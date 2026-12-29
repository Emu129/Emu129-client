#!/usr/bin/perl
# Tests de patches/apply.pl sur un faux client : de petits SWF écrits ici, et des patchs faits pour eux.
#
#   prove tests
#
# La recompilation des classes par FFDec n'est pas rejouée ici : la CI applique les vrais patchs au vrai client.
use strict;
use warnings;
use Compress::Zlib;
use Digest::MD5 qw(md5_hex);
use File::Basename qw(dirname);
use File::Copy qw(copy);
use File::Path qw(make_path remove_tree);
use File::Spec;
use File::Temp qw(tempdir);
use Test::More;

my $APPLY = File::Spec->rel2abs(dirname(__FILE__)) . '/../patches/apply.pl';

# ---------- Faux SWF ----------

sub tag {
    my ($code, $data) = @_;
    return pack('v', ($code << 6) | length $data) . $data if length $data < 63;
    return pack('vV', ($code << 6) | 63, length $data) . $data;
}

# SWF compressé : en-tête, cadre vide (un octet), cadence, nombre d'images, puis les balises.
sub swf {
    my (@tags) = @_;
    my $body = "\0" . pack('vv', 25 << 8, 1) . join('', @tags);
    return 'CWS' . chr(8) . pack('V', 8 + length $body) . compress($body, 9);
}

sub body {
    my ($swf) = @_;
    return uncompress(substr($swf, 8));
}

sub sprite { my ($id) = @_; return tag(39, pack('vv', $id, 1) . tag(1, '') . tag(0, '')) }
sub export { my ($id, $name) = @_; return tag(56, pack('vv', 1, $id) . "$name\0") }
sub class_code { my ($id, $code) = @_; return tag(59, pack('v', $id) . $code) }
my ($SHOW_FRAME, $END) = (tag(1, ''), tag(0, ''));

# Le SWF de départ de presque tous les tests : un symbole, une classe « AAAA », une image.
my $ORIGINAL = swf(sprite(1), export(1, '__Packages.shop.Basket'), class_code(1, 'AAAA'), $SHOW_FRAME, $END);

# ---------- Faux dépôt ----------

sub write_file {
    my ($path, $content) = @_;
    make_path(dirname($path));
    open my $fh, '>:raw', $path or die "$path: $!";
    print $fh $content;
    close $fh or die "$path: $!";
}

sub read_file {
    my ($path) = @_;
    open my $fh, '<:raw', $path or die "$path: $!";
    local $/;
    return scalar <$fh>;
}

# Patch qui remplace un texte par un autre dans le SWF décompressé.
sub replace_patch {
    my ($file, $md5, $old, $new, $output) = @_;
    my $extra = defined $output ? "output => '$output'," : '';
    return <<"PATCH";
return {
    file => '$file', md5 => '$md5', $extra
    apply => sub { my (\$swf) = \@_; \$swf =~ s/$old/$new/ or die "text $old not found\\n"; return \$swf; },
};
PATCH
}

# Un dépôt (patches/ avec apply.pl) et un client, dans un dossier temporaire. Toujours le même dossier, vidé à chaque
# fois : la mesure de couverture (KEEP_TEST_FILES=1 pour le garder) y retrouve un seul apply.pl.
my $BASE = tempdir(CLEANUP => !$ENV{KEEP_TEST_FILES});

sub workspace {
    my (%files) = @_;
    my $dir = "$BASE/work";
    remove_tree($dir);
    make_path("$dir/patches", "$dir/client");
    copy($APPLY, "$dir/patches/apply.pl") or die $!;
    write_file("$dir/$_", $files{$_}) for keys %files;
    return $dir;
}

# Lance apply.pl : code de sortie, puis sortie standard et d'erreur réunies.
sub apply {
    my ($dir, @arguments) = @_;
    local %ENV = %ENV;
    delete @ENV{qw(CLIENT_VERSION CLIENT_BUILD RUFFLE_VERSION RUFFLE_BUILD)};
    $ENV{$main::setting} = $main::version if defined $main::version;
    $ENV{FFDEC_JAR} = "$dir/no-ffdec.jar";
    my $command = join ' ', map { "'$_'" } $^X, "$dir/patches/apply.pl", @arguments;
    my $output = `$command 2>&1`;
    return ($? >> 8, $output);
}

