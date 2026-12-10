# Step 6: Temperature-Dependent Conductivity

[Return to the heat-transfer training roadmap](tutorials/training/fundamentals/index.md).

## Learning objectives

After completing this exercise, you should be able to:

- define a temperature-dependent material property;
- recognize the resulting nonlinear residual; and
- inspect nonlinear convergence and solver controls.

## A note on this exercise's checks

Although conductivity depends on temperature, this problem has an exact
closed-form solution through the classical Kirchhoff transform, and MOOSE
output for the reference input agrees with it. For the conductivity
$k(T)=k_0\left[1+a(T-300)\right]$, with 300 at the left end and $T_R$ at the
right end, the temperature at position $x$ is the root between the two
boundary temperatures of

!equation
(T-300)+\frac{a}{2}(T-300)^2=\frac{x}{L}\left[(T_R-300)+\frac{a}{2}(T_R-300)^2\right].

The nonlinear iteration counts mentioned in the substeps are
observations and are not graded, because they depend on solver settings.

`DerivativeParsedMaterial`, used below, defines a material property from a
formula in the temperature variable.

## Starting input

This is Step 1's exact baseline: 300 K and 400 K fixed boundaries, constant
conductivity. Since conductivity is constant and there is no source, this
problem is LINEAR. With MOOSE's default solver settings it converges in two
nonlinear iterations, which you can see in the console output.

The temperature variable has `initial_condition = 300`. Keep that line. A
nonlinear solve starts from the initial condition, and from the default of
zero the stronger conductivity law used in Substeps 2 and 3 would be negative.
From that starting point MOOSE either fails to converge or converges to a
temperature field that has no physical meaning.

!listing modules/heat_transfer/tutorials/training/fundamentals/step06/step06_start.i caption=Starting input file for Step 6.

## See parameters available for the required object

The missing object is a `DerivativeParsedMaterial` in the `[Materials]`
system.

!syntax parameters /Materials/DerivativeParsedMaterial heading='DerivativeParsedMaterial parameters' heading-level=3

## Guided exercise

Each substep has one check. The hint can be opened at any time. The solution for
a substep opens after its check is passed.

!training sequence id=heat-transfer-step06 title='Step 6 progress' completion=heat-transfer-step06-complete next=g01_analytic_transient.html next_label='Continue to the graduate track'

!training! substep id=step06-substep-1 title='Make conductivity temperature-dependent' requires='heat-transfer-step06-substep01'

Replace the constant-conductivity `Material` with one where conductivity
increases by 0.2 percent for every Kelvin above 300 K:
`k(T) = 10 * (1 + 0.002 * (T - 300))`. Before running, predict whether the
resulting temperature profile will still be a straight line, the way it was
in Step 1, or whether it will curve. Then run it and check MOOSE's console
output for how many nonlinear iterations it took to converge, and compare
that to the constant-conductivity baseline (two iterations).

Upload the CSV file of this run.

!style! class=moose-training-hint

#### Physics

Once conductivity depends on temperature, the conduction equation is
nonlinear in `T`, and the profile is no longer a straight line. Where the
conductivity is higher, the temperature gradient is smaller.

#### MOOSE system

The conductivity is still provided in the `[Materials]` block. A
`DerivativeParsedMaterial` needs `property_name = thermal_conductivity`, the
variable in `coupled_variables`, and the formula in `expression`.

!style-end!

!training csv-check id=heat-transfer-step06-substep01 gold=modules/heat_transfer/tutorials/training/fundamentals/step06/gold/step06_solution_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

!listing modules/heat_transfer/tutorials/training/fundamentals/step06/step06_solution.i caption=Reference Step 6 solution (0.2 percent per Kelvin).

The profile is 300, 326.7827, 352.2681, 376.6281, 400. The interior points
sit above the straight line of Step 1. With the default solver settings the
run takes 4 nonlinear iterations.

!style-end!

!training-end!

!training! substep id=step06-substep-2 title='Strengthen the temperature dependence' requires='heat-transfer-step06-substep02'

Increase the sensitivity from 0.2 percent per Kelvin to 1 percent per
Kelvin (`k(T) = 10 * (1 + 0.01 * (T - 300))`). Compare the resulting
profile's curvature and the nonlinear iteration count against Substep 1.

Upload the CSV file of this run.

!style! class=moose-training-hint

Only the coefficient in the expression changes. Expect the profile to bend
further in the same direction.

!style-end!

!training csv-check id=heat-transfer-step06-substep02 gold=modules/heat_transfer/tutorials/training/fundamentals/step06/gold/step06_a01_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

The profile is 300, 332.2876, 358.1139, 380.2776, 400, and the run takes 5
nonlinear iterations.

!style-end!

!training-end!

!training! substep id=step06-substep-3 title='A much larger temperature range' requires='heat-transfer-step06-substep03'

Keep the 1-percent-per-Kelvin dependence from Substep 2, but change the
right boundary from 400 K to 800 K. This makes the nonlinearity much
stronger across the bar. If the solve struggles to converge, investigate
MOOSE's nonlinear solver controls (for example `nl_max_its` or `nl_rel_tol`)
before assuming that the physics in your input is wrong.

Upload the CSV file of this run.

!style! class=moose-training-hint

Check that the temperature variable still has its `initial_condition`. With
it, the default solver settings converge for this case.

!style-end!

!training csv-check id=heat-transfer-step06-substep03 gold=modules/heat_transfer/tutorials/training/fundamentals/step06/gold/step06_a01_wide_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

The profile is 300, 512.2499, 630.1163, 722.0153, 800, and the run takes 6
nonlinear iterations.

!style-end!

!training-end!

!training! substep id=step06-substep-4 title='A conductivity that falls with temperature' requires='heat-transfer-step06-substep04'

Return to the 400 K right boundary and make the conductivity fall by 0.2
percent for every Kelvin above 300 K:
`k(T) = 10 * (1 - 0.002 * (T - 300))`. Before running, predict which way the
profile bends compared with Substep 1.

Upload the CSV file of this run.

!style! class=moose-training-hint

Where the conductivity is lower, the temperature gradient must be steeper to
carry the same heat flux.

!style-end!

!training csv-check id=heat-transfer-step06-substep04 gold=modules/heat_transfer/tutorials/training/fundamentals/step06/gold/step06_am002_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

The profile is 300, 323.0303, 347.2308, 372.7998, 400. The interior points
now sit below the straight line of Step 1, the opposite of Substep 1.

!style-end!

!training-end!

!content pagination previous=tutorials/training/fundamentals/step05.md next=tutorials/training/fundamentals/g01_analytic_transient.md
