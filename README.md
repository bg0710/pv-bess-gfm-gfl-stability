# Small-Signal Stability of PV–BESS Microgrids with Grid-Forming / Grid-Following Inverters

**Bhargab Gogoi** and **Aarhan Aadib Hussain** · M.Tech (Smart Electric Grid), NIT Warangal · Group term paper, *Microgrid Dynamics and Control*, 2026

Project page: https://bg0710.github.io/projects/pv-bess.html

![Stability boundary map](figures/fig13.png)
*Best operating mode (all-GFL / hybrid / all-GFM) of a 20-kVA PV–BESS plant over grid strength (SCR) and PV share, for a 20-Hz (left) and 50-Hz (right) PLL. × marks points where all-GFL is unstable.*

---

## What this is

PV and battery inverters get their dynamics from their controllers, not from rotating mass. This project asks: **for a PV–BESS plant, when should the inverters run grid-following (GFL), grid-forming (GFM), or hybrid (BESS-GFM + PV-GFL)?** And how does the answer depend on grid strength, PV share, virtual inertia, damping and PLL bandwidth?

The repository contains:

- an averaged **state-space model** of GFM (droop / VSG) and GFL (SRF-PLL) inverters with LCL filters and an RL network, for islanded and grid-tied systems;
- **eigenvalue, participation-factor, sensitivity and dq-impedance (generalized Nyquist) analysis** of that model;
- an independent **three-phase Simscape Electrical circuit** of a single GFL inverter, used to check the state-space model.

## Key results

| Result | Value |
|---|---|
| Benchmark droop mode (Pogaku et al. topology, all GFM) | 7.69 Hz, ζ = 0.184 (paper reports ≈ 7.2 Hz) |
| GFL weak-grid limit, single 10-kVA inverter, with voltage feed-forward | SCR ≈ 8.6 (≈ 3.1 without feed-forward) |
| Same limit if the benchmark's 1-kΩ virtual bus resistor is used | SCR 5 → **the virtual resistor hides the instability** |
| Simscape circuit vs eigenvalue model | SCR 10: −1.9 vs −1.86 s⁻¹ · SCR 6: +6.2 vs +5.1 s⁻¹ |
| Generalized Nyquist criterion vs eigenvalue count | agrees in 12 / 12 cases |
| Hybrid plant, 20-Hz PLL, GFM BESS = 10 % of rating | stable down to SCR 1.5 |
| Strongest single parameter at the stability limit | PLL bandwidth (unstable above ≈ 52 Hz at SCR 8, 90 % PV) |

**Design guidelines (from this model):** run all-GFL in strong grids (SCR > ~20); make the BESS grid-forming in weak grids; keep the PV PLL slow (10–20 Hz); tune virtual inertia and damping together (H ≈ 5–10 s, D ≈ 100–200 pu); avoid several high-droop GFM units on a stiff grid.

## Repository structure

```
pv-bess-gfm-gfl-stability/
├── matlab/
│   ├── run_01_validation.m … run_05_boundary_map.m   analysis scripts (run in order)
│   ├── build_simulink_validation.m                   Simulink model of the same equations
│   ├── model.slx                                     three-phase Simscape validation circuit
│   ├── plot_circuit.m                                plots the Simscape run
│   ├── mg_*.m                                        model, solver and analysis functions
│   └── README.md                                     detailed notes on every file
├── figures/           figures used in the paper (fig01–fig13) + Simulink screenshot
└── docs/
    └── references.bib
```

## How to reproduce the results

Set `matlab/` as the MATLAB current folder and run the scripts in order. Generated figures go to
`matlab/figures/`, data to `matlab/results/`. The analysis scripts need **base MATLAB only**
(own Newton solver; no Optimization or Control System Toolbox).

| Script | What it does | Paper |
|---|---|---|
| `run_01_validation.m` | All-GFM benchmark vs Pogaku et al.; linear vs nonlinear +5 % load step | Table II, Fig. 3 |
| `run_02_basecase.m` | Case A eigenvalues and participation factors; Cases A/B/C compared | Table IV, Figs. 6–7 |
| `run_03_sweeps.m` | Droop-gain sweep; PLL sweep on a weak feeder; hybrid-plant sensitivity λ = f(H, D, f_PLL, P_BESS) | Figs. 8, 9, 12 |
| `run_04_scr_impedance.m` | SCR sweep of a single GFL/GFM inverter; dq admittance; generalized Nyquist vs eigenvalues | Table V, Figs. 10–11 |
| `run_05_boundary_map.m` | Best operating mode over SCR × PV share, f_PLL = 20 and 50 Hz (a few minutes) | Fig. 13 |
| `build_simulink_validation.m` | Builds a Simulink model of the same equations and repeats the load step | Sec. IV-B |
| `model.slx` + `plot_circuit.m` | Three-phase Simscape circuit; ripple decay/growth after the grid is weakened | Table III, Fig. 5 |

