# Step 1: Steady Conduction Through a Bar

[Return to the heat-transfer training roadmap](tutorials/training/fundamentals/index.md).

## Learning objectives

After completing this exercise, you should be able to:

- identify the MOOSE systems and objects in a heat-conduction input;
- apply fixed-temperature boundary conditions;
- use a material to specify thermal conductivity;
- run a steady simulation;
- sample a solution with postprocessors;
- validate numerical output against expected results; and
- predict how boundary temperatures and conductivity affect the solution.

## Problem

Consider a two-dimensional bar whose steady temperature solution varies only
along the `x` direction. The model has:

- length $L=0.1$;
- height $H=0.02$;
- thermal conductivity $k=10$;
- left temperature $T(0)=300$; and
- right temperature $T(L)=400$.

There is no volumetric heat source. For constant thermal conductivity, the
expected steady solution is linear:

!equation
T(x)=300+\frac{400-300}{0.1}x.

The value of a constant conductivity does not change this temperature profile
when there is no source and both boundary temperatures are prescribed. It does
change the heat flux.

## See MOOSE systems and objects used

The links below open the existing MOOSE reference documentation. A *system*
organizes a part of the input file; an *object* supplies a particular behavior
inside that system.

| Input system | Object used here | Purpose in this exercise |
| - | - | - |
| [Mesh](syntax/Mesh/index.md) | [GeneratedMeshGenerator](source/meshgenerators/GeneratedMeshGenerator.md) | Create the rectangular finite-element mesh |
| [Variables](syntax/Variables/index.md) | Nonlinear variable `T` | Define the unknown temperature field |
| [Kernels](syntax/Kernels/index.md) | [HeatConduction](source/kernels/HeatConduction.md) | Add the heat-conduction term to the residual |
| [Materials](syntax/Materials/index.md) | [HeatConductionMaterial](source/materials/HeatConductionMaterial.md) | Provide thermal conductivity |
| [BCs](syntax/BCs/index.md) | [DirichletBC](source/bcs/DirichletBC.md) | Prescribe a boundary temperature |
| [Postprocessors](syntax/Postprocessors/index.md) | [PointValue](source/postprocessors/PointValue.md) | Sample temperature at specified points |
| [Postprocessors](syntax/Postprocessors/index.md) | [SideDiffusiveFluxAverage](source/postprocessors/SideDiffusiveFluxAverage.md) | Report the heat flux through the right boundary |
| [Executioner](syntax/Executioner/index.md) | [Steady](source/executioners/Steady.md) | Solve the steady nonlinear system |
| [Outputs](syntax/Outputs/index.md) | [CSV](source/outputs/CSV.md) | Write postprocessor values for validation |

## Starting input

The starting input contains most of the model, but it is missing the condition
needed at the right boundary. Besides the five sampled temperatures, it reports
`q_x`, the heat flux through the right boundary in the positive `x` direction.

!listing modules/heat_transfer/tutorials/training/fundamentals/step01/step01_start.i caption=Starting input file for Step 1.

## See parameters available for the required object

The missing object is a `DirichletBC` in the `[BCs]` system. The parameter
groups below are generated from the application executable, so they stay in
sync with the installed MOOSE version. Expand a group to inspect its available
input options. The object's [complete reference page](source/bcs/DirichletBC.md)
provides additional usage context.

!syntax parameters /BCs/DirichletBC heading='DirichletBC parameters' heading-level=3

## Guided exercise

Each substep has one check. The hint can be opened at any time. The solution for
a substep opens after its check is passed.

!training sequence id=heat-transfer-step01 title='Step 1 progress' completion=heat-transfer-step01-complete next=step02.html next_label='Continue to Step 2' legacy_first=heat-transfer-step01-output

!training! substep id=step01-substep-1 title='Baseline model' requires='heat-transfer-step01-substep01'

### Substep 1: Complete and validate the baseline model

1. Copy `step01_start.i` to `step01_working.i`.
2. Add the object needed to impose $T=400$ on the right boundary.
3. Run the simulation.
4. Inspect the five sampled temperatures and the heat flux `q_x` in the generated CSV file.
5. Upload that CSV file below.

The CSV checker compares every column in the final row, not only the midpoint.

!style! class=moose-training-hint

#### Physics

The target temperature profile requires a prescribed temperature on the right
boundary. Without that object, the unlisted boundary keeps the natural
zero-flux condition and the model does not produce the requested profile. The
required physical condition is $T(x=0.1)=400$.

#### MOOSE system

Boundary conditions are defined inside the `[BCs]` block. A prescribed
temperature can be imposed using `DirichletBC`.

#### Required information

The new boundary-condition object must specify the boundary-condition type,
the temperature variable, the right boundary and the prescribed value. The
`left` block already in the input shows the pattern.

!style-end!

