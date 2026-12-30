# Report notes

Working notes for the project report: decisions, results and open questions, with
their sources. Reference values come from
[`t-junction/targetConditions.json`](../t-junction/targetConditions.json)
(Walker et al. 2010).

Last updated: 2026-12-30

## 1. Flow conditions

| Quantity | Value | Source |
|---|---|---|
| Pipe diameter D | 0.05 m | Walker 2010, simulation set-up (the abstract says 51 mm) |
| Bulk velocity U | 0.5 m/s | Walker cases 1–7, both inlets |
| Kinematic viscosity ν | 1.004×10⁻⁶ m²/s | water at 20 °C, same as in Fluent; not given in the paper |
| Reynolds number U·D/ν | 24 900 | calculated, turbulent |

Hand estimates for developed pipe flow (Blasius):

| Quantity | Formula | Value |
|---|---|---|
| Friction factor f | 0.316 · Re^(−0.25) | 0.0252 |
| Friction velocity u_τ | U · √(f/8) | 0.028 m/s |
| Wall distance at y⁺ = 30 | y⁺ · ν / u_τ | 1.07 mm, so a wall cell of about 2.1 mm |
| Wall distance at y⁺ = 1 | y⁺ · ν / u_τ | 0.036 mm, so a wall cell of about 0.07 mm |

**Point for the report:** at this Reynolds number, wall functions (y⁺ ≥ 30) allow
only about 12 equal cells across the radius. This limits the resolution of the
k-ε mesh. A mesh with y⁺ ≈ 1 needs grading towards the wall.

## 2. Precursor pipe: set-up

Purpose: velocity and turbulence profiles for the two T-junction inlets.

- **Solver:** OpenFOAM 14, `foamRun` with `incompressibleFluid`, steady state
  (SIMPLE).
- **Turbulence model:** standard k-ε with wall functions (`nutkWallFunction`,
  `kqRWallFunction`, `epsilonWallFunction`).
- **Schemes:** `linearUpwind` for U, `limitedLinear 1` for k and ε.
- **Stopping limits (initial residuals):** p, k, ε below 10⁻⁴; U below 10⁻³. This
  is looser than Walker's RMS target of 10⁻⁵, and the residuals are defined
  differently.
- **Mesh:** `blockMesh` O-grid with a square core and four outer blocks. Each
  cross-section has 384 cells: 12 × 12 in the core and 4 × (12 × 5) around it. The
  wall cells are 2.25 mm (core corners) to 3.06 mm (side middles) thick.

| Boundary | U | p | k | ε |
|---|---|---|---|---|
| inlet | 0.5 m/s, uniform | zero gradient | 9.375×10⁻⁴ m²/s² | 7.9×10⁻³ m²/s³ |
| outlet | zero gradient | 0 | zero gradient | zero gradient |
| walls | no slip | zero gradient | wall function | wall function |

Inlet turbulence follows Walker (TI = 5 %, μ_t/μ = 10): k = 1.5 (TI·U)²,
ν_t = 10 ν, ε = 0.09 k²/ν_t.

| Case | Length | Cells along the pipe | Cell length | Total cells | Iterations |
|---|---|---|---|---|---|
| `pipe-precursor` | 18D = 0.9 m | 180 | 5 mm | 69 120 | 195 |
| `pipe-precursor-long` | 60D = 3.0 m | 300 | 10 mm | 115 200 | 165 |

Both meshes pass `checkMesh` (max. non-orthogonality 28.6°, max. skewness 0.43).
The iteration counts are not comparable: the first case started from U = 0, the
second from U = 0.5 m/s. Both cases are in `mesh-tests/`, which is not in Git.

## 3. Precursor pipe: checks (18D)

| Check | Simulation | Hand calculation | Difference |
|---|---|---|---|
| Flow rate | 9.790×10⁻⁴ m³/s | 9.817×10⁻⁴ (πR²U) | −0.3 % |
| Pressure drop Δp/ρ | 0.0581 m²/s² | 0.0566 (f · L/D · U²/2) | +2.6 % |
| y⁺ at the wall | 20–40, average 35 | 31–43 | see below |

