%{
#include <stdio.h>
#include <string.h>
#include <ctype.h>
#include "parser.tab.h"

int current_column = 1;
int line_number = 1;

extern int yylineno;
%}

%option noyywrap yylineno

DIGIT       [0-9]
ID_START    [A-Za-z]
ID_CONT     [A-Za-z0-9-]
IDENT       {ID_START}{ID_CONT}*
WS          [ \t\r]+

%%

    /* Colunas 1-6: Números de sequência - IGNORAR */
^[0-9]{1,6} {
    current_column += yyleng;
}

    /* Coluna 7: Asterisco (comentário) - IGNORAR LINHA INTEIRA */
^[0-9]{0,6}\*.* {
    current_column = 1;
    line_number++;
    yylineno++;
}

    /* Coluna 7: Espaço ou hífen (continuação) */
^[0-9]{0,6}[ -] {
    current_column += yyleng;
}

    /* DIVISÕES E SEÇÕES */
IDENTIFICATION  { return IDENTIFICATION; }
DIVISION        { return DIVISION; }
ENVIRONMENT     { return ENVIRONMENT; }
DATA            { return DATA; }
PROCEDURE       { return PROCEDURE; }
WORKING-STORAGE { return WORKING_STORAGE; }
LINKAGE         { return LINKAGE; }
FILE            { return FILE_; }
SECTION         { return SECTION; }

    /* IDENTIFICATION DIVISION */
PROGRAM-ID      { return PROGRAM_ID; }
AUTHOR          { return AUTHOR; }
INSTALLATION    { return INSTALLATION; }
DATE-WRITTEN    { return DATE_WRITTEN; }

    /* DECLARAÇÕES DE DADOS */
PIC             { return PIC; }
PICTURE         { return PICTURE; }
VALUE           { return VALUE; }
USAGE           { return USAGE; }
IS              { return IS; }
COMP            { return COMP; }
COMP-3          { return COMP_3; }
OCCURS          { return OCCURS; }
TIMES           { return TIMES; }

    /* COMANDOS PROCEDURE DIVISION */
DISPLAY         { return DISPLAY; }
MOVE            { return MOVE; }
COMPUTE         { return COMPUTE; }
ACCEPT          { return ACCEPT; }
PERFORM         { return PERFORM; }
UNTIL           { return UNTIL; }
VARYING         { return VARYING; }
FROM            { return FROM; }
BY              { return BY; }
END-PERFORM     { return END_PERFORM; }
CALL            { return CALL; }
USING           { return USING; }
ADD             { return ADD; }
DIVIDE          { return DIVIDE; }
GIVING          { return GIVING; }
EXIT            { return EXIT; }

    /* ESTRUTURAS DE CONTROLE */
IF              { return IF; }
THEN            { return THEN; }
ELSE            { return ELSE; }
END-IF          { return END_IF; }
EVALUATE        { return EVALUATE; }
WHEN            { return WHEN; }
END-EVALUATE    { return END_EVALUATE; }

    /* COMANDOS FINAIS */
STOP            { return STOP; }
RUN             { return RUN; }
EXIT            { return EXIT; }
PROGRAM         { return PROGRAM; }
GOBACK          { return GOBACK; }

    /* OPERADORES E PREPOSIÇÕES */
TO              { return TO; }
OF              { return OF; }
IN              { return IN; }
NOT             { return NOT; }
AND             { return AND; }
OR              { return OR; }

    /* NÍVEIS NUMÉRICOS */
^[ ]{0,11}[0-9]{2}[ ]+ {
    /* Extrai apenas os dígitos do nível */
    char *p = yytext;
    while (*p == ' ') p++;  /* pula espaços */
    char level[3];
    level[0] = p[0];
    level[1] = p[1];
    level[2] = '\0';
    yylval.str = strdup(level);
    current_column += yyleng;
    return LEVEL_NUMBER;
}

    /* NÚMEROS */
[0-9]+          {
    yylval.str = strdup(yytext);
    current_column += yyleng;
    return NUMBER;
}

    /* IDENTIFICADORES */
[A-Za-z][A-Za-z0-9-]* { 
    yylval.str = strdup(yytext);
    current_column += yyleng;
    return IDENTIFIER;
}

    /* STRINGS E LITERAIS */
\"[^"]*\"       { 
    yylval.str = strdup(yytext);
    current_column += yyleng;
    return STRING;
}
'[^']*'         { 
    yylval.str = strdup(yytext);
    current_column += yyleng;
    return STRING;
}

    /* CLÁUSULAS PIC/PICTURE */
S9\([0-9]+\)    { 
    yylval.str = strdup(yytext);
    current_column += yyleng;
    return PIC_STRING;
}
X\([0-9]+\)     { 
    yylval.str = strdup(yytext);
    current_column += yyleng;
    return PIC_STRING;
}
9\([0-9]+\)     { 
    yylval.str = strdup(yytext);
    current_column += yyleng;
    return PIC_STRING;
}
S9+             { 
    yylval.str = strdup(yytext);
    current_column += yyleng;
    return PIC_STRING;
}
X+              { 
    yylval.str = strdup(yytext);
    current_column += yyleng;
    return PIC_STRING;
}
9+              { 
    yylval.str = strdup(yytext);
    current_column += yyleng;
    return PIC_STRING;
}
A+              { 
    yylval.str = strdup(yytext);
    current_column += yyleng;
    return PIC_STRING;
}

    /* PONTUAÇÃO */
\.              { return DOT; }
,               { return COMMA; }
;               { return SEMICOLON; }
\(              { return LPAREN; }
\)              { return RPAREN; }

    /* OPERADORES */
">"             { return GT; }
"<"             { return LT; }
"="             { return EQ; }
">="            { return GEQ; }
"<="            { return LEQ; }
"<>"            { return NEQ; }
"+"             { return PLUS; }
"-"             { return MINUS; }
"*"             { return MULT; }
"/"             { return DIV; }

    /* FIM DE LINHA */
\n              { 
    current_column = 1;
    line_number++;
    yylineno++;
}

    /* ESPAÇOS EM BRANCO */
{WS}            { current_column += yyleng; }

    /* CARACTERE INVÁLIDO */
.               { 
    fprintf(stderr, "❌ ERRO LÉXICO (linha %d, coluna %d): Caractere inválido '%c'\n", 
            line_number, current_column, yytext[0]);
    current_column += 1;
    return ERROR;
}

%%