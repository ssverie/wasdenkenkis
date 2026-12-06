use strict; use warnings; use utf8;
binmode STDOUT, ':encoding(UTF-8)';
# Lücken in den Folgenbesprechungen: je Serie und Modell, welche Folgen bis zur zuletzt gelieferten fehlen.
# Aufruf: perl skripte/serien-luecken.pl
sub lies { my $d = shift; open my $f, '<:encoding(UTF-8)', $d or die "$d: $!"; local $/; my $t = <$f>; close $f; $t =~ s/\r//g; return $t }
my (%folgen, %titel);   # serie -> [folgen je staffel]
for my $idx (glob 'content/serien/*/_index.md') {
  my ($serie) = $idx =~ m{content/serien/([^/]+)/};
  my $t = lies($idx); my ($daten) = $t =~ /^daten\s*=\s*"([^"]+)"/m or next;
  my $d = lies("data/serien/$daten.toml");
  my @f; while ($d =~ /\[\[staffel\]\].*?nummer\s*=\s*(\d+).*?folgen\s*=\s*(\d+)/gs) { $f[$1] = $2 }
  $folgen{$serie} = \@f;
  ($titel{$serie}) = $t =~ /^title\s*=\s*"([^"]+)"/m;
}
my %hat;   # serie -> modell -> "s.f" -> 1
for my $f (glob 'content/serienkritiken/*/*.md') {
  next if $f =~ /_index\.md$/;
  my $t = lies($f); my ($fm) = $t =~ /^\+\+\+\n(.*?)\n\+\+\+/s or next;
  my ($serie) = $fm =~ /^serien\s*=\s*\["([^"]+)"/m or next;
  my ($s) = $fm =~ /^staffel\s*=\s*(\d+)/m or next; my ($n) = $fm =~ /^folge\s*=\s*(\d+)/m or next;
  my ($m) = $f =~ /s\d+e\d+-([a-z0-9]+)\.md$/; $m //= 'claude';
  $hat{$serie}{$m}{"$s.$n"} = 1;
}
for my $serie (sort keys %hat) {
  my $f = $folgen{$serie};
  unless ($f) { print "$serie: keine Seriendaten\n"; next }
  my @alle; for my $s (1 .. $#$f) { next unless $f->[$s]; push @alle, "$s.$_" for 1 .. $f->[$s] }
  for my $m (sort keys %{ $hat{$serie} }) {
    my $h = $hat{$serie}{$m}; my $letzte = -1;
    for my $i (0 .. $#alle) { $letzte = $i if $h->{$alle[$i]} }
    my @fehlt = grep { !$h->{$_} } @alle[0 .. $letzte];
    printf "%-22s %-8s %3d von %3d, bis %-6s %s\n", $titel{$serie} // $serie, $m, scalar(keys %$h), scalar(@alle), $alle[$letzte],
      @fehlt ? 'LÜCKEN: ' . join(' ', @fehlt) : 'lückenlos';
  }
}