my $MD5 = md5_hex($ORIGINAL);
our $version;    # version du prochain lancement, si elle est définie
our $setting = 'CLIENT_VERSION';    # variable qui la porte

# ---------- Patchs de bytecode ----------

subtest 'a patch rewrites the SWF and keeps the original beside it' => sub {
    my $dir = workspace(
        'client/modules/core.swf' => $ORIGINAL,
        'client/untouched.swf'    => 'untouched',
        'patches/a-first.pl'      => replace_patch('modules/core.swf', $MD5, 'AAAA', 'BBBB'),
        'patches/b-second.pl'     => replace_patch('modules/core.swf', $MD5, 'BBBB', 'CCCC'),
    );
    my ($code, $output) = apply($dir, "$dir/client");
    is($code, 0, 'succeeds') or diag($output);
    is($output, "modules/core.swf: a-first.pl\nmodules/core.swf: b-second.pl\n", 'patches are applied in name order');
    my $patched = read_file("$dir/client/modules/core.swf");
    is(substr($patched, 0, 8), substr($ORIGINAL, 0, 8), 'header is kept');
    is(body($patched), body($ORIGINAL) =~ s/AAAA/CCCC/r, 'both patches are applied');
    is(read_file("$dir/client/modules/core.swf.orig"), $ORIGINAL, 'original is kept as .orig');
    is(read_file("$dir/client/untouched.swf"), 'untouched', 'other files are left alone');
    ok(!-e "$dir/client/untouched.swf.orig", 'no backup for a file without patch');

    # Deuxième passage : repart de l'original, pas du fichier déjà patché.
    ($code, $output) = apply($dir, "$dir/client");
    is($code, 0, 'second run succeeds') or diag($output);
    is(read_file("$dir/client/modules/core.swf"), $patched, 'second run gives the same file');
    is(read_file("$dir/client/modules/core.swf.orig"), $ORIGINAL, 'backup is still the original');
};

subtest '--no-backup leaves no .orig' => sub {
    my $dir = workspace(
        'client/modules/core.swf' => $ORIGINAL,
        'patches/a.pl'            => replace_patch('modules/core.swf', $MD5, 'AAAA', 'BBBB'),
    );
    my ($code, $output) = apply($dir, "$dir/client", '--no-backup');
    is($code, 0, 'succeeds') or diag($output);
    is(body(read_file("$dir/client/modules/core.swf")), body($ORIGINAL) =~ s/AAAA/BBBB/r, 'patch is applied');
    ok(!-e "$dir/client/modules/core.swf.orig", 'no backup');
    # Sans sauvegarde, le fichier patché n'est plus l'original attendu.
    ($code, $output) = apply($dir, "$dir/client", '--no-backup');
    is($code >= 1, 1, 'second run fails');
    like($output, qr{client/modules/core\.swf: neither this file nor its backup is the expected original}, 'and says why');
};

subtest 'an error leaves the whole client intact' => sub {
    my $other = swf(sprite(1), class_code(1, 'ZZZZ'), $SHOW_FRAME, $END);
    my %client = ('client/a.swf' => $ORIGINAL, 'client/b.swf' => $other);
    my %cases = (
        'unexpected original' => [
            { 'patches/a.pl' => replace_patch('a.swf', $MD5, 'AAAA', 'BBBB'),
              'patches/b.pl' => replace_patch('b.swf', '0' x 32, 'ZZZZ', 'YYYY') },
            qr{client/b\.swf: neither this file nor its backup is the expected original},
        ],
        'patch that changes the size' => [
            { 'patches/a.pl' => replace_patch('a.swf', $MD5, 'AAAA', 'BBBB'),
              'patches/b.pl' => replace_patch('b.swf', md5_hex($other), 'ZZZZ', 'YYYYY') },
            qr{b\.pl: the patch must keep the size of the uncompressed SWF},
        ],
        'patch that does not find its target' => [
            { 'patches/a.pl' => replace_patch('a.swf', $MD5, 'AAAA', 'BBBB'),
              'patches/b.pl' => replace_patch('b.swf', md5_hex($other), 'QQQQ', 'YYYY') },
            qr{text QQQQ not found},
        ],
        'missing file' => [
            { 'patches/a.pl' => replace_patch('a.swf', $MD5, 'AAAA', 'BBBB'),
              'patches/c.pl' => replace_patch('c.swf', $MD5, 'AAAA', 'BBBB') },
            qr{client/c\.swf: neither this file nor its backup is the expected original},
        ],
    );
    for my $name (sort keys %cases) {
        my ($patches, $message) = @{ $cases{$name} };
        my $dir = workspace(%client, %$patches);
        my ($code, $output) = apply($dir, "$dir/client");
        isnt($code, 0, "$name: fails");
        like($output, $message, "$name: says why");
        is(read_file("$dir/client/a.swf"), $ORIGINAL, "$name: the first file is not written");
        is(read_file("$dir/client/b.swf"), $other, "$name: the second file is not written");
        ok(!-e "$dir/client/a.swf.orig", "$name: no backup");
    }
};

