# Limits

A number may have any number of digits, except memory. Most of the numbers here only choose between two ways to the same result. The ones that
a program can meet are the radix from 2 to 36 and the range of `INTEGER` in `ToInteger`.

## limbs
- Value: 1000000000, 9, 8000000000
- Why: A number is kept in limbs of nine decimal digits, four bytes each. So reading and writing decimal digits needs no division of the whole
  number, and the product of two limbs with what is carried still fits an `INTEGER`. The third number is where a sum of products is
  brought back into limbs before it could grow too large.
- At the limit: a longer number takes one more limb.

## ways-to-the-result
- Value: 288, 144, 128, 8, 4
- Why: They choose the faster way for numbers of this many limbs. The comments beside them in the source give the times that were measured.
- At the limit: the other way begins, with the same result. Above the first three a number is split into parts, from 8 limbs on a square root
  starts from that of the upper half, and from 4 limbs on a sum is made in arrays.

## arrays-of-limbs
- Value: 577, 1152, 1156, 256
- Why: The first is for a number of twice the 288 limbs above that is divided, such as the square in `PowerMod`, with one more limb for a
  carry. The next two hold the 288 limbs as bytes, once with a carry. The last is a block of bytes that is filled before it is joined to the
  result.
- At the limit: a full block is joined, and the next begins. Longer numbers are split first.

## radix
- Value: 2, 36, 10
- Why: A digit is one of 0 to 9 and a to z, which are 36. Below 2 there is no way to write numbers with digits. `Parse` is `ParseRadix` with 10.
- At the limit: another radix is `InvalidRange` in `ParseRadix`. `FormatRadix` traps, because there the radix comes from the program.

## digits-in-parts
- Value: 32, 513
- Why: The digits are made in parts, each of as many digits as a factor up to two to the 32nd allows: for radix 2 these are 32. They are collected in a block
  of 512 characters and the 0 at its end.
- At the limit: a full block is joined to the text, and the next begins.

## powers-of-a-radix
- Value: 64
- Why: To change the radix, a number is halved again and again, and each step needs the square of the power before. 64 such steps are enough for
  more digits than any memory holds.
- At the limit: no number can reach it.

## range-of-integer
- Value: 9, 3
- Why: The largest `INTEGER`, 9223372036854775807, has three limbs, and the highest is 9.
- At the limit: `ToInteger` returns `TooLarge`, and `value` is unchanged.

## small-factor
- Value: 4294967296
- Why: Up to two to the 32nd, a factor or divisor times a limb fits an `INTEGER`, so one pass over the number is enough.
- At the limit: a larger one takes the general way, with the same result.

## highest-limbs
- Value: 2, 3
- Why: The first digits of a quotient, and the steps of `GCD` and `Inverse`, are estimated from the two or three highest limbs. Numbers of up to
  two limbs fit an `INTEGER` and are finished there. A product splits the longer number if it has twice the limbs of the other.
- At the limit: nothing happens. An estimate that is one too large is corrected.
