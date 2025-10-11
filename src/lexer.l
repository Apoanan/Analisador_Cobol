%{
#include <stdio.h>
#include <string.h>
#include <ctype.h>
#include "parser.tab.h"

void str_toupper(char *s) {
    for (; *s; ++s)
        *s = toupper((unsigned char)*s);
}

int is_keyword(const char *s) {
    const char *keywords[] = {
        "IDENTIFICATION", "DIVISION", "PROGRAM-ID", "DATA", "PROCEDURE",
        "MOVE", "TO", "DISPLAY", "IF", "ELSE", "END-IF", "STOP", "RUN",
        "USING", "VALUE", "PIC", "COMP", "COMP-3", "PERFORM", "UNTIL",
        "END-PERFORM", "ADD", "SUBTRACT", "MULTIPLY", "DIVIDE", "COMPUTE",
        "ACCEPT", "FROM", "CALL", "RETURNING", "WORKING-STORAGE",
        "LINKAGE", "SECTION", "AUTHOR", "IS", "THEN", "TIMES", "BY",
        NULL
    };
    for (int i = 0; keywords[i]; i++) {
        if (strcmp(s, keywords[i]) == 0) return 1;
    }
    return 0;
}
%}

%option noyywrap

DIGIT       [0-9]
ID_START    [A-Za-z]
ID_CONT     [A-Za-z0-9-]
IDENT       {ID_START}{ID_CONT}*
LEVEL_NUM   [0-9][0-9]
WS          [ \t\r\n]+

%%

"IDENTIFICATION"    { return IDENTIFICATION; }
"DIVISION"          { return DIVISION; }
"PROGRAM-ID"        { return PROGRAM_ID; }
"DATA"              { return DATA; }
"PROCEDURE"         { return PROCEDURE; }
"MOVE"              { return MOVE; }
"TO"                { return TO; }
"DISPLAY"           { return DISPLAY; }
"IF"                { return IF; }
"ELSE"              { return ELSE; }
"END-IF"            { return END_IF; }
"STOP"              { return STOP; }
"RUN"               { return RUN; }
"USING"             { return USING; }
"VALUE"             { return VALUE; }
"PIC"               { return PIC; }
"COMP"              { return COMP; }
"COMP-3"            { return COMP_3; }
"PERFORM"           { return PERFORM; }
"UNTIL"             { return UNTIL; }
"END-PERFORM"       { return END_PERFORM; }
"ADD"               { return ADD; }
"SUBTRACT"          { return SUBTRACT; }
"MULTIPLY"          { return MULTIPLY; }
"DIVIDE"            { return DIVIDE; }
"COMPUTE"           { return COMPUTE; }
"ACCEPT"            { return ACCEPT; }
"FROM"              { return FROM; }
"CALL"              { return CALL; }
"RETURNING"         { return RETURNING; }
"WORKING-STORAGE"   { return WORKING_STORAGE; }
"LINKAGE"           { return LINKAGE; }
"SECTION"           { return SECTION; }
"AUTHOR"            { return AUTHOR; }
"IS"                { return IS; }
"THEN"              { return THEN; }
"TIMES"             { return TIMES; }
"BY"                { return BY; }

{LEVEL_NUM}         { yylval.level = atoi(yytext); return LEVEL_NUM; }

">="                { return GEQ; }
"<="                { return LEQ; }
"<>"                { return NEQ; }
">"                 { return GT; }
"<"                 { return LT; }
"="                 { return EQ; }

"+"                 { return PLUS; }
"-"                 { return MINUS; }
"*"                 { return MULT; }
"/"                 { return DIV; }

","                 { return COMMA; }
"."                 { return DOT; }
"("                 { return LPAREN; }
")"                 { return RPAREN; }
":"                 { return COLON; }

[+-]?{DIGIT}+(\.{DIGIT}+)?    { 
    yylval.number = atof(yytext); 
    return NUMBER; 
}

\"([^\"\\]|\\.)*\"   { 
    yylval.string = strdup(yytext);
    return STRING; 
}

\'([^\'\\]|\\.)*\'   { 
    yylval.string = strdup(yytext);
    return STRING; 
}

{IDENT}     {
    char buf[256];
    strncpy(buf, yytext, sizeof(buf)-1);
    buf[sizeof(buf)-1] = 0;
    str_toupper(buf);
    yylval.identifier = strdup(yytext);
    return IDENTIFIER;
}

{WS}        { /* ignora espaços */ }

"*>".*      { /* ignora comentários */ }

.           { printf("Caractere desconhecido: %s\n", yytext); }

%%