subtest 'patches of one file must agree on its original' => sub {
    my $dir = workspace(
        'client/a.swf' => $ORIGINAL,
        'patches/a.pl' => replace_patch('a.swf', $MD5, 'AAAA', 'BBBB'),
        'patches/b.pl' => replace_patch('a.swf', '1' x 32, 'BBBB', 'CCCC'),
    );
    my ($code, $output) = apply($dir, "$dir/client");
    isnt($code, 0, 'fails');
    is($output, "b.pl: original differs from the other patches of a.swf\n", 'says which patch');
    is(read_file("$dir/client/a.swf"), $ORIGINAL, 'client is intact');
};

subtest 'a patch with an output writes a variant after the other patches' => sub {
    my $dir = workspace(
        'client/a.swf'       => $ORIGINAL,
        'patches/a-variant.pl' => replace_patch('a.swf', $MD5, 'BBBB', 'VVVV', 'variants/a60.swf'),
        'patches/z-patch.pl'   => replace_patch('a.swf', $MD5, 'AAAA', 'BBBB'),
    );
    make_path("$dir/client/variants");
    my ($code, $output) = apply($dir, "$dir/client");
    is($code, 0, 'succeeds') or diag($output);
    is($output, "a.swf: z-patch.pl\na.swf: a-variant.pl -> variants/a60.swf\n", 'the variant comes last');
    is(body(read_file("$dir/client/a.swf")), body($ORIGINAL) =~ s/AAAA/BBBB/r, 'the file has the ordinary patch only');
    is(body(read_file("$dir/client/variants/a60.swf")), body($ORIGINAL) =~ s/AAAA/VVVV/r, 'the variant has both');
    ok(!-e "$dir/client/variants/a60.swf.orig", 'a variant has no backup');
};

subtest 'a file with only a variant is rewritten unchanged' => sub {
    my $dir = workspace(
        'client/a.swf'         => $ORIGINAL,
        'patches/a-variant.pl' => replace_patch('a.swf', $MD5, 'AAAA', 'VVVV', 'a60.swf'),
    );
    my ($code, $output) = apply($dir, "$dir/client");
    is($code, 0, 'succeeds') or diag($output);
    is(body(read_file("$dir/client/a.swf")), body($ORIGINAL), 'the file keeps its content');
    is(body(read_file("$dir/client/a60.swf")), body($ORIGINAL) =~ s/AAAA/VVVV/r, 'the variant is written');
};

# ---------- Paquets de symboles ----------

subtest 'symbols are added before the first frame' => sub {
    my $pack = swf(tag(69, pack('V', 0)), tag(9, "\0\0\0"), sprite(2), export(2, 'RetroButton'), $SHOW_FRAME, $END);
    my $plain = 'FWS' . substr($pack, 3, 5) . body($pack);    # paquet non compressé : accepté aussi
    for my $case (['compressed', $pack], ['uncompressed', $plain]) {
        my ($name, $content) = @$case;
        my $dir = workspace(
            'client/a.swf'                      => $ORIGINAL,
            'patches/a.pl'                      => replace_patch('a.swf', $MD5, 'AAAA', 'BBBB'),
            'patches/symbols/a.swf/buttons.swf' => $content,
        );
        my ($code, $output) = apply($dir, "$dir/client");
        is($code, 0, "$name: succeeds") or diag($output);
        is($output, "a.swf: a.pl\na.swf: symbols/a.swf/buttons.swf\n", "$name: says what it adds");
        my $expected = swf(sprite(1), export(1, '__Packages.shop.Basket'), class_code(1, 'BBBB'),
            tag_long(39, pack('vv', 2, 1) . tag(1, '') . tag(0, '')), tag_long(56, pack('vv', 1, 2) . "RetroButton\0"),
            $SHOW_FRAME, $END);
        my $patched = read_file("$dir/client/a.swf");
        is(body($patched), body($expected), "$name: symbol and name are before the frame, without the pack's own tags");
        is(unpack('V', substr($patched, 4, 4)), 8 + length body($patched), "$name: the length in the header follows");
    }
};

