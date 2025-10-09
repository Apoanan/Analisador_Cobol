%{
#include <stdio.h>
#include <string.h>
#include <ctype.h>
#include "parser.tab.h"

void str_toupper(char *s) {
    for (; *s; ++s)
        *s = toupper((unsigned char)*s);
}

int current_column = 1;
int line_number = 1;

extern int yylineno;
%}

%option noyywrap yylineno

DIGIT       [0-9]
ID_START    [A-Za-z]
ID_CONT     [A-Za-z0-9-]
IDENT       {ID_START}{ID_CONT}*

%%

    /* VERSÃO CORRIGIDA - SEM REGRAS PROBLEMÁTICAS */
    
    /* Colunas 1-6: Números de sequência - IGNORAR */
^[0-9]{6} {
    printf("[IGNORADO] Sequência: %s\n", yytext);
    current_column += 6;
}

    /* Coluna 7: Asterisco (comentário) - IGNORAR LINHA INTEIRA */
^[0-9]{6}\*.* {
    printf("[IGNORADO] Comentário linha inteira: %s\n", yytext);
    current_column = 1;
    yylineno++;
}

    /* Coluna 7: Espaço - apenas avança */
^\ * { 
    if (current_column == 7 && yytext[6] == ' ') {
        current_column += 1;
    }
}

    /* Tokens principais */
IDENTIFICATION  { printf("[TOKEN] IDENTIFICATION\n"); return IDENTIFICATION; }
DIVISION        { printf("[TOKEN] DIVISION\n"); return DIVISION; }
PROGRAM-ID      { printf("[TOKEN] PROGRAM_ID\n"); return PROGRAM_ID; }
AUTHOR          { printf("[TOKEN] AUTHOR\n"); return AUTHOR; }
DATA            { printf("[TOKEN] DATA\n"); return DATA; }
PROCEDURE       { printf("[TOKEN] PROCEDURE\n"); return PROCEDURE; }
WORKING-STORAGE { printf("[TOKEN] WORKING_STORAGE\n"); return WORKING_STORAGE; }
SECTION         { printf("[TOKEN] SECTION\n"); return SECTION; }
PIC             { printf("[TOKEN] PIC\n"); return PIC; }
PICTURE         { printf("[TOKEN] PICTURE\n"); return PICTURE; }

    /* Comandos PROCEDURE DIVISION */
DISPLAY         { printf("[TOKEN] DISPLAY\n"); return DISPLAY; }
MOVE            { printf("[TOKEN] MOVE\n"); return MOVE; }
COMPUTE         { printf("[TOKEN] COMPUTE\n"); return COMPUTE; }
IF              { printf("[TOKEN] IF\n"); return IF; }
THEN            { printf("[TOKEN] THEN\n"); return THEN; }
ELSE            { printf("[TOKEN] ELSE\n"); return ELSE; }
END-IF          { printf("[TOKEN] END_IF\n"); return END_IF; }
STOP            { printf("[TOKEN] STOP\n"); return STOP; }
RUN             { printf("[TOKEN] RUN\n"); return RUN; }
TO              { printf("[TOKEN] TO\n"); return TO; }
FROM            { printf("[TOKEN] FROM\n"); return FROM; }

    /* Níveis numéricos - APENAS quando estiver na área A */
[0-9]{2}        { 
    if (current_column >= 8 && current_column <= 11) {
        printf("[TOKEN] LEVEL_NUMBER: %s\n", yytext);
        yylval.str = strdup(yytext);
        current_column += 2;
        return LEVEL_NUMBER;
    }
    /* Se não estiver na área A, trata como número normal */
    printf("[TOKEN] NUMBER: %s\n", yytext);
    yylval.str = strdup(yytext);
    current_column += yyleng;
    return NUMBER;
}

    /* Números - tratamento geral */
[0-9]+          {
    printf("[TOKEN] NUMBER: %s\n", yytext);
    yylval.str = strdup(yytext);
    current_column += yyleng;
    return NUMBER;
}

    /* Identificadores */
[A-Za-z][A-Za-z0-9-]* { 
    printf("[TOKEN] IDENTIFIER: %s\n", yytext);
    yylval.str = strdup(yytext);
    current_column += yyleng;
    return IDENTIFIER;
}

    /* Strings - incluindo PIC strings como X(20), 9(03) */
\"[^"]*\"       { 
    printf("[TOKEN] STRING: %s\n", yytext);
    yylval.str = strdup(yytext);
    current_column += yyleng;
    return STRING;
}
X\([0-9]+\)     { 
    printf("[TOKEN] PIC_STRING: %s\n", yytext);
    yylval.str = strdup(yytext);
    current_column += yyleng;
    return STRING;
}
9\([0-9]+\)     { 
    printf("[TOKEN] PIC_STRING: %s\n", yytext);
    yylval.str = strdup(yytext);
    current_column += yyleng;
    return STRING;
}

    /* Pontuação */
\.              { printf("[TOKEN] DOT\n"); return DOT; }
\n              { 
    printf("[TOKEN] NEWLINE\n");
    yylineno++; 
    current_column = 1;
    line_number++;
}
[ \t\r]+        { current_column += yyleng; /* ignora */ }

    /* Operadores */
">"             { printf("[TOKEN] GT\n"); return GT; }
"+"             { printf("[TOKEN] PLUS\n"); return PLUS; }
"="             { printf("[TOKEN] EQ\n"); return EQ; }

    /* Qualquer outro caractere */
.               { 
    printf("[TOKEN] CHAR: '%c'\n", yytext[0]);
    current_column += 1;
    return yytext[0]; 
}

%%
