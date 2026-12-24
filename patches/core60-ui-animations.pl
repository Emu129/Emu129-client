# modules/core60.swf : copie de modules/core.swf pour le pack Remastered, qui tourne à 60 images/s (EMU129-84).
# Les animations d'interface 1.29 (flèche du tutoriel, flèches et voyants clignotants, Boune, écran d'attente...) sont
# faites pour 20 images/s : chaque image y dure trois fois plus longtemps. Le pack Classique garde core.swf.
use strict;
use warnings;

# Clips dont l'animation se déroule toute seule. Les autres clips à plusieurs images (cœur de vie, flèches de direction
# de la carte, onglets des montures, cases de donjon, états des défis) sont placés par le code, à un numéro d'image.
my %ANIMATED = map { $_ => 1 } (
    109, 113, 116, 117,    # Boune, l'aide du jeu
    192, 193,              # demande d'aide en combat
    254,                   # icône de zone payante
    269, 274,              # voyant et flèche du tutoriel
    396,                   # lien des armes à deux mains de l'inventaire
    446, 448,              # emplacements mis en valeur (inventaire, forgemagie)
    470,                   # parcours de texte des cinématiques
    482,                   # cadres clignotants des échanges et de l'artisanat
    505,                   # lancement d'un combat
    569, 586, 592, 593,    # écran de connexion, choix du serveur et du personnage
    1120, 1179,            # sabliers
    1528,                  # flèches de l'hôtel de vente
    1579,                  # personnage sélectionné
    2279,                  # drapeau
);
my ($SHOW_FRAME, $DO_ACTION, $DEFINE_SPRITE, $GOTO_FRAME) = (1, 12, 39, 0x81);
my $FACTOR = 3;

# Appelle $each->(code, données) pour chaque balise à partir de $pos.
sub each_tag {
    my ($swf, $pos, $end, $each) = @_;
    while ($pos < $end) {
        my $header = unpack 'v', substr($swf, $pos, 2);
        my ($code, $length) = ($header >> 6, $header & 63);
        $pos += 2;
        ($length, $pos) = (unpack('V', substr($swf, $pos, 4)), $pos + 4) if $length == 63;
        $each->($code, substr($swf, $pos, $length));
        $pos += $length;
        last if $code == 0;
    }
}

sub tag {
    my ($code, $data) = @_;
    my $length = length $data;
    # La forme longue convient à toutes les balises, sauf aux images vides, qui n'ont pas de données.
    return ($length == 0 ? pack('v', $code << 6) : pack('vV', ($code << 6) | 63, $length)) . $data;
}

# Les sauts « image n » visent la première des trois copies ; ceux vers une étiquette n'ont pas besoin de changer.
sub stretch_actions {
    my ($actions) = @_;
    my $pos = 0;
    while ($pos < length $actions) {
        my $code = ord substr($actions, $pos, 1);
        my $length = $code >= 0x80 ? unpack('v', substr($actions, $pos + 1, 2)) : 0;
        if ($code == $GOTO_FRAME) {
            substr($actions, $pos + 3, 2) = pack 'v', $FACTOR * unpack('v', substr($actions, $pos + 3, 2));
        }
        $pos += $code >= 0x80 ? 3 + $length : 1;
    }
    return $actions;
}

sub stretch {
    my ($swf) = @_;
    my $start = 8 + ((5 + 4 * (ord(substr($swf, 8, 1)) >> 3) + 7) >> 3) + 4;
    my %left = %ANIMATED;
    my $content = '';
    each_tag($swf, $start, length $swf, sub {
        my ($code, $data) = @_;
        if ($code == $DEFINE_SPRITE && delete $left{unpack 'v', $data}) {
            my ($id, $frames) = unpack 'vv', $data;
            my $timeline = '';
            each_tag($data, 4, length $data, sub {
                my ($inner, $bytes) = @_;
                $bytes = stretch_actions($bytes) if $inner == $DO_ACTION;
                $timeline .= tag($inner, $bytes) x ($inner == $SHOW_FRAME ? $FACTOR : 1);
            });
            $data = pack('vv', $id, $frames * $FACTOR) . $timeline;
        }
        $content .= tag($code, $data);
    });
    die 'animated clips not found: ', join(', ', sort keys %left), "\n" if %left;
    my $stretched = substr($swf, 0, $start) . $content;
    substr($stretched, 4, 4) = pack 'V', length $stretched;
    return $stretched;
}

{
    file   => 'modules/core.swf',
    md5    => '86f85a0554cbc28cf0277f48eb1f6f78',
    # Écrit à part, à partir du SWF une fois tous ses autres patchs appliqués.
    output => 'modules/core60.swf',
    apply  => \&stretch,
};
