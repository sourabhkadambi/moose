# Step 1: Hints and Solutions

[Return to the exercise](tutorials/training/fundamentals/step01.md).

## Hint 1: Physics

The target temperature profile requires a prescribed temperature on the right
boundary. Without that object, the unlisted boundary retains the natural
zero-flux condition and the model does not produce the requested profile. The
required physical condition is

!equation
T(x=0.1)=400.

## Hint 2: MOOSE system

Boundary conditions are defined inside the `[BCs]` block. A prescribed
temperature can be imposed using `DirichletBC`. A function-based boundary
condition can produce the same physical result.

## Hint 3: Required information

The new boundary-condition object must specify:

- the temperature variable;
- the right boundary;
- the prescribed value; and
- the boundary-condition type.

## Reference solution

This implementation uses a constant Dirichlet boundary condition.

!listing modules/heat_transfer/tutorials/training/fundamentals/step01/step01_solution.i caption=Reference Step 1 solution.

## Alternative solution

This implementation uses a function-based boundary condition.

!listing modules/heat_transfer/tutorials/training/fundamentals/step01/step01_solution_function.i caption=Alternative function-based solution.

Both implementations are valid because they produce the same sampled
temperature profile within the specified numerical tolerance.

## Boundary-temperature investigation

For this source-free, constant-conductivity problem,

!equation
T(L/2)=\frac{T(0)+T(L)}{2}.

| Left temperature | Right temperature | Midpoint temperature | Temperature gradient |
| -: | -: | -: | -: |
| 300 | 350 | 325 | 500 |
| 300 | 400 | 350 | 1000 |
| 300 | 450 | 375 | 1500 |

The gradient units are temperature per unit length. Increasing the right
boundary temperature increases both the midpoint and the positive gradient.

## Conductivity investigation

With the baseline boundary values, the temperature gradient is 1000. The
temperature samples remain unchanged when constant $k$ changes, but the heat
flux changes:

| Conductivity | Heat flux $q_x$ |
| -: | -: |
| 5 | -5000 |
| 10 | -10000 |
| 20 | -20000 |

The negative sign indicates heat flow in the negative `x` direction under the
stated sign convention.

## Reversed-boundary investigation

Reversing the endpoints gives a midpoint temperature of 350, exactly as in the
baseline case, but changes the gradient from 1000 to -1000. The complete CSV
profile distinguishes the two solutions even though a midpoint-only check does
not.

| Sample | Expected temperature |
| - | -: |
| `T_x000` | 400 |
| `T_x025` | 375 |
| `T_x050` | 350 |
| `T_x075` | 325 |
| `T_x100` | 300 |

!content pagination previous=tutorials/training/fundamentals/step01.md next=tutorials/training/fundamentals/step02.md
