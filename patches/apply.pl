#!/usr/bin/perl
# Applique tous les patchs de ce dossier à un client Dofus.
#
#   perl patches/apply.pl <dossier du client> [--no-backup]
#
# Trois sortes de patchs, appliquées dans cet ordre à chaque SWF :
# - les scripts *.pl de ce dossier, qui réécrivent du bytecode sur place (taille inchangée). Celui qui a un champ
#   « output » passe après tous les autres et écrit son résultat dans un nouveau fichier ;
# - les paquets de symboles symbols/<fichier SWF>/*.swf (faits par tools/transplant-retro-ui.py) : leurs symboles et
#   leurs noms exportés sont ajoutés au SWF, avant sa première image. Leurs numéros doivent être libres dans le SWF.
#   Ceux de symbols/<fichier SWF>/repairs/*.swf (faits par tools/repair-interface.py) remplacent au contraire les symboles
#   de même numéro, une fois les autres paquets ajoutés ;
# - les classes ActionScript 2 de sources/<fichier SWF>/__Packages/..., recompilées dans le SWF par JPEXS FFDec
#   (tools/download-ffdec.sh, ou la variable FFDEC_JAR). Chacune remplace la classe du même nom ; une classe qui
#   n'existe pas dans le SWF y est d'abord créée, vide, pour que FFDec la compile.
#   L'empreinte du SWF d'origine est dans sources/<fichier SWF>.md5.
#   @CLIENT_VERSION@, @CLIENT_BUILD@, @RUFFLE_VERSION@ et @RUFFLE_BUILD@ y sont remplacés par la variable
#   d'environnement du même nom (« dev » par défaut).
#
# L'original de chaque SWF modifié est gardé à côté, en « .orig », et sert de départ à chaque application :
# on peut donc relancer la commande après avoir changé un patch.
use strict;
use warnings;
use Compress::Zlib;
use Digest::MD5 qw(md5_hex);
use File::Basename qw(dirname basename);
use File::Find;
use File::Path qw(make_path);
use File::Spec;
use File::Temp qw(tempdir);

my ($client, $option) = @ARGV;
die "usage: $0 <client directory> [--no-backup]\n"
    if !defined $client || (defined $option && $option ne '--no-backup');

my (%patches, %variants, %md5);
my $here = File::Spec->rel2abs(dirname(__FILE__));
opendir my $dir, $here or die "$here: $!\n";
for my $name (sort grep { /\.pl$/ && $_ ne basename(__FILE__) } readdir $dir) {
    my $patch = do "$here/$name";
    die "$name: ", $@ || $! || 'invalid patch', "\n" unless ref $patch eq 'HASH';
    my $file = $patch->{file};
    die "$name: original differs from the other patches of $file\n"
        if exists $md5{$file} && $md5{$file} ne $patch->{md5};
    $md5{$file} = $patch->{md5};
    if (defined $patch->{output}) {
        push @{ $variants{$file} }, [$name, $patch->{apply}, $patch->{output}];
        $patches{$file} //= [];
        next;
    }
    push @{ $patches{$file} }, [$name, $patch->{apply}];
}

# Classes à recompiler, par SWF.
my %sources;
find({ no_chdir => 1, wanted => sub {
    return unless -f && /\.as$/;
    my ($file) = File::Spec->abs2rel($_, "$here/sources") =~ m{^(.+?\.swf)/} or die "$_: not under sources/<file>.swf/\n";
    $file =~ s{\\}{/}g;
    push @{ $sources{$file} }, $_;
} }, "$here/sources") if -d "$here/sources";
for my $file (sort keys %sources) {
    my $md5 = read_file("$here/sources/$file.md5") =~ s/\s+//gr;
    die "sources/$file: original differs from the other patches of $file\n" if exists $md5{$file} && $md5{$file} ne $md5;
    $md5{$file} = $md5;
    $patches{$file} //= [];
}
# Paquets de symboles, par SWF.
my %symbols;
find({ no_chdir => 1, wanted => sub {
    return unless -f && /\.swf$/;
    my ($file) = File::Spec->abs2rel($_, "$here/symbols") =~ m{^(.+?\.swf)[/\\](?:repairs[/\\])?[^/\\]+$} or die "$_: not under symbols/<file>.swf/\n";
    $file =~ s{\\}{/}g;
    die "symbols/$file: no other patch of this file gives the expected original\n" unless exists $md5{$file};
    push @{ $symbols{$file} }, $_;
} }, "$here/symbols") if -d "$here/symbols";
die "no patch found\n" unless %patches;