- **Flow rate:** slightly low because straight cell edges cut off part of the
  circle.
- **Pressure drop:** the hand value assumes developed flow over the whole length,
  while the simulation includes the inlet region. In the developed part of the 60D
  pipe (40D–58D), the pressure gradient gives f = 0.0237, which is 6 % below
  Blasius. The close agreement over 18D is therefore partly a coincidence.
- **y⁺:** values below 30 occur mainly in the first one to two diameters, where the
  flow has not yet adjusted to the wall. Further downstream y⁺ is about 30–39.

## 4. Is the flow developed after 18D?

**No.** Values on the pipe axis in the 60D pipe:

| x/D | U (m/s) | k (10⁻³ m²/s²) |
|---|---|---|
| 18 | 0.604 | 0.06 |
| 23.5 (peak) | 0.622 | – |
| 30 | 0.605 | 0.88 |
| 40 | 0.592 | 0.95 |
| 50 | 0.591 | 0.89 |
| 60 | 0.592 | 0.86 |

- **Up to about 24D:** the wall layers grow inwards and the undisturbed core speeds
  up.
- **After that:** the layers meet, k in the centre rises more than tenfold, and the
  stronger mixing slows the centre down again.
- **From about 40D:** the axis velocity stays within about 0.2 %. k still drifts
  slightly.

**Points for the discussion:**
- Walker et al. state that the profile is developed after about 10D and take it at
  18D. Our k-ε result does not support this.
- The experiment had inlet lengths of 31D (main) and 11D (branch), so its inflow
  may not have been fully developed either. The upstream conditions differ from
  ours, so this is only an indication.

**Axial cell length:** at 18D, both pipes give U = 0.604 m/s on the axis, although
the cells are 5 mm and 10 mm long. The result does not depend noticeably on the
axial cell length. The cross-section mesh has not been varied yet.

## 5. Comparison with the Fluent profile

Fluent profile: `T-junction-Ansys/main_inlet_U0p5.prof` (not in Git).

| r/R | U 18D | U 60D | U Fluent | k 18D | k 60D | k Fluent |
|---|---|---|---|---|---|---|
| 0.05 | 0.604 | 0.592 | 0.610 | 0.07 | 0.86 | 0.08 |
| 0.2 | 0.602 | 0.587 | 0.603 | 0.13 | 0.94 | 0.26 |
| 0.4 | 0.583 | 0.570 | 0.578 | 0.57 | 1.18 | 0.81 |
| 0.6 | 0.540 | 0.539 | 0.538 | 1.27 | 1.53 | 1.44 |
| 0.7 | 0.512 | 0.515 | 0.512 | 1.63 | 1.76 | 1.72 |
| 0.8 | 0.474 | 0.480 | 0.478 | 1.98 | 2.05 | 1.99 |
| 0.9 | 0.415 | 0.422 | 0.423 | 2.24 | 2.31 | 2.24 |

U in m/s, k in 10⁻³ m²/s².

- U at 18D agrees with Fluent within 2 % at these radii.
- k agrees well near the wall. The largest relative difference is around
  r/R = 0.2, where k is small and changes steeply.
- The low k in the centre suggests that the Fluent profile is not fully developed
  either.

## 6. T-junction: first mesh (test mesh)

Purpose: test the set-up and the mapped inlets, not for final results.

- **Geometry:** `t-junction/geometry.geo`, two joined cylinders with D = 0.05 m.
  Main pipe 6D before and 6D after the junction, branch 6D (0.3 m), measured from
  the pipe axes. The origin is where the axes cross.
- **Mesh:** Gmsh tetrahedra of size D/8 = 6.25 mm, no wall layers, 34 006 cells.
- **Quality:** max. non-orthogonality 68.7° (pipe O-grid: 28.6°), max. skewness
  0.81. `checkMesh` passes.
