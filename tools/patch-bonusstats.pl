#!/usr/bin/perl
# Fenêtre « Stats » (dofus.graphics.gapi.ui.BonusStats) de modules/core.swf :
# envoie tous les points en un paquet « AB<caractéristique>|<points> » au lieu d'un « AB<caractéristique> » par cran.
#
#   perl tools/patch-bonusstats.pl <core.swf d'origine> <core.swf modifié>
#
# Le code est remplacé sur place, à taille égale : le fichier décompressé garde sa longueur et le reste est intact.
use strict;
use warnings;
use Compress::Zlib;
use Digest::MD5 qw(md5_hex);

my $ORIGINAL_MD5 = '86f85a0554cbc28cf0277f48eb1f6f78';
# Dans addPoint() : du calcul du coût jusqu'à l'affichage de la caractéristique (exclu), puis la fin de la méthode.
my ($START, $DISPLAY, $END) = (6518057, 6518223, 6518647);

my ($in, $out) = @ARGV;
die "usage : $0 <origine> <sortie>\n" unless defined $out;
die "$out existe déjà, rien n'est écrasé\n" if -e $out;
open my $fh, '<:raw', $in or die "$in : $!\n";
my $swf = do { local $/; <$fh> };
close $fh;
die "$in n'est pas le core.swf attendu\n" unless md5_hex($swf) eq $ORIGINAL_MD5;
my $raw = substr($swf, 0, 8) . uncompress(substr($swf, 8));
my $length = length $raw;

# Constantes du code de la fenêtre (push type 8) et instructions AVM1.
sub c { pack 'CC', 8, shift }
my ($POINT, $OLD, $NUMBER, $NSTAT, $API, $AB, $NETWORK, $SEND) = map { c($_) } 0x33, 0x37, 0x38, 0x0c, 0x39, 0x3e, 0x3f, 0x40;
my $THIS = pack 'CC', 4, 1;
sub int32  { pack 'Cl<', 7, shift }
sub string { pack 'CZ*', 0, shift }
sub push_  { my $v = join '', @_; pack('Cv', 0x96, length $v) . $v }
my ($GETVAR, $SETVAR, $MEMBER, $ADD, $GREATER, $NOT, $NEW, $CALL, $POP) =
    map { chr } 0x1c, 0x1d, 0x4e, 0x47, 0x67, 0x12, 0x40, 0x52, 0x17;

# old = new Number(point);
my $code = push_($OLD, $POINT) . $GETVAR . push_(int32(1), $NUMBER) . $NEW . $SETVAR;
# if (point > 0) { ... } sinon (200 ms plus tard, fiche à jour reçue) : affiche la caractéristique et s'arrête.
$code .= push_($POINT) . $GETVAR . push_(int32(0)) . $GREATER . $NOT;
$code .= pack('Cvs<', 0x9d, 2, $DISPLAY - ($START + length($code) + 5));
# this.api.network.send("AB" + this._nStat + "|" + point);
$code .= push_($AB, $THIS, $NSTAT) . $MEMBER . $ADD . push_(string('|')) . $ADD . push_($POINT) . $GETVAR . $ADD;
$code .= push_(int32(1), $THIS, $API) . $MEMBER . push_($NETWORK) . $MEMBER . push_($SEND) . $CALL . $POP;
# point = 0;
$code .= push_($POINT, int32(0)) . $SETVAR;
$code .= pack('Cvs<', 0x99, 2, $END - ($START + length($code) + 5));

my $room = $DISPLAY - $START;
die "code trop long\n" if length $code > $room;
substr($raw, $START, $room) = $code . $POP x ($room - length $code);    # reste jamais exécuté
die "taille modifiée\n" unless length $raw == $length;

open $fh, '>:raw', $out or die "$out : $!\n";
print $fh substr($raw, 0, 8), compress(substr($raw, 8), 9);
close $fh or die "$out : $!\n";
print "$out : ", md5_hex(do { open my $r, '<:raw', $out or die; local $/; <$r> }), "\n";
