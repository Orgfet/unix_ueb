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

@test "01. Hilfeaufruf, Beispieltest" {
    runMake help

    echo "$output" | diff --binary - test/data/exp/help.exp
    assert_equal "$stderr" ""
    assert_success
}

@test "02. ppm aus jpg, Beispieltest" {
    rm -f fh-wedel.ppm
    runMake fh-wedel.ppm

    diff -q --binary fh-wedel.ppm test/data/exp/fh-wedel.ppm.exp
    assert_success
    
    rm -f fh-wedel.ppm
}

@test "03. make png, Beispieltest" {
    rm -f fh-wedel.ppm fh-wedel.scaled fh-wedel.png
    rm -f tga.ppm tga.scaled tga.png
    
    runMake png

    diff -q --binary fh-wedel.png test/data/exp/fh-wedel.png.exp
    diff -q --binary tga.png test/data/exp/tga.png.exp
    assert_success
    
    rm -f fh-wedel.ppm fh-wedel.scaled fh-wedel.png
    rm -f tga.ppm tga.scaled tga.png
}

@test "04. png aus jpg, skaliert (Querformat, SIZE=200), Beispieltest" {
    rm -f fh-wedel.ppm fh-wedel.scaled fh-wedel.png
    
    runMake fh-wedel.png SIZE=200

    diff -q --binary fh-wedel.ppm test/data/exp/fh-wedel.ppm.exp
    diff -q --binary fh-wedel.scaled test/data/exp/fh-wedel.scaled_200.exp
    diff -q --binary fh-wedel.png test/data/exp/fh-wedel.png_200.exp
    assert_success
    
    rm -f fh-wedel.ppm fh-wedel.scaled fh-wedel.png
}
