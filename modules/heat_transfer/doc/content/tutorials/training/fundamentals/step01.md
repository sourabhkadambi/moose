# Step 1: Steady Conduction Through a Bar

[Return to the heat-transfer training roadmap](tutorials/training/fundamentals/index.md).

## Learning objectives

After completing this exercise, you should be able to:

- identify the MOOSE systems and objects in a heat-conduction input;
- add a fixed-temperature boundary condition in `[BCs]`;
- change the geometry and the element count in `[Mesh]`;
- change a material property in `[Materials]`;
- add a postprocessor in `[Postprocessors]` to report a quantity that MOOSE does not print by default;
- run a steady simulation and read its CSV output; and
- predict the result of each change before running it.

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

The heat flux in the `x` direction is constant along the bar:

!equation
q_x=-k\frac{T(L)-T(0)}{L}.

## See MOOSE systems and objects used

The links below open the existing MOOSE reference documentation. A *system*
organizes a part of the input file; an *object* supplies a particular behavior
inside that system. The last column names the substep in which you edit that
system.

| Input system | Object used here | Purpose in this exercise | Edited in |
| - | - | - | - |
| [Mesh](syntax/Mesh/index.md) | [GeneratedMeshGenerator](source/meshgenerators/GeneratedMeshGenerator.md) | Create the rectangular finite-element mesh | Substep 2 |
| [Variables](syntax/Variables/index.md) | Nonlinear variable `T` | Define the unknown temperature field |  |
| [Kernels](syntax/Kernels/index.md) | [HeatConduction](source/kernels/HeatConduction.md) | Add the heat-conduction term to the residual |  |
| [Materials](syntax/Materials/index.md) | [HeatConductionMaterial](source/materials/HeatConductionMaterial.md) | Provide thermal conductivity | Substep 3 |
| [BCs](syntax/BCs/index.md) | [DirichletBC](source/bcs/DirichletBC.md) | Prescribe a boundary temperature | Substep 1 |
| [Postprocessors](syntax/Postprocessors/index.md) | [PointValue](source/postprocessors/PointValue.md) | Sample temperature at specified points |  |
| [Postprocessors](syntax/Postprocessors/index.md) | [ElementAverageMaterialProperty](source/postprocessors/ElementAverageMaterialProperty.md) | Report the thermal conductivity that the model uses |  |
| [Postprocessors](syntax/Postprocessors/index.md) | [NumElements](source/postprocessors/NumElements.md) | Report the number of elements in the mesh |  |
| [Postprocessors](syntax/Postprocessors/index.md) | [SideDiffusiveFluxAverage](source/postprocessors/SideDiffusiveFluxAverage.md) | Report the heat flux through the right boundary | Substep 4 |
| [Executioner](syntax/Executioner/index.md) | [Steady](source/executioners/Steady.md) | Solve the steady nonlinear system |  |
| [Outputs](syntax/Outputs/index.md) | [CSV](source/outputs/CSV.md) | Write postprocessor values for validation |  |

## Starting input

The starting input contains most of the model, but it is missing the condition
needed at the right boundary. Its postprocessors report the temperature at five
points along the bar, the thermal conductivity (`conductivity`) and the number
of elements (`num_elements`). Each postprocessor becomes one column of the CSV
file. The input does not report the heat flux. You add that in Substep 4.

!listing modules/heat_transfer/tutorials/training/fundamentals/step01/step01_start.i caption=Starting input file for Step 1.

## See parameters available for the required objects

You add two objects in this exercise: a `DirichletBC` in Substep 1 and a
`SideDiffusiveFluxAverage` in Substep 4. The parameter groups below are
generated from the application executable, so they stay in sync with the
installed MOOSE version. Expand a group to inspect its available input options.
The complete reference pages of [DirichletBC](source/bcs/DirichletBC.md) and
[SideDiffusiveFluxAverage](source/postprocessors/SideDiffusiveFluxAverage.md)
provide additional usage context.

!syntax parameters /BCs/DirichletBC heading='DirichletBC parameters' heading-level=3

