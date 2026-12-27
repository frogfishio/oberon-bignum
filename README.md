# BigNum for Oberon

Whole numbers of any size. A `B.Integer` is a plain value, like an `INTEGER`:
assign it, put it in a record, pass it around. There is nothing to open, size or
close, and a new variable is 0. Arithmetic is exact.

**Not for secret keys.** The time an operation takes depends on the numbers, so
it can leak them. Use a cryptography library for private keys.

```oberon
MODULE Main;
(* Exact arithmetic on numbers far beyond INTEGER. *)
IMPORT B := BigNum, IO, C := IO.Console;

PROCEDURE Show(label: STRING; n: B.Integer);
BEGIN ASSERT(C.PrintLine(label + B.Format(n)) = IO.Ok) END Show;

PROCEDURE main(): INTEGER;
VAR a, b, quotient, remainder: B.Integer; status: INTEGER;
BEGIN
  ASSERT(B.Parse("123456789012345678901234567890", a) = B.Ok);
  B.Multiply(a, a, b);
  Show("a * a = ", b);

  B.FromInteger(-97, a);
  ASSERT(B.DivMod(b, a, quotient, remainder) = B.Ok);
  Show("a * a DIV -97 = ", quotient);
  Show("a * a MOD -97 = ", remainder);

  ASSERT(B.Power(a, 20, b) = B.Ok);
  Show("(-97) to the 20th = ", b);

  status := B.Parse("12x", b);
  ASSERT(C.PrintLine("12x: " + B.Describe(status)) = IO.Ok);
  Show("still ", b)
RETURN 0
END main;
END Main.
```

It prints:

```text
a * a = 15241578753238836750495351562536198787501905199875019052100
a * a DIV -97 = -157129677868441615984488160438517513273215517524484732495
a * a MOD -97 = 85
(-97) to the 20th = 5437943429267472574499737549036572950401
12x: the text is not a whole number
still 5437943429267472574499737549036572950401
```

## Install

