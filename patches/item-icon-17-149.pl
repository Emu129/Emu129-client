# Icône d'objet vivant clips/items/17/149.swf : la Cape Obvijevan.
# Le client cherche l'icône d'un Obvijevan dans le dossier du type d'objet qu'il affectionne (clips/items/17),
# pas dans clips/items/113. C'est la même sorte d'icône ActionScript 3 que clips/items/113/139.swf, qui passait
# par toutes les apparences : on lui applique la même conversion.
use strict;
use warnings;
use File::Basename qw(dirname);
use File::Spec;

my $patch = do(File::Spec->rel2abs(dirname(__FILE__)) . '/item-icon-113-139.pl') or die "item-icon-113-139.pl: $@$!\n";
return { %$patch, file => 'clips/items/17/149.swf', md5 => '4eb0d1b68c2915e6edd7a76eedd9620e' };
