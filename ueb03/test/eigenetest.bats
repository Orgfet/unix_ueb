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
    # Ausgabe des Aufrufs bei fehlgeschlagenen Testfaellen
    echo "Aufruf: $BATS_RUN_COMMAND"
}

@test "1. DIV NULL" {

    run --separate-stderr "$DUT" 1 0 DIV

    assert_failure
    assert_output '' # Es darf keine Ausgabe auf stdout geben

    echo "$stderr" | head --lines=1 | grep --regexp '^Error:' # Pruefen, ob Error in der ersten Zeile steht
    echo "$stderr" | tail --lines=+2 | diff - ./test/data/exp/help.exp
}

@test "2. MOD NULL" {

    run --separate-stderr "$DUT" 1 0 MOD

    assert_failure
    assert_output '' # Es darf keine Ausgabe auf stdout geben

    echo "$stderr" | head --lines=1 | grep --regexp '^Error:' # Pruefen, ob Error in der ersten Zeile steht
    echo "$stderr" | tail --lines=+2 | diff - ./test/data/exp/help.exp
}

@test "3. Random OP" {

    run --separate-stderr "$DUT" 3 0 HEHE
    assert_failure
    assert_output '' # Es darf keine Ausgabe auf stdout geben

    echo "$stderr" | head --lines=1 | grep --regexp '^Error:' # Pruefen, ob Error in der ersten Zeile steht
    echo "$stderr" | tail --lines=+2 | diff - ./test/data/exp/help.exp
}

@test "4. Not enough Args" {

    run --separate-stderr "$DUT" 1
    assert_failure
    assert_output '' # Es darf keine Ausgabe auf stdout geben

    echo "$stderr" | head --lines=1 | grep --regexp '^Error:' # Pruefen, ob Error in der ersten Zeile steht
    echo "$stderr" | tail --lines=+2 | diff - ./test/data/exp/help.exp
}

@test "5. To many Args" {

    run --separate-stderr "$DUT" -h 1
    assert_failure
    assert_output '' # Es darf keine Ausgabe auf stdout geben

    echo "$stderr" | head --lines=1 | grep --regexp '^Error:' # Pruefen, ob Error in der ersten Zeile steht
    echo "$stderr" | tail --lines=+2 | diff - ./test/data/exp/help.exp
}

@test "6. Exponent muss >=0 sein" {

    run --separate-stderr "$DUT" 6 -1 EXP
    assert_failure
    assert_output '' # Es darf keine Ausgabe auf stdout geben

    echo "$stderr" | head --lines=1 | grep --regexp '^Error:' # Pruefen, ob Error in der ersten Zeile steht
    echo "$stderr" | tail --lines=+2 | diff - ./test/data/exp/help.exp
}

@test "7. Exponent mit 0" {

    run --separate-stderr "$DUT" 6 0 EXP

    assert_success
    assert_output '1'

    assert_equal "$stderr" '> EXP 6 0'
}

@test "8. Fehler: ungerade anzahl an args" {

    run --separate-stderr "$DUT" 1 2 ADD 3

    assert_failure
    assert_output ''

    echo "$stderr" | head --lines=1 | grep --regexp '^Error:' # Pruefen, ob Error in der ersten Zeile steht
    echo "$stderr" | tail --lines=+2 | diff - ./test/data/exp/help.exp
}

@test "9. Fehler: Leere args" {

    run --separate-stderr "$DUT"   ADD 

    assert_failure
    assert_output ''

    echo "$stderr" | head --lines=1 | grep --regexp '^Error:' # Pruefen, ob Error in der ersten Zeile steht
    echo "$stderr" | tail --lines=+2 | diff - ./test/data/exp/help.exp
}