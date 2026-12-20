# Icône d'objet vivant clips/items/113/161.swf : redevient un SWF AS1/2 (voir living-item-icon.pm).
use strict;
use warnings;
use File::Basename qw(dirname);

my $convert = do(dirname(__FILE__) . '/living-item-icon.pm') or die "living-item-icon.pm: $@$!\n";

return {
    file  => 'clips/items/113/161.swf',
    md5   => '4e84082cc6e1878785d1b0c239cc60d3',
    apply => $convert,
};
