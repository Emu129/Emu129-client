# Icône d'objet vivant clips/items/113/161.swf.
# Icônes des objets vivants (clips/items/113) : elles ont été réexportées en ActionScript 3, que le client 1.29
# (ActionScript 1 et 2) ne pilote pas. Le client choisit l'apparence et l'humeur avec gotoAndStop("H<n>"), mais un
# SWF AS3 chargé dans un SWF AS2 joue toutes ses images en boucle, sous Flash comme sous Ruffle : l'icône passait
# par toutes les apparences. Ici le SWF redevient un SWF AS1/2 : l'attribut « ActionScript 3 » est retiré, et les
# balises propres à AS3 (bytecode DoABC2, SymbolClass, DefineSceneAndFrameLabelData) prennent un code inconnu, que
# les lecteurs sautent. Les étiquettes FrameLabel H0…H19 et U0…U19 restent : le client peut s'arrêter dessus.
# La taille ne change pas.
use strict;
use warnings;

my %AS3_ONLY = map { $_ => 1 } (72, 76, 82, 86);    # DoABC, SymbolClass, DoABC2, DefineSceneAndFrameLabelData
my $IGNORED = 1023;
my $FILE_ATTRIBUTES = 69;

return {
    file  => 'clips/items/113/161.swf',
    md5   => '4e84082cc6e1878785d1b0c239cc60d3',
    apply => sub {
        my ($swf) = @_;
        my $bits = ord(substr($swf, 8, 1)) >> 3;
        my $pos = 8 + int((5 + 4 * $bits + 7) / 8) + 4;
        my $changed = 0;
        while ($pos < length $swf) {
            my $header = unpack 'v', substr($swf, $pos, 2);
            my ($code, $length, $size) = ($header >> 6, $header & 63, 2);
            ($length, $size) = (unpack('V', substr($swf, $pos + 2, 4)), 6) if $length == 63;
            if ($code == $FILE_ATTRIBUTES) {
                substr($swf, $pos + $size, 1) = chr(ord(substr($swf, $pos + $size, 1)) & ~0x08);
                $changed++;
            }
            elsif ($AS3_ONLY{$code}) {
                substr($swf, $pos, 2) = pack 'v', ($IGNORED << 6) | ($header & 63);
                $changed++;
            }
            last if $code == 0;
            $pos += $size + $length;
        }
        die "not an ActionScript 3 icon\n" unless $changed;
        return $swf;
    },
};
