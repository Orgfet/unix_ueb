1. Nur eine Textdatei vorhanden: notiz.txt -> files erstellt, notiz.txt kopiert, myfiles mit:
notiz.txt

2. Keine .txt-Dateien vorhanden: bild.png, dokument.pdf -> files erstellt (falls noch nicht vorhanden), bleibt leer, myfiles wird erstellt, aber ist leer.

3. Bereits vorhandener Zielordner mit vorhandener Datei: files/bericht.txt existiert bereits, auch im aktuellen Ordner -> bericht.txt wird nicht überschrieben, myfiles listet bericht.txt.

4. Files existiert bereits und enthält weitere Dateien: files/extra.txt vorhanden, im aktuellen Ordner a.txt und b.txt -> a.txt und b.txt werden kopiert, extra.txt bleibt, myfiles listet alle drei (sortiert nach Größe).

5. Versteckte .txt-Dateien im Zielordner: .geheim.txt liegt in files -> wird nicht in myfiles aufgelistet.

6. Die file myfiles existiert und hat irgendwas drinnen -> wird mit den aktuellen .txt files überschrieben.