sub tag_long { my ($code, $data) = @_; return pack('vV', ($code << 6) | 63, length $data) . $data }

subtest 'a symbol number already used is refused' => sub {
    my $dir = workspace(
        'client/a.swf'                      => $ORIGINAL,
        'patches/a.pl'                      => replace_patch('a.swf', $MD5, 'AAAA', 'BBBB'),
        'patches/symbols/a.swf/buttons.swf' => swf(sprite(1), $SHOW_FRAME, $END),
    );
    my ($code, $output) = apply($dir, "$dir/client");
    isnt($code, 0, 'fails');
    like($output, qr{buttons\.swf: symbol 1 is already used \(last one: 1\)}, 'says which symbol');
    is(read_file("$dir/client/a.swf"), $ORIGINAL, 'client is intact');
};

subtest 'a repaired symbol takes the place of the one with its number' => sub {
    my $before = swf(sprite(1), sprite(2), sprite(3), class_code(1, 'AAAA'), $SHOW_FRAME, $END);
    my $shape = pack('v', 2) . 'repaired drawing';
    my %files = (
        'client/a.swf' => $before,
        'patches/a.pl' => replace_patch('a.swf', md5_hex($before), 'AAAA', 'BBBB'),
    );
    my $piece = pack('v', 60000) . 'piece';
    my $dir = workspace(
        %files,
        'patches/symbols/a.swf/repairs/icons.swf' => swf(tag(2, $piece), tag(2, $shape), $SHOW_FRAME, $END),
        'patches/symbols/a.swf/windows.swf'       => swf(sprite(4), $SHOW_FRAME, $END),
    );
    my ($code, $output) = apply($dir, "$dir/client");
    is($code, 0, 'succeeds') or diag($output);
    is($output, "a.swf: a.pl\na.swf: symbols/a.swf/windows.swf\na.swf: symbols/a.swf/repairs/icons.swf\n",
        'repairs come after the added symbols');
    my $expected = swf(sprite(1), tag_long(2, $piece), tag_long(2, $shape), sprite(3), class_code(1, 'BBBB'),
        tag_long(39, pack('vv', 4, 1) . tag(1, '') . tag(0, '')), $SHOW_FRAME, $END);
    my $patched = read_file("$dir/client/a.swf");
    is(body($patched), body($expected), 'only this symbol changes, at the same place, with its piece before it');
    is(unpack('V', substr($patched, 4, 4)), 8 + length body($patched), 'the length in the header follows');

    $dir = workspace(%files, 'patches/symbols/a.swf/repairs/icons.swf' => swf(sprite(4), $SHOW_FRAME, $END));
    ($code, $output) = apply($dir, "$dir/client");
    isnt($code, 0, 'unknown number: fails');
    like($output, qr{icons\.swf: symbol 4 is not in the SWF}, 'unknown number: says which one');
    is(read_file("$dir/client/a.swf"), $before, 'unknown number: client is intact');
};

subtest 'symbols need a SWF with a frame and a known original' => sub {
    my $no_frame = swf(sprite(1), class_code(1, 'AAAA'), $END);
    my $dir = workspace(
        'client/a.swf'                      => $no_frame,
        'patches/a.pl'                      => replace_patch('a.swf', md5_hex($no_frame), 'AAAA', 'BBBB'),
        'patches/symbols/a.swf/buttons.swf' => swf(sprite(2), $SHOW_FRAME, $END),
    );
    my ($code, $output) = apply($dir, "$dir/client");
    isnt($code, 0, 'without frame: fails');
    like($output, qr{buttons\.swf: the SWF has no frame}, 'without frame: says why');

    $dir = workspace(
        'client/a.swf'                      => $ORIGINAL,
        'client/b.swf'                      => $ORIGINAL,
        'patches/a.pl'                      => replace_patch('a.swf', $MD5, 'AAAA', 'BBBB'),
        'patches/symbols/b.swf/buttons.swf' => swf(sprite(2), $SHOW_FRAME, $END),
    );
    ($code, $output) = apply($dir, "$dir/client");
    isnt($code, 0, 'without other patch: fails');
    is($output, "symbols/b.swf: no other patch of this file gives the expected original\n", 'without other patch: says why');
};

