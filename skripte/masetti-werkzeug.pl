use strict; use warnings;
# Stellt das Masetti-Werkzeug in test-masetti/ wieder auf (aus input-arc/2026-11-11/_testreste/test-masetti/) und schreibt
# ansicht.html als EINE Datei mit pdf.js, pdf.js-Worker und dem PDF (Base64) – der Browser-Bereich der App zeigt lokale Dateien
# ohne Netz und ohne Nachbardateien, ein Webserver ist so nicht nötig.
# Vorher einmal pdf.min.js und pdf.worker.min.js (pdf.js 3.11.174 von cdnjs) per curl nach test-masetti/ laden.
# Aufruf: perl skripte/masetti-werkzeug.pl, dann
# file:///C:/Projekte/opus-55/test-masetti/ansicht.html#<seite>,<x>,<y>,<breite>,<höhe>,<maßstab> öffnen (PDF-Punkte, Seite 480 × 681).
use FindBin; use File::Copy qw(copy); use MIME::Base64 qw(encode_base64);
chdir "$FindBin::Bin/.." or die;
my $q = 'input-arc/2026-11-11/_testreste/test-masetti'; my $z = 'test-masetti';
mkdir $z unless -d $z;
for my $d (qw(buch.pdf pruef2.pl rochade.pl loesungen2.pl auswerten2.pl buch2.txt neu2.txt)) { copy("$q/$d", "$z/$d") or die "$d: $!" unless -f "$z/$d" }
# pdf.js liegt seit Kapitel 3 im Archiv dieses Laufs (sonst neu per curl holen, siehe oben)
for my $d (qw(pdf.min.js pdf.worker.min.js)) { my $a = "input-arc/2026-12-19/schach/masetti-kap3/$d"; copy($a, "$z/$d") if !-f "$z/$d" && -f $a }
sub lies { my ($d) = @_; open my $f, '<:raw', $d or die "$d: $!"; local $/; my $t = <$f>; close $f; return $t }
my $pdf = encode_base64(lies("$z/buch.pdf"), '');
my ($lib, $wrk) = map { (my $t = lies("$z/$_")) =~ s{</script}{<\\/script}gi; $t } qw(pdf.min.js pdf.worker.min.js);
open my $o, '>:raw', "$z/ansicht.html" or die;
print $o qq{<!doctype html>\n<html><head><meta charset="utf-8"><title>Seite</title>\n<style>body{margin:0;background:#fff} canvas{display:block}</style>\n},
  "<script>$lib</script>\n<script>$wrk</script>\n<script>window.PDFDATEN=\"$pdf\";</script>\n", <<'HTML';
</head><body>
<canvas id="c"></canvas>
<script>
// Aufruf: ansicht.html#seite,x,y,breite,hoehe,massstab – zeichnet einen Ausschnitt der PDF-Seite (PDF-Punkte) groß.
let pdfDok;
async function zeichne() {
  const [seite, x, y, b, h, m] = (location.hash.slice(1) || '7,0,0,600,800,2').split(',').map(Number);
  if (!pdfDok) {
    // Der Worker ist oben eingebettet (globalThis.pdfjsWorker) – pdf.js arbeitet dann im Hauptfaden.
    pdfjsLib.GlobalWorkerOptions.workerSrc = 'pdf.worker.min.js';
    const bin = atob(window.PDFDATEN); const u = new Uint8Array(bin.length);
    for (let i = 0; i < bin.length; i++) u[i] = bin.charCodeAt(i);
    pdfDok = await pdfjsLib.getDocument({ data: u }).promise;
  }
  const p = await pdfDok.getPage(seite);
  const vp = p.getViewport({ scale: m, offsetX: -x * m, offsetY: -y * m });
  const c = document.getElementById('c');
  c.width = b * m; c.height = h * m;
  await p.render({ canvasContext: c.getContext('2d'), viewport: vp }).promise;
  document.title = 'fertig ' + seite + ' ' + JSON.stringify(p.view);
}
zeichne().catch(e => { document.title = 'Fehler ' + e; });
window.addEventListener('hashchange', () => zeichne().catch(e => { document.title = 'Fehler ' + e; }));
</script>
</body></html>
HTML
close $o;
print "test-masetti aufgestellt (ansicht.html ", int((-s "$z/ansicht.html") / 1024), " KB)\n";
