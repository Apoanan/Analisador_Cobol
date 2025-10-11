%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void yyerror(const char *s);
int yylex(void);

extern FILE *yyin;
extern int yylineno;
%}

%union {
    char *str;
    int count;
}

%token <str> IDENTIFIER NUMBER STRING LEVEL_NUMBER PIC_STRING
%token IDENTIFICATION DIVISION PROGRAM_ID DATA PROCEDURE ENVIRONMENT
%token WORKING_STORAGE FILE_ LINKAGE SECTION
%token PIC PICTURE VALUE USAGE IS COMP COMP_3
%token DISPLAY MOVE TO FROM STOP RUN
%token IF THEN ELSE END_IF COMPUTE
%token GEQ LEQ NEQ GT LT EQ
%token PLUS MINUS MULT DIV
%token COMMA DOT LPAREN RPAREN SEMICOLON
%token AUTHOR INSTALLATION DATE_WRITTEN
%token END_PERFORM PERFORM VARYING UNTIL BY
%token ADD DIVIDE GIVING EXIT
%token OCCURS TIMES
%token ACCEPT CALL USING
%token EVALUATE WHEN END_EVALUATE
%token PROGRAM GOBACK
%token OF IN NOT AND OR
%token ERROR

%type <count> display_list
%type <str> expression string_value pic_clause condition
%type <count> data_declarations identification_clauses optional_identification_clauses

/* Precedência para resolver ambiguidades */
%left OR
%left AND
%left EQ NEQ GT LT GEQ LEQ
%left PLUS MINUS
%left MULT DIV

%%

program:
    identification_division
    optional_data_division
    procedure_division
    {
        printf("✓ Programa COBOL analisado com sucesso!\n");
    }
    ;

identification_division:
    IDENTIFICATION DIVISION DOT
    program_id_clause
    optional_identification_clauses
    {
        printf("→ Identificação completa\n");
    }
    ;

program_id_clause:
    PROGRAM_ID DOT IDENTIFIER DOT
    {
        printf("→ Programa: %s\n", $3);
        free($3);
    }
    ;

optional_identification_clauses:
    identification_clauses
    | /* vazio */
    {
        printf("→ Sem cláusulas adicionais de identificação\n");
    }
    ;

identification_clauses:
    identification_clause
    {
        $$ = 1;
    }
    | identification_clauses identification_clause
    {
        $$ = $1 + 1;
    }
    ;

identification_clause:
    AUTHOR DOT IDENTIFIER DOT
    {
        printf("→ Autor: %s\n", $3);
        free($3);
    }
    ;

optional_data_division:
    data_division
    | /* vazio */
    {
        printf("→ Seção DATA (omitida)\n");
    }
    ;

data_division:
    DATA DIVISION DOT
    working_storage_section
    {
        printf("→ Seção DATA\n");
    }
    ;

working_storage_section:
    WORKING_STORAGE SECTION DOT
    data_declarations
    {
        printf("→ Seção WORKING-STORAGE\n");
    }
    | /* vazio */
    {
        printf("→ Seção WORKING-STORAGE (vazia)\n");
    }
    ;

data_declarations:
    data_declaration
    {
        $$ = 1;
    }
    | data_declarations data_declaration
    {
        $$ = $1 + 1;
    }
    | /* vazio */
    {
        $$ = 0;
    }
    ;

data_declaration:
    LEVEL_NUMBER IDENTIFIER pic_clause optional_occurs_clause optional_value_clause DOT
    {
        printf("→ Variável: nível %s, nome %s\n", $1, $2);
        free($1);
        free($2);
    }
    | LEVEL_NUMBER IDENTIFIER DOT
    {
        printf("→ Grupo: nível %s, nome %s\n", $1, $2);
        free($1);
        free($2);
    }
    ;

pic_clause:
    PIC string_value
    {
        $$ = $2;
    }
    | PICTURE string_value
    {
        $$ = $2;
    }
    | PIC PIC_STRING
    {
        printf("  Tipo: %s\n", $2);
        free($2);
        $$ = $2;
    }
    | PICTURE PIC_STRING
    {
        printf("  Tipo: %s\n", $2);
        free($2);
        $$ = $2;
    }
    ;

string_value:
    STRING
    {
        printf("  Tipo: %s\n", $1);
        free($1);
    }
    ;

optional_occurs_clause:
    OCCURS NUMBER TIMES
    {
        printf("  Ocorrências: %s\n", $2);
        free($2);
    }
    | /* vazio */
    ;

optional_value_clause:
    VALUE IS expression
    {
        printf("  Valor inicial: definido\n");
    }
    | VALUE expression
    {
        printf("  Valor inicial: definido\n");
    }
    | /* vazio */
    ;

procedure_division:
    PROCEDURE DIVISION DOT
    statements
    {
        printf("→ Seção PROCEDURE\n");
    }
    ;

statements:
    statement
    | statements statement
    ;

