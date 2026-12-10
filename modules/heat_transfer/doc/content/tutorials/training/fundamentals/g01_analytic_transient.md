# G1: Transient Conduction with an Analytic Solution

[Return to the heat-transfer training roadmap](tutorials/training/fundamentals/index.md).

## Learning objectives

After completing this exercise, you should be able to:

- compare a numerical transient solution against a rigorous, independent
  analytic reference;
- quantify numerical error and observe how it changes with time-step
  size; and
- explain why verification against a known solution is a core practice
  in computational science, not just a classroom exercise.

## A note on this exercise's reference values

The reference in this exercise is a classical closed-form series solution, a
standard result in heat transfer texts, not a numerical result. The checks
below grade what MOOSE computes. The exercise is to compare that with the
analytic reference and to explain the difference, which is time-stepping
error. See `gold/PROVENANCE.md` for the series and how it was evaluated.

## The problem

This exercise reuses Step 4's exact physical setup: a bar held at 300 K
on the left and jumped to 400 K on the right at the start of the
simulation, initially uniform at 300 K. Rather than just observing the
transient response, you will compare your numerical result directly
against the known analytic solution for this classic problem, with
`theta = (T - 300) / (400 - 300)` satisfying:

```
theta(x,t) = x/L + sum_{n=1}^inf [ 2*(-1)^n / (n*pi) ] * sin(n*pi*x/L) * exp(-n^2*pi^2*alpha*t/L^2)
```

where `alpha = k / (rho * cp)` is the thermal diffusivity (here,
`2.5e-6 m^2/s`). You do not need to evaluate this series yourself --
the reference values below were computed from it directly.

!listing modules/heat_transfer/tutorials/training/fundamentals/step04/step04_solution.i caption=Reusing Step 4's exact input file as this exercise's starting point.

## Guided exercise

Each substep has one check. The hint can be opened at any time. The solution for
a substep opens after its check is passed.

!training sequence id=heat-transfer-g01 title='G1 progress' completion=heat-transfer-g01-complete next=g02_convergence.html next_label='Continue to G2'

!training! substep id=g01-substep-1 title='Compare against the analytic reference' requires='heat-transfer-g01-substep01'

Run `step04_solution.i` exactly as given (`dt = 100`, `end_time = 2000`).
The analytic solution's value at the midpoint at this time is 349.5422 K.
Work out the difference between your MOOSE midpoint temperature and this
reference, and enter its magnitude.

!style! class=moose-training-hint

Subtract the analytic value from the `T_x050` in your CSV file. The check
asks for the size of the difference, without its sign.

!style-end!

!training check id=heat-transfer-g01-substep01 question='Enter the magnitude of the difference, in K, between your midpoint temperature and the analytic value.' answer=0.3108 tolerance=0.001

!style! class=moose-training-solution

MOOSE gives 349.2314 K, which is 0.3108 K below the analytic 349.5422 K. The
bar warms slightly too slowly in the simulation, because implicit Euler with
20 time steps damps the transient less quickly than the exact solution does.

This problem has an exact solution because writing
`theta = (T - 300) / (400 - 300)` turns it into a steady part, `x/L`, plus a
Fourier sine series that decays in time. The higher terms of the series
decay much faster than the first.

!style-end!

!training-end!

!training! substep id=g01-substep-2 title='Observe convergence toward the analytic reference' requires='heat-transfer-g01-substep02'

Reusing Step 4 Substep 3's three `dt` values (1000, 100, 10) at the same
`end_time = 2000`, compute each run's error against the analytic reference
(349.5422 K). The error should shrink by roughly a factor of 10 each time
`dt` shrinks by a factor of 10. This is the signature of first-order
convergence, which is what implicit Euler time integration is expected to
show.

Upload the CSV file of the run with `dt = 10`.

!style! class=moose-training-hint

First-order convergence means the error is roughly proportional to `dt`. A
very large `dt`, such as 1000, is outside the range where that proportionality
holds well.

!style-end!

!training csv-check id=heat-transfer-g01-substep02 gold=modules/heat_transfer/tutorials/training/fundamentals/step04/gold/step04_dt10_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

| `dt` | MOOSE midpoint | Analytic | Difference |
| -: | -: | -: | -: |
| 1000 | 344.7456 | 349.5422 | -4.797 |
| 100 | 349.2314 | 349.5422 | -0.311 |
| 10 | 349.5177 | 349.5422 | -0.0245 |

The error falls by a factor of 15 and then 13 for each tenfold reduction in
`dt`, close to the factor of 10 expected of a first-order method.

!style-end!

!training-end!

!training! substep id=g01-substep-3 title='A new time, full profile' requires='heat-transfer-g01-substep03'

Make a new copy with `end_time = 500` (a new time, not used in Step 4),
keeping `dt = 100`, and record the full five-point temperature profile. The
analytic profile at this time is 300, 312.1195, 331.4611, 361.6617, 400.
Compare your values with it before you upload your file.

Upload the CSV file of this run.

!style! class=moose-training-hint

Five time steps of 100 seconds are few for a transient that is still
changing quickly. Expect a visible difference from the analytic profile.

!style-end!

!training csv-check id=heat-transfer-g01-substep03 gold=modules/heat_transfer/tutorials/training/fundamentals/step04/gold/g01_t500_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

| x | Analytic | MOOSE, `dt = 100` | MOOSE, `dt = 10` |
| -: | -: | -: | -: |
| 0.025 | 312.1195 | 311.0293 | 311.9776 |
| 0.050 | 331.4611 | 328.9227 | 331.1899 |
| 0.075 | 361.6617 | 358.9990 | 361.4186 |

With `dt = 100` MOOSE's values are lower than the analytic ones by up to
2.7 K. A time step of 10 brings the difference down to about 0.3 K.

!style-end!

!training-end!

!training! substep id=g01-substep-4 title='Reflect on verification versus validation' requires='heat-transfer-g01-substep04'

Step 4 asked you to observe transient behavior and compare runs to each
other. This exercise asked you to compare a run against an independent,
rigorous reference. The first kind of comparison is useful for building
intuition. The second is closer to formal code verification. Which category
does this exercise's comparison belong to, and which would comparing against
a real experimental measurement belong to instead?

!style! class=moose-training-hint

Ask what each comparison is made against: the equations the code is meant to
solve, or the physical system those equations are meant to describe.

!style-end!

!training placeholder-check id=heat-transfer-g01-substep04 question='Answer the verification-versus-validation question above, then enter the development unlock code to continue.'

!style! class=moose-training-solution

Comparing with an exact solution of the same equations is verification. It
checks that the numerical method solves the equations it claims to solve.
Comparing with an experimental measurement is validation. It checks whether
those equations describe the physical system in the first place.

!style-end!

!training-end!

!content pagination previous=tutorials/training/fundamentals/step06.md next=tutorials/training/fundamentals/g02_convergence.md
