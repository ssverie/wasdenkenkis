use strict; use warnings; use utf8;
# Stand der Schachbücher: je data/schach/<daten>.toml die Kapitel mit Zahl der Aufgaben/Partien und wie viele eine Lösung haben.
# Aufruf: perl skripte/schachbuch-stand.pl masetti-1001 rizzitano-1001 gallagher-365 ivanchuk-100 rubinstein-mbm
use FindBin; chdir "$FindBin::Bin/.." or die;
binmode STDOUT, ':encoding(UTF-8)';
for my $d (@ARGV) {
  open my $f, '<:encoding(UTF-8)', "data/schach/$d.toml" or die "$d: $!"; local $/; my $t = <$f>; close $f;
  my (%titel, %zahl, %loes, @reihe);
  for my $b (split /^\[\[/m, $t) {
    if ($b =~ /^kapitel\]\]/) { my ($n) = $b =~ /^nr\s*=\s*(\d+)/m; my ($ti) = $b =~ /^titel\s*=\s*"([^"]*)"/m; $titel{$n} = $ti; push @reihe, $n }
    elsif ($b =~ /^aufgabe\]\]/) { my ($k) = $b =~ /^kapitel\s*=\s*(\d+)/m; $k //= 0; $zahl{$k}++; $loes{$k}++ if $b =~ /^loesung\s*=\s*"\S/m }
  }
  my ($s, $l) = (0, 0); $s += $_ for values %zahl; $l += $_ for values %loes;
  print "== $d: $s Einträge, $l mit Lösung\n";
  printf "   %-3s %-45s %4d / %d\n", $_, $titel{$_} // '', $zahl{$_} // 0, $loes{$_} // 0 for @reihe;
}
