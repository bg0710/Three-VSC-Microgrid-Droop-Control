# Three-VSC Islanded Microgrid: Droop and Distributed Secondary Control

MATLAB/Simulink (Simscape Electrical) model of an **islanded AC microgrid with three parallel voltage-source converters** under decentralized P–f and Q–V droop control. Each VSC is a switched 10-kHz bridge with cascaded dq voltage/current PI control. The project covers:

1. **Single-inverter V/f control:** cascaded voltage and current loops and their gain design.
2. **Droop-based power sharing:** three VSCs responding to a 6.3 kW + 1 kVAr load step.
3. **Droop-gain stability study:** a scripted sweep of m<sub>p</sub> and n<sub>q</sub> to find where the microgrid becomes unstable.
4. **Distributed secondary control:** a consensus-based controller, with no central controller, that restores 50 Hz and the average voltage while sharing P and Q equally.

**Project page:** https://bg0710.github.io/projects/three-vsc.html · **Technical report:** [docs/Three_VSC_Microgrid_Technical_Report.pdf](docs/Three_VSC_Microgrid_Technical_Report.pdf)

![Frequency and active power during the load step](figures/08_frequency_active_power.png)

## Key results

| Result | Value |
|---|---|
| Single inverter, 10-kW load | ≈ 311 V peak (220 V RMS), ≈ 21 A peak, 50 Hz, balanced |
| Active-power sharing (m<sub>p</sub> = 6×10⁻⁵) | equal: ≈ 6 kW → ≈ 8 kW per VSC when the 6.3-kW load connects at 0.2 s |
| Steady frequency after the step | ≈ 49.94 Hz, matching m<sub>p</sub>·P = 6×10⁻⁵ × 6 kW → 0.057 Hz droop |
| Reactive-power sharing | unequal during the step: the VSC nearest the switched load carries ≈ 1.15 kVAr vs 0.5–0.7 kVAr |
| Distributed secondary control (load on) | **50.000 Hz**, average voltage **≈ 311.1 V**, ≈ 8.05 kW and ≈ 850 VAr per VSC |
| Droop-gain sweep | well damped for m<sub>p</sub> = 5–7×10⁻⁵ (n<sub>q</sub> = 3–5×10⁻³); unstable from m<sub>p</sub> ≈ 9×10⁻⁵ (n<sub>q</sub> = 7×10⁻³) |

## Repository structure

```text
Three-VSC-Microgrid-Droop-Control/
├── model/
│   ├── mgdc_exp3.slx              three-VSC microgrid with primary droop (Simscape Electrical, R2025a)
│   ├── distributed_secondary_control.slx   same microgrid with distributed secondary control
│   └── run_droop_gain_sweep.m     runs the model for a series of droop gains and plots f, P, V, Q
├── figures/                       model diagrams (01–06), droop results (07–12), secondary control (13–17)
└── docs/
    ├── MODEL_NOTES.md             every parameter, load and logged signal in the model
    ├── Three_VSC_Microgrid_Technical_Report.pdf   full technical report (all four stages)
    └── report_source/             LaTeX source of the report
```

## How to run

1. Open MATLAB **R2025a** or newer with Simulink and Simscape Electrical, and set `model/` as the current folder.
2. Run `run_droop_gain_sweep.m`.
   - The defaults reproduce the 10-run sweep (m<sub>p</sub> from 3×10⁻⁵, n<sub>q</sub> from 10⁻³, increasing by 10⁻⁵ and 10⁻³ each run).
   - Set `N = 1`, `mp0 = 6e-5`, `nq0 = 4e-3` for the base-case plots (figures 08 and 09).
3. `distributed_secondary_control.slx` runs directly (all gains are in its InitFcn). Open it and press Run.
4. To run `mgdc_exp3.slx` directly, first define the droop gains in the workspace, for example `mp = 6e-5; nq = 4e-3;`. They are not set inside the model. All other parameters and controller gains are computed in the model's InitFcn.

The breaker connects the extra 6.3 kW + 1 kVAr load at **0.2 s** and disconnects it at **0.6 s**. The simulation runs for 1.5 s.

## System parameters

| Parameter | Value |
|---|---:|
| DC link, `Vdc` | 700 V |
| Switching frequency, `fsw` | 10 kHz |
| Solver | discrete, 1 µs |
| Voltage reference, `Vodref` / `Voqref` | 220√2 V / 0 V |
| Frequency reference, `fref` | 50 Hz |
| Filter, `Lf`, `Rf`, `Cf` | 3.5 mH, 0.1 Ω, 50 µF |
| Coupling inductor, `Lc`, `Rc` | 0.35 mH, 0.05 Ω |
| Lines (×2) | 0.15 Ω, X = 0.11 Ω |
| Local loads (380 V, Y-grounded) | 5.8 kW + 0.2 kVAr, 5.8 kW + 0.2 kVAr, 6.3 kW + 1 kVAr |
| Switched load | 6.3 kW + 1 kVAr (0.2–0.6 s) |
| Droop power filter | 4π/(s + 4π) |
| Base-case droop gains, `mp`, `nq` | 6×10⁻⁵ rad/(s·W), 4×10⁻³ V/var |

