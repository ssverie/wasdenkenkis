use strict; use warnings; use utf8;
use File::Find; use File::Path qw(remove_tree); use Time::Local;
# Wochencheck, maschineller Teil (Sven, 2026-12-30). Aufruf aus dem Projektordner: perl skripte/wochencheck.pl
# 1. Build in test-wochencheck/public, Warnungen und Fehler von Hugo
# 2. tote interne Links und Bilder im Build
# 3. Eingang, liegengebliebene Testordner
# 4. Tagebuch: Alter des letzten Eintrags
# 5. Refactoring-Hinweise: Größe von CLAUDE.md und notizen/*.md, längste Absätze, Länge der Freigabe-Zeile, nirgends erwähnte Skripte
# Danach wird test-wochencheck wieder entfernt. Ändert sonst nichts.
binmode STDOUT, ':encoding(UTF-8)';
-f 'hugo.toml' && -d 'skripte' or die "Bitte aus C:/Projekte/opus-55 aufrufen\n";
my $tmp = 'test-wochencheck'; my $pub = "$tmp/public";
die "$tmp gibt es schon (letzter Lauf abgebrochen?)\n" if -e $tmp;
sub lies { my $d = shift; open my $i, '<:encoding(UTF-8)', $d or die "$d: $!"; local $/; my $t = <$i>; close $i; $t }

# 1. Build
print "== 1. Build\n";
my $aus = `tools/hugo.exe build --cacheDir "C:/Projekte/opus-55/.cache" --destination $pub --baseURL "http://wochencheck.invalid/" 2>&1`;
my $rc = $? >> 8;
my @meld = grep { /\b(WARN|ERROR)\b/ } split /\n/, $aus;
print "Hugo-Rückgabe $rc, ", scalar(@meld), " Warnungen/Fehler\n";
print "  $_\n" for @meld[0 .. ($#meld < 19 ? $#meld : 19)];

# 2. Links
print "== 2. Interne Links\n";
my (@html, %gesehen, %tot);
find(sub { push @html, $File::Find::name if /\.html\z/ }, $pub) if -d $pub;
my $verweise = 0;
for my $f (@html) {
  my $t = lies($f);
  while ($t =~ /\b(?:href|src)="([^"]+)"/g) {
    my $u = $1;
    $u =~ s{\Ahttp://wochencheck\.invalid/}{/} or ($u =~ m{\A/(?!/)} or next);
    $u =~ s/[#?].*//s; next if $u eq '';
    $u =~ s/%([0-9A-Fa-f]{2})/chr hex $1/ge;
    $verweise++;
    my $ok = $gesehen{$u} //= do {
      my $p = "$pub$u"; utf8::encode($p);
      ($u =~ m{/\z}) ? (-f "${p}index.html" ? 1 : 0) : ((-f $p || -f "$p/index.html") ? 1 : 0)
    };
    next if $ok;
    (my $q = $f) =~ s{\A\Q$pub\E}{}; push @{ $tot{$u} }, $q;
  }
}
printf "%d Seiten, %d interne Verweise, %d tote Ziele\n", scalar @html, $verweise, scalar keys %tot;
my $n = 0;
for my $u (sort keys %tot) { last if ++$n > 30; my @q = @{ $tot{$u} }; printf "  %s  (von %s%s)\n", $u, $q[0], @q > 1 ? ' und ' . (@q - 1) . ' weiteren' : '' }

# 3. Eingang und Testordner
print "== 3. Eingang und Testordner\n";
my @ein; find(sub { push @ein, $File::Find::name if -f $_ }, 'input') if -d 'input';
print @ein ? "input enthält " . scalar(@ein) . " Dateien:\n" . join('', map { "  $_\n" } @ein[0 .. ($#ein < 9 ? $#ein : 9)]) : "input ist leer\n";
opendir my $wd, '.' or die; my @test = grep { /\Atest-/ && $_ ne $tmp && -d $_ } readdir $wd; closedir $wd;
print @test ? "Testordner liegen noch: @test\n" : "keine Testordner\n";

# 4. Tagebuch
print "== 4. Tagebuch\n";
opendir my $tb, 'content/tagebuch' or die; my @e = sort grep { /\A\d{4}-\d\d-\d\d-/ } readdir $tb; closedir $tb;
if (@e) {
  my ($j, $m, $d) = $e[-1] =~ /\A(\d{4})-(\d\d)-(\d\d)/;
  my @h = localtime;
  my $tage = int((timelocal(0, 0, 12, $h[3], $h[4], $h[5] + 1900) - timelocal(0, 0, 12, $d, $m - 1, $j)) / 86400 + 0.5);
  print "letzter Eintrag: $e[-1] (vor $tage Tagen)", $tage > 7 ? " – älter als eine Woche, Thema vorschlagen\n" : "\n";
}

# 5. Refactoring-Hinweise
print "== 5. Notizen\n";
my @notiz = ('CLAUDE.md', glob('notizen/*.md'));
my (@absatz, $summe);
for my $f (@notiz) {
  my $t = lies($f); $summe += length $t;
  my @z = split /\n/, $t;
  for my $k (0 .. $#z) { push @absatz, [ length $z[$k], $f, $k + 1, substr($z[$k], 0, 60) ] }
  printf "  %-38s %7d Zeichen\n", $f, length $t if $f eq 'CLAUDE.md' || length $t > 40000;
}
printf "CLAUDE.md und %d Kurzfassungen zusammen %d Zeichen\n", @notiz - 1, $summe;
print "längste Absätze:\n";
printf "  %6d  %s:%d  %s…\n", @$_ for (sort { $b->[0] <=> $a->[0] } @absatz)[0 .. 5];
my ($frei) = lies('CLAUDE.md') =~ /^- \(leer – zuletzt freigegeben([^\n]*)/m;
printf "Freigabe-Zeile: %d Zeichen\n", length($frei // '');
my $alles = join "\n", map { lies($_) } @notiz, glob('notizen/chronik/*.md');
opendir my $sk, 'skripte' or die; my @skr = sort grep { /\.(pl|ps1)\z/ } readdir $sk; closedir $sk;
my @still = grep { my $s = $_; $s ne 'wochencheck.pl' && index($alles, $s) < 0 } @skr;
print @still ? "in keiner Notiz erwähnt: @still\n" : "alle Skripte sind in den Notizen erwähnt\n";

remove_tree($tmp); print -e $tmp ? "ACHTUNG: $tmp nicht entfernt\n" : "$tmp entfernt\n";
