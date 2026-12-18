# Fenêtre « Stats » (dofus.graphics.gapi.ui.BonusStats) de modules/core.swf :
# envoie tous les points en un paquet « AB<caractéristique>|<points> » au lieu d'un « AB<caractéristique> » par cran,
# puis se ferme quand la fiche à jour est reçue : on retrouve la fenêtre des caractéristiques.
# Demande un serveur Emu129 qui connaît cette variante.
use strict;
use warnings;

# Dans addPoint() : du calcul du coût jusqu'à l'affichage de la caractéristique (exclu), puis l'affichage des points
# restants et la fin de la méthode.
my ($START, $DISPLAY, $END, $FUNCTION_END) = (6518057, 6518223, 6518647, 6518717);

# Constantes du code de la fenêtre (push type 8) et instructions AVM1.
my $c = sub { pack 'CC', 8, shift };
my ($POINT, $OLD, $NUMBER, $NSTAT, $API, $AB, $NETWORK, $SEND) = map { $c->($_) } 0x33, 0x37, 0x38, 0x0c, 0x39, 0x3e, 0x3f, 0x40;
my ($INTERVAL, $CLEAR_INTERVAL, $BONUS_STATS, $GAPI, $UNLOAD) = map { $c->($_) } 0x35, 0x4e, 0x05, 0x03, 0x54;
my $THIS = pack 'CC', 4, 1;
my $int32 = sub { pack 'Cl<', 7, shift };
my $string = sub { pack 'CZ*', 0, shift };
my $push = sub { my $v = join '', @_; pack('Cv', 0x96, length $v) . $v };
my ($GETVAR, $SETVAR, $MEMBER, $ADD, $GREATER, $NOT, $NEW, $CALL, $CALL_FUNCTION, $POP) =
    map { chr } 0x1c, 0x1d, 0x4e, 0x47, 0x67, 0x12, 0x40, 0x52, 0x3d, 0x17;

# old = new Number(point);
my $code = $push->($OLD, $POINT) . $GETVAR . $push->($int32->(1), $NUMBER) . $NEW . $SETVAR;
# if (point > 0) { ... } sinon (200 ms plus tard, fiche à jour reçue) : la fenêtre se ferme (plus bas).
$code .= $push->($POINT) . $GETVAR . $push->($int32->(0)) . $GREATER . $NOT;
my $to_close = length $code;
$code .= pack('Cvs<', 0x9d, 2, 0);    # saut complété plus bas
# this.api.network.send("AB" + this._nStat + "|" + point);
$code .= $push->($AB, $THIS, $NSTAT) . $MEMBER . $ADD . $push->($string->('|')) . $ADD . $push->($POINT) . $GETVAR . $ADD;
$code .= $push->($int32->(1), $THIS, $API) . $MEMBER . $push->($NETWORK) . $MEMBER . $push->($SEND) . $CALL . $POP;
# point = 0;
$code .= $push->($POINT, $int32->(0)) . $SETVAR;
$code .= pack('Cvs<', 0x99, 2, $END - ($START + length($code) + 5));
# clearInterval(interval); this.gapi.unloadUIComponent("BonusStats"); comme le bouton de fermeture.
substr($code, $to_close + 3, 2) = pack 's<', length($code) - ($to_close + 5);
$code .= $push->($INTERVAL) . $GETVAR . $push->($int32->(1), $CLEAR_INTERVAL) . $CALL_FUNCTION . $POP;
$code .= $push->($BONUS_STATS, $int32->(1), $THIS, $GAPI) . $MEMBER . $push->($UNLOAD) . $CALL . $POP;
$code .= pack('Cvs<', 0x99, 2, $FUNCTION_END - ($START + length($code) + 5));

my $room = $DISPLAY - $START;
die "code too long\n" if length $code > $room;
$code .= $POP x ($room - length $code);    # reste jamais exécuté

return {
    file  => 'modules/core.swf',
    md5      => '86f85a0554cbc28cf0277f48eb1f6f78',
    apply => sub {
        my ($swf) = @_;
        substr($swf, $START, $room) = $code;
        return $swf;
    },
};