# ---------- Classes à recompiler ----------

subtest 'sources need FFDec and agree with the patches on the original' => sub {
    my $dir = workspace(
        'client/loader.swf'                                         => $ORIGINAL,
        'patches/sources/loader.swf.md5'                            => "$MD5\n",
        'patches/sources/loader.swf/__Packages/shop/Basket.as'      => "class shop.Basket {}\n",
        'patches/sources/loader.swf/__Packages/shop/tools/Scale.as' => "class shop.tools.Scale {}\n",
    );
    my ($code, $output) = apply($dir, "$dir/client");
    isnt($code, 0, 'without FFDec: fails');
    # La classe absente du SWF y est d'abord créée ; celle qui existe déjà ne l'est pas.
    like($output, qr{^loader\.swf: new class shop\.tools\.Scale$}m, 'the class missing from the SWF gets a slot');
    unlike($output, qr{new class shop\.Basket}, 'the class already in the SWF does not');
    like($output, qr{^FFDec not found \(\Q$dir\E/no-ffdec\.jar\)}m, 'without FFDec: says so');
    is(read_file("$dir/client/loader.swf"), $ORIGINAL, 'without FFDec: client is intact');

    write_file("$dir/patches/a.pl", replace_patch('loader.swf', '2' x 32, 'AAAA', 'BBBB'));
    ($code, $output) = apply($dir, "$dir/client");
    isnt($code, 0, 'different original: fails');
    is($output, "sources/loader.swf: original differs from the other patches of loader.swf\n", 'different original: says why');
};

# ---------- Arguments ----------

subtest 'arguments and settings are checked' => sub {
    my $dir = workspace(
        'client/a.swf' => $ORIGINAL,
        'patches/a.pl' => replace_patch('a.swf', $MD5, 'AAAA', 'BBBB'),
    );
    my ($code, $output) = apply($dir);
    isnt($code, 0, 'no client: fails');
    like($output, qr{\Ausage: .*apply\.pl <client directory> \[--no-backup\]\n\z}, 'no client: usage');
    ($code, $output) = apply($dir, "$dir/client", '--backup');
    isnt($code, 0, 'unknown option: fails');
    like($output, qr{\Ausage: }, 'unknown option: usage');
    is(read_file("$dir/client/a.swf"), $ORIGINAL, 'unknown option: client is intact');

    for my $name (qw(CLIENT_VERSION CLIENT_BUILD RUFFLE_VERSION RUFFLE_BUILD)) {
        local $main::setting = $name;
        for my $version ('v1.2.3', 'dev 0a1b2c3', '2026-12-15', '140') {
            local $main::version = $version;
            ($code, $output) = apply($dir, "$dir/client");
            is($code, 0, "$name '$version' is accepted") or diag($output);
        }
        for my $version ('1.2.3"', 'a<b', "two\nlines", '', 'x;y') {
            local $main::version = $version;
            ($code, $output) = apply($dir, "$dir/client");
            isnt($code, 0, "invalid $name: fails");
            like($output, qr{\A$name: invalid value '}, "invalid $name: says why");
        }
    }

    my $empty = workspace('client/a.swf' => $ORIGINAL);
    ($code, $output) = apply($empty, "$empty/client");
    isnt($code, 0, 'no patch: fails');
    is($output, "no patch found\n", 'no patch: says why');

    my $invalid = workspace('client/a.swf' => $ORIGINAL, 'patches/a.pl' => "1;\n");
    ($code, $output) = apply($invalid, "$invalid/client");
    isnt($code, 0, 'patch that is not a description: fails');
    like($output, qr{\Aa\.pl: }, 'patch that is not a description: named');

    my $broken = workspace('client/a.swf' => $ORIGINAL, 'patches/a.pl' => "return {;\n");
    ($code, $output) = apply($broken, "$broken/client");
    isnt($code, 0, 'patch that does not compile: fails');
    like($output, qr{\Aa\.pl: syntax error}, 'patch that does not compile: named with its error');
};

done_testing();
