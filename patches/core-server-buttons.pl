# Boutons « Sélection automatique du serveur de jeu » (AutomaticServer) et « Retour » (ServerInformations) de
# modules/core.swf : leur zone cliquable est leur dessin enfoncé, dont le contour est tracé deux fois. Ruffle y voit un
# trou : le bouton ne réagissait que sur son bord. La zone devient leur dessin au repos, de même taille et sans trou.
use strict;
use warnings;

my ($UP, $DOWN, $HIT) = (0x01, 0x04, 0x08);    # états d'un dessin de bouton (BUTTONRECORD)
# Premiers octets d'un dessin de bouton : ses états, son numéro et sa profondeur.
my $record = sub { pack 'Cvv', @_ };

return {
    file  => 'modules/core.swf',
    md5   => '86f85a0554cbc28cf0277f48eb1f6f78',
    apply => sub {
        my ($swf) = @_;
        # États d'origine, nouveaux états, numéro et profondeur de chaque dessin.
        for ([$UP, $UP | $HIT, 1123, 1], [$DOWN | $HIT, $DOWN, 1125, 2],
             [$UP, $UP | $HIT, 1200, 1], [$DOWN | $HIT, $DOWN, 1202, 1]) {
            my ($before, $after, @drawing) = @$_;
            my $original = $record->($before, @drawing);
            my $found = () = $swf =~ /\Q$original\E/g;
            die "button drawing $drawing[0] found $found times\n" if $found != 1;
            substr($swf, index($swf, $original), length $original) = $record->($after, @drawing);
        }
        return $swf;
    },
};
