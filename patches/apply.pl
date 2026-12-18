#!/usr/bin/perl
# Applique tous les patchs de ce dossier à un client Dofus.
#
#   perl patches/apply.pl <dossier du client> [--no-backup]
#
# Deux sortes de patchs, appliquées dans cet ordre à chaque SWF :
# - les scripts *.pl de ce dossier, qui réécrivent du bytecode sur place (taille inchangée) ;
# - les classes ActionScript 2 de sources/<fichier SWF>/__Packages/..., recompilées dans le SWF par JPEXS FFDec
#   (tools/download-ffdec.sh, ou la variable FFDEC_JAR). Chacune remplace la classe du même nom.
#   L'empreinte du SWF d'origine est dans sources/<fichier SWF>.md5.
#   @CLIENT_VERSION@ y est remplacé par la variable CLIENT_VERSION (« dev » par défaut).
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

my (%patches, %md5);
my $here = File::Spec->rel2abs(dirname(__FILE__));
opendir my $dir, $here or die "$here: $!\n";
for my $name (sort grep { /\.pl$/ && $_ ne basename(__FILE__) } readdir $dir) {
    my $patch = do "$here/$name";
    die "$name: ", $@ || $! || 'invalid patch', "\n" unless ref $patch eq 'HASH';
    my $file = $patch->{file};
    die "$name: original differs from the other patches of $file\n"
        if exists $md5{$file} && $md5{$file} ne $patch->{md5};
    $md5{$file} = $patch->{md5};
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
die "no patch found\n" unless %patches;

my $version = $ENV{CLIENT_VERSION} // 'dev';
die "CLIENT_VERSION: invalid value '$version'\n" unless $version =~ /^[\w .+()-]+$/;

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
    $swf = substr($swf, 0, 8) . compress(substr($swf, 8), 9);
    $swf = compile($file, $swf) if $sources{$file};
    push @outputs, [$path, $original, $swf];
}
for my $output (@outputs) {
    my ($path, $original, $swf) = @$output;
    write_file("$path.orig", $original) unless defined $option || -e "$path.orig";
    write_file($path, $swf);
}

# Recompile les classes de sources/<file> dans le SWF (compressé), avec FFDec.
sub compile {
    my ($file, $swf) = @_;
    my $jar = $ENV{FFDEC_JAR} // "$here/../dist/ffdec/ffdec-cli.jar";
    die "FFDec not found ($jar): run tools/download-ffdec.sh or set FFDEC_JAR\n" unless -f $jar;
    my $dir = tempdir(CLEANUP => 1);
    write_file("$dir/in.swf", $swf);
    # Copie des classes, avec la version du client à la place de @CLIENT_VERSION@.
    for my $source (@{ $sources{$file} }) {
        my $copy = "$dir/src/" . File::Spec->abs2rel($source, "$here/sources/$file");
        make_path(dirname($copy));
        write_file($copy, read_file($source) =~ s/\@CLIENT_VERSION\@/$version/gr);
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
