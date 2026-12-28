# difference-engine

Charles Babbage's Difference Engine, in pure Crush. It needs no grants: `crush-run caps`
lists only ambient builtins (printing, arguments, exit and string/list helpers), nothing that needs a
`--` flag.

A polynomial of degree *d* has a constant *d*-th difference. Set the engine's columns to p(x0) and
its first *d* differences, and every turn of the handle adds each column into the one to its left:
the next value of the table falls out of additions alone. That is the whole machine.

```
$ crush-run run -L src src/main.crush -- --rows 5
Difference Engine: p(x) = x^2 + x + 41, x from 0 by 1
set by hand: [41,2,2]  (p(x0) and its differences)

     x   p(x)     D1     D2
---------------------------
     0     41      2      2
     1     43      4      2
     2     47      6      2
     3     53      8      2
     4     61     10      2

checked 5 rows against direct evaluation: all agree
```

The default, x² + x + 41 for x = 0..39, is the table Babbage cranked on his demonstration piece
for visitors; every value in it is prime. After the table the program evaluates p(x) directly for
each row and says whether they all agree; it exits 1 if any row disagrees.

## Options

| option | default | meaning |
|---|---|---|
| `--poly c0,c1,...` | `41,1,1` | integer coefficients, lowest power first |
| `--from X` | `0` | first x |
| `--step H` | `1` | the step between rows (may be negative) |
| `--rows N` | `40` | rows to print |
| `--digits D` | `18` | digits on each column's wheels, 1..18 |

## The machine's limits

Babbage's Difference Engine No. 2 has eight columns (the table and seven orders of difference) of
31 digits. Here the engine holds seven orders (`orders` in `tabulate_with`) and each column holds
up to 18 digits, the most a 64-bit integer carries. A degree-8 polynomial is refused, and a value
that does not fit on the wheels stops the engine with an overflow error, keeping the rows printed
before it, rather than printing a wrong figure. Negative values are carried as signed integers;
the real engine used tens' complements.

## Library

`src/difference_engine.crush`: `poly_eval`, `degree`, `seed`, `crank`, `tabulate`,
`tabulate_with`, `check`, `poly_text`, `format_table`. See the comment at its top.

## Tests

```
./run-tests.sh
```

It checks that both files need no grants, runs `tests/test_difference_engine.crush`, and runs the
CLI's default table and an overflow.

Written fresh from the public-domain history of the machine; it ports no existing emulator.