- **Limits:** without wall layers, the wall distance of the first cell centre
  varies from cell to cell, so y⁺ is not controlled. Final runs need a mesh with
  wall layers.

### First flow result on the test mesh (2026-12-29)

- **Set-up:** k-ε with wall functions, 18D profiles from the precursor pipe mapped
  onto both inlets (`timeVaryingMappedFixedValue`; the branch profile is rotated by
  −90° about z).
- **Changes from the pipe settings, needed for convergence on tetrahedra:** limited
  gradient for U, first-order upwind for k and ε, limited non-orthogonal correction
  (0.5), relaxation factors 0.7, residual limit for p 5×10⁻⁴.
- **Convergence:** 271 iterations.

| Patch | Flow rate (m³/s) |
|---|---|
| mainInlet | 9.735×10⁻⁴ in |
| branchInlet | 9.736×10⁻⁴ in |
| outlet | 1.9471×10⁻³ out |

- **Mass balance:** closed to within 0.01 %. The inflow is 0.8 % below πR²U, because
  the coarse mesh does not fill the circle completely.
- **Mean speed at the outlet:** 0.99 m/s, twice the inlet speed.
- **Backflow:** on the upper wall behind the branch, from the corner (x/D = 0.5) to
  x/D ≈ 2. Walker's profile at x/D = 1 lies inside it, x/D = 3 and 5.3 behind it.
- **y⁺:** 23–243, average 55.
- **Use:** a check of the set-up only. The mesh is coarse, has no wall layers, and
  has not been tested for mesh independence.

### Scalar mixing on the test mesh (2026-12-30)

- **Set-up:** passive scalar θ (main inlet 1, branch 0) with the `scalarTransport`
  function, D = ν_t / Sc_t, Sc_t = 0.9, molecular diffusion neglected as in Walker.
  First-order upwind for θ.
- **Outlet:** area average 0.486. Weighted by flow rate it is 0.500, as expected for
  equal inflows of 0 and 1.
- **Boundedness:** θ stays between 0 and 1. Limited second-order schemes gave values
  from −0.18 to 1.28 on this mesh.
- **Pitfalls:** `residualControl` does not watch θ, so its residual has to be checked
  in the log. Starting from θ = 0.5 can look like a correct outlet value.
- **Use:** not for comparison with Walker yet. Upwind and the coarse mesh add
  artificial mixing.

## 7. T-junction: snappyHexMesh mesh, first-order schemes (2026-12-30)

Case `t-junction-snappy/`. Same k-ε set-up, inlet profiles and schemes as the test
mesh (first-order upwind for k, ε and θ).

- **Mesh:** 2.5 mm cubes, one wall layer of 2.25 mm on 100 % of the wall, 130 532
  cells. Max. non-orthogonality 48.1° (average 4.0°), max. skewness 0.89.
- **Convergence:** 252 iterations, mass balance closed. Inflow 0.4 % below πR²U.
- **y⁺:** 20–117, average 42.

Mean absolute difference of θ on Walker's lines (z = 1.5 mm; Walker's y axis is
mirrored):

| x/D | Tet mesh to experiment | Snappy to experiment | Tet mesh to Walker k-ε | Snappy to Walker k-ε | Walker k-ε to experiment |
|---|---|---|---|---|---|
| 1 | 0.04 | 0.03 | 0.10 | 0.07 | 0.06 |
| 3 | 0.08 | 0.07 | 0.22 | 0.09 | 0.14 |
| 5.3 | 0.04 | 0.14 | 0.24 | 0.10 | 0.24 |

**Finding:** on the better mesh, the curves move towards Walker's k-ε at all three
positions. At x/D = 5.3, the good agreement of the coarse mesh with the experiment
disappears. It came from numerical diffusion hiding that k-ε predicts too little
mixing.

## 8. T-junction: second-order schemes (2026-12-30)

Same case and mesh as section 7, continued from iteration 252 with `limitedLinear 1`
for k and ε and `limitedLinear01 1` for θ. U already used `linearUpwind`.

- **Convergence:** at iteration 585, so 333 more iterations. Last initial residual
  of θ: 3.4×10⁻⁴.