The commands below use a Unix shell. Gritpack shows you the [Oberon](https://oberonlang.org) compiler licence and asks you to accept it.

```sh
curl -fsSL https://get.gritpack.org/install/gritpack | sh
export PATH="$HOME/.frogfish/gritpack/bin:$PATH"
gritpack install oberon
oberon new demo
cd demo
gritpack add @oberon/bignum 1.0.1
gritpack add @oberon/stdlib 1.0.0
```

Then put the program above in `src/main.ob` and run it with `oberon run`.

## Interface

Results come last. A result variable may also be an operand, so
`B.Add(total, n, total)` works. Procedures without a result cannot fail. Those
that return an `INTEGER` return a status, and when it is not `Ok` they leave your
variables as they were.

| Call | Meaning |
|---|---|
| `Parse(text, x): INTEGER` | Decimal text: an optional `+` or `-`, then digits and nothing else. `Syntax` |
| `Format(x): STRING` | Decimal text |
| `ParseRadix(text, radix, x): INTEGER` | Radix 2 to 36, letters in either case, no `0x`. Also `InvalidRange` |
| `FormatRadix(x, radix): STRING` | Lowercase. Traps if the radix is not 2 to 36 |
| `FromInteger(value, x)` | Any `INTEGER` |
| `ToInteger(x, value): INTEGER` | `TooLarge` if x does not fit |
| `FromBytes(data, x)` | Unsigned, most significant byte first. Empty data is 0 |
| `ToBytes(x, data): INTEGER` | The same form, without leading zero bytes. `InvalidRange` if x is negative |
| `Add(a, b, x)`, `Subtract(a, b, x)`, `Multiply(a, b, x)` | |
| `Negate(a, x)`, `Abs(a, x)` | |
| `Sign(x): INTEGER` | -1, 0 or 1 |
| `Compare(a, b): INTEGER` | -1, 0 or 1 |
| `Equal(a, b): BOOLEAN` | |
| `DivMod(a, b, quotient, remainder): INTEGER` | As `DIV` and `MOD`: the remainder is never negative. `DivideByZero` |
| `Divide(a, b, x): INTEGER`, `Modulo(a, b, x): INTEGER` | Just the quotient or just the remainder of `DivMod`. `DivideByZero` |
| `Power(base, exponent, x): INTEGER` | The exponent is an `INTEGER`. `Power(0, 0)` is 1. `InvalidRange` if it is negative |
| `PowerMod(base, exponent, modulus, x): INTEGER` | From 0 to \|modulus\| - 1. `DivideByZero`, `InvalidRange` for a negative exponent. Exchanged, exponent and modulus give `Ok` and another number |
| `GCD(a, b, x)` | Never negative. `GCD(0, 0)` is 0 |
| `ModularInverse(a, modulus, x): INTEGER` | From 0 to \|modulus\| - 1. With modulus 1 it is 0. `DivideByZero`, `NoInverse` |
| `Sqrt(a, root): INTEGER` | Rounded down. `InvalidRange` if a is negative |
| `BitLength(x): INTEGER` | Bits in \|x\|: 0 for 0, 8 for 255 and for -255 |
| `Describe(status): STRING` | A short phrase, such as "division by zero" |

Compare numbers with `Equal` and `Compare`. Oberon has no `=` for records, and a
function cannot return one, which is why results are parameters. Give `DivMod`
two different result variables: if you pass the same one twice it holds the
remainder.

## Statuses

| Name | Value | Meaning |
|---|---|---|
| `Ok` | 0 | |
| `Syntax` | 1 | The text is not a whole number |
| `TooLarge` | 2 | The number does not fit `INTEGER` |
| `InvalidRange` | 3 | A radix, sign or exponent the operation does not accept |
| `DivideByZero` | 4 | |
| `NoInverse` | 5 | The number and the modulus share a factor |

## Long numbers

There is no limit on the length of a number; [LIMITS.md](LIMITS.md) gives the reason for each number in the source. `Parse` takes back whatever
`Format` wrote. As with `+` on `STRING`, the program traps if memory runs out.

Seconds of CPU time in an optimized build on an Apple M1, for numbers of this
many digits:

| Call | 1,000 | 10,000 | 100,000 | 1,000,000 | 10,000,000 |
|---|---|---|---|---|---|
| `Parse`, `Format`, radix 10 | below 0.001 | below 0.001 | 0.005 | 0.06 | 0.7 |
| `Multiply` | below 0.001 | 0.007 | 0.4 | 15 | (10 minutes) |
| `DivMod`, twice as many digits by this many | below 0.001 | 0.01 | 0.7 | | |
| `GCD` | below 0.001 | 0.01 | 1.2 | | |
| `FormatRadix`, radix 16 | below 0.001 | 0.01 | 0.7 | | |
| `ModularInverse` | 0.001 | 0.1 | 7 | | |
| `Sqrt` | below 0.001 | 0.02 | 1.1 | 39 | |
| `PowerMod`, exponent and modulus of this length | 0.9 | (15 minutes) | (6 days) | (years) | (years) |

The times in parentheses are calculated from the others, not measured. Long
numbers are split, so twice the digits take three times as long to multiply, and
not four times. `PowerMod` takes about seven times as long for twice the digits: 6.5 s for 2,000.

### Numbers from strangers

A short request can ask for much work, above all with `PowerMod` and `Power`.
Choose the length that you can afford and refuse longer input before you
calculate. `MyTooLong` stands for a constant of your program:

```oberon
IF LEN(text) > 2000 THEN status := MyTooLong ELSE status := B.Parse(text, x) END;
IF (status = B.Ok) & (B.BitLength(x) > 4096) THEN status := MyTooLong END
```

A product is as long as its two operands together. `Power(base, exponent, x)`
gives up to `exponent * BitLength(base)` bits.

## Not supported

Fractions, bitwise operations, random numbers, prime tests, digit separators and
arithmetic in constant time.

## Running the tests

```sh
git clone https://github.com/frogfishio/oberon-bignum.git
cd oberon-bignum
gritpack sync
oberon run --member tests
```

Exit status 0 means that every test passed. A failure names the line that failed.

The folders `arithmetic`, `division`, `long`, `splitting` and `theory` hold a program each. To run one of them, copy its `Main.ob` over
`tests/src/Main.ob` and run it again, with `-O` for the long ones.

`tests/src/Main.ob` checks the statuses, numbers of 100,000 digits and that
failures change nothing. `tests/splitting` checks numbers on both sides of every
size at which they are split, by identities such as `q * d + r = n`, with
products made the slow way in the test. The other four programs are written by `tests/oracle`, a second, plain
implementation that shares nothing with this package. Their results were first
computed with the integers of another language, and the oracle gives the same
files byte for byte. `oracle NAME SEED` writes a fresh program. They cover every operation, sizes on both sides of the places
where the way of calculating changes, and divisions chosen because they need the rare
correction steps of long division. The tests ran on macOS arm64 and
Linux x86-64 with Oberon 1.2.0.

The package needs `@oberon/stdlib` 1.0.0 or any later 1.x. It is MIT licensed.
