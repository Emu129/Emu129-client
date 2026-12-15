#!/usr/bin/perl
# Ajoute à la configuration « Perso » de config.xml le choix « En ligne », qui vise un serveur Emu129 à l'adresse donnée.
#
#   perl tools/home-server.pl <dossier du client> <adresse>
#
# Adresse : IPv4 ou nom de la machine (ports 450 et 8080), ou https://domaine pour un client qui passe par le relais
# d'Emu129-client-ruffle (relay/Relay.java), à l'écoute sur ce même ordinateur.
# Le choix « Local » reste disponible. L'adresse est aussi écrite dans server.txt, à côté.
# Les textes du jeu (dataserver) sont communs aux deux choix : le client essaie le serveur en ligne, puis le local.
use strict;
use warnings;

die "usage: $0 <client directory> <address>\n" unless @ARGV == 2;
my ($client, $address) = @ARGV;
my ($ip, $login_port, $http_port) = ($address, 450, 8080);
if ($address =~ m{\Ahttps?://[A-Za-z0-9.-]+(?::[0-9]+)?/?\z}) {
    ($ip, $login_port, $http_port) = ('127.0.0.1', 14500, 18080);    # ports du relais
} elsif ($address !~ /\A[A-Za-z0-9.-]+\z/) {
    die "invalid address: $address\n";
}

my $config = "$client/config.xml";
open my $in, '<:raw', $config or die "$config: $!\n";
my $xml = do { local $/; <$in> };
close $in;
die "server \"En ligne\" already present\n" if $xml =~ /<connserver name="En ligne"/;
my $eol = $xml =~ /\r\n/ ? "\r\n" : "\n";
my $online_server = qq(<connserver name="En ligne" ip="$ip" port="$login_port" \/>$eol\t\t);
my $online_texts = qq(<dataserver url="http:\/\/$ip:$http_port\/dofus\/" priority="2" \/>$eol\t\t);
$xml =~ s{(<conf name="Perso">\s*)(<connserver name="Local".*?)(<dataserver url="http:[^>]*?priority=")2"}
         {$1$online_server$2$online_texts${3}1"}s
    or die "configuration \"Perso\" not found in $config\n";
write_file($config, $xml);
write_file("$client/server.txt", "$address\n");

sub write_file {
    my ($path, $content) = @_;
    open my $f, '>:raw', $path or die "$path: $!\n";
    print $f $content;
    close $f or die "$path: $!\n";
}
