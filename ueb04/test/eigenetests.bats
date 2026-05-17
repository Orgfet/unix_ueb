BATS_TEST_TIMEOUT=10


setup_file() {
    # sichergehen, dass $DUT gesetzt ist
    if [ -z ${DUT+x} ]; then
        echo 'DUT not set'
        exit
    fi

    bats_require_minimum_version 1.11.0
}

setup() {
    # zusätzliche asserts laden
    load 'test_helper/bats-support/load'
    load 'test_helper/bats-assert/load'
    load 'test_helper/bats-file/load'

}

teardown() {
    echo "Aufruf: $BATS_RUN_COMMAND"
    echo "Exit-Code: $status"
}

@test "1. Fehlercode 1: Zu wenige Argumente" {
    run "$DUT"
    assert_failure 1
    assert_output --partial "Invalid number of arguments"
}

@test "2. Fehlercode 2: Datei existiert nicht" {
    run "$DUT" doesnotexist.tex -g
    assert_failure 2
    assert_output --partial "File does not exist"
}

@test "3. Fehlercode 3: Unbekannte Option" {
    TMPFILE="tmp.tex"
    echo '\section{Test}' > "$TMPFILE"
    run "$DUT" "$TMPFILE" --unknown
    assert_failure 3
    assert_output --partial "Unknown option"
    rm -f "$TMPFILE"
}

@test "4. Option -g mit gültiger Datei" {
    echo '\includegraphics{bild.png}' > tmp.tex
    run "$DUT" tmp.tex -g
    assert_success
    assert_output --partial "bild.png"
    rm -f tmp.tex
}

@test "5. Option -s mit gültiger Datei" {
    echo '\section{Abschnitt}' > tmp.tex
    run "$DUT" tmp.tex -s
    assert_success
    assert_output --partial "|-- Abschnitt"
    rm -f tmp.tex
}

@test "6. Option -u mit gültiger Datei" {
    echo '\usepackage[utf8]{inputenc}' > tmp.tex
    run "$DUT" tmp.tex -u
    assert_success
    assert_output --partial "inputenc:utf8"
    rm -f tmp.tex
}

@test "7. Leere Datei mit -g" {
    touch tmp.tex
    run "$DUT" tmp.tex -g
    assert_success
    assert_output ""
    rm -f tmp.tex
}

@test "8. Datei ohne includegraphics" {
    echo "Text ohne Grafik" > tmp.tex
    run "$DUT" tmp.tex -g
    assert_success
    assert_output ""
    rm -f tmp.tex
}

@test "9. Mehrere Pakete in einer Zeile" {
    echo '\usepackage{a}\usepackage[opt]{b}' > tmp.tex
    run "$DUT" tmp.tex -u
    assert_success
    assert_output --partial "a:"
    assert_output --partial "b:opt"
    rm -f tmp.tex
}

@test "10. Option -g mit includegraphics und Optionen" {
    echo '\includegraphics[width=5cm]{bild2.jpg}' > tmp.tex
    run "$DUT" tmp.tex -g
    assert_success
    assert_output --partial "bild2.jpg"
    rm -f tmp.tex
}

@test "11. Option -g mit mehreren Grafiken in einer Klammer" {
    echo '\includegraphics{bild1.png,bild2.jpg}' > tmp.tex
    run "$DUT" tmp.tex -g
    assert_success
    assert_output --partial "bild1.png,bild2.jpg"
    rm -f tmp.tex
}

@test "12. Option -u mit mehreren Paketen, Optionen und mehrzeiligem usepackage" {
    cat > tmp.tex <<EOF
\\usepackage[T1]{fontenc}
\\usepackage[
  colorlinks,
  citecolor=black,
  filecolor=black
 ]{
  hyperref
 }
\\usepackage{amsmath}
EOF
    run "$DUT" tmp.tex -u
    assert_success
    # Die Reihenfolge ist wegen sort festgelegt:
    assert_line --index 0 "amsmath:"
    assert_line --index 1 "fontenc:T1"
    assert_line --index 2 "hyperref:colorlinks,citecolor=black,filecolor=black"
    rm -f tmp.tex
}

@test "13. Mehrere includegraphics in einer Zeile" {
    echo '\includegraphics{img1.png}\includegraphics{img2.jpg}' > tmp.tex
    run "$DUT" tmp.tex -g
    assert_success
    assert_output --partial "img1.png"
    assert_output --partial "img2.jpg"
    rm -f tmp.tex
}

@test "14. Nur eine Kapitelüberschrift" {
    echo '\chapter{Einleitung}' > tmp.tex
    run "$DUT" tmp.tex -s
    assert_success
    assert_output --partial "Einleitung"
    rm -f tmp.tex
}

@test "15. Mischung aus section, subsection und Kommentaren" {
    cat > tmp.tex <<EOF
% \chapter{Wird ignoriert}
\section{Hauptteil}
\subsection{Details}
EOF
    run "$DUT" tmp.tex -s
    assert_success
    assert_line --index 0 "|-- Hauptteil"
    assert_line --index 1 "    |-- Details"
    rm -f tmp.tex
}

@test "16. Leere Datei mit -s" {
    touch tmp.tex
    run "$DUT" tmp.tex -s
    assert_success
    assert_output ""
    rm -f tmp.tex
}


@test "17. usepackage über mehrere Zeilen mit Kommentaren zwischen Klammern" {
    cat > tmp.tex <<EOF
\usepackage[
  left=1cm,  % linker Rand
  right=1cm
]{geometry}
EOF
    run "$DUT" tmp.tex -u
    assert_success
    assert_output --partial "geometry:left=1cm,right=1cm"
    rm -f tmp.tex
}

@test "18. Datei mit nur Kommentaren sollte bei allen Optionen leer sein" {
    cat > tmp.tex <<EOF
% Nur Kommentar
% \includegraphics{abc.png}
% \section{test}
% \usepackage{foo}
EOF
    run "$DUT" tmp.tex -g
    assert_success
    assert_output ""

    run "$DUT" tmp.tex -s
    assert_success
    assert_output ""

    run "$DUT" tmp.tex -u
    assert_success
    assert_output ""

    rm -f tmp.tex
}

@test "19. Mehrere usepackage mit und ohne Optionen in einer Zeile" {
    echo '\usepackage{a}\usepackage[opt]{b}\usepackage{c}' > tmp.tex
    run "$DUT" tmp.tex -u
    assert_success
    assert_output --partial "a:"
    assert_output --partial "b:opt"
    assert_output --partial "c:"
    rm -f tmp.tex
}

@test "20. includegraphics, section und usepackage in einer Zeile ohne Leerzeichen & zeilen umbruch" {
    echo '\usepackage{mypkg}\includegraphics{image.jpg}\section{Title}' > tmp.tex

    run "$DUT" tmp.tex -g
    assert_success
    assert_output --partial "image.jpg"

    run "$DUT" tmp.tex -s
    assert_success
    assert_output --partial "|-- Title"

    run "$DUT" tmp.tex -u
    assert_success
    assert_output --partial "mypkg:"

    rm -f tmp.tex
}
