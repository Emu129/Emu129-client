# Icône d'objet vivant clips/items/113/139.swf : redevient un SWF AS1/2 (voir living-item-icon.pm).
use strict;
use warnings;
use File::Basename qw(dirname);

my $convert = do(dirname(__FILE__) . '/living-item-icon.pm') or die "living-item-icon.pm: $@$!\n";

return {
    file  => 'clips/items/113/139.swf',
    md5   => 'a7e7045a8c81216cbc19661fd3d59717',
    apply => $convert,
};
