#!/usr/bin/perl
# Prüft FEN-Stellungen auf Plausibilität: je Zeile "<nr> <fen>" (oder nur "<fen>").
# Aufruf: perl skripte/fen-pruefen.pl <datei>   – oder: perl skripte/fen-pruefen.pl data/schach/<buch>.toml
# Bei TOML-Dateien werden alle Zeilen  fen = "…"  geprüft (mit der Nummer aus  nr = …  davor).
# Prüft: 8 Reihen à 8 Felder, je ein König, keine Bauern auf Reihe 1/8, höchstens 8 Bauern und 16 Steine
# je Seite, Seite nicht am Zug steht nicht im Schach, Könige nicht nebeneinander, Rochaderechte passen.
# Bei TOML-Dateien außerdem die Nummern der [[aufgabe]]-Blöcke: doppelte Nummer, Aufgabe ohne fen oder ohne
# bekanntes Kapitel = Fehler; Lücken in der Nummernfolge (z. B. 35 fehlt, 36 ist da) = nur Hinweis, weil eine
# Lieferung absichtlich eine Seite überspringen kann. Gibt am Ende die Zahl der Fehler aus.
use strict;
use warnings;

my $datei = shift or die "Aufruf: perl skripte/fen-pruefen.pl <datei>\n";
open my $fh, '<:encoding(UTF-8)', $datei or die "Kann $datei nicht lesen: $!\n";
my @stellungen;
my $nr = '';
my $toml = $datei =~ /\.toml$/;
my ($block, %auf, @aufgaben, %kapitel) = ('');
while (my $z = <$fh>) {
    chomp $z;
    if ($z =~ /^\s*\[\[(\w+)\]\]/) {
        push @aufgaben, {%auf} if $block eq 'aufgabe';
        $block = $1; %auf = (); next;
    }
    if ($z =~ /^\s*nr\s*=\s*(\d+)/) {
        $nr = $1;
        $kapitel{$1} = 1 if $block eq 'kapitel';
        $auf{nr} = $1 if $block eq 'aufgabe';
        next;
    }
    if ($z =~ /^\s*kapitel\s*=\s*(\d+)/) { $auf{kapitel} = $1 if $block eq 'aufgabe'; next }
    if ($z =~ /^\s*fen\s*=\s*"([^"]+)"/) { push @stellungen, [$nr, $1]; $auf{fen} = $1 if $block eq 'aufgabe'; next }
    next if $z =~ /^\s*(#|$)/;
    next if $toml;
    if ($z =~ /^\s*(\d+)\s+(\S.*)$/) { push @stellungen, [$1, $2] }
    else { push @stellungen, ['?', $z] }
}
push @aufgaben, {%auf} if $block eq 'aufgabe';
close $fh;

my $fehler = 0;
for my $s (@stellungen) {
    my ($n, $fen) = @$s;
    my @f = pruefe($fen);
    if (@f) { $fehler++; print "Nr. $n: ", join('; ', @f), "\n" }
}

# Nummern der Aufgaben (nur TOML)
if (@aufgaben) {
    my %gesehen;
    for my $x (@aufgaben) {
        my $n = $x->{nr} // '?';
        if ($n eq '?') { $fehler++; print "Aufgabe ohne nr\n"; next }
        if ($gesehen{$n}++) { $fehler++; print "Nr. $n: doppelt\n" }
        unless (defined $x->{fen}) { $fehler++; print "Nr. $n: ohne fen\n" }
        unless (defined $x->{kapitel} && $kapitel{$x->{kapitel}}) { $fehler++; print "Nr. $n: Kapitel fehlt oder unbekannt\n" }
    }
    my @nummern = sort { $a <=> $b } keys %gesehen;
    my @luecken = grep { !$gesehen{$_} } $nummern[0] .. $nummern[-1];
    print "Hinweis: Lücke bei Nr. ", join(', ', @luecken), "\n" if @luecken;
    print "Aufgaben: ", scalar(@nummern), " (Nr. $nummern[0]–$nummern[-1])\n";
}
print "$fehler\n";
exit($fehler ? 1 : 0);

