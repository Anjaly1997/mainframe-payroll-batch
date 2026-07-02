      *****************************************************************
      * PROGRAM   : VALIDATE.CBL
      * PURPOSE   : Reads raw employee records, validates them,
      *             and splits them into GOOD and BAD output files.
      *             Sets RETURN-CODE so the calling JCL step can
      *             decide whether to continue the batch job.
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALIDATE.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EMP-IN ASSIGN TO "employees.txt"
               ORGANIZATION IS LINE SEQUENTIAL.

           SELECT EMP-GOOD ASSIGN TO "employees-good.txt"
               ORGANIZATION IS LINE SEQUENTIAL.

           SELECT EMP-BAD ASSIGN TO "employees-bad.txt"
               ORGANIZATION IS LINE SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.
       FD  EMP-IN.
       01  EMP-IN-RECORD.
           05  IN-EMP-ID          PIC X(6).
           05  IN-EMP-NAME        PIC X(20).
           05  IN-EMP-HOURS       PIC 9(3)V99.
           05  IN-EMP-RATE        PIC 9(3)V99.
           05  IN-TAX-STATUS      PIC X(1).

       FD  EMP-GOOD.
       01  GOOD-RECORD            PIC X(37).

       FD  EMP-BAD.
       01  BAD-RECORD             PIC X(75).

       WORKING-STORAGE SECTION.
       01  WS-EOF                 PIC X(1)   VALUE "N".
       01  WS-TOTAL-COUNT         PIC 9(5)   VALUE 0.
       01  WS-GOOD-COUNT          PIC 9(5)   VALUE 0.
       01  WS-BAD-COUNT           PIC 9(5)   VALUE 0.
       01  WS-BAD-REASON          PIC X(30).
       01  WS-BAD-PERCENT         PIC 9(3)V99.

       PROCEDURE DIVISION.
       MAIN-LOGIC.
           OPEN INPUT  EMP-IN
           OPEN OUTPUT EMP-GOOD
           OPEN OUTPUT EMP-BAD

           PERFORM UNTIL WS-EOF = "Y"
               READ EMP-IN
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-TOTAL-COUNT
                       PERFORM VALIDATE-RECORD
               END-READ
           END-PERFORM

           CLOSE EMP-IN
           CLOSE EMP-GOOD
           CLOSE EMP-BAD

           PERFORM CHECK-ERROR-THRESHOLD

           DISPLAY "TOTAL RECORDS READ : " WS-TOTAL-COUNT
           DISPLAY "GOOD RECORDS        : " WS-GOOD-COUNT
           DISPLAY "BAD RECORDS         : " WS-BAD-COUNT
           DISPLAY "RETURN CODE         : " RETURN-CODE

           STOP RUN.

       VALIDATE-RECORD.
           MOVE SPACES TO WS-BAD-REASON

           EVALUATE TRUE
               WHEN IN-EMP-ID = SPACES
                   MOVE "MISSING EMP ID" TO WS-BAD-REASON
               WHEN IN-EMP-HOURS NOT NUMERIC
                   MOVE "INVALID HOURS" TO WS-BAD-REASON
               WHEN IN-EMP-HOURS = ZERO
                   MOVE "ZERO HOURS" TO WS-BAD-REASON
               WHEN IN-EMP-RATE NOT NUMERIC
                   MOVE "INVALID RATE" TO WS-BAD-REASON
               WHEN IN-EMP-RATE = ZERO
                   MOVE "ZERO RATE" TO WS-BAD-REASON
               WHEN IN-TAX-STATUS NOT = "S" AND
                    IN-TAX-STATUS NOT = "M"
                   MOVE "INVALID TAX STATUS" TO WS-BAD-REASON
               WHEN OTHER
                   CONTINUE
           END-EVALUATE

           IF WS-BAD-REASON = SPACES
               MOVE EMP-IN-RECORD TO GOOD-RECORD
               WRITE GOOD-RECORD
               ADD 1 TO WS-GOOD-COUNT
           ELSE
               STRING EMP-IN-RECORD DELIMITED BY SIZE
                      " - "        DELIMITED BY SIZE
                      WS-BAD-REASON DELIMITED BY SIZE
                      INTO BAD-RECORD
               WRITE BAD-RECORD
               ADD 1 TO WS-BAD-COUNT
           END-IF.

       CHECK-ERROR-THRESHOLD.
           IF WS-TOTAL-COUNT > 0
               COMPUTE WS-BAD-PERCENT =
                   (WS-BAD-COUNT / WS-TOTAL-COUNT) * 100
               IF WS-BAD-PERCENT > 25
                   DISPLAY "ERROR: BAD RECORD RATE EXCEEDS THRESHOLD"
                   MOVE 16 TO RETURN-CODE
               ELSE
                   MOVE 0 TO RETURN-CODE
               END-IF
           END-IF.
