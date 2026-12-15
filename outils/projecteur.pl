#!/usr/bin/perl
# Assemble un exécutable autonome : lecteur Flash + SWF + marque + taille du SWF.
#
#   perl outils/projecteur.pl <lecteur> <swf> <sortie>
#
# Un SWF ouvert comme simple fichier n'a pas le droit d'aller sur le réseau, et le client refuse de démarrer.
# Dans un exécutable autonome, ce blocage n'existe pas.
use strict;
use warnings;

die "usage : $0 <lecteur> <swf> <sortie>\n" unless @ARGV == 3;
my ($lecteur, $swf, $sortie) = @ARGV;
my ($programme, $film) = (lire($lecteur), lire($swf));
die "$swf n'est pas un SWF\n" unless $film =~ /^[FC]WS/;
open my $fh, '>:raw', $sortie or die "$sortie : $!\n";
print $fh $programme, $film, pack('VV', 0xFA123456, length $film) or die "$sortie : $!\n";
close $fh or die "$sortie : $!\n";
chmod 0755, $sortie;

sub lire {
    my ($chemin) = @_;
    open my $f, '<:raw', $chemin or die "$chemin : $!\n";
    local $/;
    return scalar <$f>;
}