!training csv-check id=heat-transfer-step01-substep01 gold=modules/heat_transfer/tutorials/training/fundamentals/step01/gold/step01_solution_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

This implementation uses a constant Dirichlet boundary condition.

!listing modules/heat_transfer/tutorials/training/fundamentals/step01/step01_solution.i caption=Reference Step 1 solution.

A function-based boundary condition gives the same result.

!listing modules/heat_transfer/tutorials/training/fundamentals/step01/step01_solution_function.i caption=Alternative function-based solution.

Both give the sampled temperatures 300, 325, 350, 375 and 400, and a heat
flux `q_x` of -10000. The flux is negative because heat flows from the hot
right end toward the left, in the negative `x` direction.

!style-end!

!training-end!

!training! substep id=step01-substep-2 title='Boundary temperatures' requires='heat-transfer-step01-substep02'

### Substep 2: Change the right boundary temperature

Keep the validated baseline file unchanged and make two copies. In the first
copy, set the right boundary temperature to 350. In the second, set it to 450.

Before each run, predict the midpoint temperature and the sign and magnitude of
the temperature gradient. Run both cases and compare your predictions with
`T_x050` in the generated CSV files.

| Run | Left temperature | Right temperature | Predicted midpoint | Computed midpoint |
| - | -: | -: | -: | -: |
| Lower right boundary | 300 | 350 |  |  |
| Baseline | 300 | 400 |  |  |
| Higher right boundary | 300 | 450 |  |  |

Upload the CSV file of the case with the right boundary at 450.

!style! class=moose-training-hint

With no source and a constant conductivity the profile is a straight line, so
the midpoint temperature is the average of the two boundary temperatures.

!style-end!

!training csv-check id=heat-transfer-step01-substep02 gold=modules/heat_transfer/tutorials/training/fundamentals/step01/gold/step01_right450_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

| Left temperature | Right temperature | Midpoint temperature | Temperature gradient | Heat flux `q_x` |
| -: | -: | -: | -: | -: |
| 300 | 350 | 325 | 500 | -5000 |
| 300 | 400 | 350 | 1000 | -10000 |
| 300 | 450 | 375 | 1500 | -15000 |

The gradient is in temperature per unit length. Raising the right boundary
temperature raises the midpoint, the positive gradient and the magnitude of
the heat flux.

!style-end!

!training-end!

!training! substep id=step01-substep-3 title='Thermal conductivity' requires='heat-transfer-step01-substep03'

### Substep 3: Change thermal conductivity

Return to the baseline boundary temperatures and run copies with
$k=5$, $k=10$, and $k=20$. Record whether the five sampled temperatures
change. Then calculate the one-dimensional conductive heat flux by hand,

!equation
q_x=-k\frac{T(L)-T(0)}{L},

and compare it with the `q_x` column of each CSV file.

This separates two ideas that are easy to conflate: fixed boundary
temperatures determine the linear temperature profile, while conductivity
scales the heat flux needed to maintain that profile.

Upload the CSV file of the case with $k=20$.

!style! class=moose-training-hint

The sampled temperatures do not depend on the conductivity here, so use the
two boundary temperatures you prescribed. A negative flux means that heat
flows in the negative `x` direction.

!style-end!

!training csv-check id=heat-transfer-step01-substep03 gold=modules/heat_transfer/tutorials/training/fundamentals/step01/gold/step01_k20_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

The five sampled temperatures are the same for every conductivity. The
midpoint stays at 350. The heat flux changes in proportion to the
conductivity:

| Conductivity | Heat flux `q_x` |
| -: | -: |
| 5 | -5000 |
| 10 | -10000 |
| 20 | -20000 |

!style-end!

!training-end!

!training! substep id=step01-substep-4 title='Full-profile validation' requires='heat-transfer-step01-substep04'

### Substep 4: Test what a midpoint-only check misses

Make one more copy of the baseline input and reverse the boundary values: set
the left side to 400 and the right side to 300. Predict the five sampled values
and the heat flux before running the case.

Upload the CSV file generated by the reversed-boundary case.

!style! class=moose-training-hint

Only the two boundary values change. Ask yourself which of the five sampled
values stays the same as in the baseline, and what a check on that value
alone would miss.

!style-end!

!training csv-check id=heat-transfer-step01-substep04 gold=modules/heat_transfer/tutorials/training/fundamentals/step01/gold/step01_reversed_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

The midpoint remains 350, exactly as in the baseline, even though the gradient
changes from 1000 to -1000 and the heat flux changes from -10000 to 10000.
The complete profile distinguishes the two solutions, which a midpoint-only
check cannot.

| Sample | Expected value |
| - | -: |
| `T_x000` | 400 |
| `T_x025` | 375 |
| `T_x050` | 350 |
| `T_x075` | 325 |
| `T_x100` | 300 |
| `q_x` | 10000 |

!style-end!

!training-end!
