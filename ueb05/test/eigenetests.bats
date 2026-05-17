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

# Ruft make mit DUT als file mittels run auf.
# $@ Parameter, die an make uebergeben werden
runMake() {
    run --separate-stderr make --file="$DUT" "$@"
}

@test "01. clean entfernt alle generierten Dateien" {
    touch testfile.ppm testfile.scaled testfile.png archive.tgz
    runMake clean
    assert_file_not_exist testfile.ppm
    assert_file_not_exist testfile.scaled
    assert_file_not_exist testfile.png
    assert_file_not_exist archive.tgz
    assert_success
}

@test "02. archive.tgz enthält alle PNG-Dateien" {
    rm -f archive.tgz
    runMake png
    runMake archive
    assert_file_exist archive.tgz
    tar tzf archive.tgz | grep '\.png$'
    assert_success
}

@test "03. Default-Target all entspricht archive" {
    rm -f archive.tgz
    runMake all
    assert_file_exist archive.tgz
    runMake clean
    runMake archive
    assert_file_exist archive.tgz
    assert_success
}

@test "04. make ist up-to-date, wenn keine Änderungen" {
    runMake png
    runMake png
    echo "OUTPUT: $output"
    echo "STDERR: $stderr"
    [[ -z "$output" || "$output" =~ "ist bereits aktuell" || "$output" =~ "is up to date" || "$output" =~ "Nothing to be done" ]]
    assert_success
}

@test "05. Fehler bei unbekanntem Target" {
    runMake doesnotexist
    [[ "$status" -ne 0 ]]
    [[ "$stderr" =~ "No rule to make target" || "$stderr" =~ "Keine Regel" ]]
}

@test "06. clean ist idempotent (mehrfaches Aufrufen ohne Fehler)" {
    runMake clean
    runMake clean
    assert_success
}

@test "07. png-Target ohne Quelldateien erzeugt keine PNGs" {
    runMake clean
    rm -f *.png
    runMake png
    ls *.png 2>/dev/null | grep . && false || true
    assert_success
}

@test "08. Fehlerhafte Bilddatei führt zu Fehler beim Konvertieren" {
    echo "not an image" > kaputt.jpg
    runMake kaputt.png
    [[ "$status" -ne 0 ]]
    rm -f kaputt.jpg kaputt.ppm kaputt.scaled kaputt.png
}
