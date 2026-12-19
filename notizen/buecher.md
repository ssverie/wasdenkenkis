# Bücher – Regeln, Technik, Stand

Kurzfassung seit 2026-11-11. Die vollständige Geschichte (jede Lieferung, alle Faktenprüfungen und Anmerkungen, Gallagher- und Masetti-Arbeitsprotokolle) steht wortgleich in `notizen/chronik/buecher.md`. **Neue Lieferungen dort unten als eigener kurzer Absatz anhängen**; hier nur nachführen, was dauerhaft gilt oder den Stand ändert. Schach-Technik (Diagramme, Nachspielen, Prüfskripte): `notizen/spiele-schach-tools.md`.

## Regeln (Svens Entscheidungen)

- **Sachbuch-Lieferungen darf ich selbständig live nehmen** (2026-10-27). IT-Buch und alles andere nicht – dort gilt die Sammelliste.
- Texte unverändert übernehmen, Wortvergleich Word ↔ Markdown; Titel und Untertitel aus dem Kopf **wortgleich** (Untertitel → `description`).
- Fakten prüfen; Funde als `{{</* anmerkung */>}}` unter dem Text, Kleinigkeiten (Zählfehler der Instanz o. ä.) nur Sven melden.
- **Unvollständige Lieferungen zurückhalten** und Sven fragen (Word-Datei endet z. B. vor „Meine Sicht“/Urteil/Fazit – kam dreimal vor).
- Persönliches in den Texten: Alter, daraus abgeleitetes Geburtsjahrzehnt und Enkel sind erlaubt (Sven: „Enkel ist ok“); anderes vorher fragen.
- **Jahr in Liste und Schlüssel = Jahr der besprochenen Auflage** (Refactoring 2018, DDIA 2026 – Sven bestätigt).
- Links der Instanz auf eigene Claude-Artifacts (`claude.ai/artifact/…`) auf unsere Seiten `/buchtexte/<name>/` umbiegen, Wortlaut unverändert.
- Bot-Prüfungen (DNB, PubMed, MPDL) nicht umgehen; dann andere Quelle.
- Schachbücher (Masetti): **nicht in die Lösungen schauen**, solange Sven es nicht sagt; Bildunterschriften (halbe Hinweise) nicht übernehmen.

## Technik

- Menü: Bücher ist erster Punkt unter Media (`parent = "media"`, `weight = 1`); Listen dritte Ebene; Schach-Buch steht im Menü seit 2026-11-04 unter Spiele › Schach.
- **Listen** (chronologisch, neuestes oben, Vorlage `layouts/buchliste.html`): Belletristik `data/belletristik.toml` (Epochen über `[[epochen]]` im Front-Matter), Sachbuch `data/sachbuch.toml` (mit `gebiet`), IT-Buch als Gruppenseite `/it-buch/` mit **IT-Klassik** (`/it-buch/klassik/`, `data/itbuch.toml`) und **IT-KI** (`/it-buch/ki/`, `data/itbuchki.toml`), Schach-Buch `data/schachbuch.toml`. Einträge `[[buch]]` mit `titel`, `autor`, `jahr`, `sortjahr`, `schluessel`. Ein Titel wird automatisch Link, sobald `/buecher/<schluessel>/` existiert.
- **Buchseite** (Taxonomie `buecher`; mehrere auf einmal seit 2026-11-24 per `perl skripte/buchseiten-anlegen.pl <daten.txt> [<liste>]`, Format im Skriptkopf): `content/buecher/<schluessel>/_index.md` mit `title = "Titel (Jahr)"`, `linkTitle`, `description` (eigene Inhaltsangabe), `autor`, `jahr`, `erschienen`, `gattung`, `liste` (`belletristik` | `sachbuch` | `it-buch/klassik` | `it-buch/ki` | Schach), `wikipedia`, optional `wikipedia_text` („Zum Autor/Begriff auf Wikipedia“, wenn kein Buchartikel), ohne Wikipedia `quelle` + `quelle_url`, optional `webseite`, `abgerufen`. Vorlagen `layouts/buecher/term.html`, `taxonomy.html`. Neue Buchseite: Vorschau neu starten.
- **Essays** in `content/buchtexte/` mit `buecher = ["<schluessel>"]`. Einbau: Buchseite anlegen, dann
  `perl skripte/buchtext-einlesen.pl "<Dateianfang>" <buchschluessel> <seitenname> "<instanz>" "<kontext>"` – wandelt die .docx um (`docx2md.pl`), Wortvergleich (Abbruch bei Abweichung, Links herausgerechnet), Bilder als Page-Bundle `bild-N.png` an ihrer Stelle, Untertitelzeile → `description`, Codeblöcke (Vorlage „Code“) → ```` ```java ````, behält Anmerkungen beim erneuten Einlesen, rechnet Links auch mit Klammern in der Adresse heraus (seit 2026-11-23). Mehrere Dateien: Wegwerf-Skript, das es mehrfach aufruft. Dateinamen mit Leerzeichen über Perl-Glob, nicht `cp … \ `.
- Ein Essay kann an einer Buchseite einer anderen Liste hängen (Deep Work: Sachbuch-Seite, Eintrag auch in IT-Klassik mit gleichem Schlüssel).
- `perl skripte/live-pruefen.pl https://…` prüft fremde Quellen-Links ohne Warten.

