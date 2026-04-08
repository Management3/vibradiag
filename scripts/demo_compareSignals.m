%% demo_compareSignals.m
% Side-by-side comparison of a healthy bearing and three fault types.
% Run from the project root with `startup` already executed.

clearvars; close all; clc;

fs       = 12000;       % sampling rate, Hz
duration = 1.0;         % seconds
rpm      = 1772;        % shaft speed (CWRU benchmark setting)

rng(42);                % reproducible noise

[xH, ~] = generateHealthySignal(fs, duration, rpm);
[xO, ~] = generateFaultSignal(fs, duration, rpm, 'outer');
[xI, ~] = generateFaultSignal(fs, duration, rpm, 'inner');
[xB, ~] = generateFaultSignal(fs, duration, rpm, 'ball');

plotDiagnostics(xH, fs, rpm, 'Healthy bearing');
plotDiagnostics(xO, fs, rpm, 'Outer race fault');
plotDiagnostics(xI, fs, rpm, 'Inner race fault');
plotDiagnostics(xB, fs, rpm, 'Ball fault');

fprintf('\nCharacteristic frequencies at %.0f rpm:\n', rpm);
freqs = bearingFrequencies(rpm);
fprintf('  Shaft (fr) : %7.2f Hz\n', freqs.fr);
fprintf('  BPFO       : %7.2f Hz\n', freqs.BPFO);
fprintf('  BPFI       : %7.2f Hz\n', freqs.BPFI);
fprintf('  BSF        : %7.2f Hz\n', freqs.BSF);
fprintf('  FTF        : %7.2f Hz\n', freqs.FTF);
