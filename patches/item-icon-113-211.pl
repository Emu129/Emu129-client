# Icône d'objet vivant clips/items/113/211.swf : redevient un SWF AS1/2 (voir living-item-icon.pm).
use strict;
use warnings;
use File::Basename qw(dirname);

my $convert = do(dirname(__FILE__) . '/living-item-icon.pm') or die "living-item-icon.pm: $@$!\n";

return {
    file  => 'clips/items/113/211.swf',
    md5   => '4a927c542fe02169094dca4cd0e90a0e',
    apply => $convert,
};
