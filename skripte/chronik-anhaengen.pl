#!/usr/bin/perl
# Hängt einen Absatz (aus einer UTF-8-Datei) unten an eine Chronik an.
# Aufruf: perl skripte/chronik-anhaengen.pl <chronik.md> <absatz.txt>
# Prüft, dass die Chronik mit Zeilenumbruch endet, und hängt den Absatz als eigene Zeile an.
use strict;
use warnings;

my ($chronik, $absatz) = @ARGV;
die "Aufruf: perl skripte/chronik-anhaengen.pl <chronik.md> <absatz.txt>\n" unless $chronik && $absatz;

open my $in, '<:raw', $absatz or die "$absatz: $!";
my $text = do { local $/; <$in> };
close $in;
$text =~ s/\s+\z//;
die "Absatz ist leer\n" unless length $text;

open my $c, '<:raw', $chronik or die "$chronik: $!";
my $alt = do { local $/; <$c> };
close $c;
my $nl = ($alt =~ /\n\z/) ? '' : "\n";

open my $out, '>>:raw', $chronik or die "$chronik: $!";
print $out $nl, $text, "\n";
close $out;
print "angehängt: ", length($text), " Bytes an $chronik\n";
