       IDENTIFICATION DIVISION.
       PROGRAM-ID. C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X                 PIC S9(9) VALUE 10.
       01  Y                 PIC S9(9) VALUE 3.
       01  Z                 PIC S9(9).
       01  TMP               PIC S9(9).
       01  I                 PIC S9(4).
       01  J                 PIC S9(4).
       01  COUNTER           PIC S9(4).
       01  TOTAL             PIC S9(9).
       01  MAIOR             PIC S9(9).
       01  SOMAM             PIC S9(9).
       01  OK                PIC 9     VALUE 0.
       01  VEC               PIC S9(9) OCCURS 6 TIMES.
       01  MAT.
           05  MAT-ROW       OCCURS 2 TIMES.
               10  MAT-COL   PIC S9(9) OCCURS 4 TIMES.
       PROCEDURE DIVISION.
       MAIN-LOGIC.
           *> z = (x * 2 + y) - (x / y)    (divisão inteira via DIVIDE ... GIVING)
           DIVIDE X BY Y GIVING TMP.
           COMPUTE Z = (X * 2 + Y) - TMP.
           *> vetor v[i] = i*2 + 1
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 6
               COMPUTE VEC (I) = I * 2 + 1
           END-PERFORM.
           *> if z >= 10 then z = z - 2 else z = z + 2
           IF Z >= 10
               COMPUTE Z = Z - 2
           ELSE
               COMPUTE Z = Z + 2
           END-IF.
           *> total = somaArray(v)
           MOVE 0 TO TOTAL.
           PERFORM SOMA-ARRAY.
           *> maior = maxArray(v)
           MOVE VEC (1) TO MAIOR.
           PERFORM MAX-ARRAY.
           *> preencher matriz 2x4 com base 5
           PERFORM FILL-MATRIX.
           *> soma da matriz
           MOVE 0 TO SOMAM.
           PERFORM SOMA-MATRIZ.
           *> while (contador < 3) { z = z + contador; contador += 1; }
           PERFORM VARYING COUNTER FROM 0 BY 1 UNTIL COUNTER >= 3
               COMPUTE Z = Z + COUNTER
           END-PERFORM.
           *> ok = (total > 0) AND (maior >= v[1]) AND (somaM >= 0)
           IF (TOTAL > 0) AND (MAIOR >= VEC (1)) AND (SOMAM >= 0)
               MOVE 1 TO OK
           ELSE
               MOVE 0 TO OK
           END-IF.
           IF OK = 0
               MOVE 0 TO Z
           END-IF.
           STOP RUN.
       *> ======= "Funções" (parágrafos) =======
       SOMA-ARRAY.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 6
               ADD VEC (I) TO TOTAL
           END-PERFORM.
           EXIT.
       MAX-ARRAY.
           PERFORM VARYING I FROM 2 BY 1 UNTIL I > 6
               IF VEC (I) > MAIOR
                   MOVE VEC (I) TO MAIOR
               END-IF
           END-PERFORM.
           EXIT.
       FILL-MATRIX.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 4
                   COMPUTE MAT-COL (I, J) = 5 + (I - 1) * 4 + (J - 1)
               END-PERFORM
           END-PERFORM.
           EXIT.
       SOMA-MATRIZ.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 4
                   ADD MAT-COL (I, J) TO SOMAM
               END-PERFORM
           END-PERFORM.
           EXIT.
