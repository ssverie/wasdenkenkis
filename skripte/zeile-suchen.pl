use strict; use warnings;
# Zeigt aus einer Datei die Umgebung (±N Zeichen) jeder Fundstelle eines Musters: perl skripte/zeile-suchen.pl <datei> <muster> [N]
my ($d, $m, $n) = @ARGV; $n //= 600;
open my $f, '<:encoding(UTF-8)', $d or die "$d: $!"; local $/; my $t = <$f>; close $f;
binmode STDOUT, ':encoding(UTF-8)';
while ($t =~ /$m/g) { my $p = pos($t); my $a = $p - $n < 0 ? 0 : $p - $n; print "--- bei $p:\n", substr($t, $a, 2 * $n), "\n" }
