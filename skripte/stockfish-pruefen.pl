use strict; use warnings;
# Stockfish-Prüfung einer Partie aus einer Schach-TOML (seit 2027-01-01, Sven: „engine installieren …, du machst analyse
# wie die sw-partien“). Engine: tools/stockfish/ (Stockfish 19, nicht im Git). Nur nach einer Partie benutzen, nie währenddessen.
# Aufruf: perl skripte/stockfish-pruefen.pl <daten.toml> <aufgabe-nr> <ausgabe.tsv> [<tiefe, Standard 24>]
# Holt Startstellung und Züge über  loesung-nachspielen.pl --uci , rechnet jede Stellung (vor dem ersten Zug bis nach dem
# letzten) auf feste Tiefe und schreibt je Halbzug eine Zeile:
#   ply  zug  bewertung_danach(Weiß)  bester_zug(UCI)  bewertung_bester(Weiß)  verlust(Sicht des Ziehenden, Bauern)
#   beste_linie(UCI)  antwort_linie(UCI, beste Fortsetzung nach dem gespielten Zug)
# Dazu eine Zeile  BEWERTUNGEN <Werte je Halbzug>  im Format des Felds bewertungen (+0.32, Matt als M3 / -M3).
my ($datei, $nr, $aus, $tiefe) = @ARGV;
die "Aufruf: perl skripte/stockfish-pruefen.pl <daten.toml> <aufgabe-nr> <ausgabe.tsv> [<tiefe>]\n" unless $aus;
$tiefe ||= 24;
my $exe = 'tools/stockfish/stockfish-windows-x86-64-universal.exe';
die "$exe fehlt\n" unless -e $exe;

my @l = `perl skripte/loesung-nachspielen.pl --uci $nr $datei`;
my ($fen, @zuege, @uci);
for (@l) { s/\r?\n$//; $fen = $1 if /^FEN (.+)$/; @zuege = split / /, $1 if /^ZUEGE (.+)$/; @uci = split / /, $1 if /^UCI (.+)$/ }
die "keine Züge für Aufgabe $nr\n" unless $fen && @uci && @uci == @zuege;
my $weiss_beginnt = (split / /, $fen)[1] eq 'w';

use IPC::Open2;
my $pid = open2(my $von, my $an, $exe) or die "Stockfish: $!";
sub sende { print $an "$_[0]\n" }
sub bis { my $m = shift; my @z; while (my $x = <$von>) { $x =~ s/\r?\n$//; push @z, $x; last if $x =~ $m } @z }
sende('uci'); bis(qr/^uciok/);
sende('setoption name Threads value 4'); sende('setoption name Hash value 256');
sende('isready'); bis(qr/^readyok/);

# Stellung i = nach i Halbzügen; Wert aus Sicht von Weiß (Bauerneinheiten, Matt = ±(100 - n))
my (@wert, @text, @linie);
for my $i (0 .. @uci) {
    sende('ucinewgame') if $i == 0;
    sende("position fen $fen" . ($i ? " moves @uci[0 .. $i - 1]" : ''));
    sende("go depth $tiefe");
    my @g = bis(qr/^bestmove/);
    my ($info) = grep { /^info .*\bdepth $tiefe\b.*\bscore\b.*\bpv\b/ } reverse @g;
    ($info) = grep { /^info .*\bscore\b.*\bpv\b/ } reverse @g unless $info;
    my $w_am_zug = ($i % 2 == 0) == $weiss_beginnt;
    my ($w, $t, $pv);
    if ($g[-1] =~ /^bestmove \(none\)/) {    # Matt oder Patt auf dem Brett
        $w = 0; $t = '0.00'; $pv = '';
    } else {
        my ($art, $zahl) = $info =~ /score (cp|mate) (-?\d+)/ or die "keine Bewertung bei Stellung $i\n";
        ($pv) = $info =~ / pv (.+)$/;
        my $s = $w_am_zug ? 1 : -1;
        if ($art eq 'cp') { $w = $s * $zahl / 100; $t = sprintf('%+.2f', $w) }
        else { my $m = $s * $zahl; $w = ($m > 0 ? 1 : -1) * (100 - abs $m); $t = ($m > 0 ? 'M' : '-M') . abs $m }
    }
    ($wert[$i], $text[$i], $linie[$i]) = ($w, $t, $pv);
    print STDERR "." ;
}
sende('quit'); waitpid $pid, 0;
print STDERR "\n";

open my $o, '>:raw', $aus or die "$aus: $!";
print $o join("\t", qw(ply zug danach bester bester_wert verlust beste_linie antwort)), "\n";
for my $i (1 .. @uci) {
    my $ziehend_weiss = (($i - 1) % 2 == 0) == $weiss_beginnt;
    my $verlust = ($ziehend_weiss ? 1 : -1) * ($wert[$i - 1] - $wert[$i]);
    my @bl = split / /, ($linie[$i - 1] // ''); my @al = split / /, ($linie[$i] // '');
    print $o join("\t", $i, $zuege[$i - 1], $text[$i], $bl[0] // '', $text[$i - 1], sprintf('%.2f', $verlust),
        join(' ', @bl[0 .. ($#bl < 7 ? $#bl : 7)]), join(' ', @al[0 .. ($#al < 7 ? $#al : 7)])), "\n";
}
print $o "BEWERTUNGEN ", join(' ', @text[1 .. $#text]), "\n";
close $o;
print "geschrieben: $aus (", scalar(@uci), " Halbzüge, Tiefe $tiefe)\n";
