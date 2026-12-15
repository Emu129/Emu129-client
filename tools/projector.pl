#!/usr/bin/perl
# Assemble un exécutable autonome : lecteur Flash + SWF + marque + taille du SWF.
#
#   perl tools/projector.pl <lecteur> <swf> <sortie>
#
# Un SWF ouvert comme simple fichier n'a pas le droit d'aller sur le réseau, et le client refuse de démarrer.
# Dans un exécutable autonome, ce blocage n'existe pas.
use strict;
use warnings;

die "usage: $0 <player> <swf> <output>\n" unless @ARGV == 3;
my ($player, $swf, $output) = @ARGV;
my ($program, $movie) = (read_file($player), read_file($swf));
die "$swf is not a SWF\n" unless $movie =~ /^[FC]WS/;
open my $fh, '>:raw', $output or die "$output: $!\n";
print $fh $program, $movie, pack('VV', 0xFA123456, length $movie) or die "$output: $!\n";
close $fh or die "$output: $!\n";
chmod 0755, $output;

sub read_file {
    my ($path) = @_;
    open my $f, '<:raw', $path or die "$path: $!\n";
    local $/;
    return scalar <$f>;
}