## Requirements

- MATLAB **R2025a** (the model was saved in R2025a; older releases may not open it)
- Simscape Electrical (Specialized Power Systems), only for `model.slx`
- Simulink, only for `model.slx` and `build_simulink_validation.m`

## Simscape validation circuit

![Validation circuit](figures/fig04.png)

`matlab/model.slx` builds the single GFL inverter of the study as a three-phase circuit, so the filter, network and grid are solved by the circuit simulator, independently of the state-space equations.

- Three controlled voltage sources represent the averaged inverter and feed the L<sub>f</sub>–C<sub>f</sub>–L<sub>c</sub> filter.
- The grid is a 380-V source with internal impedance for SCR 20. A breaker in parallel with `Zextra` opens at **t = 1.2 s**, weakening the grid to SCR 10 or SCR 6 (two `Zextra` blocks are provided; connect the one you want).
- The controller (SRF-PLL, P/Q loops, current loop with voltage feed-forward, start-up) runs in a MATLAB Function block `ctrl`, which calls `mg_sl_gfl_ctrl.m`. Its eight states are held by the Integrator block.
- The PLL locks in the first 0.2 s, then the power ramps to 8 kW. Solver: `ode23tb`, max step 20 µs.

**To run:** set `matlab/` as the current folder, open `model.slx`, connect either `Zextra SCR10` or `Zextra SCR6` in parallel with the breaker, and run (stop time 2.5 s; 1.6 s for SCR 6, since the unstable case diverges). Then type `plot_circuit`. The algebraic-loop warning during start-up (t < 0.2 s, while the PLL locks) is harmless.

![Simscape results](figures/fig05.png)
*Grid weakened at 1.2 s: to SCR 10 the disturbance decays (top); to SCR 6 it grows (bottom).*

## Model and methods (summary)

- **GFM unit (BESS):** filtered P–ω / Q–V droop + PI voltage and current loops, 13 states. Equivalent to a VSG with H ≈ 5.3 s, D ≈ 334 pu.
- **GFL unit (PV):** SRF-PLL + PI power loops + PI current loop with capacitor-voltage feed-forward, 14 states.
- **Network:** RL branches in a common DQ frame; bus voltages from a 1-µF shunt capacitance per bus (not a virtual resistor).
- **Operating point:** stiff time-domain simulation from flat start, refined by damped Newton iterations; A = ∂f/∂x by central differences.
- **Analysis:** eigenvalues and damping ratios, participation factors, continuation sweeps, 2×2 dq admittance with the generalized Nyquist criterion (sweep to 100 kHz).

Parameters (10-kVA unit): 380 V, 50 Hz; L<sub>f</sub> = 1.35 mH, C<sub>f</sub> = 50 µF, L<sub>c</sub> = 0.35 mH; m<sub>p</sub> = 9.4×10⁻⁵ rad/(s·W), n<sub>q</sub> = 1.3×10⁻³ V/var, ω<sub>c</sub> = 31.41 rad/s; K<sub>pv</sub> = 0.05, K<sub>iv</sub> = 390; K<sub>pc</sub> = 10.5, K<sub>ic</sub> = 16 000; f<sub>PLL</sub> = 20 Hz, ζ = 0.707.

## Limitations

Averaged inverter models (no PWM or sampling delay), ideal DC links, balanced network, no converter current limits. The stability boundaries are small-signal results, not guarantees for large disturbances.

## Citation

If you use this work, please cite:

```
B. Gogoi and A. A. Hussain, "Small-Signal Stability of PV–BESS Microgrids with Grid-Forming/Grid-Following
Inverters," Term paper, Microgrid Dynamics and Control, M.Tech (Smart Electric Grid),
National Institute of Technology Warangal, 2026.
```

## License

Code is released under the [MIT License](LICENSE).

## Contact

Bhargab Gogoi · gogoibhargab77@gmail.com