my %texts;
for my $name (qw(CLIENT_VERSION CLIENT_BUILD RUFFLE_VERSION RUFFLE_BUILD)) {
    $texts{$name} = $ENV{$name} // 'dev';
    die "$name: invalid value '$texts{$name}'\n" unless $texts{$name} =~ /^[\w .+()-]+$/;
}

# Balises qui définissent un symbole (son numéro est en tête des données).
my %definition = map { $_ => 1 } (2, 6, 7, 10, 11, 13, 14, 20, 21, 22, 32, 33, 34, 35, 36, 37, 39, 46, 48, 60, 75, 83, 84, 90, 91);

# Tout est calculé avant la première écriture : une erreur laisse le client intact.
my @outputs;
for my $file (sort keys %patches) {
    my $path = "$client/$file";
    my ($original) = grep { defined && md5_hex($_) eq $md5{$file} }
        map { -e $_ ? read_file($_) : undef } $path, "$path.orig";
    die "$path: neither this file nor its backup is the expected original\n" unless defined $original;
    my $swf = substr($original, 0, 8) . (uncompress(substr($original, 8)) // die "$path: unreadable SWF\n");
    my $size = length $swf;
    for my $patch (@{ $patches{$file} }) {
        my ($name, $apply) = @$patch;
        $swf = $apply->($swf);
        die "$name: the patch must keep the size of the uncompressed SWF\n" unless length $swf == $size;
        print "$file: $name\n";
    }
    my $repairs = qr{[/\\]repairs[/\\][^/\\]+$};
    my @packs = sort @{ $symbols{$file} // [] };
    for my $pack ((grep { !/$repairs/ } @packs), (grep { /$repairs/ } @packs)) {
        $swf = $pack =~ $repairs ? replace_symbols($swf, $pack) : add_symbols($swf, $pack);
        print "$file: symbols/", File::Spec->abs2rel($pack, "$here/symbols"), "\n";
    }
    $swf = add_class_slots($file, $swf) if $sources{$file};
    $swf = substr($swf, 0, 8) . compress(substr($swf, 8), 9);
    $swf = compile($file, $swf) if $sources{$file};
    push @outputs, [$path, $original, $swf];
    for my $variant (@{ $variants{$file} // [] }) {
        my ($name, $apply, $output) = @$variant;
        my $copy = $apply->(substr($swf, 0, 8) . uncompress(substr($swf, 8)));
        push @outputs, ["$client/$output", undef, substr($copy, 0, 8) . compress(substr($copy, 8), 9)];
        print "$file: $name -> $output\n";
    }
}
for my $output (@outputs) {
    my ($path, $original, $swf) = @$output;
    write_file("$path.orig", $original) unless !defined $original || defined $option || -e "$path.orig";
    write_file($path, $swf);
}

# Recompile les classes de sources/<file> dans le SWF (compressé), avec FFDec.
sub compile {
    my ($file, $swf) = @_;
    my $jar = $ENV{FFDEC_JAR} // "$here/../dist/ffdec/ffdec-cli.jar";
    die "FFDec not found ($jar): run tools/download-ffdec.sh or set FFDEC_JAR\n" unless -f $jar;
    my $dir = tempdir(CLEANUP => 1);
    write_file("$dir/in.swf", $swf);
    # Copie des classes, avec les versions à la place de @CLIENT_VERSION@ et des autres.
    for my $source (@{ $sources{$file} }) {
        my $copy = "$dir/src/" . File::Spec->abs2rel($source, "$here/sources/$file");
        make_path(dirname($copy));
        write_file($copy, read_file($source) =~ s/\@(CLIENT_VERSION|CLIENT_BUILD|RUFFLE_VERSION|RUFFLE_BUILD)\@/$texts{$1}/gr);
    }
    my $log = `java -jar "$jar" -importScript "$dir/in.swf" "$dir/out.swf" "$dir/src" 2>&1`;
    die "$file: compilation failed\n$log" if $? != 0 || !-f "$dir/out.swf";
    my $compiled = read_file("$dir/out.swf");
    # Une classe dont le chemin ne correspond à aucune classe du SWF serait ignorée sans erreur.
    my %before = map { $_ => 1 } action_tags($swf);
    my $changed = grep { !$before{$_} } action_tags($compiled);
    my $count = @{ $sources{$file} };
    die "$file: $count classes in sources/, but $changed replaced in the SWF\n" unless $changed == $count;
    print "$file: $_\n" for map { File::Spec->abs2rel($_, "$here/sources/$file/__Packages") } sort @{ $sources{$file} };
    return $compiled;
}

# Balises de premier niveau d'un SWF décompressé : [code, position de l'en-tête, position des données, longueur].
sub tags {
    my ($swf) = @_;
    my $pos = 8 + ((5 + 4 * (ord(substr($swf, 8, 1)) >> 3) + 7) >> 3) + 4;
    my @tags;
    while ($pos < length $swf) {
        my $start = $pos;
        my $header = unpack 'v', substr($swf, $pos, 2);
        my ($code, $length) = ($header >> 6, $header & 63);
        $pos += 2;
        ($length, $pos) = (unpack('V', substr($swf, $pos, 4)), $pos + 4) if $length == 63;
        push @tags, [$code, $start, $pos, $length];
        $pos += $length;
        last if $code == 0;
    }
    return @tags;
}

sub tag_bytes {
    my ($code, $data) = @_;
    return pack('vV', ($code << 6) | 63, length $data) . $data;
}

sub read_pack {
    my ($pack) = @_;
    my $packed = read_file($pack);
    return $packed if substr($packed, 0, 3) ne 'CWS';
    return substr($packed, 0, 8) . (uncompress(substr($packed, 8)) // die "$pack: unreadable SWF\n");
}

# Remplace, dans un SWF décompressé, les symboles qu'un paquet redéfinit : celui de même numéro laisse sa place au nouveau.
# Les symboles dont le numéro est libre sont les pièces du remplaçant qui les suit dans le paquet : ils vont juste devant.
sub replace_symbols {
    my ($swf, $pack) = @_;
    my $packed = read_pack($pack);
    my @target = grep { $definition{$_->[0]} } tags($swf);
    my %known = map { unpack('v', substr($swf, $_->[2], 2)) => 1 } @target;
    my (%replacement, $number);
    my $pieces = '';
    for my $tag (grep { $definition{$_->[0]} } tags($packed)) {
        my ($code, undef, $pos, $length) = @$tag;
        my $data = substr($packed, $pos, $length);
        $number = unpack 'v', $data;
        $pieces .= tag_bytes($code, $data);
        next unless $known{$number};
        $replacement{$number} = $pieces;
        $pieces = '';
    }
    die "$pack: symbol $number is not in the SWF\n" if $pieces ne '';
    # De la fin vers le début : les positions des balises qui restent à traiter ne bougent pas.
    for my $tag (reverse @target) {
        my (undef, $start, $pos, $length) = @$tag;
        my $content = $replacement{unpack 'v', substr($swf, $pos, 2)} // next;
        substr($swf, $start, $pos + $length - $start) = $content;
    }
    substr($swf, 4, 4) = pack 'V', length $swf;
    return $swf;
}

# Insère, devant la première image du SWF (décompressé), les symboles et les noms exportés d'un paquet.
sub add_symbols {
    my ($swf, $pack) = @_;
    my $packed = read_pack($pack);
    my @target = tags($swf);
    my $max = 0;
    for my $tag (grep { $definition{$_->[0]} } @target) {
        my $id = unpack 'v', substr($swf, $tag->[2], 2);
        $max = $id if $id > $max;
    }
    my $content = '';
    for my $tag (tags($packed)) {
        my ($code, undef, $pos, $length) = @$tag;
        next if $code == 0 || $code == 1 || $code == 9 || $code == 69;
        my $data = substr($packed, $pos, $length);
        die "$pack: symbol " . unpack('v', $data) . " is already used (last one: $max)\n"
            if $definition{$code} && unpack('v', $data) <= $max;
        $content .= tag_bytes($code, $data);
    }
    my ($frame) = grep { $_->[0] == 1 } @target or die "$pack: the SWF has no frame\n";
    substr($swf, $frame->[1], 0) = $content;
    substr($swf, 4, 4) = pack 'V', length $swf;
    return $swf;
}

# Crée, vides, les classes de sources/<file> absentes du SWF (décompressé) : symbole « __Packages.<classe> » et
# balise DoInitAction, après celles du SWF (une classe peut en étendre une autre). FFDec les remplit ensuite.
sub add_class_slots {
    my ($file, $swf) = @_;
    my @target = tags($swf);
    my (%exported, $max);
    $max = 0;
    for my $tag (@target) {
        my ($code, undef, $pos, $length) = @$tag;
        if ($definition{$code}) {
            my $id = unpack 'v', substr($swf, $pos, 2);
            $max = $id if $id > $max;
        } elsif ($code == 56) {
            my ($count, $offset) = (unpack('v', substr($swf, $pos, 2)), $pos + 2);
            for (1 .. $count) {
                my $end = index($swf, "\0", $offset + 2);
                $exported{substr($swf, $offset + 2, $end - $offset - 2)} = 1;
                $offset = $end + 1;
            }
        }
    }
    my $content = '';
    for my $source (sort @{ $sources{$file} }) {
        my $class = File::Spec->abs2rel($source, "$here/sources/$file/__Packages") =~ s{\.as$}{}r =~ s{[/\\]}{.}gr;
        next if $exported{"__Packages.$class"};
        my $id = ++$max;
        $content .= tag_bytes(39, pack('vv', $id, 1) . pack('v', 1 << 6) . pack('v', 0))
            . tag_bytes(56, pack('vv', 1, $id) . "__Packages.$class\0")
            . tag_bytes(59, pack('v', $id) . "\0");
        print "$file: new class $class\n";
    }
    return $swf if $content eq '';
    my ($last) = grep { $_->[0] == 59 } reverse @target or die "$file: no class in the SWF\n";
    substr($swf, $last->[2] + $last->[3], 0) = $content;
    substr($swf, 4, 4) = pack 'V', length $swf;
    return $swf;
}

# Contenu des balises DoInitAction de premier niveau d'un SWF compressé.
sub action_tags {
    my ($swf) = @_;
    my $data = uncompress(substr($swf, 8)) // die "unreadable SWF\n";
    my $pos = (5 + 4 * (ord($data) >> 3) + 7 >> 3) + 4;
    my @tags;
    while ($pos < length $data) {
        my $header = unpack 'v', substr($data, $pos, 2);
        my ($code, $length) = ($header >> 6, $header & 63);
        $pos += 2;
        ($length, $pos) = (unpack('V', substr($data, $pos, 4)), $pos + 4) if $length == 63;
        push @tags, substr($data, $pos, $length) if $code == 59;
        $pos += $length;
    }
    return @tags;
}

sub read_file {
    my ($path) = @_;
    open my $fh, '<:raw', $path or die "$path: $!\n";
    local $/;
    return scalar <$fh>;
}

sub write_file {
    my ($path, $content) = @_;
    open my $fh, '>:raw', $path or die "$path: $!\n";
    print $fh $content or die "$path: $!\n";
    close $fh or die "$path: $!\n";
}
