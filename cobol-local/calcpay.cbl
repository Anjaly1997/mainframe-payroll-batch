      *****************************************************************
      * PROGRAM   : CALCPAY.CBL
      * PURPOSE   : Reads validated employee records and calculates
      *             gross pay (with overtime), tax withholding, and
      *             net pay for each employee.
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALCPAY.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EMP-GOOD-IN ASSIGN TO "employees-good.txt"
               ORGANIZATION IS LINE SEQUENTIAL.

           SELECT CALC-OUT ASSIGN TO "employees-calculated.txt"
               ORGANIZATION IS LINE SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.
       FD  EMP-GOOD-IN.
       01  EMP-GOOD-RECORD.
           05  IN-EMP-ID          PIC X(6).
           05  IN-EMP-NAME        PIC X(20).
           05  IN-EMP-HOURS       PIC 9(3)V99.
           05  IN-EMP-RATE        PIC 9(3)V99.
           05  IN-TAX-STATUS      PIC X(1).

       FD  CALC-OUT.
       01  CALC-OUT-RECORD.
           05  OUT-EMP-ID         PIC X(6).
           05  OUT-EMP-NAME       PIC X(20).
           05  OUT-HOURS          PIC 9(3)V99.
           05  OUT-RATE           PIC 9(3)V99.
           05  OUT-TAX-STATUS     PIC X(1).
           05  OUT-GROSS-PAY      PIC 9(5)V99.
           05  OUT-TAX-AMOUNT     PIC 9(5)V99.
           05  OUT-NET-PAY        PIC 9(5)V99.

       WORKING-STORAGE SECTION.
       01  WS-EOF                 PIC X(1)   VALUE "N".
       01  WS-RECORD-COUNT        PIC 9(5)   VALUE 0.
       01  WS-REGULAR-HOURS       PIC 9(3)V99.
       01  WS-OT-HOURS            PIC 9(3)V99.
       01  WS-TAX-RATE            PIC V99.

       PROCEDURE DIVISION.
       MAIN-LOGIC.
           OPEN INPUT  EMP-GOOD-IN
           OPEN OUTPUT CALC-OUT

           PERFORM UNTIL WS-EOF = "Y"
               READ EMP-GOOD-IN
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-RECORD-COUNT
                       PERFORM CALC-RECORD
               END-READ
           END-PERFORM

           CLOSE EMP-GOOD-IN
           CLOSE CALC-OUT

           DISPLAY "RECORDS CALCULATED : " WS-RECORD-COUNT

           IF WS-RECORD-COUNT = 0
               DISPLAY "WARNING: NO RECORDS TO CALCULATE"
               MOVE 4 TO RETURN-CODE
           ELSE
               MOVE 0 TO RETURN-CODE
           END-IF

           STOP RUN.

       CALC-RECORD.
           MOVE IN-EMP-ID       TO OUT-EMP-ID
           MOVE IN-EMP-NAME     TO OUT-EMP-NAME
           MOVE IN-EMP-HOURS    TO OUT-HOURS
           MOVE IN-EMP-RATE     TO OUT-RATE
           MOVE IN-TAX-STATUS   TO OUT-TAX-STATUS

           IF IN-EMP-HOURS > 40
               MOVE 40 TO WS-REGULAR-HOURS
               COMPUTE WS-OT-HOURS = IN-EMP-HOURS - 40
           ELSE
               MOVE IN-EMP-HOURS TO WS-REGULAR-HOURS
               MOVE 0 TO WS-OT-HOURS
           END-IF

      * Overtime hours are paid at 1.5x the normal rate
           COMPUTE OUT-GROSS-PAY ROUNDED =
               (WS-REGULAR-HOURS * IN-EMP-RATE) +
               (WS-OT-HOURS * IN-EMP-RATE * 1.5)

      * Simplified tax rule: Single = 20%, Married = 15%
           EVALUATE IN-TAX-STATUS
               WHEN "S"
                   MOVE 0.20 TO WS-TAX-RATE
               WHEN "M"
                   MOVE 0.15 TO WS-TAX-RATE
               WHEN OTHER
                   MOVE 0.20 TO WS-TAX-RATE
           END-EVALUATE

           COMPUTE OUT-TAX-AMOUNT ROUNDED =
               OUT-GROSS-PAY * WS-TAX-RATE

           COMPUTE OUT-NET-PAY ROUNDED =
               OUT-GROSS-PAY - OUT-TAX-AMOUNT

           WRITE CALC-OUT-RECORD.
