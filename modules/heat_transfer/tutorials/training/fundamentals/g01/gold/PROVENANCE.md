# Provenance of G1's reference values

**These values come from a classical, well-established analytic series
solution, not from running MOOSE.** This environment cannot run MOOSE.
Unlike Step 4's values (an independent NUMERICAL transient solver, which
carries real uncertainty about MOOSE's default time-integration scheme),
this exercise's reference is a textbook closed-form result -- a
genuinely different, and stronger, category of confidence. The real
uncertainty in THIS exercise is the same as Step 4's: the learner's own
MOOSE run still depends on MOOSE's actual time-integration scheme, which
is why the checks below use the same wide tolerance as Step 4.

## The analytic solution

This is the exact same physical setup as Step 4: a slab held at
`T0 = 300` on the left, jumped to `T1 = 400` on the right at `t = 0`,
initially uniform at `T0`. Define `theta = (T - T0) / (T1 - T0)`, so
`theta(0,t) = 0`, `theta(L,t) = 1`, `theta(x,0) = 0`. This is a standard
problem in introductory heat transfer texts (e.g. Incropera's
*Fundamentals of Heat and Mass Transfer*, transient conduction with a
Dirichlet boundary step change), with the well-known solution:

```
theta(x,t) = x/L + sum_{n=1}^inf [ 2*(-1)^n / (n*pi) ] * sin(n*pi*x/L) * exp(-n^2*pi^2*alpha*t/L^2)

T(x,t) = T0 + theta(x,t) * (T1 - T0)
```

where `alpha = k / (rho * cp)` is the thermal diffusivity. With this
problem's values (`k=10`, `cp=500`, `rho=8000`), `alpha = 2.5e-6 m^2/s`.

The series was evaluated in Python with 100-200 terms and confirmed, by
direct truncation-sensitivity testing, to be converged to 8 decimal
places by as few as 20 terms at every time used in this exercise -- the
exponential decay factor is strong enough that truncation error is
never a practical concern here.

## Cross-validation against Step 4's independent numerical solver

As a genuine cross-check (not just a formality), this analytic value at
`t=2000, x=0.05` (349.5422 K) was compared against Step 4's
independently-implemented Backward-Euler finite-element solver's own
result at the same point (349.2314 K, from `dt=100`). The two agree to
within 0.31 K -- strong, independent evidence that Step 4's numerical
scheme assumption (Backward Euler) was reasonable, even though it was
never confirmed directly against MOOSE itself.

**A genuinely useful verification result, worth presenting to the
learner directly**: using this same analytic reference as ground truth,
Step 4's Backward-Euler solver's error at the midpoint, at `t=2000`,
shrinks cleanly as `dt` shrinks:

| dt | Numerical midpoint T | Error vs. analytic |
| -: | -: | -: |
| 1000 | 344.7456 | 4.7965 |
| 100 | 349.2314 | 0.3108 |
| 10 | 349.5177 | 0.0245 |
| 1 | 349.5431 | 0.0009 |

This is close to the expected first-order convergence behavior for
Backward Euler (error shrinking by roughly a factor of 10 each time `dt`
shrinks by a factor of 10), which is exactly the kind of convergence
check this exercise asks the learner to observe for themselves using
their own real MOOSE output.

## Values used in `g01_analytic_transient.md`

| Substep | Time | Midpoint T (analytic) | Full profile (x=0, 0.025, 0.05, 0.075, 0.1) |
| - | -: | -: | - |
| 1 (reusing Step 4 Substep 1's run) | 2000 | 349.5422 | 300.0000, 324.6763, 349.5422, 374.6763, 400.0000 |
| 3 (new time) | 500 | 331.4611 | 300.0000, 312.1195, 331.4611, 361.6617, 400.0000 |

Substep 2 (the dt-convergence check) reuses Step 4 Substep 3's three
`dt` values and compares each against the same `t=2000` analytic
reference (349.5422 K) -- this is an ungraded, qualitative observation,
since the pedagogical point is the convergence PATTERN across three
values, not a single target number (same reasoning as Step 4 Substep 3).

## What this does NOT cover

This confirms the analytic series formula itself is correct and
converged. It does NOT confirm the learner's own MOOSE run uses the same
time-integration scheme this exercise's tolerance assumes (Backward
Euler) -- the same caveat Step 4 already carries. The wide tolerance
(2 K) on Substeps 1 and 3 accommodates this.

## What to do before fully trusting this exercise

Run `step04_solution.i` unmodified (`dt=100`, `end_time=2000`) and
compare its midpoint value against 349.5422 using the built-in 2 K
tolerance. This is the exact same run Step 4 Substep 1 already asked
for -- if that one passed, this one should too.
