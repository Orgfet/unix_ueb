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

@test "Testet die Ausgabe und die Datei mithilfe von diff" {

    run --separate-stderr "$DUT" ./test/data/out/beispieltest.out < ./test/data/in/beispieltest.in

    assert_success
    assert_output 'SoRichtigSchlecht'
    [ -z "$stderr" ]  # es darf keine Ausgabe auf stderr geben

    diff ./test/data/out/beispieltest.out ./test/data/exp/beispieltest.exp
}