## Control design

**Droop laws** (powers computed in the dq frame, then low-pass filtered):

```text
P = 3/2 (v_od i_od + v_oq i_oq)        Q = 3/2 (v_oq i_od − v_od i_oq)
ω_i = ω_0 − m_p P_i                    V_i = V_0 − n_q Q_i
```

**Current loop:** τ<sub>c</sub> = 4/(2π f<sub>sw</sub>) = 63.7 µs, ω<sub>ci</sub> = 15.7 krad/s. Pole–zero cancellation gives K<sub>pc</sub> = L<sub>f</sub> ω<sub>ci</sub> = 55.0 and K<sub>ic</sub> = R<sub>f</sub> ω<sub>ci</sub> = 1571.

**Voltage loop:** 50° phase margin. ω<sub>cv</sub> = ω<sub>ci</sub>(1 − sin 50°)/(1 + sin 50°) = 2.08 krad/s and ω<sub>gc</sub> = √(ω<sub>cv</sub> ω<sub>ci</sub>) = 5.72 krad/s, giving K<sub>pv</sub> = C<sub>f</sub> ω<sub>gc</sub> = 0.286 and K<sub>iv</sub> = K<sub>pv</sub> ω<sub>cv</sub> = 595.

Both loops include ωL<sub>f</sub> / ωC<sub>f</sub> cross-coupling and feed-forward terms, and the modulation signals are scaled by 2/V<sub>dc</sub>.

## Results

| | |
|---|---|
| ![](figures/08_frequency_active_power.png) | ![](figures/09_voltage_reactive_power.png) |
| Frequency and active power, m<sub>p</sub> = 6×10⁻⁵ | Voltage and reactive power, n<sub>q</sub> = 4×10⁻³ |
| ![](figures/10_gain_sweep_mp3e-5.png) | ![](figures/11_gain_sweep_mp9e-5_unstable.png) |
| m<sub>p</sub> = 3×10⁻⁵: bounded | m<sub>p</sub> = 9×10⁻⁵: sustained oscillation |

In the sweep, m<sub>p</sub> and n<sub>q</sub> are raised together, so the results show their combined effect rather than the effect of each gain separately.

## Distributed secondary control (`model/distributed_secondary_control.slx`)

Primary droop leaves the frequency at 50 Hz − m<sub>p</sub>P/2π and the voltage below its reference, and reactive sharing depends on line impedance. The secondary layer removes these offsets without a central controller. Each DG has its own secondary controller and exchanges data only with its neighbours (all-to-all graph, every DG pinned to the reference).

```text
Frequency:  ω_ni = ∫[ Σ a_ij(ω_j − ω_i) + b(ω_ref − ω_i) ] dt + ∫ Σ (mp_j P_j − mp_i P_i) dt
Voltage:    V̄_i  = v_i + ∫ Σ a_ij^v (V̄_j − V̄_i) dt            (average-voltage estimator)
            V_ni = V_ref + ∫ b_v (V_ref − V̄_i) dt + k_q ∫ Σ (nq_j Q_j − nq_i Q_i) dt
```

- The frequency loop acts on the **measured** droop frequencies, so it only settles when every DG is at 50 Hz.
- Equal Q sharing through unequal lines needs different bus voltages, so the voltage loop restores the **average** voltage using a dynamic-consensus estimator.
- Gains (InitFcn): m<sub>p</sub> = 5×10⁻⁵, n<sub>q</sub> = 3×10⁻³, a = 1, b = 8 (frequency); a<sub>v</sub> = 20, b<sub>v</sub> = 4, k<sub>q</sub> = 5 (voltage). The estimator is the fastest loop, then Q sharing, then restoration. When these loops ran at similar speeds they pulled against each other and Q took several seconds to settle.
- Test: 6.3 kW + 1 kVAr load at the VSC 3 bus from 0.5 s to 2 s, stop time 4 s, discrete step 2 µs. All parameters are set in the model's InitFcn, so the model runs as it is.

| Quantity (load on) | Primary droop only | With distributed secondary control |
|---|---|---|
| Frequency | 49.937 Hz | **50.000 Hz** |
| Average voltage | ≈ 308 V | **≈ 311.1 V** (ref. 311.13 V) |
| Active power per VSC | ≈ 7.9 kW, equal | ≈ 8.05 kW, equal |
| Reactive power per VSC | ≈ 830 VAr, slow to equalise | **≈ 850 VAr each**, settled in ≈ 0.4 s |

| | |
|---|---|
| ![](figures/13_secondary_active_power_frequency.png) | ![](figures/14_secondary_reactive_power_voltage.png) |
| Active power and frequency (yellow DG1, blue DG2, orange DG3) | Reactive power and voltage |

## Future extensions

- Vary m<sub>p</sub> and n<sub>q</sub> independently
- Small-signal eigenvalue analysis to explain the stability limit
- Communication delays and link failures in the secondary layer
- Unequal converter ratings, THD analysis

## Author

**Bhargab Gogoi** · M.Tech (Smart Electric Grid), NIT Warangal · gogoibhargab77@gmail.com
