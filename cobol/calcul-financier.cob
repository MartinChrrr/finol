      *> ============================================================
      *> PROGRAM: calcul-financier
      *> PURPOSE: Financial calculator for loans, insurance premiums,
      *>          compound interest, and late payment penalties.
      *>
      *> HOW IT WORKS:
      *>   - Reads 4 values from standard input (one per line)
      *>   - Performs the requested calculation
      *>   - Writes the result to standard output
      *>
      *> PROTOCOL:
      *>   Input  (stdin):  PRET | COTIS | INTERET | PENALITE
      *>                     100000.00   (amount)
      *>                     0.0350      (annual rate as decimal)
      *>                     240         (duration in months)
      *>   Output (stdout):  OK 497.42
      *>                 or: ERROR UNKNOWN-CALC-TYPE
      *>
      *> COMPILE WITH:
      *>   cobc -x -free -o calcul-financier calcul-financier.cob
      *>
      *> The "-free" flag enables free-format source code, which means
      *> we don't have to worry about the traditional COBOL column
      *> rules (columns 1-6 for sequence numbers, column 7 for
      *> indicators, columns 8-72 for code). Free format lets us
      *> write code starting at any column, just like modern languages.
      *> ============================================================

      *> ============================================================
      *> IDENTIFICATION DIVISION
      *> ------------------------------------------------------------
      *> This is the first and only mandatory division in a COBOL
      *> program. It gives the program a name and optional metadata
      *> like the author and date. Think of it as the "header" of
      *> your program.
      *> ============================================================
       IDENTIFICATION DIVISION.

      *> PROGRAM-ID is the only required paragraph in this division.
      *> It defines the name that identifies this program.
       PROGRAM-ID. CALCUL-FINANCIER.

      *> ============================================================
      *> ENVIRONMENT DIVISION
      *> ------------------------------------------------------------
      *> This division describes the computing environment: what
      *> hardware and files the program uses. For our simple program
      *> that only uses stdin/stdout (via ACCEPT and DISPLAY), we
      *> don't need any special configuration here. We include it
      *> for completeness — in real mainframe COBOL, this is where
      *> you'd define file assignments (e.g., linking a logical file
      *> name to a physical dataset on disk or tape).
      *> ============================================================
       ENVIRONMENT DIVISION.

      *> ------------------------------------------------------------
      *> CONFIGURATION SECTION / SPECIAL-NAMES
      *> ------------------------------------------------------------
      *> SPECIAL-NAMES lets us map system devices to names we can
      *> use in ACCEPT and DISPLAY statements.
      *> Here we map the console (keyboard input) to the name
      *> STANDARD-INPUT so we can read from stdin explicitly.
      *> Without this, "ACCEPT ... FROM STANDARD-INPUT" would fail
      *> because COBOL doesn't know what STANDARD-INPUT refers to.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CONSOLE IS STANDARD-INPUT.

      *> ============================================================
      *> DATA DIVISION
      *> ------------------------------------------------------------
      *> This is where ALL variables are declared. COBOL does not
      *> allow you to declare variables inline in the procedure code
      *> (unlike Java or Python). Everything must be declared here
      *> upfront, in the WORKING-STORAGE SECTION.
      *>
      *> Variables in COBOL are defined with "level numbers" and
      *> "PIC" (PICTURE) clauses:
      *>   - Level 01: top-level variable (standalone or group)
      *>   - Level 05, 10, etc.: sub-items within a group
      *>   - PIC X(n): alphanumeric (text), n characters wide
      *>   - PIC 9(n): numeric, n digits
      *>   - PIC 9(n)V9(m): numeric with decimal point
      *>     V marks the implied decimal position
      *>     e.g., PIC 9(5)V9(2) holds up to 99999.99
      *>   - PIC -(n)9.9(m): edited numeric for display
      *>     - (minus) means leading negative sign if needed
      *>     . is the actual decimal point in the output
      *> ============================================================
       DATA DIVISION.
       WORKING-STORAGE SECTION.

      *> --------------------------------------------------------
      *> INPUT VARIABLES (received from stdin as text strings)
      *> --------------------------------------------------------
      *> We first ACCEPT the data as strings (PIC X), then convert
      *> them to numeric values using FUNCTION NUMVAL.
      *> NUMVAL is a built-in COBOL function that parses a string
      *> like "100000.00" into its numeric equivalent.

      *> The calculation type: PRET, COTIS, INTERET, or PENALITE
       01 WS-CALC-TYPE          PIC X(10).

      *> Raw string inputs — we read text from stdin first
       01 WS-AMOUNT-STR         PIC X(20).
       01 WS-RATE-STR           PIC X(20).
       01 WS-DURATION-STR       PIC X(10).

      *> --------------------------------------------------------
      *> NUMERIC VARIABLES (converted from the string inputs)
      *> --------------------------------------------------------
      *> These hold the actual numbers we compute with.
      *> The "V" in PIC clauses marks the implied decimal point.
      *> COBOL uses fixed-point arithmetic, not floating-point,
      *> which is actually ideal for financial calculations because
      *> it avoids the rounding errors you get with float/double.

      *> The principal amount (up to 9,999,999,999.99)
       01 WS-AMOUNT             PIC 9(10)V9(2).

      *> Annual interest rate as a decimal (e.g., 0.035 for 3.5%)
       01 WS-RATE               PIC 9(1)V9(6).

      *> Duration in months (up to 9999 months)
       01 WS-DURATION           PIC 9(4).

      *> --------------------------------------------------------
      *> INTERMEDIATE CALCULATION VARIABLES
      *> --------------------------------------------------------
      *> These are "scratch" variables used during formulas.
      *> We use large decimal precision (V9(10)) to avoid
      *> losing accuracy in intermediate steps.

      *> Monthly rate = annual rate / 12
       01 WS-MONTHLY-RATE       PIC 9(1)V9(10).

      *> 1 + monthly rate (used in exponentiation)
       01 WS-ONE-PLUS-RATE      PIC 9(2)V9(10).

      *> Result of (1 + monthly rate) raised to a power
       01 WS-POWER-RESULT       PIC 9(10)V9(10).

      *> Numerator and denominator for the loan formula
       01 WS-NUMERATOR          PIC 9(12)V9(6).
       01 WS-DENOMINATOR        PIC 9(12)V9(6).

      *> --------------------------------------------------------
      *> OUTPUT VARIABLES
      *> --------------------------------------------------------

      *> The final calculated result (2 decimal places for currency)
       01 WS-RESULT             PIC 9(10)V9(2).

      *> Formatted result for display output.
      *> The "-" at the start means: show a minus sign only if the
      *> number is negative; otherwise show a space.
      *> The "9" digits and "." decimal point produce a human-
      *> readable number like "    497.42".
       01 WS-RESULT-DISPLAY     PIC -(10)9.9(2).

      *> The final output line we send to stdout
       01 WS-OUTPUT-LINE        PIC X(30).

      *> ============================================================
      *> PROCEDURE DIVISION
      *> ------------------------------------------------------------
      *> This is where the actual executable code lives. COBOL code
      *> is organized into "paragraphs" (named blocks of code) and
      *> optionally "sections" (groups of paragraphs).
      *>
      *> Key statements we use:
      *>   ACCEPT  — reads a line from stdin
      *>   DISPLAY — writes a line to stdout
      *>   PERFORM — calls a paragraph (like a function call)
      *>   EVALUATE — like a switch/case statement
      *>   COMPUTE — evaluates a math expression
      *>   STOP RUN — ends the program
      *>
      *> COBOL reads top-to-bottom by default. Unlike Java or C,
      *> there is no "main()" function. Execution starts at the
      *> first statement in the PROCEDURE DIVISION.
      *> ============================================================
       PROCEDURE DIVISION.

      *> --------------------------------------------------------
      *> MAIN-PROGRAM paragraph
      *> --------------------------------------------------------
      *> This is our entry point. It orchestrates the whole flow:
      *> 1. Read inputs from stdin
      *> 2. Dispatch to the correct calculation
      *> 3. Output the result
      *>
      *> "PERFORM" is how COBOL calls a paragraph. When the
      *> paragraph finishes, control returns to the next line
      *> after the PERFORM — just like calling a function.
      *> --------------------------------------------------------
       MAIN-PROGRAM.
           PERFORM READ-INPUT
           PERFORM DISPATCH-CALCULATION
           PERFORM WRITE-OUTPUT
           STOP RUN.

      *> --------------------------------------------------------
      *> READ-INPUT paragraph
      *> --------------------------------------------------------
      *> Reads 4 lines from standard input using ACCEPT.
      *> Each ACCEPT reads one complete line from stdin.
      *>
      *> After reading the text strings, we convert them to
      *> numeric values using FUNCTION NUMVAL. This is necessary
      *> because ACCEPT always reads text (PIC X), and we need
      *> numbers (PIC 9) to do math.
      *>
      *> FUNCTION NUMVAL("123.45") returns the numeric value 123.45.
      *> It handles leading/trailing spaces, signs, and decimals.
      *> --------------------------------------------------------
       READ-INPUT.
      *>   Read the calculation type (e.g., "PRET")
           ACCEPT WS-CALC-TYPE FROM STANDARD-INPUT

      *>   Read the amount as a string (e.g., "100000.00")
           ACCEPT WS-AMOUNT-STR FROM STANDARD-INPUT

      *>   Read the annual rate as a string (e.g., "0.0350")
           ACCEPT WS-RATE-STR FROM STANDARD-INPUT

      *>   Read the duration as a string (e.g., "240")
           ACCEPT WS-DURATION-STR FROM STANDARD-INPUT

      *>   Convert strings to numeric values.
      *>   COMPUTE is COBOL's way of doing math with expressions.
      *>   It's more readable than the older ADD/SUBTRACT/MULTIPLY
      *>   /DIVIDE verbs, and supports complex formulas.
           COMPUTE WS-AMOUNT =
               FUNCTION NUMVAL(WS-AMOUNT-STR)
           COMPUTE WS-RATE =
               FUNCTION NUMVAL(WS-RATE-STR)
           COMPUTE WS-DURATION =
               FUNCTION NUMVAL(WS-DURATION-STR)
           .

      *> --------------------------------------------------------
      *> DISPATCH-CALCULATION paragraph
      *> --------------------------------------------------------
      *> Routes to the correct calculation based on the type.
      *>
      *> EVALUATE is COBOL's equivalent of switch/case.
      *> It's more powerful than most switch statements because
      *> it can evaluate conditions, ranges, and multiple subjects
      *> simultaneously. Here we use the simplest form: matching
      *> a variable against literal values.
      *>
      *> FUNCTION TRIM removes leading/trailing spaces from the
      *> input string, so "PRET    " becomes "PRET".
      *> --------------------------------------------------------
       DISPATCH-CALCULATION.
           EVALUATE FUNCTION TRIM(WS-CALC-TYPE)
      *>       WHEN matches the value — like "case" in Java
               WHEN "PRET"
                   PERFORM CALCULATE-LOAN
               WHEN "COTIS"
                   PERFORM CALCULATE-PREMIUM
               WHEN "INTERET"
                   PERFORM CALCULATE-INTEREST
               WHEN "PENALITE"
                   PERFORM CALCULATE-PENALTY
      *>       WHEN OTHER is the default case — no match found
               WHEN OTHER
                   PERFORM HANDLE-ERROR
           END-EVALUATE.

      *> --------------------------------------------------------
      *> CALCULATE-LOAN paragraph
      *> --------------------------------------------------------
      *> Computes the monthly payment for a fixed-rate loan.
      *>
      *> Formula: M = C * (t / (1 - (1 + t) ^ -n))
      *>   where:
      *>     C = loan amount (capital)
      *>     t = monthly interest rate (annual rate / 12)
      *>     n = number of monthly payments (duration in months)
      *>
      *> This is the standard amortization formula used by banks.
      *>
      *> The "**" operator is COBOL's exponentiation operator.
      *> COBOL supports it natively — (1 + t) ** n raises
      *> (1 + t) to the power of n, just like Math.pow() in Java.
      *> Since our exponent (duration) is always a positive integer,
      *> this works perfectly with COBOL's fixed-point arithmetic.
      *>
      *> ROUNDED tells COBOL to round the result instead of
      *> truncating. This is critical for financial calculations
      *> where you want proper banker's rounding.
      *> --------------------------------------------------------
       CALCULATE-LOAN.
      *>   Step 1: Compute the monthly interest rate
           COMPUTE WS-MONTHLY-RATE = WS-RATE / 12

      *>   Step 2: Compute (1 + monthly rate)
           COMPUTE WS-ONE-PLUS-RATE = 1 + WS-MONTHLY-RATE

      *>   Step 3: Compute (1 + monthly rate) ^ duration
      *>   This gives us the growth factor over the loan period
           COMPUTE WS-POWER-RESULT =
               WS-ONE-PLUS-RATE ** WS-DURATION

      *>   Step 4: Compute the numerator: C * t * (1+t)^n
           COMPUTE WS-NUMERATOR =
               WS-AMOUNT * WS-MONTHLY-RATE * WS-POWER-RESULT

      *>   Step 5: Compute the denominator: (1+t)^n - 1
           COMPUTE WS-DENOMINATOR =
               WS-POWER-RESULT - 1

      *>   Step 6: Final result = numerator / denominator
      *>   ROUNDED ensures we get proper rounding to 2 decimals
           COMPUTE WS-RESULT ROUNDED =
               WS-NUMERATOR / WS-DENOMINATOR
           .

      *> --------------------------------------------------------
      *> CALCULATE-PREMIUM paragraph
      *> --------------------------------------------------------
      *> Computes the total insurance premium over the duration.
      *>
      *> Formula: premium = amount * rate / 12 * duration
      *>
      *> This is a simple linear calculation: the monthly premium
      *> is (amount * annual_rate / 12), and we multiply by the
      *> number of months to get the total premium.
      *> --------------------------------------------------------
       CALCULATE-PREMIUM.
           COMPUTE WS-RESULT ROUNDED =
               WS-AMOUNT * WS-RATE / 12 * WS-DURATION
           .

      *> --------------------------------------------------------
      *> CALCULATE-INTEREST paragraph
      *> --------------------------------------------------------
      *> Computes compound interest earned over a period.
      *>
      *> Formula: interest = amount * (1 + rate/12) ^ duration
      *>                     - amount
      *>
      *> Compound interest means that each month's interest is
      *> calculated on the principal PLUS all previously earned
      *> interest. This is the standard formula used for savings
      *> accounts and investment returns.
      *> --------------------------------------------------------
       CALCULATE-INTEREST.
      *>   Step 1: Monthly rate
           COMPUTE WS-MONTHLY-RATE = WS-RATE / 12

      *>   Step 2: Growth factor = (1 + monthly rate) ^ duration
           COMPUTE WS-ONE-PLUS-RATE = 1 + WS-MONTHLY-RATE
           COMPUTE WS-POWER-RESULT =
               WS-ONE-PLUS-RATE ** WS-DURATION

      *>   Step 3: Interest = final amount - initial amount
      *>   We subtract the original amount because we only want
      *>   the interest earned, not the total balance.
           COMPUTE WS-RESULT ROUNDED =
               WS-AMOUNT * WS-POWER-RESULT - WS-AMOUNT
           .

      *> --------------------------------------------------------
      *> CALCULATE-PENALTY paragraph
      *> --------------------------------------------------------
      *> Computes a late payment penalty.
      *>
      *> Formula: penalty = amount * rate
      *>
      *> This is the simplest calculation — a flat percentage of
      *> the overdue amount. Duration is not used here.
      *> --------------------------------------------------------
       CALCULATE-PENALTY.
           COMPUTE WS-RESULT ROUNDED =
               WS-AMOUNT * WS-RATE
           .

      *> --------------------------------------------------------
      *> WRITE-OUTPUT paragraph
      *> --------------------------------------------------------
      *> Formats the result and writes it to standard output.
      *>
      *> MOVE copies a value from one variable to another.
      *> When we MOVE a numeric value (PIC 9) into an edited
      *> numeric field (PIC -(10)9.9(2)), COBOL automatically
      *> formats it with the decimal point and leading spaces.
      *>
      *> STRING is COBOL's concatenation statement. It joins
      *> multiple values together into one output variable.
      *> DELIMITED BY SIZE means "use the entire field".
      *> DELIMITED BY SPACES means "stop at the first space"
      *> (useful for trimming).
      *>
      *> DISPLAY writes a line to standard output (stdout).
      *> By default it adds a newline at the end.
      *> --------------------------------------------------------
       WRITE-OUTPUT.
      *>   Format the numeric result into a display string
      *>   e.g., WS-RESULT = 497.42 becomes "       497.42"
           MOVE WS-RESULT TO WS-RESULT-DISPLAY

      *>   Build the output line: "OK " + trimmed result
      *>   FUNCTION TRIM removes leading/trailing spaces so
      *>   "       497.42" becomes "497.42"
           STRING
               "OK "
               DELIMITED BY SIZE
               FUNCTION TRIM(WS-RESULT-DISPLAY)
               DELIMITED BY SIZE
               INTO WS-OUTPUT-LINE
           END-STRING

      *>   Send the result to stdout for the Java process to read
           DISPLAY FUNCTION TRIM(WS-OUTPUT-LINE)
           .

      *> --------------------------------------------------------
      *> HANDLE-ERROR paragraph
      *> --------------------------------------------------------
      *> Called when the calculation type is not recognized.
      *> Outputs an error message and exits the program.
      *>
      *> STOP RUN immediately terminates the COBOL program.
      *> The Java ProcessBuilder will see this output and can
      *> parse it to detect the error condition.
      *> --------------------------------------------------------
       HANDLE-ERROR.
           DISPLAY "ERROR UNKNOWN-CALC-TYPE"
           STOP RUN.
