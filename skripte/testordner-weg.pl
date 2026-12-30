#!/usr/bin/perl
# Entfernt einen Wegwerf-Testordner im Projekt samt Inhalt.
# Aufruf: perl skripte/testordner-weg.pl test-<thema>
# Nimmt nur Ordner direkt im Projekt, deren Name mit "test-" beginnt.
use strict;
use warnings;
use File::Path qw(remove_tree);

my $ordner = shift // die "Aufruf: perl skripte/testordner-weg.pl test-<thema>\n";
$ordner =~ s{/+\z}{};
die "Nur Ordner der Form test-<thema> direkt im Projekt: $ordner\n"
  unless $ordner =~ /\Atest-[A-Za-z0-9_-]+\z/;
die "Kein Ordner: $ordner\n" unless -d $ordner;

remove_tree($ordner, { result => \my $liste, error => \my $fehler });
my @dateien = @{ $liste // [] };
if ($fehler && @$fehler) {
    for my $f (@$fehler) { my ($datei, $meldung) = %$f; warn "Fehler bei $datei: $meldung\n"; }
    exit 1;
}
print "entfernt: $ordner (", scalar(@dateien), " Einträge)\n";
