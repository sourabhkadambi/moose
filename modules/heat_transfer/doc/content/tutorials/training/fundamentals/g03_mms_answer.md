# G3: Hints and Solutions

[Return to the exercise](tutorials/training/fundamentals/g03_mms.md).

## Hint 1: Deriving the source term, step by step

`T_mms(x) = 300 + 50*(x/L) + 40*sin(1.5*pi*x/L)`. Differentiating twice:

```
dT/dx = 50/L + 40*(1.5*pi/L)*cos(1.5*pi*x/L)
d2T/dx2 = 40*(-(1.5*pi/L)^2)*sin(1.5*pi*x/L)
```

The linear term `50*(x/L)` vanishes completely after two derivatives --
only the sinusoidal part ever contributes a source term. Substituting
into `k*d^2T/dx^2 + Q(x) = 0`:

```
Q(x) = -k*d^2T/dx^2 = k*(1.5*pi/L)^2*40*sin(1.5*pi*x/L)
```

With `k=10`, `L=0.1`: `Q(x) = 888264.3961 * sin(47.123890 * x)` --
exactly what `g03_start.i`'s `mms_source_fn` already provides.

## Hint 2: Why this specific manufactured solution, and not a simpler one

A simpler choice, like `T_mms = 300 + 100*sin(2*pi*x/L)`, would have been
easier to write down -- but `sin(2*pi*x/L)` is exactly zero at `x=0`,
`x=L/2`, AND `x=L`, which are exactly three of this exercise's five
standard sample points. A broken or missing source term could easily go
unnoticed if the sinusoidal part happens to vanish at every point you
check. The `1.5*pi/L` frequency used here was chosen specifically to
avoid this -- a real, if easy to overlook, pitfall when designing your
own MMS problems later.

## Reference values

!listing modules/heat_transfer/tutorials/training/fundamentals/g03/g03_start.i caption=G3 starting input file.

Full profile: 300.0000, 349.455181, 353.284271, 322.192663, 310.0000.

See `gold/PROVENANCE.md` for the full derivation and an independent FEM
verification showing convergence toward this exact manufactured value as
the mesh is refined.

!content pagination previous=tutorials/training/fundamentals/g03_mms.md next=tutorials/training/fundamentals/g04_conservation.md