!syntax parameters /Postprocessors/SideDiffusiveFluxAverage heading='SideDiffusiveFluxAverage parameters' heading-level=3

## Guided exercise

Each substep edits a different block of the input file and has one check, a
CSV file that MOOSE writes. The hint can be opened at any time. The solution
for a substep opens after its check is passed.

!training sequence id=heat-transfer-step01 title='Step 1 progress' completion=heat-transfer-step01-complete next=step02.html next_label='Continue to Step 2' legacy_first=heat-transfer-step01-output

!training! substep id=step01-substep-1 title='Boundary condition' requires='heat-transfer-step01-substep01'

### Substep 1: Add the missing boundary condition

1. Copy `step01_start.i` to `step01_working.i`.
2. In `[BCs]`, add the object needed to impose $T=400$ on the right boundary.
3. Run the simulation.
4. Inspect the five sampled temperatures in the generated CSV file.
5. Upload that CSV file below.

The CSV checker compares every column in the final row, not only the midpoint.

!style! class=moose-training-hint

#### Physics

The target temperature profile requires a prescribed temperature on the right
boundary. Without that object, the unlisted boundary keeps the natural
zero-flux condition and the whole bar stays at 300. The required physical
condition is $T(x=0.1)=400$.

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

!listing modules/heat_transfer/tutorials/training/fundamentals/step01/step01_solution.i caption=Reference solution for Substep 1.

A function-based boundary condition gives the same result.

!listing modules/heat_transfer/tutorials/training/fundamentals/step01/step01_solution_function.i caption=Alternative function-based solution.

Both give the sampled temperatures 300, 325, 350, 375 and 400.

!style-end!

!training-end!

!training! substep id=step01-substep-2 title='Mesh and geometry' requires='heat-transfer-step01-substep02'

### Substep 2: Lengthen the bar

1. Copy `step01_working.i` to `step01_long.i`. Keep `step01_working.i` for Substep 3.
2. In `[Mesh]`, make the bar twice as long, so that it extends from 0 to 0.2 in `x`, and keep the size of the elements unchanged.
3. Leave everything else as it is. The five sampling points stay where they are, between 0 and 0.1.
4. Before running, predict the five sampled temperatures and the value of `num_elements`.
5. Run the simulation and upload the generated CSV file.

!style! class=moose-training-hint

#### MOOSE system

The mesh extends from `xmin` to `xmax` in `x` and from `ymin` to `ymax` in `y`.
The bar starts at `xmin`, which is 0, so its length is the value of `xmax`,
0.1 in the starting input. The value 0.02 of `ymax` is the height of the bar
and does not change. `nx` is the number of elements along `x`. The element
length is the bar length divided by `nx`, so a bar of twice the length needs twice as many elements to keep the
same element size. The `num_elements` column reports the element count of the
mesh that MOOSE built.

#### Physics

The right boundary moves with the mesh, so the temperature still rises in a
straight line from 300 at the left end to 400 at the new right end. The
sampling points now cover only the first half of that line.

!style-end!

!training csv-check id=heat-transfer-step01-substep02 gold=modules/heat_transfer/tutorials/training/fundamentals/step01/gold/step01_long_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

Two parameters change in the `[Mesh]` block:

```
[Mesh]
  [bar]
    type = GeneratedMeshGenerator
    dim = 2
    nx = 40
    ny = 4
    xmin = 0
    xmax = 0.2
    ymin = 0
    ymax = 0.02
  []
[]
```

The mesh has 40 by 4 elements, so `num_elements` is 160. The temperature
gradient is half of the baseline value, and the sampled temperatures are the
first half of the new profile:

| Column | Baseline | Long bar |
| - | -: | -: |
| `T_x000` | 300 | 300 |
| `T_x025` | 325 | 312.5 |
| `T_x050` | 350 | 325 |
| `T_x075` | 375 | 337.5 |
| `T_x100` | 400 | 350 |
| `num_elements` | 80 | 160 |

