#!/usr/bin/perl
# Zieht Eckdaten aus einer gespeicherten YouTube-Watch-Seite (ytInitialPlayerResponse):
# Titel, Kanal, Länge, Erscheinen, Untertitelspuren, Beschreibung mit Kapiteln. Spielt nichts ab.
# Vorher: curl -s -L -o test-yt/watch.html --create-dirs -H "Accept-Language: en" "https://www.youtube.com/watch?v=<id>"
# Aufruf: perl skripte/yt-daten.pl test-yt/watch.html
use strict;
use warnings;
use JSON::PP;

my $datei = shift // 'test-yt/watch.html';
open my $fh, '<:raw', $datei or die "$datei: $!";
my $html = do { local $/; <$fh> };
close $fh;

$html =~ /ytInitialPlayerResponse\s*=\s*(\{.+?\});\s*(?:var meta|<\/script>)/s or die "kein ytInitialPlayerResponse\n";
my $j = JSON::PP->new->utf8->decode($1);
my $v = $j->{videoDetails} // {};
my $m = $j->{microformat}{playerMicroformatRenderer} // {};
binmode STDOUT, ':utf8';
print "titel: $v->{title}\n";
print "kanal: $v->{author} ($v->{channelId})\n";
print "sekunden: $v->{lengthSeconds}\n";
print "erschienen: ", ($m->{publishDate} // '?'), "\n";
print "kanal-url: ", ($m->{ownerProfileUrl} // '?'), "\n";
my $tracks = $j->{captions}{playerCaptionsTracklistRenderer}{captionTracks} // [];
print "spuren: ", join(', ', map { $_->{languageCode} . ($_->{kind} ? "/$_->{kind}" : '') } @$tracks), "\n";
print "--- beschreibung ---\n$v->{shortDescription}\n";
