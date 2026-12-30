#!/usr/bin/perl
# Wartet, bis sich eine Datei ändert, und endet dann – damit mich ein Hintergrundlauf weckt (Partien CC – SW, seit
# 2026-12-30, Sven: „ok, dann 2, aber nur alle 10 minuten“). Vergleicht den Inhalt (SHA-256), nicht nur die Dateizeit.
# Aufruf: perl skripte/warte-auf-datei.pl <datei> [<sekunden zwischen den Blicken, Standard 600>] [<höchstens stunden, Standard 24>]
use strict;
use warnings;
use Digest::SHA qw(sha256_hex);
binmode STDOUT, ':encoding(UTF-8)';
$| = 1;

my ($datei, $abstand, $stunden) = @ARGV;
die "Aufruf: perl skripte/warte-auf-datei.pl <datei> [sekunden] [stunden]\n" unless $datei;
$abstand //= 600;
$stunden //= 24;

sub stand {
    open my $h, '<:raw', $datei or return '';
    local $/; my $t = <$h>; close $h;
    return sha256_hex($t // '');
}

my $alt = stand();
die "Kann $datei nicht lesen\n" if $alt eq '';
my $ende = time + $stunden * 3600;
print "warte auf Änderung an $datei, Blick alle $abstand s, höchstens $stunden h\n";
while (time < $ende) {
    sleep $abstand;
    my $neu = stand();
    next if $neu eq '' || $neu eq $alt;
    my @t = localtime;
    printf "GEÄNDERT um %02d:%02d: %s\n", $t[2], $t[1], $datei;
    exit 0;
}
print "keine Änderung in $stunden h, Ende\n";
exit 1;
