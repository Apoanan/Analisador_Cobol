      IDENTIFICATION DIVISION.
       PROGRAM-ID. A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-NUM            PIC S9(9) VALUE 2.
       01  B-NUM            PIC S9(9) VALUE 3.
       01  C-NUM            PIC S9(9).
       PROCEDURE DIVISION.
           COMPUTE C-NUM = A-NUM + B-NUM.
           IF C-NUM > 4
               COMPUTE C-NUM = C-NUM - 1
           END-IF.
           STOP RUN.