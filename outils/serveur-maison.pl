#!/usr/bin/perl
# Ajoute en tête de config.xml une configuration « Maison » qui vise un serveur Emu129 à l'adresse donnée.
#
#   perl outils/serveur-maison.pl <dossier du client> <adresse>
#
# Adresse : IPv4 ou nom de la machine (ports 450 et 8080), ou https://domaine pour un client qui passe par le relais
# d'Emu129-client-ruffle (relais/Relais.java), à l'écoute sur ce même ordinateur.
# La configuration « Local » reste disponible. L'adresse est aussi écrite dans serveur.txt, à côté.
use strict;
use warnings;

die "usage : $0 <dossier du client> <adresse>\n" unless @ARGV == 2;
my ($client, $adresse) = @ARGV;
my ($ip, $connexion, $http) = ($adresse, 450, 8080);
if ($adresse =~ m{\Ahttps?://[A-Za-z0-9.-]+(?::[0-9]+)?/?\z}) {
    ($ip, $connexion, $http) = ('127.0.0.1', 14500, 18080);    # ports du relais
} elsif ($adresse !~ /\A[A-Za-z0-9.-]+\z/) {
    die "adresse invalide : $adresse\n";
}

my $config = "$client/config.xml";
open my $entree, '<:raw', $config or die "$config : $!\n";
my $xml = do { local $/; <$entree> };
close $entree;
die "configuration « Maison » déjà présente\n" if $xml =~ /<conf name="Maison">/;
my $fin = $xml =~ /\r\n/ ? "\r\n" : "\n";
my $ajout = join $fin,
    '<conf name="Maison">',
    qq(\t\t<connserver name="Maison" ip="$ip" port="$connexion" />),
    "\t\t<dataserver url=\"data/\" type=\"local\" priority=\"3\" />",
    qq(\t\t<dataserver url="http://$ip:$http/dofus/" priority="2" />),
    "\t</conf>", "\t";
$xml =~ s/(?=<conf name="Local">)/$ajout/ or die "configuration « Local » introuvable dans $config\n";
ecrire($config, $xml);
ecrire("$client/serveur.txt", "$adresse\n");

sub ecrire {
    my ($chemin, $contenu) = @_;
    open my $f, '>:raw', $chemin or die "$chemin : $!\n";
    print $f $contenu;
    close $f or die "$chemin : $!\n";
}
