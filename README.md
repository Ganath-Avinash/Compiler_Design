# Compiler Design lab

**Small lexical analysers written in Lex: programs that read text and recognise its parts, the first step of a compiler.**

## Exercise 2: basic patterns

| File (`Ex2/Codes/`) | What it does |
|---|---|
| `q1.l` | Counts characters, words and lines |
| `q2.l` | Splits input into tokens |
| `vowels.l` | Counts vowels and consonants |
| `dig_alp_counter.l` | Counts digits and letters |
| `keywordcounter.l` | Counts keywords |
| `identifier.l` | Checks identifiers |
| `opiden.l` | Recognises operators |
| `commentiden.l` | Recognises comments |
| `numclass.l`, `int.l` | Recognise kinds of numbers |
| `lower.l` | Counts upper-case and lower-case letters |
| `palindrome.l` | Checks palindromes |

## Exercise 3: checking real formats

| File (`Ex3/`) | What it checks |
|---|---|
| `lexerex3.l` | A small tokeniser for C-like code |
| `q1_sql.l` | SQL statements |
| `q2_packet.l` | Network packet descriptions (version, addresses, protocol, length, port) |
| `q3_html.l` | HTML |
| `q4_python.l` | Python code, including indentation errors |
| `q5_expr.l` | Arithmetic expressions |

## Run one

On Linux, with `flex` and `gcc` installed:

```bash
flex Ex3/q2_packet.l
gcc lex.yy.c -o packet -lfl
./packet
```

Coursework by [Ganath Avinash](https://github.com/Ganath-Avinash), B.Tech Computer Science, Amrita Vishwa Vidyapeetham, Chennai.
