CC = gcc
FLEX = flex
BISON = bison

SRCDIR = src
BUILDDIR = build
BINDIR = bin

CFLAGS = -g
BISONFLAGS = -d

OBJECTS = $(BUILDDIR)/lex.yy.o $(BUILDDIR)/parser.tab.o

all: $(BINDIR)/cobol_compiler

$(BINDIR)/cobol_compiler: $(OBJECTS)
	@mkdir -p $(BINDIR)
	$(CC) $^ -o $@ -lfl

$(BUILDDIR)/parser.tab.c $(BUILDDIR)/parser.tab.h: $(SRCDIR)/parser.y
	@mkdir -p $(BUILDDIR)
	$(BISON) $(BISONFLAGS) -o $(BUILDDIR)/parser.tab.c $<

$(BUILDDIR)/lex.yy.c: $(SRCDIR)/lexer.l $(BUILDDIR)/parser.tab.h
	@mkdir -p $(BUILDDIR)
	$(FLEX) -o $@ $<

$(BUILDDIR)/%.o: $(BUILDDIR)/%.c
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	rm -rf $(BUILDDIR) $(BINDIR)

test: $(BINDIR)/cobol_compiler
	$(BINDIR)/cobol_compiler test/input.cbl

.PHONY: all clean test
