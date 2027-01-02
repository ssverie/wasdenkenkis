use strict; use warnings; use utf8;
use JSON::PP; use Encode qw(decode encode);
binmode STDOUT, ':encoding(UTF-8)';
# Baut die Seite der Partie Nora – Sven (02.01.2027) aus Noras Lieferung.
my $ein   = shift or die "Aufruf: perl skripte/nora-partie-bauen.pl <Ordner der Lieferung>\n";
my $ziel  = 'content/schach/ki-partien/nora-sven-2027-01-02';
my $astra = 'content/schach/ki-partien/sven-gpt-2027-01-01';

sub lesen { my $f = shift; open my $h, '<:raw', $f or die "$f: $!"; local $/; my $t = <$h>; close $h;
  $t = decode('UTF-8', $t); $t =~ s/\r\n/\n/g; return $t }
sub schreiben { my ($f, $t) = @_; open my $h, '>:raw', $f or die "$f: $!"; print $h encode('UTF-8', $t); close $h }
sub esc { my $t = shift; $t =~ s/&/&amp;/g; $t =~ s/</&lt;/g; $t =~ s/>/&gt;/g; return $t }

my %fig = (N => 'S', B => 'L', R => 'T', Q => 'D', K => 'K');
sub de { my $s = shift; $s =~ s/^([NBRQK])/$fig{$1}/; $s =~ s/=([NBRQ])/=$fig{$1}/; return $s }

# Variante (englische SAN mit Zugnummern) -> Liste deutscher Etiketten "13.cxd4", "13…Sc6"
sub etiketten { my $v = shift; my @l; my ($n, $w) = (0, 1);
  for my $t (split ' ', $v) {
    if ($t =~ /^(\d+)\.\.\.$/) { ($n, $w) = ($1, 0); next }
    if ($t =~ /^(\d+)\.$/)     { ($n, $w) = ($1, 1); next }
    if ($t =~ /^(\d+)\.\.\.(\S+)$/) { ($n, $w) = ($1, 0); $t = $2 }
    elsif ($t =~ /^(\d+)\.(\S+)$/)  { ($n, $w) = ($1, 1); $t = $2 }
    push @l, $w ? "$n." . de($t) : "$n…" . de($t);
    if ($w) { $w = 0 } else { $n++; $w = 1 } }
  return \@l }
