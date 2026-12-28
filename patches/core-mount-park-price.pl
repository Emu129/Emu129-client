# Fenêtre d'achat et de vente d'un enclos (UI_MountParkSale) de modules/core.swf : le dernier chiffre du prix passait
# sous l'icône des kamas, « 590000 » se lisait « 59000 ». Le prix (_txtPrice) est posé 11,5 px plus à gauche.
use strict;
use warnings;

# Fin du placement de _txtPrice : son caractère (921), sa matrice (une translation) et son nom.
my $BEFORE = pack('H*', '99031cfd196080') . "_txtPrice\0";    # translation (404,95 ; 141) px
my $AFTER = pack('H*', '99031cf5e96080') . "_txtPrice\0";     # translation (393,45 ; 141) px

return {
    file  => 'modules/core.swf',
    md5   => '86f85a0554cbc28cf0277f48eb1f6f78',
    apply => sub {
        my ($swf) = @_;
        my $found = () = $swf =~ /\Q$BEFORE\E/g;
        die "mount park price found $found times\n" if $found != 1;
        substr($swf, index($swf, $BEFORE), length $BEFORE) = $AFTER;
        return $swf;
    },
};
