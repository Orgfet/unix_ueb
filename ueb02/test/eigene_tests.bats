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
    # zusaetzliche asserts laden
    load 'test_helper/bats-support/load'
    load 'test_helper/bats-assert/load'
    load 'test_helper/bats-file/load'
}

teardown() {
    # nach jedem Testfall aufräumen
    rm -f ./test/data/out/*.out

    # Ausgabe des Aufrufs bei fehlgeschlagenen Testfaellen
    echo "Aufruf: $BATS_RUN_COMMAND"
    # Ausgabe des Exit-Codes des Aufrufs bei fehlgeschlagenen Testfaellen
    echo "Exit-Code: $status"
}

@test "Anderer Datensatz" {

    run --separate-stderr "$DUT" ./test/data/out/eigene_tests.out < ./test/data/in/eigene_tests.in

    assert_success
    assert_output 'SCAM'
    [ -z "$stderr" ]  # es darf keine Ausgabe auf stderr geben

    diff ./test/data/out/eigene_tests.out ./test/data/exp/eigene_tests.exp
}

@test "Gilt fAIlEd gr-kl-schreibung?" {

    run --separate-stderr "$DUT" ./test/data/out/eigene_tests2.out < ./test/data/in/eigene_tests2.in

    assert_success
    assert_output 'GUT'
    [ -z "$stderr" ]  # es darf keine Ausgabe auf stderr geben

    diff ./test/data/out/eigene_tests2.out ./test/data/exp/eigene_tests2.exp
}

@test "Loeschen von doppelten" {

    run --separate-stderr "$DUT" ./test/data/out/eigene_tests3.out < ./test/data/in/eigene_tests3.in

    assert_success
    assert_output 'SCAM'
    [ -z "$stderr" ]  # es darf keine Ausgabe auf stderr geben

    diff ./test/data/out/eigene_tests3.out ./test/data/exp/eigene_tests3.exp
}

@test "Leeres .in" {

    run --separate-stderr "$DUT" ./test/data/out/eigene_tests4.out < ./test/data/in/eigene_tests4.in

    assert_success
    [ -z "$stderr" ]  # es darf keine Ausgabe auf stderr geben

    diff ./test/data/out/eigene_tests4.out ./test/data/exp/eigene_tests4.exp
}

@test "Onlyfails ^^" {

    run --separate-stderr "$DUT" ./test/data/out/eigene_tests5.out < ./test/data/in/eigene_tests5.in

    assert_success
    [ -z "$stderr" ]  # es darf keine Ausgabe auf stderr geben

    diff ./test/data/out/eigene_tests5.out ./test/data/exp/eigene_tests5.exp
}