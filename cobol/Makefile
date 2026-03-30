# ============================================================
# Makefile for the COBOL Financial Calculator
# ============================================================
# Prerequisites: GnuCOBOL must be installed
#   Fedora/RHEL: sudo dnf install gnucobol
#   Ubuntu/Debian: sudo apt install gnucobol
#   macOS: brew install gnucobol
# ============================================================

COBC    = cobc
SRC     = calcul-financier.cob
BIN     = calcul-financier
# -x    : compile to standalone executable (not a shared module)
# -free : free-format source (no column restrictions)
# -o    : output binary name
CFLAGS  = -x -free -o

# Default target: compile the COBOL program
all: $(BIN)

$(BIN): $(SRC)
	$(COBC) $(CFLAGS) $(BIN) $(SRC)

# Run the test script
test: $(BIN)
	bash test.sh

# Remove compiled binary
clean:
	rm -f $(BIN)

.PHONY: all test clean
