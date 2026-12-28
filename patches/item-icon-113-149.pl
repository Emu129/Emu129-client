# Icône d'objet vivant clips/items/113/149.swf : même conversion que clips/items/113/139.swf (item-icon-113-139.pl).
use strict;
use warnings;
use File::Basename qw(dirname);
use File::Spec;

my $patch = do(File::Spec->rel2abs(dirname(__FILE__)) . '/item-icon-113-139.pl') or die "item-icon-113-139.pl: $@$!\n";
return { %$patch, file => 'clips/items/113/149.swf', md5 => '0c2bad6b510dff4e79ca7f402cb45201' };
