function fig = plotDiagnostics(x, fs, rpm, titleStr)
%PLOTDIAGNOSTICS  Render a 4-panel diagnostic plot for a vibration signal.
%
%   FIG = PLOTDIAGNOSTICS(X, FS, RPM) shows:
%       (1) raw time series
%       (2) magnitude FFT (single sided)
%       (3) envelope spectrum with characteristic fault frequencies marked
%       (4) bar chart of time-domain features
%
%   FIG = PLOTDIAGNOSTICS(X, FS, RPM, TITLESTR) adds a super title.

    if nargin < 4
        titleStr = 'Vibration diagnostics';
    end

    x = x(:);
    N = numel(x);
    t = (0:N-1).' / fs;
    freqs = bearingFrequencies(rpm);

    fig = figure('Name', titleStr, 'Color', 'w', 'Position', [100 100 1100 720]);

    % --- (1) time series ---
    subplot(2,2,1);
    plot(t, x, 'Color', [0.10 0.45 0.74]);
    grid on; xlabel('Time [s]'); ylabel('Amplitude');
    title('Time series'); xlim([0 min(0.2, t(end))]);

    % --- (2) FFT ---
    subplot(2,2,2);
    Y = fft(x);
    P2 = abs(Y) / N;
    P1 = P2(1:floor(N/2)+1);
    P1(2:end-1) = 2 * P1(2:end-1);
    f = (0:floor(N/2)) * (fs/N);
    plot(f, P1, 'Color', [0.85 0.33 0.10]);
    grid on; xlabel('Frequency [Hz]'); ylabel('|X(f)|');
    title('Magnitude spectrum'); xlim([0 fs/2]);

    % --- (3) envelope spectrum ---
    subplot(2,2,3);
    [envSpec, fEnv] = envelopeSpectrum(x, fs, [2000 4000]);
    plot(fEnv, envSpec, 'Color', [0.13 0.55 0.13]); hold on;
    yl = ylim;
    markFreq(freqs.BPFO, yl, 'BPFO', [0.85 0.10 0.10]);
    markFreq(freqs.BPFI, yl, 'BPFI', [0.10 0.10 0.85]);
    markFreq(2*freqs.BSF, yl, '2 BSF', [0.55 0.27 0.07]);
    grid on; xlabel('Frequency [Hz]'); ylabel('Envelope');
    title('Envelope spectrum (resonance band)');
    xlim([0 600]);

    % --- (4) time-domain features bar chart ---
    subplot(2,2,4);
    td = timeDomainFeatures(x);
    vals  = [td.rms, td.kurtosis, td.crestFactor, td.impulseFactor];
    names = {'RMS', 'Kurtosis', 'CrestF', 'ImpF'};
    bar(vals, 'FaceColor', [0.50 0.20 0.55]);
    set(gca, 'XTickLabel', names);
    grid on; ylabel('Value');
    title('Time-domain features');

    sgtitle(titleStr, 'FontWeight', 'bold');
end


function markFreq(freq, yl, label, color)
    plot([freq freq], yl, '--', 'Color', color, 'LineWidth', 1.2);
    text(freq, yl(2)*0.9, [' ' label], 'Color', color, 'FontSize', 9);
end
