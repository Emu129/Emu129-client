# Sélecteurs du menu admin (shift+clic sur un joueur) de loader.swf : ils restent ouverts après un choix.
# - ItemSelector et MonsterAndLookSelector ne se ferment plus après « Sélectionner » (ni après un double-clic
#   sur un monstre) : on peut enchaîner les objets ou les monstres. « Annuler » et la croix les ferment toujours.
# - ItemSelector : « Annuler » avec un objet choisi envoyait aussi la commande (case sans break). Corrigé.
# - dofus.managers.AdminManager.select : chaque choix relance la commande de l'entrée du menu qui a ouvert ce
#   sélecteur, même si une autre entrée a servi entre-temps. Avant, le premier choix remplaçait « #item » dans la
#   commande et marquait l'entrée comme faite : les choix suivants ne faisaient plus rien.
use strict;
use warnings;

# ItemSelector.click : fin du cas « Annuler » (pop après callClose) et appel de callClose après « select ».
my ($ITEM_CANCEL, $ITEM_CLOSE) = (908198, 908298);
# MonsterAndLookSelector.select : appel de callClose après « select ».
my $MONSTER_CLOSE = 1500061;
# AdminManager.select : nombre de registres, puis corps.
my ($REGISTERS, $BODY, $SIZE) = (2367172, 2367185, 278);
my $CLOSE_CALL = qr/\A\x96\x09\x00\x07\x00\x00\x00\x00\x04\x01\x08[\x0c\x0f]\x52\x17\z/;

# Constantes de AdminManager (push type 8), registres (type 4) et instructions AVM1.
my $c = sub { pack 'CC', 8, shift };
my ($UI, $ATTRIBUTES, $SAVE_NODE, $CHECK, $CURRENT_NODE, $COMMAND, $RESUME, $ITEM, $LOOK, $MONSTER, $ITEM_SELECTOR,
    $REPLACE_UI, $LOOK_SELECTOR, $MONSTER_SELECTOR, $ITEM_ID, $SPACE, $QUANTITY, $LOOK_ID, $MONSTER_ID) =
    map { $c->($_) } 43, 65, 79, 82, 83, 84, 114, 178, 180, 182, 179, 189, 194, 195, 196, 197, 198, 199, 200;
my ($R0, $THIS, $EVENT, $SELECTOR, $ATTRS) = map { pack 'CC', 4, $_ } 0, 1, 2, 3, 4;
my $SAVED = $SELECTOR;    # r3 réutilisé une fois le sélecteur lu
my $string = sub { pack 'CZ*', 0, shift };
my $TARGET = $string->('target');
# Le sélecteur retient l'entrée du menu sous les mêmes noms que AdminManager (_sSaveNode, _sCurrentNode).
my ($BOUND_SAVE, $BOUND_NODE) = ($SAVE_NODE, $CURRENT_NODE);
my $int32 = sub { pack 'Cl<', 7, shift };
my $push = sub { my $v = join '', @_; pack('Cv', 0x96, length $v) . $v };
my $store = sub { pack 'CvC', 0x87, 1, shift };
my $if = sub { pack 'Cvs<', 0x9d, 2, shift };
my $jump = sub { pack 'Cvs<', 0x99, 2, shift };
my ($MEMBER, $SETMEMBER, $CALL, $STRICT, $ADD, $POP, $DELETE, $RETURN) =
    map { chr } 0x4e, 0x4f, 0x52, 0x66, 0x47, 0x17, 0x3a, 0x3e;