- **Flow rates:** 9.781×10⁻⁴ m³/s in at each inlet, 1.9562×10⁻³ m³/s out.
- **y⁺:** 20–120, average 42.
- **θ:** −0.001 to 1.011, so slightly outside 0 to 1. Area average at the outlet
  0.480.

Mean absolute difference of θ on Walker's lines:

| x/D | To experiment, first order | To experiment, second order | To Walker k-ε, first order | To Walker k-ε, second order |
|---|---|---|---|---|
| 1 | 0.034 | 0.044 | 0.071 | 0.065 |
| 3 | 0.067 | 0.084 | 0.087 | 0.068 |
| 5.3 | 0.142 | 0.152 | 0.101 | 0.091 |

Difference from Walker's k-ε, split by side (Walker's axis: y < 0 is the branch
side):

| x/D | y < 0, first order | y < 0, second order | y > 0, first order | y > 0, second order |
|---|---|---|---|---|
| 1 | 0.053 | 0.082 | 0.089 | 0.048 |
| 3 | 0.066 | 0.021 | 0.108 | 0.115 |
| 5.3 | 0.117 | 0.082 | 0.085 | 0.100 |

**Findings:**
- On average, the results move further towards Walker's k-ε and away from the
  experiment, at all three positions. The change is smaller than the one between
  the two meshes.
- The shift is not uniform. At x/D = 3 and 5.3, the branch side (y < 0) gets closer
  to Walker and the other side (y > 0) moves slightly away. At x/D = 1 it is the
  other way round.
- At x/D = 1 and y < −10 mm, inside the backflow zone, Walker's k-ε has θ ≈ 0.10–0.13
  and the experiment 0.05–0.08. Ours is about 0.01, so almost no main water reaches
  this zone. The reason is not known yet.

**Possible reasons for the remaining difference from Walker's k-ε:**
- Mesh: 130 532 cells here, 783 360 in Walker's case 4. Mesh independence has not
  been shown.
- Wall treatment: wall functions with y⁺ of about 42 here, y⁺ < 10 in Walker.
- Code and schemes: CFX with "high resolution" advection in Walker.

## 9. Decisions

| Date | Decision | Reason |
|---|---|---|
| 2026-12-29 | Use the 18D profile at both T-junction inlets | Same sampling position as Walker, and close to the Fluent profile |
| 2026-12-30 | Do not use the tetrahedral mesh for results | Its agreement with the experiment comes from numerical diffusion |
| 2026-12-30 | Use second-order schemes on the snappy mesh | Less numerical diffusion, and stable on this mesh |
| – | Share one mesh between OpenFOAM and Fluent | Agreed in the group; which mesh is still open |

## 10. Open questions

- [x] Fluent precursor settings: k-ε, at least 18D long, TI = 5 %, μ_t/μ = 10. The exact
      length and sampling position would still be useful for section 5.
- [ ] Run the T-junction once with the 60D profile, to show how much the inlet
      profile affects the mixing?
- [ ] Viscosity: μ = 1.003×10⁻³ Pa·s with ρ = 998.2 kg/m³ gives ν = 1.005×10⁻⁶ m²/s,
      while OpenFOAM uses 1.004×10⁻⁶ (0.1 % lower). Negligible, but state the same
      values for both codes in the report.
- [ ] Why does almost no main water reach the backflow zone at x/D = 1?
- [ ] Vary the cross-section mesh of the pipe?

## 11. Figures to prepare

- [ ] Cross-section of the O-grid mesh
- [ ] Axis velocity over x/D for the 60D pipe, with 18D marked
- [ ] Profiles of U and k over r/R: 18D, 60D and Fluent
- [x] θ profiles, both meshes: `compare_tetrah_and_snappy.png`
- [x] θ profiles with second-order schemes: `withGausslimitedLinear.png` (made with
      `plot_theta.py`)
- [ ] Slice of θ and of U_x at z = 0
- [ ] Velocity profiles against Walker Fig. 11
