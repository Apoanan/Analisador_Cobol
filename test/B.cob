       IDENTIFICATION DIVISION.
       PROGRAM-ID. B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-NUM            PIC S9(9) VALUE 0.
       PROCEDURE DIVISION.
           MOVE 5 A-NUM.        *> ERRO: faltou 'TO' (correto seria 'MOVE 5 TO A-NUM.')
           IF A-NUM = 5
               COMPUTE A-NUM = A-NUM + 1
           END-IF.
           STOP RUN.
