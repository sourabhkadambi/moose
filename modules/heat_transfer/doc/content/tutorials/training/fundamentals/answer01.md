# Step 1: Hints and Solutions

[Return to the exercise](tutorials/training/fundamentals/step01.md).

## Hint 1: Physics

A second boundary condition is required to determine the steady temperature
profile uniquely.

The required physical condition is

\[
T(x=0.1)=400.
\]

## Hint 2: MOOSE system

Boundary conditions are defined inside the `[BCs]` block.

A prescribed temperature can be imposed using `DirichletBC`. Alternatively, a
function-based boundary condition can produce the same physical result.

## Hint 3: Required information

The boundary condition must specify:

- the temperature variable;
- the right boundary;
- the prescribed value or function; and
- the appropriate boundary-condition type.

## Reference solution

!listing modules/heat_transfer/tutorials/training/fundamentals/step01/step01_solution.i
         caption=Reference implementation using a constant Dirichlet boundary condition.

## Alternative solution

!listing modules/heat_transfer/tutorials/training/fundamentals/step01/step01_solution_function.i
         caption=Alternative implementation using a function-based boundary condition.

Both implementations are valid because they produce the same sampled
temperature profile within the specified numerical tolerance.

!content pagination previous=tutorials/training/fundamentals/step01.md next=tutorials/training/fundamentals/step02.md use_title=True
