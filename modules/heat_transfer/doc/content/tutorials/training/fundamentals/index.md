# Heat Transfer Self-Guided Training

This training collection supports two approaches:

- Follow the common sequence if you are new to MOOSE heat-transfer modeling.
- Select an individual graduate or professional exercise if you already have
  the listed prerequisite knowledge.

Exercises marked **Planned** show the intended curriculum structure but have
not yet been populated.

## How to use this training

Each completed exercise provides:

- a physical problem and learning objective;
- a starting MOOSE input file;
- expected physical behavior;
- numerical output checks;
- hints and a reference solution; and
- links to relevant MOOSE objects and documentation.

Where CSV checking is available, run your completed MOOSE input and select the
resulting CSV file on the exercise page. The checker compares the physical
results rather than requiring one specific input-file implementation.

## Common foundation

These exercises introduce the principal components of a MOOSE heat-transfer
input and progressively add physical and numerical complexity.

| Exercise | Primary topic | Suggested prerequisite | Status |
|---|---|---|---|
| [Step 1: Steady One-Dimensional Conduction](tutorials/training/fundamentals/step01.md) | Conduction, fixed-temperature boundaries, postprocessors, and CSV validation | None | Available |
| [Step 2: Prescribed Heat Flux and Energy Balance](tutorials/training/fundamentals/step02.md) | Flux boundary conditions and heat balance | Step 1 | Planned |
| [Step 3: Volumetric Heat Generation](tutorials/training/fundamentals/step03.md) | Internal heat sources and peak temperature | Step 1 | Planned |
| [Step 4: Transient Heat Conduction](tutorials/training/fundamentals/step04.md) | Initial conditions, time derivatives, and time integration | Step 1 | Planned |
| [Step 5: Convection and Radiation](tutorials/training/fundamentals/step05.md) | Convective and radiative surface conditions | Steps 1 and 4 | Planned |
| [Step 6: Temperature-Dependent Conductivity](tutorials/training/fundamentals/step06.md) | Nonlinear materials and nonlinear solution methods | Steps 1 and 3 | Planned |

## Graduate track: verification and development

This track emphasizes numerical verification, convergence analysis, and MOOSE
application development. Learners may enter the track directly if they already
have the recommended background.

| Exercise | Primary topic | Suggested prerequisite | Status |
|---|---|---|---|
| [G1: Transient Conduction with an Analytic Solution](tutorials/training/fundamentals/g01_analytic_transient.md) | Error relative to an analytic transient solution | Step 4 | Planned |
| [G2: Mesh and Element-Order Convergence](tutorials/training/fundamentals/g02_convergence.md) | Spatial convergence and observed order of accuracy | G1 | Planned |
| [G3: Method of Manufactured Solutions](tutorials/training/fundamentals/g03_mms.md) | Formal code verification using MMS | G2 | Planned |
| [G4: Custom Heat-Source Kernel](tutorials/training/fundamentals/g04_custom_kernel.md) | C++ development, residuals, Jacobians, and testing | G2 or equivalent MOOSE experience | Planned |

## Professional track: engineering and nuclear applications

This track emphasizes engineering workflows, standardized benchmarks, nuclear
applications, and quality-assurance evidence. Experienced users may select an
individual exercise without completing the entire common sequence.

| Exercise | Primary topic | Suggested prerequisite | Status |
|---|---|---|---|
| [P1: Composite Multilayer Wall](tutorials/training/fundamentals/p01_composite_wall.md) | Multiple materials, interfaces, and thermal resistance | Step 1 | Planned |
| [P2: NAFEMS T3 Transient-Conduction Benchmark](tutorials/training/fundamentals/p02_nafems_t3.md) | Standardized benchmark and mesh sensitivity | Step 4 | Planned |
| [P3: Convection and Radiation Benchmark](tutorials/training/fundamentals/p03_convection_radiation.md) | Engineering surface boundary conditions | Step 5 | Planned |
| [P4: Fuel Pellet–Gap–Cladding Heat Transfer](tutorials/training/fundamentals/p04_fuel_rod_gap.md) | Axisymmetric fuel geometry and gap resistance | P1 and Step 5 | Planned |
| [P5: Heat-Transfer QA and Verification](tutorials/training/fundamentals/p05_qa_vv.md) | Requirements, gold files, TestHarness, and CIVET evidence | Any completed professional exercise | Planned |

## Browse by topic

### Boundary conditions

- [Fixed-temperature boundaries](tutorials/training/fundamentals/step01.md)
- [Prescribed heat flux](tutorials/training/fundamentals/step02.md)
- [Convection and radiation](tutorials/training/fundamentals/step05.md)
- [Engineering convection and radiation benchmark](tutorials/training/fundamentals/p03_convection_radiation.md)

### Heat sources and nonlinear materials

- [Volumetric heat generation](tutorials/training/fundamentals/step03.md)
- [Temperature-dependent conductivity](tutorials/training/fundamentals/step06.md)
- [Custom heat-source kernel](tutorials/training/fundamentals/g04_custom_kernel.md)

### Transient analysis

- [Transient heat conduction](tutorials/training/fundamentals/step04.md)
- [Transient analytic verification](tutorials/training/fundamentals/g01_analytic_transient.md)
- [NAFEMS T3 transient benchmark](tutorials/training/fundamentals/p02_nafems_t3.md)

### Verification and convergence

- [Transient analytic verification](tutorials/training/fundamentals/g01_analytic_transient.md)
- [Mesh and element-order convergence](tutorials/training/fundamentals/g02_convergence.md)
- [Method of Manufactured Solutions](tutorials/training/fundamentals/g03_mms.md)
- [NAFEMS T3 benchmark](tutorials/training/fundamentals/p02_nafems_t3.md)
- [Heat-transfer QA and verification](tutorials/training/fundamentals/p05_qa_vv.md)

### Multiple materials and nuclear applications

- [Composite multilayer wall](tutorials/training/fundamentals/p01_composite_wall.md)
- [Fuel pellet–gap–cladding heat transfer](tutorials/training/fundamentals/p04_fuel_rod_gap.md)

### MOOSE application development

- [Custom heat-source kernel](tutorials/training/fundamentals/g04_custom_kernel.md)
