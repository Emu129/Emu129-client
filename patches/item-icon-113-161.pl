# Icône d'objet vivant clips/items/113/161.swf : même conversion que clips/items/113/139.swf (item-icon-113-139.pl).
use strict;
use warnings;
use File::Basename qw(dirname);
use File::Spec;

my $patch = do(File::Spec->rel2abs(dirname(__FILE__)) . '/item-icon-113-139.pl') or die "item-icon-113-139.pl: $@$!\n";
return { %$patch, file => 'clips/items/113/161.swf', md5 => '4e84082cc6e1878785d1b0c239cc60d3' };
