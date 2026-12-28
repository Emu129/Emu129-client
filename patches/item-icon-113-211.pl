# Icône d'objet vivant clips/items/113/211.swf : même conversion que clips/items/113/139.swf (item-icon-113-139.pl).
use strict;
use warnings;
use File::Basename qw(dirname);
use File::Spec;

my $patch = do(File::Spec->rel2abs(dirname(__FILE__)) . '/item-icon-113-139.pl') or die "item-icon-113-139.pl: $@$!\n";
return { %$patch, file => 'clips/items/113/211.swf', md5 => '4a927c542fe02169094dca4cd0e90a0e' };
