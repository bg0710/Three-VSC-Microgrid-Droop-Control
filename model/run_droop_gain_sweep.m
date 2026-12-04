% run_droop_gain_sweep.m
% Runs mgdc_exp3.slx for a series of droop gains and plots f, P, V, Q of the
% three VSCs for each run.  Bhargab Gogoi, MGDC Lab Experiment 3, NIT Warangal.
%
% Set N = 1 with mp0 = 6e-5, nq0 = 4e-3 to reproduce the base-case plots
% (figures 08 and 09).  The defaults reproduce the 10-run study of the report.

clc; clear;

mp0 = 3e-5;   dmp = 1e-5;     % active-power droop gain: start, step (rad/s/W)
nq0 = 1e-3;   dnq = 1e-3;     % reactive-power droop gain: start, step (V/var)
N   = 10;                     % number of runs

mp = mp0;  nq = nq0;
for i = 1:N
    simout = sim('mgdc_exp3');

    % Extract signals from SimulationOutput
    f = simout.f;
    P = simout.P;
    Q = simout.Q;
    V = simout.V;

    figure();
    subplot(2,1,1);
    plot(f.time, f.signals.values);
    title(sprintf('Frequency Plot for mp=%g, nq=%g', mp, nq));
    legend('F1','F2','F3');
    xlabel('Time (s)');

    subplot(2,1,2);
    plot(P.time, P.signals.values);
    title(sprintf('Active Power Plot for mp=%g, nq=%g', mp, nq));
    legend('P1','P2','P3');
    xlabel('Time (s)');

    figure();
    subplot(2,1,1);
    plot(V.time, V.signals.values);
    title(sprintf('Voltage Plot for mp=%g, nq=%g', mp, nq));
    legend('V1','V2','V3');
    xlabel('Time (s)');

    subplot(2,1,2);
    plot(Q.time, Q.signals.values);
    title(sprintf('Reactive Power Plot for mp=%g, nq=%g', mp, nq));
    legend('Q1','Q2','Q3');
    xlabel('Time (s)');

    mp = mp + dmp;
    nq = nq + dnq;
end
