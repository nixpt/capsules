# analytical-engine

A small Analytical Engine in pure Crush, and a card deck for Ada Lovelace's program in Note G (1843),
which computes Bernoulli numbers. It needs no grants: `crush-run caps` lists only ambient builtins (printing, arguments, exit and
string/list helpers), nothing that needs a `--` flag.

```
$ crush-run run -L src src/main.crush
Analytical Engine: Note G (operation 4 corrected: V4 / V5)
  n = 1: Ada's B1 = 1/6   (10 operations, 12 cards read)
  n = 2: Ada's B3 = -1/30   (16 operations, 19 cards read)
  n = 3: Ada's B5 = 1/42   (29 operations, 33 cards read)
  n = 4: Ada's B7 = -1/30   (42 operations, 47 cards read)

today's numbering:
  B1 = -1/2    stated (the -1/2 in A0)                 ok
  B2 = 1/6     engine, Note G n = 1 (Ada's B1)         ok
  B3 = 0       stated (odd k > 1)                      ok
  B4 = -1/30   engine, Note G n = 2 (Ada's B3)         ok
  B5 = 0       stated (odd k > 1)                      ok
  B6 = 1/42    engine, Note G n = 3 (Ada's B5)         ok
  B7 = 0       stated (odd k > 1)                      ok
  B8 = -1/30   engine, Note G n = 4 (Ada's B7)         ok

all values agree with the known Bernoulli numbers
```

## The machine

- **Store**: columns `V0`, `V1`, ... A column never written reads 0.
- **Mill**: one of `+ - x /` on two columns, the result written to any number of columns.
- **Card reader**: steps forward or back over a number of cards, always (`F`, `B`) or only when the
  mill's **run-up lever** is set (`?F`, `?B`). An operation sets the lever when its result is negative
  and clears it otherwise. A conditional backward step is how the engine loops.

Babbage's engine held 50-digit integers. This one holds exact rationals in lowest terms, so Note G's
results come out as fractions: that is the one liberty taken with the machine. A division by zero, a
step off the end of the deck, or a run past `max_cards` (default 10000) stops the engine.

## The deck

One card a line, with `#` comments:

```
N V3 = 4            number card: V3 = 4 (an integer or a fraction like -1/30)
x V2 V3 -> V4 V5    operation card and its variable cards: V4 = V5 = V2 x V3
- V0 V10 ->         no result column: only sets the lever
@loop               a label, naming the next card
?B @loop            step back to it if the lever is set (or ?B 13: a count of cards)
P V24               print a column
H                   halt
```

A label is resolved to a card count when the deck is read, the count Babbage's attendant would have
punched. `--deck` prints the Note G deck.

## Note G

Ada's program finds B(2n-1), in her numbering, from

    0 = A0 + A1 B1 + A3 B3 + ... + B(2n-1),   A0 = -1/2 (2n-1)/(2n+1),   A1 = 2n/2, ...

using the B's found before it. `bernoulli` runs the deck for n = 1, 2, 3, 4 and carries each result into the
next run's B columns (V21, V22, V23), as the engine's attendant would. That gives Ada's B1, B3, B5, B7:
today's B2, B4, B6, B8. The deck keeps her 25 operations in her order and with her columns, changing operations 4 and 24. The comments
in `src/note_g.crush` give every difference. In short:

1. **Operation 4.** The table printed in 1843 divides V5 by V4, which gives (2n+1)/(2n-1). Her own formula
   needs (2n-1)/(2n+1). This is the well-known error in the published Note G. The deck divides V4 by V5.
   `--as-published` restores only operation 4 to its 1843 form (operation 24 still subtracts), which gives 3/2, -13/6, 211/30 and -25621/630 instead, and exits 1.
2. **The loop.** Ada writes that operations 13 to 23 repeat, with the variable card of operation 21 naming
   the next B on each pass. The engine's cards cannot index, so the deck always reads V22 and moves V23 into
   V22 at the end of each pass. Two test cards skip the B1 term and the loop when n is too small for them.
   These bookkeeping cards are marked `+` in the deck.
3. **Operation 24.** The 1843 table adds V13 to V24. Ada says the table ignores the signs of the B's and
   that the engine would bring them out correctly. This deck subtracts V13 from V24, which starts at 0, so
   the result carries the sign her equation gives it.
4. **Operation 25** adds 1 to n. Each run here starts from a fresh store, so the deck leaves out Ada's
   resetting of V6 and V7 at operation 25 (and of V13 at operation 24).

**What is computed and what is stated.** The engine computes B2, B4, B6 and B8. Note G does not compute
B1 = -1/2 (it appears as the -1/2 in A0) or the odd B3, B5, B7, which are 0. The table prints those four
as *stated*. The program checks all eight against the known values.

## Options

| option | meaning |
|---|---|
| `--n 1..4` | how many runs (default 4: up to B8) |
| `--trace` | every operation of the last run, with Ada's operation numbers |
| `--as-published` | operation 4 as printed in 1843 |
| `--deck` | print the deck and stop |

## Tests

```
./run-tests.sh
```

It checks that every file needs no grants, then runs `tests/test_analytical_engine.crush`. The tests cover
the rationals, the mill, the lever, forward and backward steps, 5! by a loop, the stop conditions, bad decks,
Note G's four values and operation counts, the trace, and the published deck's wrong values. The script then
runs the CLI's default and `--as-published` runs.

Written fresh from Menabrea's paper and Ada Lovelace's notes (public domain). It ports no existing emulator.
