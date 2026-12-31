#!/usr/bin/perl
# Tests de client/menuadmin.xml, le panel admin : chaque entrée doit avoir un sens là où elle s'affiche (EMU129-354).
#
#   prove tests
use strict;
use warnings;
use utf8;
use File::Basename qw(dirname);
use Test::More;

binmode Test::More->builder->$_, ':utf8' for qw(output failure_output todo_output);

my $FILE = dirname(__FILE__) . '/../client/menuadmin.xml';
my %CONTEXT = map { $_ => 1 } qw(general target player);
my %TYPE = map { $_ => 1 } qw(startup static menu menuDebug sendCommand prepareCommand sendChat prepareChat openConsole
    closeConsole clearConsole loadXML batch move emote smiley direction summoner);
# Textes libres : le nom du personnage n'est pas à la fin.
my $FREE_END = qr/^(?:KICK|BAN) %p|^RENAME %p $|^FOR %p /;

open my $fh, '<:utf8', $FILE or die "$FILE: $!";
my $xml = do { local $/; <$fh> };
close $fh;
$xml =~ s/<!--.*?-->//gs;

my (@open, @problems, %reached);
while ($xml =~ m{<(/?)item\b([^>]*?)(/?)>}g) {
    my ($closing, $text, $empty) = ($1, $2, $3);
    if ($closing) {
        @open ? pop @open : push @problems, 'closed twice';
        next;
    }
    my %item = $text =~ /(\w+)="([^"]*)"/g;
    my ($label, $command) = map { $_ // '' } @item{qw(label command)};
    my $context = $item{context} // (@open ? $open[-1] : '');
    push @problems, "unknown type: $label" if !$TYPE{ $item{type} // '' };
    push @problems, "unknown context: $label" if length $context && !$CONTEXT{$context};
    my $aimed = $context eq 'target' || $context eq 'player';
    push @problems, "no player here: $label" if "$label $command" =~ /%p/ && !$aimed;
    push @problems, "the player comes last: $label" if $command =~ /%p/ && $command !~ /%p$/ && $command !~ $FREE_END;
    push @problems, "unfinished command: $label" if ($item{type} // '') eq 'sendCommand' && $command =~ /\s$/;
    $reached{$context}{ (split ' ', $command)[0] } = 1 if length $command;
    push @open, $context if !$empty;
}
is_deeply(\@problems, [], 'every entry makes sense where it is shown');
is(scalar @open, 0, 'every menu is closed');
ok($reached{''}{$_}, "$_ is always there") for qw(TP DUNGEON WHO ANNOUNCE REBOOT EVENT);
ok($reached{target}{$_}, "$_ is there on oneself too") for qw(ITEM KAMAS LEVEL);
ok($reached{player}{$_}, "$_ is only for another player") for qw(GONAME NAMEGO KICK BAN UNBAN JAIL UNJAIL);
ok(!$reached{target}{$_} && !$reached{''}{$_}, "$_ is nowhere else") for qw(KICK BAN JAIL);

done_testing();
