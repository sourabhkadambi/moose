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
| [Executioner](syntax/Executioner/index.md) | [Steady](source/executioners/Steady.md) | Solve the steady nonlinear system |
| [Outputs](syntax/Outputs/index.md) | [CSV](source/outputs/CSV.md) | Write postprocessor values for validation |

## Starting input

The starting input contains most of the model, but it is missing the condition
needed at the right boundary.

!listing modules/heat_transfer/tutorials/training/fundamentals/step01/step01_start.i caption=Starting input file for Step 1.

## See parameters available for the required object

The missing object is a `DirichletBC` in the `[BCs]` system. The parameter
groups below are generated from the application executable, so they stay in
sync with the installed MOOSE version. Expand a group to inspect its available
input options. The object's [complete reference page](source/bcs/DirichletBC.md)
provides additional usage context.

!syntax parameters /BCs/DirichletBC heading='DirichletBC parameters' heading-level=3

## Guided exercise

!training sequence id=heat-transfer-step01 title='Step 1 progress' completion=heat-transfer-step01-complete next=step02.html next_label='Continue to Step 2' legacy_first=heat-transfer-step01-output

!training! substep id=step01-substep-1 title='Baseline model' requires='heat-transfer-step01-substep01'

### Substep 1: Complete and validate the baseline model

1. Copy `step01_start.i` to `step01_working.i`.
2. Add the object needed to impose $T=400$ on the right boundary.
3. Run the simulation.
4. Inspect the five sampled temperatures in the generated CSV file.
5. Submit that CSV file below.

The CSV checker compares every required temperature column in the final row,
not only the midpoint.

!training csv-check id=heat-transfer-step01-substep01 gold=modules/heat_transfer/tutorials/training/fundamentals/step01/gold/step01_solution_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8 reveal=answer01.html

!training-end!

!training! substep id=step01-substep-2 title='Boundary temperatures' requires='heat-transfer-step01-substep02-low heat-transfer-step01-substep02-high'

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

!training check id=heat-transfer-step01-substep02-low question='Enter the computed midpoint temperature when the right boundary is 350.' answer=325 tolerance=0.01

!training check id=heat-transfer-step01-substep02-high question='Enter the computed midpoint temperature when the right boundary is 450.' answer=375 tolerance=0.01

!training-end!

!training! substep id=step01-substep-3 title='Thermal conductivity' requires='heat-transfer-step01-substep03-temperature heat-transfer-step01-substep03-flux'

### Substep 3: Change thermal conductivity

Return to the baseline boundary temperatures and run copies with
$k=5$, $k=10$, and $k=20$. Record whether the five sampled temperatures
change. Then calculate the one-dimensional conductive heat flux,

!equation
q_x=-k\frac{T(L)-T(0)}{L}.

This separates two ideas that are easy to conflate: fixed boundary
temperatures determine the linear temperature profile, while conductivity
scales the heat flux needed to maintain that profile.

!training check id=heat-transfer-step01-substep03-temperature question='Enter T_x050 when the conductivity is 20.' answer=350 tolerance=0.01

!training check id=heat-transfer-step01-substep03-flux question='Enter q_x when the conductivity is 20, including its sign, in W/m^2.' answer=-20000 tolerance=0.1

!training-end!

!training! substep id=step01-substep-4 title='Full-profile validation' requires='heat-transfer-step01-substep04'

### Substep 4: Test what a midpoint-only check misses

Make one more copy of the baseline input and reverse the boundary values: set
the left side to 400 and the right side to 300. Predict the five sampled values
before running the case.

The midpoint remains 350 even though the gradient and heat-flow direction are
reversed. This demonstrates why output validation should compare the full
sampled profile rather than accepting only one scalar answer.

Upload the CSV generated by the reversed-boundary case.

!training csv-check id=heat-transfer-step01-substep04 gold=modules/heat_transfer/tutorials/training/fundamentals/step01/gold/step01_reversed_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8 reveal=answer01.html

!training-end!
