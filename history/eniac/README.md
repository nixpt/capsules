# eniac

For **Jean Jennings Bartik** (1924–2011), one of ENIAC's six original programmers, with Kathleen
McNulty, Betty Snyder, Marlyn Wescoff, Ruth Lichterman and Frances Bilas. She took her
mathematics degree at Northwest Missouri State Teachers College (now Northwest Missouri State
University) in 1945. With Betty Snyder (Holberton) she programmed the ballistic trajectory shown at
ENIAC's public demonstration in February 1946. ENIAC is reported to have computed it in about 20 seconds,
less than the shell's roughly 30-second flight. Her memoir is *Pioneer Programmer* (2013). She received the
IEEE Computer Society Computer Pioneer Award (2008, presented 2009) and became a Computer History Museum
Fellow in 2008.

This capsule is a small model of the machine she programmed, in pure Crush. It has a few accumulators,
their digit trays and program lines, at the level of the pulse, wired to print a small trajectory table.
The table program needs no grants. The animation needs one, `--time`.

```
$ crush-run run --max-steps unlimited -L src src/main.crush
ENIAC, for Jean Jennings Bartik (1924-2011), one of its six first programmers
trajectory, no air drag: vx = 707.11 ft/s, vy = 707.11 ft/s, steps of 0.1 s

   t (s)    range (ft)   height (ft)
     0.0         0.000         0.000
     1.0       707.110       692.620
     2.0      1414.220      1353.040
     3.0      2121.330      1981.260
     4.0      2828.440      2577.280
   ...
    42.0     29698.620      1365.840
    43.0     30405.730       706.060
    44.0     31112.840        14.080
    44.1     31183.551       -56.889

1853 addition times = 0.370 s of ENIAC time; 69035 digit pulses, 6872 carries
checked 46 rows against ordinary arithmetic: all agree
```

`--max-steps unlimited` is needed because the run takes about 3.7 million interpreter steps, which is more
than crush-run's default budget. On a desktop it finishes in well under a second.

## The model (`src/eniac.crush`)

- **Accumulators** hold ten decimal digits and a sign, P or M. ENIAC had twenty, and so does this model.
  Each digit is a decade ring counter. A negative number is held as its ten's complement with sign M, as
  on the machine, so -3 is held as M 9999999997
  (`wheels` prints it as `-9999999997`; the animation shows `M |9|9|9|9|9|9|9|9|9|7|`).
- **Digit trays** carry numbers as trains of pulses: digit *d* is *d* pulses, all in one **addition time**
  of 200 microseconds (5000 additions a second). Output **A** sends the number. Output **S** sends the
  nines' complement of each digit, the opposite sign, and one extra pulse in the lowest significant place,
  which is the units place here because all ten digits count. So receiving S subtracts.
- A decade that passes from 9 to 0 sets its **carry**, and carries are added at the end of the addition
  time. A carry can ripple through decades standing at 9. A carry out of the top decade steps the sign.
- **Program controls** wait for a pulse on their program line, do their transmits and receives (repeated
  1 to 9 times, like the repeat switches), then pulse their output line. Several trays can work in one
  addition time, which was the source of ENIAC's parallel speed.
- A **sign test** sends the next program pulse one way or the other by an accumulator's sign. On the
  machine a branch fed the sign lead of an accumulator output, through an adapter, to a program control,
  or used the master programmer. Here that is one statement.

The real machine was set up with cables and switches. Here the wiring is text:

```
acc vy = 70711                 an accumulator and its starting value
p2: g S -> d1, vy <- d1, next p3
                               on program line p2, g sends S on tray d1 and vy receives it
p3: sign y P p4 M p9           branch on the sign of y
p5: print t x y, next p6       punch these accumulators
p9: print t x y, halt
start p0                       the initiating pulse
```

`--wiring` prints the whole trajectory wiring (`src/trajectory.crush`).

## The trajectory

The shell leaves the ground at 707.11 ft/s both across and up, by default; `--vx` and `--vy` take whole ft/s.
There is **no air drag**. Firing tables had to allow for drag, and ENIAC could look up the drag function in
its function tables, but this wiring leaves it out. Every quantity is scaled so that a step of 0.1 s is
additions only: velocities in 0.01 ft/s, positions in 0.001 ft, and g = 32.2 ft/s² becomes 322 per step.
A step is two addition times:
1. x += vx, y += vy, t += 1 and the row counter += 1, on four trays at once.
2. vy -= g.

Then come two sign tests: is the shell below the ground, and is a row due. After the run, every row is
checked against the closed form of the same steps, and the program reports the ENIAC time the wiring took.
This is the wiring's own count, not a claim about the 1946 program, which had drag and multiplications.

## The number wheels

```
crush-run run --time --max-steps unlimited -L src src/animate.crush [--every N] [--delay MS]
```

The animation redraws every accumulator's ten decades after each addition time (every 4th by default), with
a pause of MS milliseconds (40 by default) between frames. It uses only `time.sleep`, so `--time` is its
only grant (it is declared `optional` in `capsule.toml`).

## Tests

```
./run-tests.sh
```

The script first checks the grants: none for `eniac`, `trajectory` and `main`, and only `--time` for
`animate`. Then `tests/test_eniac.crush` covers:
- accumulators and complements
- A and S pulses, adding and subtracting across zero, carry ripple and top-decade overflow
- trays in parallel, senders adding on a tray, one tray to two receivers
- repeat (7 × 6), a loop by sign test
- nine bad wirings, an endless wiring stopped
- all 46 trajectory rows against ordinary arithmetic

Last, the script runs the CLI table and the animation's last frame.

Written fresh from the public record (the 1946 ENIAC report, histories of the programmers); it ports no
existing emulator.
