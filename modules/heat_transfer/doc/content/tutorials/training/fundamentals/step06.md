# Step 6: Temperature-Dependent Conductivity

[Return to the heat-transfer training roadmap](tutorials/training/fundamentals/index.md).

## Learning objectives

After completing this exercise, you should be able to:

- define a temperature-dependent material property;
- recognize the resulting nonlinear residual; and
- inspect nonlinear convergence and solver controls.

## A note on this exercise's checks, and on object-name confidence

Despite conductivity itself depending on temperature, this problem has an
exact closed-form solution via the classical Kirchhoff transform (a
standard technique for exactly this problem class), so this exercise's
profile checks use real, derived expected values rather than the
development unlock code — see `gold/PROVENANCE.md` for the full
derivation. The unlock code still works as a fallback on every check
below. The nonlinear-iteration-count comparisons mentioned in each
substep remain ungraded observations, since actual solver iteration
counts are genuinely implementation-dependent and not something this
derivation can predict.

`DerivativeParsedMaterial`, used below to define conductivity as a formula
in `T`, is a real MOOSE material type used for exactly this purpose
(defining a property as a function of a variable, with its exact
derivative supplied automatically for the Jacobian, which is important for
Newton's method to converge well). Its exact parameter names
(`property_name`, `coupled_variables`, `expression`) are this exercise's
best-effort guess, with similar confidence to Step 5's objects — lower
than the framework-level objects used in Steps 2-3.

## Starting input

This is Step 1's exact baseline: 300 K and 400 K fixed boundaries, constant
conductivity. Since conductivity is constant and there is no source, this
problem is LINEAR, which is part of why it converges in a single Newton
iteration if you watch MOOSE's console output while running it.

!listing modules/heat_transfer/tutorials/training/fundamentals/step06/step06_start.i caption=Starting input file for Step 6.

## See parameters available for the required object

The missing object is a `DerivativeParsedMaterial` in the `[Materials]`
system. If this object name is wrong for your installed MOOSE version, the
directive below will fail with a clear error rather than silently showing
nothing — that failure itself is useful information about the correct name
to use instead.

!syntax parameters /Materials/DerivativeParsedMaterial heading='DerivativeParsedMaterial parameters' heading-level=3

## Guided exercise

!training sequence id=heat-transfer-step06 title='Step 6 progress' completion=heat-transfer-step06-complete next=g01_analytic_transient.html next_label='Continue to the graduate track'

!training! substep id=step06-substep-1 title='Make conductivity temperature-dependent' requires='heat-transfer-step06-substep01'

Replace the constant-conductivity `Material` with one where conductivity
increases by 0.2 percent for every Kelvin above 300 K:
`k(T) = 10 * (1 + 0.002 * (T - 300))`. Before running, predict whether the
resulting temperature profile will still be a perfectly straight line, the
way it was in Step 1, or whether it will curve — think about what it means
for conductivity (and therefore the local resistance to heat flow) to
change along the length of the bar. Then run it and check MOOSE's console
output for how many nonlinear iterations it took to converge, and compare
that to the constant-conductivity baseline (typically a single iteration).

!training csv-check id=heat-transfer-step06-substep01 gold=modules/heat_transfer/tutorials/training/fundamentals/step06/gold/step06_a002_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8 reveal=answer06.html

!training-end!

!training! substep id=step06-substep-2 title='Strengthen the temperature dependence' requires='heat-transfer-step06-substep02'

Increase the sensitivity from 0.2 percent per Kelvin to 1 percent per
Kelvin (`k(T) = 10 * (1 + 0.01 * (T - 300))`). Compare the resulting
profile's curvature and the nonlinear iteration count against Substep 1.

!training csv-check id=heat-transfer-step06-substep02 gold=modules/heat_transfer/tutorials/training/fundamentals/step06/gold/step06_a01_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!training-end!

!training! substep id=step06-substep-3 title='A much larger temperature range' requires='heat-transfer-step06-substep03'

Keep the 1-percent-per-Kelvin dependence from Substep 2, but change the
right boundary from 400 K to 800 K. This makes the nonlinearity much
stronger across the bar. If the default solver settings struggle to
converge, investigate MOOSE's nonlinear solver controls (for example,
`nl_max_its`, `nl_rel_tol`, or enabling a line search) rather than assuming
your input file's physics is wrong.

!training csv-check id=heat-transfer-step06-substep03 gold=modules/heat_transfer/tutorials/training/fundamentals/step06/gold/step06_a01_wide_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!training-end!

!training! substep id=step06-substep-4 title='Full-profile record' requires='heat-transfer-step06-substep04'

Using the Substep 2 configuration (1-percent-per-Kelvin dependence, 400 K
right boundary), record the full five-point temperature profile and
compare its shape to Step 1's straight-line baseline profile.

!training csv-check id=heat-transfer-step06-substep04 gold=modules/heat_transfer/tutorials/training/fundamentals/step06/gold/step06_a01_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8 reveal=answer06.html

!training-end!

!content pagination previous=tutorials/training/fundamentals/step05.md next=tutorials/training/fundamentals/g01_analytic_transient.md
