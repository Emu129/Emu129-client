# Écran de connexion de modules/core.swf : le titre « News » (texte figé 546, profondeur 28 de UI_Login) dépassait
# en haut à gauche de sa barre, dans Flash comme dans Ruffle. Il est placé comme
# dans Dofus Retro officiel : calé à gauche avec une marge de 9 px, et 9 px plus bas pour être centré verticalement
# dans la barre. Seule la translation de son placement change, la matrice garde sa taille.
use strict;
use warnings;

# PlaceObject2 (en-tête long) : drapeaux, profondeur et caractère, puis la matrice.
my $OFFSET = 0x0027f5c2;
my $PLACE = pack('H*', 'bf060f000000061c002202');
my $OLD_MATRIX = pack('H*', 'c9daa476a90e709cb5a0');    # échelle 1,854 ; translation (360,35 ; 145,3) px
my $NEW_MATRIX = pack('H*', 'c9daa476a90e736cc0e0');    # même échelle ; translation (369,35 ; 154,3) px

return {
    file  => 'modules/core.swf',
    md5   => '86f85a0554cbc28cf0277f48eb1f6f78',
    apply => sub {
        my ($swf) = @_;
        die "core-news-title.pl: News title placement not found\n"
            unless substr($swf, $OFFSET, length $PLACE . $OLD_MATRIX) eq $PLACE . $OLD_MATRIX;
        substr($swf, $OFFSET + length $PLACE, length $NEW_MATRIX) = $NEW_MATRIX;
        return $swf;
    },
};
