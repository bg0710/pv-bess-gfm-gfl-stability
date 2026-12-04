# MATLAB code — Small-Signal Stability of PV–BESS Microgrids with GFM/GFL Inverters

Averaged dq-frame state-space model of grid-forming (GFM) and grid-following (GFL)
inverters, numerical linearization, eigenvalues, participation factors, sensitivity
sweeps, dq-impedance analysis with the generalized Nyquist criterion, and a
GFL/hybrid/GFM stability boundary map.

The analysis scripts (`run_01` … `run_05`) need only base MATLAB (own Newton solver;
no Optimization or Control System Toolbox). `build_simulink_validation.m` needs Simulink;
the circuit model `model.slx` (in this folder) needs Simscape Electrical (Specialized Power Systems).
Tested with MATLAB R2025a.

## How to run
Set this folder as the MATLAB current folder and run the scripts in order.
Figures are written to `figures/`, data to `results/`.

| Script | What it does | Term paper |
|---|---|---|
| `run_01_validation.m` | All-GFM benchmark vs Pogaku et al. (2007); linear vs nonlinear +5 % load step | Table II, Fig. 3 |
| `run_02_basecase.m` | Case A eigenvalues and participation factors; comparison of Cases A/B/C | Table IV, Figs. 6–7 |
| `run_03_sweeps.m` | Droop-gain sweep (Case B); PLL sweep on a weak feeder; hybrid-plant sensitivity λ = f(H, D, f_PLL, P_BESS) | Figs. 8, 9, 12 |
| `run_04_scr_impedance.m` | SCR sweep of a single GFL/GFM inverter; dq admittance; generalized Nyquist vs eigenvalues | Table V, Figs. 10–11 |
| `run_05_boundary_map.m` | Best operating mode over SCR × PV share for f_PLL = 20 and 50 Hz (takes a few minutes) | Fig. 13 |
| `build_simulink_validation.m` | Builds a Simulink model of the same equations and repeats the load step | Section IV-B |
| `plot_circuit.m` | Plots the Simscape circuit run and prints the power-ripple decay/growth | Table III, Fig. 5 |

## Simscape circuit (`model.slx`)
`model.slx` is the three-phase circuit of one 10 kVA GFL inverter (block diagram:
`../figures/fig04.png`). Its MATLAB Function block calls `mg_sl_gfl_ctrl.m`, which
uses `mg_params.m` and `mg_pll_gains.m`; all are in this folder, so set this folder as the
current folder before running.

1. Connect either `Zextra SCR10` or `Zextra SCR6` in parallel with the breaker.
2. Run the model (stop time 2.5 s; 1.6 s for SCR 6, since the unstable case diverges).
3. Type `plot_circuit`.

| Grid after the step at 1.2 s | Eigenvalue model | Simscape result |
|---|---|---|
| SCR 10 (Zextra R = 0.07184 Ω, L = 2.28679 mH) | σ = −1.86 s⁻¹ | ripple 24 → 19 → 15 → 13 W per 0.1 s, σ ≈ −1.9 s⁻¹ (stable) |
| SCR 6 (Zextra R = 0.16763 Ω, L = 5.33585 mH) | σ = +5.1 s⁻¹ | ripple 66 → 114 → 234 → 424 W per 0.1 s, σ ≈ +6.2 s⁻¹ (unstable) |

The algebraic-loop warning during start-up (t < 0.2 s, controller follows the measured
voltage while the PLL locks) is harmless.

## Test systems
* **Islanded microgrid** (topology of Pogaku et al.): 3 buses, two RL lines, RL loads at buses 1 and 3.
  Unit 1 = BESS (GFM droop, frame reference); units 2, 3 = PV (GFL: SRF-PLL, PQ PI, current PI).
  Case A = GFM+GFL+GFL (base), Case B = GFM+GFL+GFM, Case C = all GFM.
* **Single inverter on an infinite bus** (`mg_single`): SCR and impedance study.
* **Grid-tied PV–BESS plant** (`mg_plant`): 20 kVA shared between PV and BESS according to the
  PV share, each unit on a short cable to the PCC; SCR on plant rating; modes all-GFL / hybrid / all-GFM.

