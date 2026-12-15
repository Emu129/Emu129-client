#!/usr/bin/perl
# Ajoute à la configuration « Perso » de config.xml le choix « En ligne », qui vise un serveur Emu129 à l'adresse donnée.
#
#   perl outils/serveur-maison.pl <dossier du client> <adresse>
#
# Adresse : IPv4 ou nom de la machine (ports 450 et 8080), ou https://domaine pour un client qui passe par le relais
# d'Emu129-client-ruffle (relais/Relais.java), à l'écoute sur ce même ordinateur.
# Le choix « Local » reste disponible. L'adresse est aussi écrite dans serveur.txt, à côté.
# Les textes du jeu (dataserver) sont communs aux deux choix : le client essaie le serveur en ligne, puis le local.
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
die "choix « En ligne » déjà présent\n" if $xml =~ /<connserver name="En ligne"/;
my $fin = $xml =~ /\r\n/ ? "\r\n" : "\n";
my $connexion_en_ligne = qq(<connserver name="En ligne" ip="$ip" port="$connexion" \/>$fin\t\t);
my $textes_en_ligne = qq(<dataserver url="http:\/\/$ip:$http\/dofus\/" priority="2" \/>$fin\t\t);
$xml =~ s{(<conf name="Perso">\s*)(<connserver name="Local".*?)(<dataserver url="http:[^>]*?priority=")2"}
         {$1$connexion_en_ligne$2$textes_en_ligne${3}1"}s
    or die "configuration « Perso » introuvable dans $config\n";
ecrire($config, $xml);
ecrire("$client/serveur.txt", "$adresse\n");

sub ecrire {
    my ($chemin, $contenu) = @_;
    open my $f, '>:raw', $chemin or die "$chemin : $!\n";
    print $f $contenu;
    close $f or die "$chemin : $!\n";
}