sub zeile_text { my $l = shift; my @o;
  for my $k (0 .. $#$l) { my $z = $l->[$k];
    if ($z =~ /^(\d+)\.(.+)$/) { push @o, "$1. $2" } else { (my $s = $z) =~ s/^\d+…//; push @o, $k ? $s : $z } }
  return join ' ', @o }
sub zeile_html { my ($l, $b) = @_; my @o;
  for my $k (0 .. $#$l) { my $z = $l->[$k]; my $a = sub { qq{<a href="#nachspielen" data-b="$b" data-k="$k">$_[0]</a>} };
    if ($z =~ /^(\d+)\.(.+)$/) { push @o, "$1. " . $a->($2) } else { (my $s = $z) =~ s/^\d+…//; push @o, $a->($k ? $s : $z) } }
  return join ' ', @o }

sub brett { my $f = shift; my %b; my @r = split '/', $f;
  for my $k (0 .. 7) { my $x = 0; for my $c (split //, $r[$k]) { if ($c =~ /\d/) { $x += $c } else { $b{chr(97 + $x) . (8 - $k)} = $c; $x++ } } }
  return \%b }
my @felder = map { my $f = $_; map { $f . $_ } 1 .. 8 } 'a' .. 'h';
sub zugfelder { my ($alt, $neu, $weiss) = @_; my (@von, @nach);
  my $eig = sub { my $c = shift; $c ne '' && ($weiss ? $c =~ /[A-Z]/ : $c =~ /[a-z]/) };
  for my $q (@felder) { my $a = $alt->{$q} // ''; my $n = $neu->{$q} // ''; next if $a eq $n;
    push @nach, $q if $eig->($n); push @von, $q if $eig->($a) && $n eq '' }
  if (@von > 1) { @von = grep { ($alt->{$_} // '') =~ /[Kk]/ } @von; @nach = grep { ($neu->{$_} // '') =~ /[Kk]/ } @nach }
  die "Zugfelder nicht eindeutig\n" unless @von == 1 && @nach == 1;
  return [$von[0], $nach[0]] }
sub wert { my $e = shift;
  if (defined $e->{matt_weiss}) { my $m = $e->{matt_weiss}; return (($m > 0 ? '+' : '-') . 'M' . abs($m), $m > 0 ? 600 : -600) }
  my $cp = $e->{centipawns_weiss}; (my $w = sprintf('%+.2f', $cp / 100)) =~ s/\./,/;
  return ($w, $cp > 600 ? 600 : $cp < -600 ? -600 : $cp + 0) }
# Prüfung: Zielfeld der SAN passt zum UCI-Zug
sub zielfeld_ok { my ($san, $u) = @_; return 1 if $san =~ /^O-O/;
  my @q = $san =~ /([a-h][1-8])/g; return $q[-1] eq substr($u, 2, 2) }

# --- Stellungen ---
my $S = decode_json(encode('UTF-8', lesen("$ein/Stellungen.json")));
die "Erwarte 73 Stellungen\n" unless @$S == 73;
my (@D, %hz);
for my $n (0 .. $#$S) { my $e = $S->[$n]; die "Halbzug $n\n" unless $e->{halbzug} == $n;
  my ($w, $v) = wert($e); my $vs = etiketten($e->{variante_san}); my $vu = $e->{variante_uci};
  die "Variante $n: Anzahl\n" unless @$vs == @$vu;
  for my $k (0 .. $#$vs) { (my $s = $vs->[$k]) =~ s/^\d+[.…]//; die "Variante $n, Zug $k: $s gegen $vu->[$k]\n" unless zielfeld_ok($s, $vu->[$k]) }
  (my $f = $e->{fen}) =~ s/ .*//;
  my %d = (f => $f, s => ($n ? $e->{zug} : ''), w => $w, v => $v, vs => $vs, vu => $vu, m => [], b => '');
  if ($n) { my $vor = $S->[$n - 1]; (my $fa = $vor->{fen}) =~ s/ .*//;
    $d{m} = zugfelder(brett($fa), brett($f), $n % 2);
    (my $b = etiketten($vor->{variante_san})->[0]) =~ s/^\d+[.…]//; $d{b} = $b;
    $hz{$e->{zug}} = $n }
  push @D, \%d }
my %XV = (ta7 => { b => 38, u => ['a1a7', 'c7a7'], s => ['20.Ta7', '20…Dxa7'], x => 'ta7', t => 'Zurückgenommen, 20.h4 zählt',
  h => '<a href="#nachspielen" data-x="ta7" data-k="0">20.Ta7</a> <a href="#nachspielen" data-x="ta7" data-k="1">Dxa7</a>' });
die "Vor 20.Ta7 steht nicht Ta1/Dc7\n" unless brett($D[38]{f})->{a1} eq 'R' && brett($D[38]{f})->{c7} eq 'q';
my $ta7 = sub { my $k = shift; qq{<a href="#nachspielen" data-x="ta7" data-k="$k">} . $XV{ta7}{s}[$k] . '</a>' };

# --- Rückblick ---
my @bl = split /\n\n+/, lesen("$ein/Rueckblick.md");
my $kopf = shift @bl; $kopf =~ s/^# //;
my $fett = shift @bl; $fett =~ s/^\*\*(.*)\*\*$/$1/ or die "Fettzeile\n";
my $erster = shift @bl;
my ($h2a, $einl, @ab, $h2b, $schluss);
$h2a = shift @bl; $h2a =~ s/^## // or die "H2\n"; $einl = shift @bl;
while (@bl) { my $b = shift @bl;
  if ($b =~ /^### (\S+) · (.+)$/) { my %a = (zug => $1, titel => $2, wert => shift(@bl), text => [], sf => undef);
    die "Zug $1 unbekannt\n" unless $hz{$1};
    while (@bl && $bl[0] !~ /^#/) { my $x = shift @bl; if ($x =~ /^Stockfish vor /) { $a{sf} = $x } else { push @{$a{text}}, $x } }
    push @ab, \%a; next }
  if ($b =~ /^## (.+)$/) { $h2b = $1; $schluss = join "\n\n", @bl; @bl = (); next }
  die "Unerwarteter Block: $b\n" }
my @alt = map { $_->{zug} } @ab;
@ab = sort { $hz{$a->{zug}} <=> $hz{$b->{zug}} } @ab;
my @neu = map { $_->{zug} } @ab;
print "Reihenfolge vorher: @alt\nReihenfolge jetzt:  @neu\n";

sub prosa { my $t = esc(shift); $t =~ s/\*\*(.+?)\*\*/<strong>$1<\/strong>/g; return $t }
my $ab_html = '';
for my $a (@ab) { my $n = $hz{$a->{zug}};
  my $h = qq{<section><h3><a href="#nachspielen" data-i="$n">$a->{zug}</a> · } . esc($a->{titel}) . qq{</h3><div class="ui mut">} . esc($a->{wert}) . '</div>';
  for my $p (@{$a->{text}}) { my $x = prosa($p);
    if ($a->{zug} eq '20.h4') { my $c = () = $x =~ /20\.Ta7/g; die "20.Ta7 zweimal erwartet\n" unless $c == 2;
      $x =~ s/20\.Ta7/$ta7->(0)/ge; $x =~ s/20…Dxa7/$ta7->(1)/e or die "20…Dxa7\n" }
    $h .= "<p>$x</p>" }
  if ($a->{sf}) { my ($vor, $zeile) = $a->{sf} =~ /^Stockfish vor (\S+) · (.+)$/ or die "Stockfish-Zeile\n";
    die "Stockfish vor $vor gehört nicht zu $a->{zug}\n" unless $vor eq $a->{zug};
    my $l = $D[$n - 1]{vs}; my $t = zeile_text($l);
    die "Variante vor $vor weicht ab:\n  Text: $zeile\n  JSON: $t\n" unless $t eq $zeile;
    $h .= qq{<p class="line">Stockfish vor $vor · } . zeile_html($l, $n - 1) . '</p>' }
  $ab_html .= "$h</section>" }

my $lz = zeile_text($D[72]{vs}); my $sch = prosa($schluss);
$sch =~ s/\Q$lz\E/zeile_html($D[72]{vs}, 72)/e or die "Schlussvariante nicht gefunden: $lz\n";
$h2b eq 'Schlussstellung nach 36…exf4' or die "Schluss-H2\n";

# --- Notation und Tabelle ---
my @not; for my $n (1 .. 72) { push @not, qq{<a href="#nachspielen" data-i="$n">$D[$n]{s}</a>};
  push @not, '<span class="mut">(' . $ta7->(0) . ' <a href="#nachspielen" data-x="ta7" data-k="1">Dxa7</a>, zurückgenommen)</span>' if $n == 39 }
my $tab = '<table><tr><th>Zug</th><th>Danach</th><th>Variante statt des Partiezugs</th></tr>';
for my $n (1 .. 72) { $tab .= qq{<tr><td><a href="#nachspielen" data-i="$n">$D[$n]{s}</a></td><td>$D[$n]{w}</td><td>} . zeile_html($D[$n - 1]{vs}, $n - 1) . '</td></tr>' }
$tab .= '</table>';

my $knoepfe = lesen("$astra/inhalt-html.txt") =~ /(<div class="np-knoepfe">.*?<\/div>)/s ? $1 : die "Knöpfe\n";
(my $fett_neu = $fett) =~ s/^Weiß – Schwarz · /Nora (Weiß) – Sven (Schwarz) · / or die "Fettzeile Anfang\n";

my $html = qq{<div class="opus56">\n<h2>} . esc($kopf) . qq{</h2><p><strong>} . esc($fett_neu) . qq{</strong></p>\n}
 . qq{<h2>Bewertungsverlauf</h2><div class="leg ui"><span><i style="background:var(--w)"></i>Weiß (Nora) steht besser</span><span><i style="background:var(--s)"></i>Schwarz (Sven) steht besser</span></div>\n}
 . qq{<div style="overflow-x:auto"><svg id="kurve" viewBox="0 0 780 270" role="img" aria-label="Bewertung nach jedem Zug, begrenzt auf plus und minus sechs Bauern"></svg></div><p class="mut ui">Stockfish 19 · Tiefe 24 · Werte aus weißer Sicht · Grafik auf ±6 Bauern begrenzt. Ein Klick auf einen Balken zeigt die Stellung.</p>\n}
 . qq{<h2>Partie nachspielen</h2><div id="nachspielen"><svg id="brett" viewBox="0 0 360 360" role="img" aria-label="Schachbrett"></svg><div class="info ui" aria-live="polite"><div><strong id="zug"></strong><span id="besser" class="mut"></span></div><div><strong id="wert"></strong><span id="wq" class="mut">Stockfish</span></div></div>\n}
 . $knoepfe . qq{</div><p id="pv"></p>\n}
 . '<h2>' . esc($h2a) . '</h2><p>' . prosa($einl) . "</p>\n" . $ab_html . "\n"
 . qq{<h2>Schlussstellung nach <a href="#nachspielen" data-i="72">36…exf4</a></h2><p>$sch</p>\n}
 . '<h2>Notation</h2><p>' . join(' ', @not) . " 0–1</p>\n"
 . qq{<button id="pgnbtn">Analyse als PGN speichern</button><details><summary>Alle Bewertungen und Zugvorschläge</summary>$tab</details>\n}
 . qq{<p class="mut">Quelle: Noras Lieferung vom 2. Januar 2027 (Partie.pgn, Stellungen.json, Rueckblick.md). Analyse mit Stockfish 19, Tiefe 24, Varianten auf höchstens zwölf Halbzüge gekürzt. 20.Ta7 wurde einvernehmlich zurückgenommen und steht nur als Variante. Figuren: Colin M. L. Burnett (Cburnett), CC BY-SA 3.0. Brett und Gestaltung nach der lokalen Vorlage Opus 5.6 gegen Sven vom 29.12.2026; Varianten zum Anklicken von CC ergänzt.</p></div>\n};

# --- Skript ---
my $aj = lesen("$astra/skript.js");
my ($P) = $aj =~ /,P=(\{.*?\}),PGN=/s or die "Figuren\n";
my $pgn = lesen("$ein/Partie.pgn");
$pgn =~ s/\[White "Weiss"\]/[White "Nora (GPT-6.3)"]/ or die "White\n";
$pgn =~ s/\[Black "Schwarz"\]/[Black "Sven"]/ or die "Black\n";
my $J = JSON::PP->new->canonical;
my $js = lesen('skripte/nora-partie-vorlage.js');
my $marken = q{[[47,'24.Sh4',-8,'end',0],[54,'27…Dd7',8,'start',1],[67,'34.Kf1',-8,'end',0]]};
$js =~ s/__D__/$J->encode(\@D)/e; $js =~ s/__XV__/$J->encode(\%XV)/e; $js =~ s/__P__/$P/; $js =~ s/__PGN__/$J->encode($pgn)/e;
$js =~ s/__MARKEN__/$marken/;
die "Platzhalter übrig\n" if $js =~ /__[A-Z]+__/;

# --- Stil ---
my $css = lesen("$astra/stil.css");
$css .= "\n/* Ergänzt von CC am 2027-01-02: Varianten zum Anklicken, der gezeigte Variantenzug ist markiert. */\n"
      . ".opus56 a.an{background:var(--hl);color:#000;border-radius:3px;padding:0 2px;text-decoration:none}\n";

mkdir $ziel unless -d $ziel;
schreiben("$ziel/inhalt-html.txt", $html); schreiben("$ziel/skript.js", $js); schreiben("$ziel/stil.css", $css);
printf "Geschrieben: inhalt %d, skript %d, stil %d Zeichen\n", length $html, length $js, length $css;
print "Kopf: $kopf\nErster Absatz: $erster\n";
