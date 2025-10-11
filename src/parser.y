%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int yylex();
extern int yyparse();
extern FILE *yyin;

void yyerror(const char *s) {
    fprintf(stderr, "Erro sintático: %s\n", s);
}

%}

%union {
    int level;
    double number;
    char *string;
    char *identifier;
}

%token IDENTIFICATION DIVISION PROGRAM_ID DATA PROCEDURE
%token MOVE TO DISPLAY IF ELSE END_IF STOP RUN
%token USING VALUE PIC COMP COMP_3 PERFORM UNTIL END_PERFORM
%token ADD SUBTRACT MULTIPLY DIVIDE COMPUTE ACCEPT FROM
%token CALL RETURNING WORKING_STORAGE LINKAGE SECTION
%token AUTHOR IS THEN TIMES BY
%token GEQ LEQ NEQ GT LT EQ
%token PLUS MINUS MULT DIV
%token COMMA DOT LPAREN RPAREN COLON
%token <level> LEVEL_NUM
%token <number> NUMBER
%token <string> STRING
%token <identifier> IDENTIFIER

%start program

%%

program: identification_division data_division procedure_division
    {
        printf("Programa COBOL válido!\n");
    }
    ;

identification_division:
    IDENTIFICATION DIVISION DOT
    program_id
    optional_paragraphs
    ;

program_id:
    PROGRAM_ID DOT IDENTIFIER
    {
        printf("Programa: %s\n", $3);
    }
    ;

optional_paragraphs:
    /* vazio */
    | AUTHOR DOT IDENTIFIER DOT
    {
        printf("Autor: %s\n", $3);
    }
    ;

data_division:
    DATA DIVISION DOT
    working_storage_section
    ;

working_storage_section:
    WORKING_STORAGE SECTION DOT
    data_items
    ;

data_items:
    /* vazio */
    | data_item data_items
    ;

data_item:
    LEVEL_NUM IDENTIFIER picture_clause optional_value DOT
    {
        printf("Variável declarada: %s nível %d\n", $2, $1);
    }
    ;

picture_clause:
    PIC STRING
    | PIC IS STRING
    ;

optional_value:
    /* vazio */
    | VALUE literal
    ;

literal:
    NUMBER
    | STRING
    ;

procedure_division:
    PROCEDURE DIVISION DOT
    statements
    ;

statements:
    statement
    | statements statement
    ;

statement:
    move_statement
    | display_statement
    | if_statement
    | perform_statement
    | compute_statement
    | accept_statement
    | call_statement
    | stop_statement
    | arithmetic_statement
    ;

move_statement:
    MOVE literal TO IDENTIFIER DOT
    {
        printf("Instrução MOVE para: %s\n", $4);
    }
    | MOVE IDENTIFIER TO IDENTIFIER DOT
    {
        printf("Instrução MOVE: %s -> %s\n", $2, $4);
    }
    ;

display_statement:
    DISPLAY literal DOT
    {
        printf("Instrução DISPLAY\n");
    }
    | DISPLAY IDENTIFIER DOT
    {
        printf("Instrução DISPLAY: %s\n", $2);
    }
    ;

if_statement:
    IF condition THEN statements else_clause END_IF DOT
    {
        printf("Estrutura IF válida\n");
    }
    ;

else_clause:
    /* vazio */
    | ELSE statements
    ;

condition:
    IDENTIFIER
    | literal
    ;

perform_statement:
    PERFORM UNTIL condition statements END_PERFORM DOT
    {
        printf("Loop PERFORM válido\n");
    }
    ;

compute_statement:
    COMPUTE IDENTIFIER EQ expression DOT
    {
        printf("Instrução COMPUTE: %s = expressão\n", $2);
    }
    ;

arithmetic_statement:
    ADD literal TO IDENTIFIER DOT
    {
        printf("Instrução ADD para: %s\n", $4);
    }
    | SUBTRACT literal FROM IDENTIFIER DOT
    {
        printf("Instrução SUBTRACT de: %s\n", $4);
    }
    | MULTIPLY literal BY IDENTIFIER DOT
    {
        printf("Instrução MULTIPLY em: %s\n", $4);
    }
    | DIVIDE literal BY IDENTIFIER DOT
    {
        printf("Instrução DIVIDE em: %s\n", $4);
    }
    ;

accept_statement:
    ACCEPT IDENTIFIER DOT
    {
        printf("Instrução ACCEPT: %s\n", $2);
    }
    ;

call_statement:
    CALL IDENTIFIER DOT
    {
        printf("Chamada: %s\n", $2);
    }
    ;

stop_statement:
    STOP RUN DOT
    {
        printf("Programa finalizado com STOP RUN\n");
    }
    ;

expression:
    term
    | expression PLUS term
    | expression MINUS term
    ;

term:
    factor
    | term MULT factor
    | term DIV factor
    ;

factor:
    NUMBER
    | IDENTIFIER
    ;

%%

int main(int argc, char *argv[]) {
    if (argc < 2) {
        printf("Uso: %s arquivo.cbl\n", argv[0]);
        return 1;
    }
    
    yyin = fopen(argv[1], "r");
    if (!yyin) {
        printf("Erro ao abrir arquivo: %s\n", argv[1]);
        return 1;
    }
    
    if (yyparse() == 0) {
        printf("Análise sintática concluída com sucesso!\n");
    } else {
        printf("Análise sintática encontrou erros.\n");
    }
    
    fclose(yyin);
    return 0;
}