sub pruefe {
    my ($fen) = @_;
    my @teile = split ' ', $fen;
    my @f;
    return ("FEN unvollständig") if @teile < 2;
    return ("Seite am Zug muss w oder b sein") unless $teile[1] =~ /^[wb]$/;
    # 9+ (seit 2026-11-22): Reserve in eckigen Klammern am Ende der Stellung, nur Figuren außer König und Bauer
    my $stellung = $teile[0];
    # Reserve mit „!“ vorne („[!N]“, Masetti „The missing piece“, seit 2026-12-19): freies Einsetzen, auch Bauern
    if ($stellung =~ s/\[(!?)([^\]]*)\]$//) { push @f, "unbekanntes Zeichen in der Reserve: $2" if $2 =~ ($1 ? qr/[^QRBNPqrbnp]/ : qr/[^QRBNqrbn]/) }
    my @reihen = split '/', $stellung;
    return ("nicht 8 Reihen") if @reihen != 8;
    my %brett;   # "x,y" (x 0..7 = a..h, y 0..7 = Reihe 1..8) => Figur
    for my $i (0 .. 7) {
        my $y = 7 - $i;
        my $x = 0;
        for my $c (split //, $reihen[$i]) {
            if ($c =~ /[1-8]/) { $x += $c }
            elsif ($c =~ /[KQRBNPkqrbnp]/) { $brett{"$x,$y"} = $c if $x < 8; $x++ }
            else { push @f, "unbekanntes Zeichen $c"; $x++ }
        }
        push @f, "Reihe " . ($y + 1) . " hat $x Felder" if $x != 8;
    }
    return @f if @f;
    my %zahl;
    $zahl{$_}++ for values %brett;
    push @f, "weißer König " . ($zahl{K} // 0) . "-mal" if ($zahl{K} // 0) != 1;
    push @f, "schwarzer König " . ($zahl{k} // 0) . "-mal" if ($zahl{k} // 0) != 1;
    for my $feld (keys %brett) {
        my ($x, $y) = split /,/, $feld;
        push @f, "Bauer auf " . chr(97 + $x) . ($y + 1) if lc $brett{$feld} eq 'p' && ($y == 0 || $y == 7);
    }
    my ($w, $b) = (0, 0);
    for my $p (values %brett) { if ($p =~ /[A-Z]/) { $w++ } else { $b++ } }
    push @f, "Weiß hat $w Steine" if $w > 16;
    push @f, "Schwarz hat $b Steine" if $b > 16;
    push @f, "Weiß hat $zahl{P} Bauern" if ($zahl{P} // 0) > 8;
    push @f, "Schwarz hat $zahl{p} Bauern" if ($zahl{p} // 0) > 8;
    return @f if @f;
    my ($kw) = grep { $brett{$_} eq 'K' } keys %brett;
    my ($ks) = grep { $brett{$_} eq 'k' } keys %brett;
    my ($ax, $ay) = split /,/, $kw;
    my ($bx, $by) = split /,/, $ks;
    push @f, "Könige stehen nebeneinander" if abs($ax - $bx) <= 1 && abs($ay - $by) <= 1;
    # Rochaderechte passen zur Stellung (König und Turm auf ihren Ausgangsfeldern)
    my %rochade = (K => ['4,0', 'K', '7,0', 'R'], Q => ['4,0', 'K', '0,0', 'R'], k => ['4,7', 'k', '7,7', 'r'], q => ['4,7', 'k', '0,7', 'r']);
    my $recht = $teile[2] // '-';
    for my $c (split //, $recht) {
        next if $c eq '-';
        my $r = $rochade{$c} or do { push @f, "unbekanntes Rochaderecht $c"; next };
        next if ($brett{$r->[0]} // '') eq $r->[1] && ($brett{$r->[2]} // '') eq $r->[3];
        # Chess960 (seit 2026-11-10): König irgendwo auf der Grundreihe, ein Turm auf der passenden Seite
        my $y = (split /,/, $r->[0])[1];
        my ($kx) = grep { ($brett{"$_,$y"} // '') eq $r->[1] } 0 .. 7;
        my $ok = defined $kx && grep { ($brett{"$_,$y"} // '') eq $r->[3] } (lc $c eq 'k' ? $kx + 1 .. 7 : 0 .. $kx - 1);
        push @f, "Rochaderecht $c passt nicht zur Stellung" unless $ok;
    }
    # Die Seite, die nicht am Zug ist, darf nicht im Schach stehen.
    my $amzug = $teile[1];
    my ($zx, $zy, $angreifer) = $amzug eq 'w' ? ($bx, $by, 'w') : ($ax, $ay, 's');
    push @f, ($amzug eq 'w' ? 'Schwarz' : 'Weiß') . " steht im Schach, obwohl " . ($amzug eq 'w' ? 'Weiß' : 'Schwarz') . " am Zug ist"
        if angegriffen(\%brett, $zx, $zy, $angreifer);
    return @f;
}

sub angegriffen {
    my ($brett, $x, $y, $seite) = @_;   # $seite = w|s: wird das Feld von dieser Seite angegriffen?
    my $eigen = sub { my $p = shift; defined $p && ($seite eq 'w' ? $p =~ /[A-Z]/ : $p =~ /[a-z]/) };
    my $art = sub { lc shift };
    my $an = sub { my ($i, $j) = @_; return undef if $i < 0 || $i > 7 || $j < 0 || $j > 7; $brett->{"$i,$j"} };
    # Bauern
    my $dy = $seite eq 'w' ? -1 : 1;
    for my $dx (-1, 1) { my $p = $an->($x + $dx, $y + $dy); return 1 if $eigen->($p) && $art->($p) eq 'p' }
    # Springer
    for my $d ([1,2],[2,1],[-1,2],[-2,1],[1,-2],[2,-1],[-1,-2],[-2,-1]) {
        my $p = $an->($x + $d->[0], $y + $d->[1]); return 1 if $eigen->($p) && $art->($p) eq 'n';
    }
    # König
    for my $i (-1 .. 1) { for my $j (-1 .. 1) { next unless $i || $j;
        my $p = $an->($x + $i, $y + $j); return 1 if $eigen->($p) && $art->($p) eq 'k' } }
    # Linien und Diagonalen
    for my $d ([1,0],[-1,0],[0,1],[0,-1],[1,1],[1,-1],[-1,1],[-1,-1]) {
        my ($i, $j) = ($x + $d->[0], $y + $d->[1]);
        while ($i >= 0 && $i <= 7 && $j >= 0 && $j <= 7) {
            my $p = $brett->{"$i,$j"};
            if (defined $p) {
                if ($eigen->($p)) {
                    my $a = $art->($p);
                    my $gerade = $d->[0] == 0 || $d->[1] == 0;
                    return 1 if $a eq 'q' || ($gerade && $a eq 'r') || (!$gerade && $a eq 'b');
                }
                last;
            }
            $i += $d->[0]; $j += $d->[1];
        }
    }
    return 0;
}
