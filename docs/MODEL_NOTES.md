# Model Notes — `model/mgdc_exp3.slx`

Saved in MATLAB **R2025a**. Simscape Electrical (Specialized Power Systems), discrete solver, 1 µs step.

## Defined in the model's InitFcn

```matlab
fsw = 10e3;  fref = 50;  Vodref = 220*sqrt(2);  Voqref = 0;  Vdc = 700;  w0 = 2*pi*fref;
Lf = 3.5e-3; Rf = 0.1;  Cf = 50e-6;  Lc = 0.35e-3;  Rc = 0.05;

Tci = 4/(2*pi*fsw);  wci = 1/Tci;          % current loop
Kpc = Lf*wci;        Kic = Rf*wci;          % 54.98, 1570.8

pm  = 50;                                   % voltage loop, 50 deg phase margin
wcv = 1/Tci*(1-sind(pm))/(1+sind(pm));      % 2080.9 rad/s
wgc = sqrt(wcv*wci);                        % 5717.2 rad/s
Kpv = Cf*wgc;        Kiv = Kpv*wcv;         % 0.286, 594.8
```

## NOT defined in the model — set before simulating

- `mp` — active-power droop gain (rad/s/W)
- `nq` — reactive-power droop gain (V/var)

`run_droop_gain_sweep.m` sets them. To run the model on its own, first type e.g. `mp = 6e-5; nq = 4e-3;`.

## Network

| Element | Value |
|---|---|
| Lines (2) | R = 0.15 Ω, X = 0.11 Ω (L = 0.11/(2π·50)) |
| Local loads (Y-grounded, 380 V) | 5.8 kW + 0.2 kVAr, 5.8 kW + 0.2 kVAr, 6.3 kW + 1 kVAr |
| Switched load | 6.3 kW + 1 kVAr; breaker initially open, switch times [0.2 0.6] s |
| Droop power filter | 4π/(s + 4π) (2 Hz) |

## Logged signals (To Workspace, Structure With Time)

`f` (F1–F3, Hz), `P` (P1–P3, W), `V` (V1–V3, V), `Q` (Q1–Q3, var)
