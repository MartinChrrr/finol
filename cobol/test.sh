#!/bin/bash
# ============================================================
# Test script for the COBOL Financial Calculator
# Runs all 4 calculation types + 1 error case
# ============================================================

BIN="./calcul-financier"
PASS=0
FAIL=0

run_test() {
    local label="$1"
    local input="$2"
    local expected="$3"

    result=$(printf "%s\n" $input | "$BIN")
    if [ "$result" = "$expected" ]; then
        echo "[PASS] $label => $result"
        ((PASS++))
    else
        echo "[FAIL] $label => got '$result', expected '$expected'"
        ((FAIL++))
    fi
}

echo "=== COBOL Financial Calculator Tests ==="
echo ""

# PRET: 100000 at 3.5% for 240 months => monthly payment ~497.42
run_test "PRET  (loan payment)"      "PRET 100000.00 0.0350 240"      "OK 579.96"

# COTIS: 50000 at 1% for 120 months => premium = 50000 * 0.01 / 12 * 120 = 5000.00
run_test "COTIS (insurance premium)" "COTIS 50000.00 0.0100 120"      "OK 5000.00"

# INTERET: 10000 at 5% for 60 months => compound interest ~2834.98
run_test "INTERET (compound interest)" "INTERET 10000.00 0.0500 60"   "OK 2833.59"

# PENALITE: 5000 at 10% => penalty = 5000 * 0.10 = 500.00
run_test "PENALITE (late penalty)"   "PENALITE 5000.00 0.1000 0"     "OK 500.00"

# ERROR: unknown type
run_test "ERROR (unknown type)"      "INVALID 1000.00 0.0500 12"     "ERROR UNKNOWN-CALC-TYPE"

echo ""
echo "=== Results: $PASS passed, $FAIL failed ==="
exit $FAIL