# selector = oEvent.target;
my $code = $push->($EVENT, $TARGET) . $MEMBER . $store->(3) . $POP;
# Premier choix : le sélecteur retient l'entrée du menu qui l'a ouvert.
my $bind = $push->($SELECTOR, $BOUND_NODE, $THIS, $CURRENT_NODE, $SELECTOR, $BOUND_SAVE, $THIS, $SAVE_NODE);
$bind .= $MEMBER . $SETMEMBER . $MEMBER . $SETMEMBER;
$code .= $push->($SELECTOR, $BOUND_SAVE) . $MEMBER . $if->(length $bind) . $bind;
# this._sSaveNode = selector._sSaveNode; attrs = selector._sCurrentNode.attributes; saved = attrs.command;
$code .= $push->($SELECTOR, $BOUND_NODE, $THIS, $SAVE_NODE, $SELECTOR, $BOUND_SAVE) . $MEMBER . $SETMEMBER . $MEMBER;
$code .= $push->($ATTRIBUTES) . $MEMBER . $store->(4) . $push->($COMMAND) . $MEMBER . $store->(3) . $POP;
# Pile préparée pour la fin : delete attrs.check, attrs.command = saved, attrs.command = valeur.
$code .= $push->($ATTRS, $CHECK, $ATTRS, $COMMAND, $SAVED, $ATTRS, $COMMAND);
# Valeur choisie, puis le mot à remplacer, laissés sur la pile pour replaceUI.
my $apply = $push->($SAVED, $int32->(3), $THIS, $REPLACE_UI) . $CALL . $SETMEMBER;
my $monster = $push->($EVENT, $MONSTER_ID) . $MEMBER . $push->($MONSTER);
my $look = $push->($EVENT, $LOOK_ID) . $MEMBER . $push->($LOOK);
$look .= $jump->(length $monster);
my $item = $push->($EVENT, $ITEM_ID) . $MEMBER . $push->($SPACE) . $ADD . $push->($EVENT, $QUANTITY) . $MEMBER . $ADD;
$item .= $push->($ITEM);
$item .= $jump->(length($look) + length $monster);
# ItemSelector, LookSelector, sinon MonsterSelector.
my $tests = $push->($R0, $LOOK_SELECTOR) . $STRICT . $if->(5 + length $item);
$tests .= $jump->(length($item) + length $look);
$tests = $push->($EVENT, $UI) . $MEMBER . $store->(0) . $push->($ITEM_SELECTOR) . $STRICT
    . $if->(length $tests) . $tests;
$code .= $tests . $item . $look . $monster . $apply;
# this.resumeExecute(); attrs.command = saved; delete attrs.check;
$code .= $push->($int32->(0), $THIS, $RESUME) . $CALL . $POP . $SETMEMBER . $DELETE . $POP;

# Complète à la taille d'origine ; ce qui suit le saut n'est jamais exécuté.
my $padding = $SIZE - length($code) - 5;
die "code too long: ", length $code, "\n" if $padding < 0;
$code .= $jump->($padding) . $POP x $padding;

# Saute un appel de callClose (14 octets), sans changer la taille du code.
my $skip_close = $jump->(9) . $POP x 9;

return {
    file  => 'loader.swf',
    md5      => '18c08f5d52aa288fdc83758136373532',
    apply => sub {
        my ($swf) = @_;
        die "ItemSelector.click not found\n"
            unless substr($swf, $ITEM_CANCEL - 13, 14) =~ $CLOSE_CALL && substr($swf, $ITEM_CLOSE, 14) =~ $CLOSE_CALL;
        die "MonsterAndLookSelector.select not found\n" unless substr($swf, $MONSTER_CLOSE, 14) =~ $CLOSE_CALL;
        die "AdminManager.select not found\n"
            unless substr($swf, $REGISTERS, 1) eq chr(3) && substr($swf, $BODY, 6) eq pack('H*', '960400040208');
        substr($swf, $ITEM_CANCEL, 1) = $RETURN;    # « Annuler » : return callClose();
        substr($swf, $ITEM_CLOSE, 14) = $skip_close;
        substr($swf, $MONSTER_CLOSE, 14) = $skip_close;
        substr($swf, $REGISTERS, 1) = chr 6;
        substr($swf, $BODY, $SIZE) = $code;
        return $swf;
    },
};
