# Provenance of Step 3's gold files and expected answers

**These gold files were derived analytically, not produced by running
MOOSE.** This environment cannot run MOOSE. Treat them as provisional
until checked against a real run, same caveat as Step 2.

## Why this case is trustworthy, with stronger evidence than Step 2 had

Step 2's exactness argument relied on a textbook result for the no-source
case. Step 3 introduces a volumetric source term, which is a meaningfully
different (and historically more disputable) claim, so rather than rely on
memory alone, this was checked directly: a small 1D linear (P1)
finite-element solver was implemented from scratch in Python, solving
`-k T'' = Q` with `T(0) = T(L) = 300` using the exact same element
formulation MOOSE uses (standard Galerkin, exact integration of the
constant source over each element), and its nodal output was compared
against the exact closed-form quadratic solution across five mesh
resolutions (2, 4, 8, 20, and 40 elements). The result: nodal error was at
the 1e-13-to-1e-14 level (floating-point round-off) at every resolution,
confirming that 1D linear FEM remains nodally exact even with a constant
volumetric source present, not only in the source-free case Step 1 and
Step 2 relied on.

## Derivation

Governing equation (1D steady conduction with uniform source, both ends
held at the same fixed temperature):

```
-k T''(x) = Q,  T(0) = T(L) = T0 = 300

T(x) = T0 + (Q / (2k)) * x * (L - x)
T_peak = T(L/2) = T0 + Q * L^2 / (8k)
```

With `k = 10`, `L = 0.1`:

```
T_peak = 300 + Q * 0.000125
```

By symmetry, the heat flux magnitude at either boundary is:

```
q_boundary = Q * L / 2
```

Values used in `step03.md`:

| Case | Q (W/m^3, 2D-per-unit-depth) | T_peak | q_left magnitude |
| - | -: | -: | -: |
| Baseline (Substep 1) | 800000 | 400 | 40000 |
| Substep 2, low | 400000 | 350 | 20000 |
| Substep 2, high | 1200000 | 450 | 60000 |
| Substep 4 | 1600000 | 500 | 80000 |

Full five-point profiles (all symmetric "tent" shapes, by construction):

- Baseline (Q=800000): 300, 375, 400, 375, 300
- Substep 4 (Q=1600000): 300, 450, 500, 450, 300

## What this does NOT cover

As with Step 2: this confirms the *mathematics and discretization* are
exact for this problem class. It does not confirm the *input files*
implementing it are bug-free — in particular, the sign convention of the
`BodyForce` kernel was assumed, not independently verified here, since this
environment cannot run MOOSE. `BodyForce` is a long-standing, widely-used
MOOSE framework kernel, but the specific claim "a positive `value` directly
raises the temperature here" was not confirmed against documentation or an
actual run.

**Built-in sanity check for this specific risk:** `step03.md` tells the
learner explicitly that the resulting peak temperature should EXCEED the
300 K boundary value. If a learner's run instead produces a DIP below
300 K at the midpoint, that is a clear, self-diagnosing signal that
`BodyForce`'s sign convention is the opposite of what was assumed here —
the fix would be to negate the `value` setting, not to doubt the learner's
own input file.

## What to do before trusting this exercise

Run `step03_solution.i` (`Q=800000`) and compare its CSV against
`gold/step03_solution_out.csv`. Then try `Q=1600000` and compare against
`gold/step03_q1600000_out.csv`. If the profile comes out as a dip instead
of a peak, see the sign-convention note above before assuming the
derivation itself is wrong.
