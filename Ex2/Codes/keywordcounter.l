%{
#include <stdio.h>
int kw_count = 0;
%}

%%
"auto"|"break"|"case"|"char"|"const"|"continue"|"default"|"do"|"double"|"else"|"enum"|"extern"|"float"|"for"|"goto"|"if"|"int"|"long"|"register"|"return"|"short"|"signed"|"sizeof"|"static"|"struct"|"switch"|"typedef"|"union"|"unsigned"|"void"|"volatile"|"while"    { kw_count++; printf("%s : Keyword\n", yytext); }
[a-zA-Z_][a-zA-Z0-9_]*                                                                                                                                                                                                                                                 { /* Identifier */ }
[ \t\n]+                                                                                                                                                                                                                                                                { /* Ignore whitespace */ }
.                                                                                                                                                                                                                                                                       { /* Ignore other characters */ }
%%

int main()
{
    printf("Enter C program / statement (press Ctrl+D to end):\n");
    yylex();
    printf("Total Keywords: %d\n", kw_count);
    return 0;
}

int yywrap()
{
    return 1;
}
