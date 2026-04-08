%% demo_fullPipeline.m
% Run the complete VibraDiag pipeline on a single unknown signal:
%   1. Generate (or load) a vibration record
%   2. Compute time-domain features and envelope spectrum
%   3. Run the rule-based classifier
%   4. Print a diagnostic report and show the diagnostic plot

clearvars; close all; clc;

fs       = 12000;
duration = 1.0;
rpm      = 1772;

rng(7);

% Try changing this to 'healthy', 'outer', 'inner', or 'ball'
unknownType = 'inner';

if strcmp(unknownType, 'healthy')
    x = generateHealthySignal(fs, duration, rpm);
else
    x = generateFaultSignal(fs, duration, rpm, unknownType);
end

td = timeDomainFeatures(x);
result = ruleBasedClassify(x, fs, rpm);

fprintf('=== VibraDiag report ============================\n');
fprintf('Sample rate     : %d Hz\n', fs);
fprintf('Shaft speed     : %d rpm\n', rpm);
fprintf('-------------------------------------------------\n');
fprintf('Time-domain features\n');
fprintf('  RMS           : %.4f\n', td.rms);
fprintf('  Peak          : %.4f\n', td.peak);
fprintf('  Crest factor  : %.4f\n', td.crestFactor);
fprintf('  Kurtosis      : %.4f  (>4 suggests impulsive content)\n', td.kurtosis);
fprintf('-------------------------------------------------\n');
fprintf('Envelope-spectrum scores (peak / noise floor)\n');
fprintf('  BPFO score    : %.2f\n', result.scores.outer);
fprintf('  BPFI score    : %.2f\n', result.scores.inner);
fprintf('  2*BSF score   : %.2f\n', result.scores.ball);
fprintf('-------------------------------------------------\n');
fprintf('DIAGNOSIS       : %s\n', upper(result.label));
fprintf('Ground truth    : %s\n', upper(unknownType));
fprintf('=================================================\n');

plotDiagnostics(x, fs, rpm, sprintf('Diagnosed: %s (truth: %s)', ...
    result.label, unknownType));
