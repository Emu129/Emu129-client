#!/usr/bin/perl
# Tests de tools/home-server.pl : le choix « En ligne » ajouté à config.xml.
use strict;
use warnings;
use File::Basename qw(dirname);
use File::Spec;
use File::Temp qw(tempdir);
use Test::More;

my $ROOT = File::Spec->rel2abs(dirname(__FILE__)) . '/..';
my $TOOL = "$ROOT/tools/home-server.pl";

sub read_file {
    my ($path) = @_;
    open my $fh, '<:raw', $path or die "$path: $!";
    local $/;
    return scalar <$fh>;
}

sub write_file {
    my ($path, $content) = @_;
    open my $fh, '>:raw', $path or die "$path: $!";
    print $fh $content;
    close $fh or die "$path: $!";
}

# Un dossier de client avec ce config.xml, puis l'outil : code de sortie, sortie, dossier.
sub run {
    my ($config, @arguments) = @_;
    my $dir = tempdir(CLEANUP => 1);
    write_file("$dir/config.xml", $config) if defined $config;
    my $command = join ' ', map { "'$_'" } $^X, $TOOL, (@arguments ? ($dir, @arguments) : ());
    my $output = `$command 2>&1`;
    return ($? >> 8, $output, $dir);
}

my $CONFIG = read_file("$ROOT/client/config.xml");
my $eol = $CONFIG =~ /\r\n/ ? "\r\n" : "\n";

subtest 'the real config.xml gets the online server before the local one' => sub {
    my ($code, $output, $dir) = run($CONFIG, '192.0.2.1');
    is($code, 0, 'succeeds') or diag($output);
    my $xml = read_file("$dir/config.xml");
    my ($perso) = $xml =~ m{(<conf name="Perso">.*?</conf>)}s;
    like($perso, qr{<conf name="Perso">\s*<connserver name="En ligne" ip="192\.0\.2\.1" port="450" />\Q$eol\E\t\t<connserver name="Local"},
        'online server first, on the game ports');
    like($perso, qr{<dataserver url="http://192\.0\.2\.1:8080/dofus/" priority="2" />\Q$eol\E\t\t<dataserver url="http:[^>]*priority="1"},
        'online texts first, local texts as a fallback');
    is(() = $perso =~ /<connserver /g, 2, 'two servers in Perso');
    is(() = $perso =~ /priority="2"/g, 1, 'one first choice for the texts');
    # Hors de la configuration « Perso », rien ne change.
    my $expected = $CONFIG;
    $expected =~ s{<conf name="Perso">.*?</conf>}{}s;
    $xml =~ s{<conf name="Perso">.*?</conf>}{}s;
    is($xml, $expected, 'the other configurations are untouched');
    is(read_file("$dir/server.txt"), "192.0.2.1\n", 'the address is written beside');
};

subtest 'a site address goes through the relay on this computer' => sub {
    for my $address ('https://play.example.org', 'https://play.example.org/', 'http://play.example.org:8443') {
        my ($code, $output, $dir) = run($CONFIG, $address);
        is($code, 0, "$address: succeeds") or diag($output);
        my $xml = read_file("$dir/config.xml");
        like($xml, qr{<connserver name="En ligne" ip="127\.0\.0\.1" port="14500" />}, "$address: relay login port");
        like($xml, qr{<dataserver url="http://127\.0\.0\.1:18080/dofus/" priority="2" />}, "$address: relay texts port");
        is(read_file("$dir/server.txt"), "$address\n", "$address: the site address is kept beside");
    }
    my ($code, $output, $dir) = run($CONFIG, 'my-server.lan');
    is($code, 0, 'machine name: succeeds') or diag($output);
    like(read_file("$dir/config.xml"), qr{<connserver name="En ligne" ip="my-server\.lan" port="450" />}, 'machine name: used as it is');
};

subtest 'the tool refuses what it cannot do' => sub {
    for my $address ('192.0.2.1" port="1', 'a b', 'https://play.example.org/path', 'ftp://play.example.org', "x\ny", '') {
        my ($code, $output, $dir) = run($CONFIG, $address);
        isnt($code, 0, 'invalid address: fails');
        like($output, qr{\Ainvalid address: }, 'invalid address: says why');
        is(read_file("$dir/config.xml"), $CONFIG, 'invalid address: config.xml is untouched');
        ok(!-e "$dir/server.txt", 'invalid address: no server.txt');
    }

    my ($code, $output, $dir) = run($CONFIG, '192.0.2.1');
    my $once = read_file("$dir/config.xml");
    $output = `'$^X' '$TOOL' '$dir' 192.0.2.2 2>&1`;
    isnt($? >> 8, 0, 'second time: fails');
    is($output, qq(server "En ligne" already present\n), 'second time: says why');
    is(read_file("$dir/config.xml"), $once, 'second time: config.xml is untouched');
    is(read_file("$dir/server.txt"), "192.0.2.1\n", 'second time: server.txt is untouched');

    ($code, $output, $dir) = run('<config><conf name="Other"></conf></config>', '192.0.2.1');
    isnt($code, 0, 'no Perso configuration: fails');
    like($output, qr{\Aconfiguration "Perso" not found in }, 'no Perso configuration: says why');
    ok(!-e "$dir/server.txt", 'no Perso configuration: no server.txt');

    ($code, $output, $dir) = run(undef, '192.0.2.1');
    isnt($code, 0, 'no config.xml: fails');
    like($output, qr{config\.xml: }, 'no config.xml: says which file');

    ($code, $output) = run($CONFIG);
    isnt($code, 0, 'no argument: fails');
    like($output, qr{\Ausage: .*home-server\.pl <client directory> <address>\n\z}, 'no argument: usage');
};

subtest 'line endings of config.xml are kept' => sub {
    my $unix = "<conf name=\"Perso\">\n\t\t<connserver name=\"Local\" ip=\"127.0.0.1\" port=\"450\" />\n"
        . "\t\t<dataserver url=\"http://127.0.0.1:8080/dofus/\" priority=\"2\" />\n\t</conf>\n";
    (my $windows = $unix) =~ s/\n/\r\n/g;
    my ($code, $output, $dir) = run($unix, '192.0.2.1');
    is(read_file("$dir/config.xml"), "<conf name=\"Perso\">\n\t\t<connserver name=\"En ligne\" ip=\"192.0.2.1\" port=\"450\" />\n"
        . "\t\t<connserver name=\"Local\" ip=\"127.0.0.1\" port=\"450\" />\n"
        . "\t\t<dataserver url=\"http://192.0.2.1:8080/dofus/\" priority=\"2\" />\n"
        . "\t\t<dataserver url=\"http://127.0.0.1:8080/dofus/\" priority=\"1\" />\n\t</conf>\n", 'unix file');
    ($code, $output, $dir) = run($windows, '192.0.2.1');
    my $result = read_file("$dir/config.xml");
    is(() = $result =~ /\r\n/g, 6, 'windows file: every line ends the windows way');
    is(() = $result =~ /(?<!\r)\n/g, 0, 'windows file: no unix line ending');
};

done_testing();
