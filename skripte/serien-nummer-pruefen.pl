use strict; use warnings;
# Prüft in allen content/serienkritiken/*/*.md, ob nummer = 100*staffel + folge (seit 2026-12-05, nach dem Gemini-Fehler „1010“). Aufruf: perl skripte/serien-nummer-pruefen.pl
my ($ok, $falsch) = (0, 0);
for my $f (sort glob('content/serienkritiken/*/*.md')) {
  next if $f =~ /_index\.md$/;
  open my $h, '<', $f or die; local $/; my $t = <$h>; close $h;
  my ($s) = $t =~ /^staffel = (\d+)/m; my ($n) = $t =~ /^folge = (\d+)/m; my ($nr) = $t =~ /^nummer = (\d+)/m;
  next unless defined $s && defined $n;
  if (!defined $nr || $nr != 100 * $s + $n) { $falsch++; print "FALSCH $f: staffel $s folge $n nummer ", $nr // '-', "\n" } else { $ok++ }
}
print "ok $ok, falsch $falsch\n";
