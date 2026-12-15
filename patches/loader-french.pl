# Langue (dofus.utils.DofusConfiguration) de loader.swf : toujours le français.
# Le client prenait la langue du système, et cherchait donc les fichiers de langue anglais sur un appareil en anglais.
use strict;
use warnings;

# Accesseur « language », sans paramètre : en-tête de la fonction, puis les premières instructions du corps.
my $GETTER = 2218481;
my $HEADER = pack 'H*', '8e08000000000429003701';
my $START = pack 'H*', '96020008031c96020008001c';
# return "fr"; complété à la taille d'origine, la suite n'est jamais exécutée.
my $code = pack('CvCZ*', 0x96, 4, 0, 'fr') . chr 0x3e;
$code .= chr(0x17) x (length($START) - length $code);

return {
    file  => 'loader.swf',
    md5      => '18c08f5d52aa288fdc83758136373532',
    apply => sub {
        my ($swf) = @_;
        my $body = $GETTER + length $HEADER;
        die "function not found\n" unless substr($swf, $GETTER, length($HEADER) + length $START) eq $HEADER . $START;
        substr($swf, $body, length $code) = $code;
        return $swf;
    },
};
