# BigNum: what remains

- [ ] Products of more than 100,000 digits: a number-theoretic transform would
  make a million digits take well below a second instead of 15. Division, `GCD`
  and the change of radix would gain with it.
- [ ] `PowerMod`: an exponent window and a separate squaring would save about half
  the work. The interface would not change.
- [ ] `GCD` takes four times as long for twice the digits: 0.025 s at 1,600 limbs, 0.4 s at 6,400. `ModularInverse` takes
  eight times as long as `GCD` at 1,600 limbs, because its factors still go through the splitting of long numbers.
- [ ] No constant-time claims, key operations or secret material belong here.
- [ ] No test reaches the branch `IF x.negative` in `Reduce`, and nobody has shown that it cannot be reached.
