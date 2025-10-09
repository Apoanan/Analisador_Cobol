# COBOL Compiler - Analisador Léxico e Sintático

Um analisador léxico e sintático para a linguagem COBOL desenvolvido em Flex e Bison.

## ��� Funcionalidades

- ✅ **Analisador Léxico** (Flex)
- ✅ **Analisador Sintático** (Bison) 
- ✅ **Formato fixo COBOL** (colunas 1-72)
- ✅ **Suporte a todas as divisões** COBOL
- ✅ **Comandos**: MOVE, COMPUTE, DISPLAY, IF/THEN/ELSE, STOP RUN
- ✅ **Declarações de variáveis** com PIC
- ✅ **Expressões aritméticas** e condições

## ���️ Estrutura do Projeto
analisador_cobol/
├── src/ # Código fonte
├── include/ # Headers
├── build/ # Arquivos compilados
├── bin/ # Executáveis
├── test/ # Casos de teste
└── Makefile # Sistema de build

## ��� Como Usar

```bash
# Compilar
make

# Executar análise
bin/cobol_compiler test/complex_test.cbl
��� Exemplo de Código COBOL Suportado

IDENTIFICATION DIVISION.
PROGRAM-ID. HELLO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-NOME PIC X(20).
PROCEDURE DIVISION.
    DISPLAY "Hello World".
    STOP RUN.

���️ Requisitos

Flex

Bison

GCC

���‍��� Desenvolvido por

Apoanã Che Ferraz