The boundary named `right` follows the mesh, so the boundary condition needed
no change. The sampling points are fixed coordinates, so they did not follow.
If you change only `xmax`, MOOSE builds 80 elements of twice the length. The
temperatures are the same for this straight-line profile, but the check
rejects the file because of `num_elements`.

!style-end!

!training-end!

!training! substep id=step01-substep-3 title='Thermal conductivity' requires='heat-transfer-step01-substep03'

### Substep 3: Change the thermal conductivity

1. Go back to `step01_working.i`, the bar of length 0.1.
2. In `[Materials]`, change the thermal conductivity from 10 to 20.
3. Before running, predict whether the five sampled temperatures change.
4. Run the simulation and upload the generated CSV file.

!style! class=moose-training-hint

#### MOOSE system

The conductivity is the `thermal_conductivity` parameter of the
`HeatConductionMaterial` object in `[Materials]`. The `conductivity` column of
the CSV file reports the value that the model used.

#### Physics

Look at the expression for $T(x)$ in the problem description and check
whether the conductivity appears in it.

!style-end!

!training csv-check id=heat-transfer-step01-substep03 gold=modules/heat_transfer/tutorials/training/fundamentals/step01/gold/step01_k20_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

One line changes in the `[Materials]` block:

```
[Materials]
  [thermal]
    type = HeatConductionMaterial
    thermal_conductivity = 20
  []
[]
```

The `conductivity` column changes from 10 to 20. The five sampled temperatures
are the same as in Substep 1. With no heat source and a fixed temperature at
both ends, the temperature profile does not depend on a constant conductivity.

What does change is the heat flux needed to maintain that profile. The CSV
file cannot show it, because no postprocessor reports the heat flux yet.
MOOSE prints only the quantities that the input asks for. Substep 4 adds
the missing postprocessor.

!style-end!

!training-end!

!training! substep id=step01-substep-4 title='Heat-flux postprocessor' requires='heat-transfer-step01-substep04'

### Substep 4: Add a heat-flux postprocessor

1. Continue in `step01_working.i` and keep the thermal conductivity at 20.
2. In `[Postprocessors]`, add a `SideDiffusiveFluxAverage` object named `q_x` that reports the heat flux through the right boundary.
3. Before running, calculate $q_x$ by hand from the expression in the problem description.
4. Run the simulation and compare the new `q_x` column with your value.
5. Upload the generated CSV file.

!style! class=moose-training-hint

#### MOOSE system

The name of a postprocessor block is the name of its CSV column, so the block
must be named `q_x`. Besides its type, a `SideDiffusiveFluxAverage` object
needs the variable, the boundary and the parameter `diffusivity`. The value of
`diffusivity` is the name of a material property. `HeatConductionMaterial`
provides the conductivity under the name `thermal_conductivity`.

#### Physics

The object reports the flux along the outward normal of the boundary. On the
right boundary the outward normal points in the positive `x` direction, so the
reported value is $q_x$. A negative value means that heat flows in the negative
`x` direction.

!style-end!

!training csv-check id=heat-transfer-step01-substep04 gold=modules/heat_transfer/tutorials/training/fundamentals/step01/gold/step01_solution_flux_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

The new block in `[Postprocessors]`:

```
[q_x]
  type = SideDiffusiveFluxAverage
  variable = T
  boundary = right
  diffusivity = thermal_conductivity
[]
```

The CSV file has a new column, `q_x`, with the value -20000. The hand
calculation gives the same value: 20 times 100 divided by 0.1, with a minus
sign. The flux is negative because heat flows from the hot right end toward
the left.

| Conductivity | Sampled temperatures | Heat flux `q_x` |
| -: | - | -: |
| 10 | 300, 325, 350, 375, 400 | -10000 |
| 20 | 300, 325, 350, 375, 400 | -20000 |

Doubling the conductivity doubles the heat flux and leaves the temperatures
unchanged. You can confirm the first row by setting the conductivity back to
10 and running again.

!listing modules/heat_transfer/tutorials/training/fundamentals/step01/step01_solution_flux.i caption=Complete input at the end of Step 1.

!style-end!

!training-end!
