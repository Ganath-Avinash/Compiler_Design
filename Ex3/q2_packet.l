%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

enum { VER, SRC, DST, PRO, LEN, PORT };
const char *names[] = {"VERSION", "SOURCE", "DESTINATION", "PROTOCOL", "LENGTH", "PORT"};
int seen[6], pkt_no, tcp, udp, icmp, valid_pkts, bad_pkts, errors;
char proto[8];

void err(const char *msg, const char *val) { printf("  ERROR: %s (%s)\n", msg, val); errors++; }

int valid_ip(const char *s) {
    int dots = 0, digits = 0, val = 0;
    for (; *s; s++) {
        if (isdigit(*s)) {
            val = val * 10 + (*s - '0');
            if (++digits > 3 || val > 255) return 0;
        } else if (*s == '.' && digits) { dots++; digits = val = 0; }
        else return 0;
    }
    return dots == 3 && digits;
}
int is_num(const char *s) { return *s && strspn(s, "0123456789") == strlen(s); }
int too_big(const char *s) { return strlen(s) > 5 || atol(s) > 65535; }

const char *value(const char *t, int field) {
    seen[field] = 1;
    t = strchr(t, ':') + 1;
    return t + strspn(t, " \t");
}
void ip(const char *v, const char *label, const char *bad) {
    if (valid_ip(v)) printf("  %-12s: %s (valid)\n", label, v);
    else err(bad, v);
}
void end_packet(void) {
    for (int i = 0; i < 6; i++)
        if (!seen[i] && !(i == PORT && !strcmp(proto, "ICMP")))
            err("missing mandatory field", names[i]);
    if (!strcmp(proto, "TCP")) tcp++;
    else if (!strcmp(proto, "UDP")) udp++;
    else if (!strcmp(proto, "ICMP")) icmp++;
    if (errors) { printf("  Classification: INVALID (%d error(s))\n", errors); bad_pkts++; }
    else { printf("  Classification: %s packet - VALID\n", proto); valid_pkts++; }
}
%}

%option noyywrap
%x REC

SP      [ \t]*
VAL     [^ \t\n}]+

%%
PACKET{SP}"{"   { memset(seen, 0, sizeof seen); errors = proto[0] = 0;
                  printf("\nPacket #%d\n", ++pkt_no); BEGIN(REC); }
<REC>VERSION{SP}:{SP}{VAL}      { const char *v = value(yytext, VER);
    if (is_num(v) && atoi(v) == 4) printf("  Version     : %s (IPv4)\n", v);
    else err("unsupported or malformed version", v); }
<REC>SOURCE{SP}:{SP}{VAL}       { ip(value(yytext, SRC), "Source IP", "invalid source IP address"); }
<REC>DESTINATION{SP}:{SP}{VAL}  { ip(value(yytext, DST), "Dest IP", "invalid destination IP address"); }
<REC>PROTOCOL{SP}:{SP}{VAL}     { const char *v = value(yytext, PRO);
    if (!strcmp(v, "TCP") || !strcmp(v, "UDP") || !strcmp(v, "ICMP"))
        printf("  Protocol    : %s\n", strcpy(proto, v));
    else err("unknown protocol", v); }
<REC>PORT{SP}:{SP}{VAL}         { const char *v = value(yytext, PORT);
    if (!is_num(v)) err("malformed port", v);
    else if (too_big(v)) err("port out of range 0-65535", v);
    else printf("  Port        : %s\n", v); }
<REC>LENGTH{SP}:{SP}{VAL}       { const char *v = value(yytext, LEN);
    if (!is_num(v)) err("malformed length", v);
    else if (too_big(v) || atol(v) < 1) err("length out of range 1-65535", v);
    else printf("  Length      : %s bytes\n", v); }
<REC>"}"                        { end_packet(); BEGIN(INITIAL); }
<REC>[A-Za-z_]+{SP}:[^\n}]*     { err("unknown or malformed field", yytext); }
<REC>[ \t\r\n]+                 ;
<REC>.                          { err("unexpected text", yytext); }
<REC><<EOF>>    { printf("  ERROR: packet is not closed with '}'\n"); bad_pkts++;
                  BEGIN(INITIAL); return 0; }
.|\n            ;
%%
int main(void) {
    yylex();
    printf("\n===== Packet Classification Summary =====\n");
    printf("Total packets : %d\n", pkt_no);
    printf("TCP : %d   UDP : %d   ICMP : %d\n", tcp, udp, icmp);
    printf("Valid : %d   Invalid : %d\n", valid_pkts, bad_pkts);
    return 0;
}
