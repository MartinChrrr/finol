      *> ============================================================
      *> PROGRAM: calcul-financier
      *> Financial calculator called by the Java backend via stdin/stdout.
      *> Compile: cobc -x -free -o calcul-financier calcul-financier.cob
      *> ============================================================

      *> Every COBOL program starts with 4 divisions, always in this order:
      *> IDENTIFICATION > ENVIRONMENT > DATA > PROCEDURE

      *> -- Gives the program a name (mandatory division) --
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALCUL-FINANCIER.

      *> -- Describes the environment (files, devices, etc.) --
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> SPECIAL-NAMES maps a device to a name we can use later
      *> Here: CONSOLE (keyboard/stdin) is aliased to STANDARD-INPUT
       SPECIAL-NAMES.
           CONSOLE IS STANDARD-INPUT.

      *> -- All variables are declared here, never inline --
       DATA DIVISION.
       WORKING-STORAGE SECTION.

      *> PIC X(n) = text variable, n characters wide
      *> PIC 9(n) = numeric, n digits
      *> PIC 9(n)V9(m) = numeric with V marking the decimal point
      *> 01 = level number (top-level standalone variable)

      *> --- Input (read as text, converted to numbers later) ---
       01 WS-CALC-TYPE          PIC X(10).
       01 WS-AMOUNT-STR         PIC X(20).
       01 WS-RATE-STR           PIC X(20).
       01 WS-DURATION-STR       PIC X(10).

      *> --- Numeric values (after conversion) ---
       01 WS-AMOUNT             PIC 9(10)V9(2).
       01 WS-RATE               PIC 9(1)V9(6).
       01 WS-DURATION           PIC 9(4).

      *> --- Intermediate calculation variables ---
       01 WS-MONTHLY-RATE       PIC 9(1)V9(10).
       01 WS-ONE-PLUS-RATE      PIC 9(2)V9(10).
       01 WS-POWER-RESULT       PIC 9(10)V9(10).
       01 WS-NUMERATOR          PIC 9(12)V9(6).
       01 WS-DENOMINATOR        PIC 9(12)V9(6).

      *> --- Output ---
       01 WS-RESULT             PIC 9(10)V9(2).
      *> PIC -(10)9.9(2) = edited numeric for display (adds "." and "-")
       01 WS-RESULT-DISPLAY     PIC -(10)9.9(2).
       01 WS-OUTPUT-LINE        PIC X(30).

      *> -- Executable code goes here --
       PROCEDURE DIVISION.

      *> PERFORM = call a paragraph (like a function call)
      *> STOP RUN = end the program
       MAIN-PROGRAM.
           PERFORM READ-INPUT
           PERFORM DISPATCH-CALCULATION
           PERFORM WRITE-OUTPUT
           STOP RUN.

      *> ACCEPT = read one line from stdin
      *> FUNCTION NUMVAL() = convert text "123.45" to number 123.45
       READ-INPUT.
           ACCEPT WS-CALC-TYPE    FROM STANDARD-INPUT
           ACCEPT WS-AMOUNT-STR   FROM STANDARD-INPUT
           ACCEPT WS-RATE-STR     FROM STANDARD-INPUT
           ACCEPT WS-DURATION-STR FROM STANDARD-INPUT

      *> COMPUTE = evaluate a math expression
           COMPUTE WS-AMOUNT   = FUNCTION NUMVAL(WS-AMOUNT-STR)
           COMPUTE WS-RATE     = FUNCTION NUMVAL(WS-RATE-STR)
           COMPUTE WS-DURATION = FUNCTION NUMVAL(WS-DURATION-STR)
           .

      *> EVALUATE = switch/case, WHEN OTHER = default
       DISPATCH-CALCULATION.
           EVALUATE FUNCTION TRIM(WS-CALC-TYPE)
               WHEN "PRET"
                   PERFORM CALCULATE-LOAN
               WHEN "COTIS"
                   PERFORM CALCULATE-PREMIUM
               WHEN "INTERET"
                   PERFORM CALCULATE-INTEREST
               WHEN "PENALITE"
                   PERFORM CALCULATE-PENALTY
               WHEN OTHER
                   PERFORM HANDLE-ERROR
           END-EVALUATE.

      *> Loan monthly payment: M = C * t * (1+t)^n / ((1+t)^n - 1)
      *> ** = exponentiation operator
      *> ROUNDED = round instead of truncate
       CALCULATE-LOAN.
           COMPUTE WS-MONTHLY-RATE  = WS-RATE / 12
           COMPUTE WS-ONE-PLUS-RATE = 1 + WS-MONTHLY-RATE
           COMPUTE WS-POWER-RESULT  =
               WS-ONE-PLUS-RATE ** WS-DURATION
           COMPUTE WS-NUMERATOR =
               WS-AMOUNT * WS-MONTHLY-RATE * WS-POWER-RESULT
           COMPUTE WS-DENOMINATOR =
               WS-POWER-RESULT - 1
           COMPUTE WS-RESULT ROUNDED =
               WS-NUMERATOR / WS-DENOMINATOR
           .

      *> Insurance premium: amount * rate / 12 * duration
       CALCULATE-PREMIUM.
           COMPUTE WS-RESULT ROUNDED =
               WS-AMOUNT * WS-RATE / 12 * WS-DURATION
           .

      *> Compound interest: amount * (1 + rate/12)^n - amount
       CALCULATE-INTEREST.
           COMPUTE WS-MONTHLY-RATE  = WS-RATE / 12
           COMPUTE WS-ONE-PLUS-RATE = 1 + WS-MONTHLY-RATE
           COMPUTE WS-POWER-RESULT  =
               WS-ONE-PLUS-RATE ** WS-DURATION
           COMPUTE WS-RESULT ROUNDED =
               WS-AMOUNT * WS-POWER-RESULT - WS-AMOUNT
           .

      *> Late penalty: amount * rate
       CALCULATE-PENALTY.
           COMPUTE WS-RESULT ROUNDED =
               WS-AMOUNT * WS-RATE
           .

      *> MOVE = copy value between variables
      *> STRING = concatenation, DELIMITED BY SIZE = use whole field
      *> DISPLAY = write to stdout
       WRITE-OUTPUT.
           MOVE WS-RESULT TO WS-RESULT-DISPLAY
           STRING
               "OK "
               DELIMITED BY SIZE
               FUNCTION TRIM(WS-RESULT-DISPLAY)
               DELIMITED BY SIZE
               INTO WS-OUTPUT-LINE
           END-STRING
           DISPLAY FUNCTION TRIM(WS-OUTPUT-LINE)
           .

       HANDLE-ERROR.
           DISPLAY "ERROR UNKNOWN-CALC-TYPE"
           STOP RUN.
