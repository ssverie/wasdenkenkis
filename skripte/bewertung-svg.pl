use strict; use warnings;
# Bewertungsverlauf als SVG (seit 2027-01-01, Stockfish-Prüfung der Fernpartie Sven – CC): aus dem Feld bewertungen
# (Weiß-Sicht je Halbzug, Matt als M3 / -M3) eine Kurve, oben = Weiß besser, auf ±10 begrenzt. Farben über die
# CSS-Variablen der Seite, also hell und dunkel. Markiert die Halbzüge aus <markierungen> (z. B. 24 27) mit Zugnamen.
# Aufruf: perl skripte/bewertung-svg.pl "<bewertungen>" "<zug je halbzug, durch Leerzeichen>" <ausgabe.txt> [<markierungen …>]
my ($bew, $zuege, $aus, @mark) = @ARGV;
die "Aufruf: perl skripte/bewertung-svg.pl \"<bewertungen>\" \"<züge>\" <ausgabe> [<halbzüge>]\n" unless $aus;
my @w = map { /^(-?)M/ ? ($1 ? -10 : 10) : $_ } split ' ', $bew;
my @z = split ' ', $zuege;
my ($b, $h, $r) = (640, 300, 10);
my $n = @w;
my $x = sub { my $i = shift; sprintf '%.1f', 34 + ($b - 60) * $i / $n };
my $y = sub { my $v = shift; $v = 10 if $v > 10; $v = -10 if $v < -10; sprintf '%.1f', $h / 2 - ($h / 2 - 12) * $v / $r };
my $pfad = 'M' . $x->(0) . ',' . $y->(0) . join('', map { ' L' . $x->($_ + 1) . ',' . $y->($w[$_]) } 0 .. $#w);
my $flaeche = $pfad . ' L' . $x->($n) . ',' . $y->(0) . ' Z';
my $svg = qq{<figure class="bew-verlauf">\n<svg viewBox="0 0 $b $h" role="img" aria-label="Bewertungsverlauf nach Stockfish, oben steht Weiß besser">\n};
for my $v (10, 5, 0, -5, -10) {
    my $yy = $y->($v);
    $svg .= qq{<line x1="30" y1="$yy" x2="} . ($b - 10) . qq{" y2="$yy" style="stroke:var(--linie)" stroke-width="} . ($v ? 1 : 1.5) . qq{"/>\n};
    $svg .= qq{<text x="26" y="} . ($yy + 6) . qq{" text-anchor="end" font-size="16" style="fill:var(--text-leise)">} . ($v > 0 ? "+$v" : $v) . qq{</text>\n};
}
$svg .= qq{<path d="$flaeche" style="fill:var(--akzent-leise)"/>\n<path d="$pfad" fill="none" style="stroke:var(--akzent)" stroke-width="2"/>\n};
for my $m0 (@mark) {
    my ($m, $unten) = $m0 =~ /^(\d+)(u?)$/ or die "Markierung $m0: Zahl, wahlweise mit u (Beschriftung unter der Kurve)\n";
    my ($xx, $yy) = ($x->($m), $y->($w[$m - 1]));
    my $t = $z[$m - 1] // ''; $t =~ s/\.\.\./…/;
    my $ty = ($unten || $yy < 30) ? $yy + 26 : $yy - 12;
    $svg .= qq{<circle cx="$xx" cy="$yy" r="5" style="fill:var(--akzent)"/>\n<text x="$xx" y="$ty" text-anchor="middle" font-size="20" font-weight="600" style="fill:var(--text)">$t</text>\n};
}
$svg .= qq{</svg>\n<figcaption>Stockfish 19, Tiefe 24, Bewertung nach jedem Halbzug aus Sicht von Weiß, oben und unten bei ±10 abgeschnitten.</figcaption>\n</figure>\n};
open my $o, '>:raw', $aus or die "$aus: $!"; print $o $svg; close $o;
print "geschrieben: $aus ($n Werte, ", scalar(@mark), " Markierungen)\n";
