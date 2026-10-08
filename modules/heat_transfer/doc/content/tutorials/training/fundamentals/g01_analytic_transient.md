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

This exercise's reference values come from a classical, closed-form
analytic series solution for this exact problem (a standard result in
introductory heat transfer texts), not from running MOOSE or from Step
4's own numerical solver. This is a genuinely stronger category of
confidence than Step 4's values. As an independent cross-check (not
just a formality): this analytic solution's value at the same point and
time as Step 4 Substep 1 agrees with Step 4's own Backward-Euler
estimate to within 0.31 K -- evidence that Step 4's scheme assumption was
reasonable, even though it was never confirmed directly against MOOSE.
The one uncertainty this exercise still carries is the same as Step 4's:
your own MOOSE run's exact numeric output still depends on MOOSE's
actual default time-integration scheme, which is why the checks below
use the same wide tolerance as Step 4. See `gold/PROVENANCE.md` for the
full derivation, including the series formula itself.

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

!training sequence id=heat-transfer-g01 title='G1 progress' completion=heat-transfer-g01-complete next=g02_convergence.html next_label='Continue to G2'

!training! substep id=g01-substep-1 title='Compare against the analytic reference' requires='heat-transfer-g01-substep01'

Run `step04_solution.i` exactly as given (`dt = 100`, `end_time = 2000`).
The analytic solution's value at this same point and time is 349.5422 K
-- compare your MOOSE result against this reference directly, rather
than just observing the transient response in isolation the way Step 4
did.

!training check id=heat-transfer-g01-substep01 question='Enter your computed midpoint temperature, in K, at an end time of 2000 seconds.' answer=349.5422 tolerance=2.0 reveal=g01_analytic_transient_answer.html

!training-end!

!training! substep id=g01-substep-2 title='Observe convergence toward the analytic reference' requires='heat-transfer-g01-substep02'

Reusing Step 4 Substep 3's three `dt` values (1000, 100, 10) at the same
`end_time = 2000`, compute each run's error against the same analytic
reference (349.5422 K). You should see the error shrink by roughly a
factor of 10 each time `dt` shrinks by a factor of 10 -- this is the
signature of first-order convergence, which is what Backward Euler time
integration is expected to show. A result that does not shrink this way
would suggest either a different time-integration scheme is in use, or
a genuine problem with the input file.

!training placeholder-check id=heat-transfer-g01-substep02 question='Compute the error at each dt value against the analytic reference and confirm the expected convergence pattern, then enter the development unlock code to continue.'

!training-end!

!training! substep id=g01-substep-3 title='A new time, full profile' requires='heat-transfer-g01-substep03'

Make a new copy with `end_time = 500` (a genuinely new time, not used in
Step 4), keeping `dt = 100`, and record the full five-point temperature
profile.

!training csv-check id=heat-transfer-g01-substep03 gold=modules/heat_transfer/tutorials/training/fundamentals/g01/gold/g01_t500_out.csv absolute_tolerance=2.0 relative_tolerance=1e-8 reveal=g01_analytic_transient_answer.html

!training-end!

!training! substep id=g01-substep-4 title='Reflect on verification versus validation' requires='heat-transfer-g01-substep04'

Step 4 asked you to observe transient behavior and compare runs to each
other. This exercise asked you to compare a run against an independent,
rigorous reference. The first kind of comparison is useful for building
intuition; the second is closer to formal code verification -- checking
that a numerical method solves the equations it claims to solve, as
opposed to validation, which checks whether those equations correctly
describe physical reality in the first place. Which category does this
exercise's comparison belong to, and which would comparing against a
real experimental measurement belong to instead?

!training placeholder-check id=heat-transfer-g01-substep04 question='Answer the verification-versus-validation question above, then enter the development unlock code to continue.'

!training-end!

!content pagination previous=tutorials/training/fundamentals/step06.md next=tutorials/training/fundamentals/g02_convergence.md