statement:
    DISPLAY display_list DOT
    {
        printf("→ Comando: DISPLAY com %d argumentos\n", $2);
    }
    | MOVE expression TO IDENTIFIER DOT
    {
        printf("→ Comando: MOVE para %s\n", $4);
        free($4);
    }
    | COMPUTE IDENTIFIER EQ expression DOT
    {
        printf("→ Comando: COMPUTE %s = ...\n", $2);
        free($2);
    }
    | STOP RUN DOT
    {
        printf("→ Comando: STOP RUN\n");
    }
    | if_statement
    | perform_statement
    | add_statement
    | divide_statement
    | exit_statement
    | IDENTIFIER DOT
    {
        printf("→ Parágrafo: %s\n", $1);
        free($1);
    }
    ;

/* REGRAS DO IF - Separadas para evitar ambiguidade do dangling else */
if_statement:
    if_with_else
    | if_without_else
    ;

if_with_else:
    IF condition THEN statements ELSE statements END_IF DOT
    {
        printf("→ Estrutura IF/THEN/ELSE completa\n");
    }
    ;

if_without_else:
    IF condition THEN statements END_IF DOT
    {
        printf("→ Estrutura IF/THEN (sem ELSE)\n");
    }
    ;

condition:
    expression GT expression
    {
        printf("  Condição: maior que\n");
        $$ = NULL;
    }
    | expression LT expression
    {
        printf("  Condição: menor que\n");
        $$ = NULL;
    }
    | expression EQ expression
    {
        printf("  Condição: igual a\n");
        $$ = NULL;
    }
    | expression GEQ expression
    {
        printf("  Condição: maior ou igual\n");
        $$ = NULL;
    }
    | expression LEQ expression
    {
        printf("  Condição: menor ou igual\n");
        $$ = NULL;
    }
    | condition AND condition
    {
        printf("  Condição: AND lógico\n");
        $$ = NULL;
    }
    | condition OR condition
    {
        printf("  Condição: OR lógico\n");
        $$ = NULL;
    }
    | LPAREN condition RPAREN
    {
        printf("  Condição: agrupada\n");
        $$ = $2;
    }
    ;

display_list:
    expression
    {
        $$ = 1;
    }
    | display_list expression
    {
        $$ = $1 + 1;
    }
    ;

expression:
    NUMBER
    {
        printf("  Valor: %s\n", $1);
        free($1);
        $$ = $1;
    }
    | STRING
    {
        printf("  Texto: %s\n", $1);
        free($1);
        $$ = $1;
    }
    | IDENTIFIER
    {
        printf("  Variável: %s\n", $1);
        free($1);
        $$ = $1;
    }
    | IDENTIFIER LPAREN expression RPAREN
    {
        printf("  Array: %s[índice]\n", $1);
        free($1);
        $$ = $1;
    }
    | IDENTIFIER LPAREN expression COMMA expression RPAREN
    {
        printf("  Matriz: %s[índice1,índice2]\n", $1);
        free($1);
        $$ = $1;
    }
    | expression PLUS expression
    {
        printf("  Operação: soma\n");
        $$ = NULL;
    }
    | expression MINUS expression
    {
        printf("  Operação: subtração\n");
        $$ = NULL;
    }
    | expression MULT expression
    {
        printf("  Operação: multiplicação\n");
        $$ = NULL;
    }
    | expression DIV expression
    {
        printf("  Operação: divisão\n");
        $$ = NULL;
    }
    | LPAREN expression RPAREN
    {
        printf("  Expressão: agrupada\n");
        $$ = $2;
    }
    ;

/* Novos comandos */
perform_statement:
    PERFORM VARYING IDENTIFIER FROM expression BY expression UNTIL condition statements END_PERFORM DOT
    {
        printf("→ Comando: PERFORM VARYING %s\n", $3);
        free($3);
    }
    | PERFORM IDENTIFIER DOT
    {
        printf("→ Comando: PERFORM %s\n", $2);
        free($2);
    }
    ;

add_statement:
    ADD expression TO IDENTIFIER DOT
    {
        printf("→ Comando: ADD para %s\n", $4);
        free($4);
    }
    ;

divide_statement:
    DIVIDE IDENTIFIER BY expression GIVING IDENTIFIER DOT
    {
        printf("→ Comando: DIVIDE %s BY ... GIVING\n", $2);
        free($2);
    }
    ;

exit_statement:
    EXIT DOT
    {
        printf("→ Comando: EXIT\n");
    }
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Erro sintático (linha %d): %s\n", yylineno, s);
    fprintf(stderr, "Contexto: Verifique a estrutura IF/THEN/ELSE\n");
}

int main(int argc, char *argv[]) {
    if (argc < 2) {
        fprintf(stderr, "Uso: %s <arquivo.cbl>\n", argv[0]);
        return 1;
    }
    
    yyin = fopen(argv[1], "r");
    if (!yyin) {
        perror("Erro ao abrir arquivo");
        return 1;
    }
    
    printf("��� Analisando: %s\n\n", argv[1]);
    int result = yyparse();
    
    fclose(yyin);
    
    if (result == 0) {
        printf("\n��� Análise concluída com sucesso!\n");
    } else {
        printf("\n❌ Análise falhou\n");
    }
    
    return result;
}
