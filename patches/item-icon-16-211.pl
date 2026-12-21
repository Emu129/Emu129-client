# Icône d'objet vivant clips/items/16/211.swf (EMU129-77).
# Le client cherche l'icône d'un Obvijevan dans le dossier du type d'objet qu'il affectionne (clips/items/16),
# pas dans clips/items/113. Ce fichier est la même icône ActionScript 3 que clips/items/113/211.swf, qui passait
# par toutes les apparences : on lui applique la même conversion (item-icon-113-211.pl).
use strict;
use warnings;
use File::Basename qw(dirname);
use File::Spec;

my $patch = do(File::Spec->rel2abs(dirname(__FILE__)) . '/item-icon-113-211.pl') or die "item-icon-113-211.pl: $@$!\n";
return { %$patch, file => 'clips/items/16/211.swf' };
