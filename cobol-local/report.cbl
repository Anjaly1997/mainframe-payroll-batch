      *****************************************************************
      * PROGRAM   : REPORT.CBL
      * PURPOSE   : Reads calculated payroll records and produces a
      *             formatted summary report: headcount, total gross,
      *             total tax, total net, and average net pay.
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPORT.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CALC-IN ASSIGN TO "employees-calculated.txt"
               ORGANIZATION IS LINE SEQUENTIAL.

           SELECT REPORT-OUT ASSIGN TO "payroll-summary-report.txt"
               ORGANIZATION IS LINE SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.
       FD  CALC-IN.
       01  CALC-IN-RECORD.
           05  IN-EMP-ID          PIC X(6).
           05  IN-EMP-NAME        PIC X(20).
           05  IN-HOURS           PIC 9(3)V99.
           05  IN-RATE            PIC 9(3)V99.
           05  IN-TAX-STATUS      PIC X(1).
           05  IN-GROSS-PAY       PIC 9(5)V99.
           05  IN-TAX-AMOUNT      PIC 9(5)V99.
           05  IN-NET-PAY         PIC 9(5)V99.

       FD  REPORT-OUT.
       01  REPORT-LINE            PIC X(60).

       WORKING-STORAGE SECTION.
       01  WS-EOF                 PIC X(1)     VALUE "N".
       01  WS-HEADCOUNT           PIC 9(5)     VALUE 0.
       01  WS-TOTAL-GROSS         PIC 9(7)V99  VALUE 0.
       01  WS-TOTAL-TAX           PIC 9(7)V99  VALUE 0.
       01  WS-TOTAL-NET           PIC 9(7)V99  VALUE 0.
       01  WS-AVG-NET             PIC 9(7)V99  VALUE 0.

       01  WS-EDIT-COUNT          PIC ZZZZ9.
       01  WS-EDIT-AMOUNT         PIC $$$,$$$,$$9.99.

       PROCEDURE DIVISION.
       MAIN-LOGIC.
           OPEN INPUT  CALC-IN
           OPEN OUTPUT REPORT-OUT

           PERFORM UNTIL WS-EOF = "Y"
               READ CALC-IN
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       PERFORM ACCUMULATE-TOTALS
               END-READ
           END-PERFORM

           PERFORM WRITE-REPORT

           CLOSE CALC-IN
           CLOSE REPORT-OUT

           DISPLAY "REPORT GENERATED. EMPLOYEES PROCESSED: "
               WS-HEADCOUNT

           MOVE 0 TO RETURN-CODE
           STOP RUN.

       ACCUMULATE-TOTALS.
           ADD 1               TO WS-HEADCOUNT
           ADD IN-GROSS-PAY    TO WS-TOTAL-GROSS
           ADD IN-TAX-AMOUNT   TO WS-TOTAL-TAX
           ADD IN-NET-PAY      TO WS-TOTAL-NET.

       WRITE-REPORT.
           IF WS-HEADCOUNT > 0
               COMPUTE WS-AVG-NET ROUNDED =
                   WS-TOTAL-NET / WS-HEADCOUNT
           END-IF

           MOVE "========================================"
               TO REPORT-LINE
           WRITE REPORT-LINE

           MOVE "        PAYROLL SUMMARY REPORT"
               TO REPORT-LINE
           WRITE REPORT-LINE

           MOVE "========================================"
               TO REPORT-LINE
           WRITE REPORT-LINE

           MOVE WS-HEADCOUNT TO WS-EDIT-COUNT
           STRING "EMPLOYEES PROCESSED : " DELIMITED BY SIZE
                  WS-EDIT-COUNT           DELIMITED BY SIZE
                  INTO REPORT-LINE
           WRITE REPORT-LINE

           MOVE WS-TOTAL-GROSS TO WS-EDIT-AMOUNT
           STRING "TOTAL GROSS PAYROLL : " DELIMITED BY SIZE
                  WS-EDIT-AMOUNT          DELIMITED BY SIZE
                  INTO REPORT-LINE
           WRITE REPORT-LINE

           MOVE WS-TOTAL-TAX TO WS-EDIT-AMOUNT
           STRING "TOTAL TAX WITHHELD  : " DELIMITED BY SIZE
                  WS-EDIT-AMOUNT          DELIMITED BY SIZE
                  INTO REPORT-LINE
           WRITE REPORT-LINE

           MOVE WS-TOTAL-NET TO WS-EDIT-AMOUNT
           STRING "TOTAL NET PAYROLL   : " DELIMITED BY SIZE
                  WS-EDIT-AMOUNT          DELIMITED BY SIZE
                  INTO REPORT-LINE
           WRITE REPORT-LINE

           MOVE WS-AVG-NET TO WS-EDIT-AMOUNT
           STRING "AVERAGE NET PAY     : " DELIMITED BY SIZE
                  WS-EDIT-AMOUNT          DELIMITED BY SIZE
                  INTO REPORT-LINE
           WRITE REPORT-LINE

           MOVE "========================================"
               TO REPORT-LINE
           WRITE REPORT-LINE.