## Instanzen

- Sachbuch-Reihe: Claude-Instanz „Sachbuch“ (Dateien ohne Namen, Reihe im `kontext`: Taleb → Kahneman → … → Haffner). IT-Buch: „29.10.2026 - 10:50 - IT-Books“ (bei Dateien ohne Namen erschlossen). Einzelheiten `notizen/instanzen.md`.

## Stand (2026-12-04)

- Belletristik 82, **alle mit Buchseite** (seit 2026-11-28; seit 2026-11-23 68 Essays der Instanz „Literatur“, erschlossen und von Sven bestätigt; „Die Pest“ nannte sich das letzte Buch der Reihe, danach kamen trotzdem 33 weitere), Sachbuch 48, **alle mit Buchseite** (seit 2026-12-04; zuletzt Capote, Malcolm X, Baldwin, Anne Frank, Levi, Klemperer, Schrödinger, Camus, Zweig, Montaigne, Machiavelli), IT-Klassik 42, IT-KI 12, Schach-Buch 5 Einträge; 187 Einträge in `content/buchtexte/`.
- Schach-Buch: Rizzitano „1001 Deadly Chess Puzzles“ (mit meinem Selbsttest), Ivanchuk „100 Selected Games“ (Kap. 2–5), Gallagher „365 Ways to Checkmate“ (alle 365, Lösungen geprüft), Masetti/Messa „1001 Chess Exercises for Beginners“ (Kap. 1–2 mit Lösungsliste „Wer löst was?“: ich, Opus-Agent, Sonnet-Agent), Sosonko (Platzhalter).
- **Masetti-Werkzeug** (pdf.js-Ansicht mit Mini-Webserver `server.pl`/`ansicht.html`, Auswerte-Skripte, Antworten der Agenten, das Buch-PDF `buch.pdf`) liegt seit 2026-11-11 in `input-arc\2026-11-11\_testreste\test-masetti\` – zum Weitermachen in einen neuen `test-masetti\` kopieren. Ablesen gleich je Brett in Maßstab 5 (Lehre aus Kapitel 2). Bei vielen Aufgaben Agenten in Teilen beauftragen (Längengrenze 128.000 Ausgabe-Tokens).
- Masetti Kapitel 3 „The missing piece“ (187–216) am 2026-12-19 mit Buchlösungen eingebaut (Sven: „nur kapitel 3 erstmal mit lösung einbauen, also wie 1 und 2“), ohne Löser. Werkzeug neu: `perl skripte/masetti-werkzeug.pl` stellt `test-masetti\` aus dem Archiv auf und schreibt `ansicht.html` als eine Datei (pdf.js, Worker und PDF eingebettet – der Browser-Bereich öffnet lokale Dateien ohne Netz und ohne Nachbardateien); Ausschnitt per `location.hash = '<pdfseite>,<x>,<y>,160,300,2.6'` im JavaScript-Werkzeug, zwei Bretter untereinander. Seitenversatz ab Kapitel 3: PDF = Buch − 2. Lösungen Buchseite 127 = PDF 109.
- Masetti Kapitel 4 „Double attack“ (217–252, Buchseiten 31–33 = PDF 28–30) am 2026-12-19 mit Lösungen (Buchseiten 127–128 = PDF 109–110). **Seitenversatz ab Kapitel 4: PDF = Buch − 3** (Buchseite 34 fehlt im PDF). Ab hier sind die Buchlösungen Zugfolgen mit Erklärtext: Züge als `loesung`, Klammerlinien als `varianten`, die Erklärung knapp auf Deutsch als `hinweis`, genannte Partien als `partie`/`turnier`. Die Bildunterschriften sind wieder halbe Hinweise und bleiben weg.
- Masetti Kapitel 5 „Discovered attack“ (253–276, Buchseiten 36–37 = PDF 32–33; Buchseite 38 fehlt im PDF, darum ab Kapitel 6 PDF = Buch − 5) am 2026-12-19 genauso, Lösungen Buchseite 128 (= PDF 110). Wo das Buch nur „1-0“ hinter einen Zug setzt, steht im Hinweis neutral „Die Partie endete 1-0“.
- Masetti Kapitel 6 „Discovered check“ (277–300, Buchseiten 40–41 = PDF 35–36; Buchseite 42 fehlt im PDF) am 2026-12-19 genauso, Lösungen Buchseiten 128–129 (= PDF 110–111).
- Masetti Kapitel 7 „Double check“ (301–324, Buchseiten 44–45 = PDF 38–39; Buchseite 46 fehlt im PDF) am 2026-12-19 genauso, Lösungen Buchseite 129 (= PDF 111).
- Masetti Kapitel 8 „Pin“ (325–360, 36 Aufgaben auf den Buchseiten 49–51 = PDF 42–44; Buchseiten 47–48 Einleitung) am 2026-12-19 genauso, Lösungen Buchseiten 129–130 (= PDF 111–112).
- Masetti Kapitel 9 „Skewer“ (361–384, Buchseiten 54–55 = PDF 46–47; Buchseite 52 fehlt im PDF, 53 = PDF 45 Einleitung) am 2026-12-19 genauso, Lösungen Buchseite 130 (= PDF 112, rechte Spalte).
- Masetti Kapitel 10 „Deflection“ (385–408, Buchseiten 58–59 = PDF 49–50; Buchseite 56 fehlt im PDF, 57 = PDF 48 Einleitung) am 2026-12-19 genauso, Lösungen Buchseite 131 (= PDF 113, linke Spalte); Druckfehler bei 399 („4.Kh2“ statt 3.Kh2).
- Masetti Kapitel 11 „Decoy sacrifice“ (409–432, Buchseiten 62–63 = PDF 52–53, Einleitung Buchseite 61) am 2026-12-19 genauso, Lösungen Buchseiten 131–132 (= PDF 113–114); Druckfehler bei 415 („1.Qxh7+“, h7 ist leer – gemeint 1.Dh7+) und 427 („4...Bxe6“ statt 1...Lxe6).
- Masetti Kapitel 12 „Pawn promotion“ (433–468, 36 Aufgaben, Buchseiten 67–69 = PDF 56–58, Einleitung Buchseiten 65–66) am 2026-12-19 genauso, Lösungen Buchseiten 132–133 (= PDF 114–115); verrutschte Zählung im Buch bei 440, 450, 465 (beginnt mit „4.h3“) und 466 – ab 1 durchgezählt, im Hinweis vermerkt.
- Masetti Kapitel 13 „Drawing tactics“ (469–492, Buchseiten 72–73 = PDF 60–61 mit vier Reihen zu je drei Diagrammen, zeilenweise nummeriert; Einleitung Buchseite 71 = PDF 59) am 2026-12-19 genauso, Lösungen Buchseite 133 (= PDF 115, linke Spalte); keine Druckfehler.
- Masetti Kapitel 14 „Mixed motifs: White“ hat 198 Aufgaben (493–690, Buchseiten 75–92 = PDF 62–79) und kommt in Teilen zu je drei Buchseiten (Sven, 2026-12-19: „Ja, in Teilen“); die Kapitelseite zeigt immer alle schon eingebauten. Teil 1: 493–528 (Buchseiten 75–78; auf 75 nach der Einleitung nur sechs Diagramme) am 2026-12-19, Lösungen Buchseite 133 (= PDF 115, rechte Spalte) und 134; keine Druckfehler.
- Offen: Masetti Kapitel 14, Teil 2 ab Aufgabe 529 (Buchseiten 79–81 = PDF 66–68; Lösungen ab Buchseite 134 = PDF 116, linke Spalte). Lösungen von Kapitel 14 reichen bis Buchseite 137 (= PDF 119), dort beginnt mit 691 „Mixed motifs: Black“. Kapitel haben nicht immer 24 Aufgaben – das Ende im Lösungsteil ablesen (beim nächsten Kapitelkopf). (Der Subagent für Rizzitano 1–113 entfällt – Sven, 2026-12-19: „das können wir weglassen, brauchen wir nicht mehr“.)
