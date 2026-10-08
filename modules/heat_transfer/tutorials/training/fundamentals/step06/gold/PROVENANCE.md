# Provenance of Step 6's gold values and expected answers

**These values were derived analytically via a closed-form substitution,
not produced by running MOOSE.** This environment cannot run MOOSE. Treat
them as provisional until checked against a real run -- same standing
caveat as every other derived step in this module, but with an unusually
strong mathematical basis: this problem has an exact, well-established
closed-form solution despite its nonlinearity.

## Why this nonlinear problem has an exact closed-form solution

The governing equation is `d/dx( k(T) * dT/dx ) = 0`, with `k(T)`
temperature-dependent. This is nonlinear in `T` directly, but it becomes
LINEAR under the classical **Kirchhoff transform**: define

```
U(T) = integral from 300 to T of k(T') dT'
```

Substituting, the governing equation becomes exactly `d^2 U / dx^2 = 0`
(Laplace's equation in `U`) -- linear, source-free, and with the same
exactness guarantee Steps 1-2 already established for 1D linear FEM. `U`
is therefore an exactly linear function of `x` between its two boundary
values, and inverting the (quadratic, for this problem's specific `k(T)`)
relationship `U(T)` back to `T(x)` at each sample point gives the exact
nodal solution.

For this problem's specific linear-in-`T` conductivity,
`k(T) = k0 * (1 + a * (T - 300))`, the Kirchhoff transform integrates to
a quadratic:

```
U(T) = k0 * [ (T - 300) + (a/2) * (T - 300)^2 ]
```

which is inverted exactly via the quadratic formula (the positive root)
to recover `T(U)`. This is a standard, well-established technique for
this exact class of problem (temperature-dependent conductivity, 1D,
steady, source-free) -- not a novel or speculative approach.

## Derivation

With `k0 = 10`, `L = 0.1`, left boundary fixed at 300 K:

```
U(T_left=300) = 0
U(T_right) = k0 * [ (T_right - 300) + (a/2) * (T_right - 300)^2 ]
U(x) = U(T_right) * (x / L)          # linear interpolation in U
T(x) = U^-1( U(x) )                  # invert the quadratic, positive root
```

Values used in `step06.md`:

| Case | a (per K) | T_left | T_right | Full profile (x = 0, 0.025, 0.05, 0.075, 0.1) |
| - | -: | -: | -: | - |
| Substep 1 | 0.002 | 300 | 400 | 300.0000, 326.7827, 352.2681, 376.6281, 400.0000 |
| Substep 2 (= Substep 4) | 0.01 | 300 | 400 | 300.0000, 332.2876, 358.1139, 380.2776, 400.0000 |
| Substep 3 | 0.01 | 300 | 800 | 300.0000, 512.2499, 630.1163, 722.0153, 800.0000 |

For comparison, Step 1's constant-conductivity baseline (same boundary
values as Substeps 1-2 and 4) gives the perfectly linear profile 300,
325, 350, 375, 400 -- every value above is noticeably ABOVE that straight
line at the interior points, consistent with conductivity increasing
toward the hot end (the hot region conducts more easily, so the
temperature "fills in" faster near that end to maintain a constant heat
flux through the bar).

## What this does NOT cover

This confirms the underlying mathematics (the Kirchhoff transform itself,
and the quadratic inversion for this specific `k(T)`) is exact. It does
NOT confirm:

- That `DerivativeParsedMaterial`'s `expression` syntax was written
  correctly, or that its parameter names (`property_name`,
  `coupled_variables`) match your installed MOOSE version exactly.
- The number of nonlinear (Newton) iterations MOOSE's solver actually
  takes to converge for any of these cases -- that is genuinely
  solver-dependent behavior this derivation cannot predict, which is why
  each substep's iteration-count comparison remains a qualitative
  observation prompt rather than a graded numeric check.

**Built-in sanity check for this specific risk:** every profile above
curves consistently AWAY from Step 1's straight line, bowing toward
HIGHER temperatures at every interior point (never below the straight
line). If a learner's real run instead produces a profile that dips BELOW
the straight line, or that is still perfectly straight, that signals
either a sign error in the `expression` (conductivity decreasing instead
of increasing with temperature) or that the material was not actually
wired into the kernel, respectively -- not that this derivation is wrong.

## What to do before fully trusting this exercise

Run `step06_solution.i` (Substep 1's 0.2%/K case) and compare its CSV
output against `gold/step06_a002_out.csv`. If the profile is a straight
line instead of a curve, the `DerivativeParsedMaterial` is likely not
being picked up by the `HeatConduction` kernel at all.