GFM inertia and damping: droop with a power filter is equivalent to a VSG with
H = ω0 / (2 S m_p ω_c) and D = ω0 / (S m_p); the base droop (m_p = 9.4e-5, ω_c = 31.41 rad/s)
gives H ≈ 5.3 s and D ≈ 334 pu (`mg_droop2HD`, `mg_HD2droop`).

## Main results
* All-GFM benchmark: least-damped mode 7.69 Hz, ζ = 0.184 (Pogaku et al. report ≈ 7.2 Hz).
* +5 % load step: linear and nonlinear BESS power agree within 11.5 W of a 261.4 W change.
* Case A: PV power-loop modes 2.2–2.4 Hz (ζ ≈ 0.85), PLL modes 14 Hz (ζ ≈ 0.70),
  BESS voltage-loop modes 309 Hz (ζ 0.10) and 370 Hz (ζ 0.15).
* Case B droop sweep: droop mode 3.9 → 13.8 Hz, unstable above m_p ≈ 7.3e-4.
* Weak feeder: PLL-mode damping 0.50 (20 Hz) → 0.22 (100 Hz) → 0.13 (175 Hz).
* Single inverter: GFL with voltage feed-forward stable at SCR 9, unstable at SCR 8;
  without feed-forward limit ≈ SCR 3.1; GFM unstable for SCR ≥ 100.
* Generalized Nyquist criterion matches the eigenvalue count in all 12 cases;
  eigenloci cross the real axis at −0.96 (SCR 9) and −1.08 (SCR 8).
* Boundary map: all-GFL unstable for SCR ≤ 6 (20 Hz PLL) / SCR ≤ 10 (50 Hz PLL); hybrid best in
  weak grids, all-GFL in strong grids; all-GFM best only at 90 % PV with a 50 Hz PLL (SCR ≤ 10).
* Hybrid plant on its stability limit (SCR 8, 90 % PV, 50 Hz PLL, 268 Hz mode): unstable for
  H < 4.7 s, D > 380 pu or f_PLL > 52 Hz; BESS power 0–1.6 kW has almost no effect.

## Assumptions
Averaged converter models (no switching), ideal DC links (BESS stiff, PV constant power),
balanced three-phase system, no PWM/sampling delay, no current limiting.
Each bus has a 1 µF shunt capacitance (`cfg.Cb`); modes above 2 kHz (bus-capacitor resonance
near 9 kHz) are outside the averaged model's range and are excluded. Setting `cfg.Cb = 0`
reverts to the 1 kΩ virtual bus resistor of Pogaku et al., which overstates GFL weak-grid
stability (limit SCR 5 instead of 8.6).

## Files
| File | Purpose |
|---|---|
| `mg_params` | Base inverter and controller parameters |
| `mg_pll_gains` | PLL gains from bandwidth and damping |
| `mg_HD2droop`, `mg_droop2HD` | VSG (H, D) ↔ droop (m_p, ω_c) conversion |
| `mg_scale` | Per-unit scaling of a unit to another rating |
| `mg_microgrid`, `mg_single`, `mg_plant` | Build the three test systems |
| `mg_build` | State indexing and state names |
| `mg_inv_f`, `mg_inv_out` | GFM/GFL inverter equations; output current and frequency |
| `mg_f` | Complete model ẋ = f(x): inverters, lines, loads, bus capacitances |
| `mg_x0`, `mg_opoint` | Initial guess and operating point (ode15s + damped Newton) |
| `mg_jac` | Numerical Jacobian (central differences) |
| `mg_modal` | Eigenvalues, frequencies, damping ratios, participation factors |
| `mg_continue` | Parameter continuation for sweeps |
| `mg_inv_ss` | Inverter state-space model for the dq admittance |
| `mg_sl_wrapper` | Model function used by the Simulink validation model |
| `mg_sl_gfl_ctrl` | Three-phase GFL controller used in the Simscape circuit |
| `mg_light`, `mg_savefig`, `mg_savemat` | White figure style, figure and result saving |
