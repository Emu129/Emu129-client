# Icône d'objet vivant clips/items/113/149.swf : redevient un SWF AS1/2 (voir living-item-icon.pm).
use strict;
use warnings;
use File::Basename qw(dirname);

my $convert = do(dirname(__FILE__) . '/living-item-icon.pm') or die "living-item-icon.pm: $@$!\n";

return {
    file  => 'clips/items/113/149.swf',
    md5   => '0c2bad6b510dff4e79ca7f402cb45201',
    apply => $convert,
};
