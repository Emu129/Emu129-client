# Icônes d'objets vivants : clips/items/113/139.swf ici, et les autres par les patchs item-icon-*.pl qui reprennent celui-ci.
# Icônes des objets vivants (clips/items/113) : elles ont été réexportées en ActionScript 3, que le client 1.29
# (ActionScript 1 et 2) ne pilote pas. Le client choisit l'apparence et l'humeur avec gotoAndStop("H<n>"), mais un
# SWF AS3 chargé dans un SWF AS2 joue toutes ses images en boucle, sous Flash comme sous Ruffle : l'icône passait
# par toutes les apparences. Ici le SWF redevient un SWF AS1/2 : l'attribut « ActionScript 3 » est retiré et les
# balises propres à AS3 (bytecode DoABC2, SymbolClass, DefineSceneAndFrameLabelData) sont enlevées. Les étiquettes
# FrameLabel H0…H19 et U0…U19 restent : le client peut s'arrêter dessus.
# Un objet vivant à l'étal d'un marchand n'a ni apparence ni humeur : le client ne demande alors aucune image et le
# clip jouerait en boucle. Chaque image étiquetée reçoit donc un stop() AS1 (DoAction) : sans ordre du client,
# l'icône reste sur la première apparence (H0, niveau 1).
# La place des balises AS3 enlevées sert aux stop() ; le reste devient une balise de code inconnu, que les lecteurs
# sautent. La taille ne change pas.
use strict;
use warnings;

my %AS3_ONLY = map { $_ => 1 } (72, 76, 82, 86);    # DoABC, SymbolClass, DoABC2, DefineSceneAndFrameLabelData
my $IGNORED = 1023;
my $FILE_ATTRIBUTES = 69;
my $FRAME_LABEL = 43;
my $STOP = pack('v', (12 << 6) | 2) . "\x07\x00";    # DoAction : ActionStop, ActionEnd

return {
    file  => 'clips/items/113/139.swf',
    md5   => 'a7e7045a8c81216cbc19661fd3d59717',
    apply => sub {
        my ($swf) = @_;
        my $bits = ord(substr($swf, 8, 1)) >> 3;
        my $start = 8 + int((5 + 4 * $bits + 7) / 8) + 4;
        my ($pos, $tags, $freed, $as3) = ($start, '', 0, 0);
        while ($pos < length $swf) {
            my $header = unpack 'v', substr($swf, $pos, 2);
            my ($code, $length, $size) = ($header >> 6, $header & 63, 2);
            ($length, $size) = (unpack('V', substr($swf, $pos + 2, 4)), 6) if $length == 63;
            my $tag = substr($swf, $pos, $size + $length);
            if ($code == 0) {
                # Le reste de la place libérée, en une balise ignorée, juste avant la fin.
                $freed -= 2;
                $freed -= 4 if $freed >= 63;
                die "not enough room for the stop actions\n" if $freed < 0;
                $tags .= $freed >= 63
                    ? pack('vV', ($IGNORED << 6) | 63, $freed)
                    : pack('v', ($IGNORED << 6) | $freed);
                $tags .= "\0" x $freed;
                $tags .= substr($swf, $pos);
                last;
            }
            if ($AS3_ONLY{$code}) {
                $freed += length $tag;
                $as3++;
                $pos += $size + $length;
                next;
            }
            if ($code == $FILE_ATTRIBUTES) {
                substr($tag, $size, 1) = chr(ord(substr($tag, $size, 1)) & ~0x08);
            }
            $tags .= $tag;
            if ($code == $FRAME_LABEL) {
                $tags .= $STOP;
                $freed -= length $STOP;
            }
            $pos += $size + $length;
        }
        die "not an ActionScript 3 icon\n" unless $as3;
        return substr($swf, 0, $start) . $tags;
    },
};
