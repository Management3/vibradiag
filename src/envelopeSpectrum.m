function [envSpec, fEnv] = envelopeSpectrum(x, fs, band)
%ENVELOPESPECTRUM  Compute the envelope spectrum of a vibration signal.
%
%   [ENVSPEC, FENV] = ENVELOPESPECTRUM(X, FS) returns the single-sided
%   envelope spectrum of signal X (sampled at FS Hz) using the full band.
%
%   [ENVSPEC, FENV] = ENVELOPESPECTRUM(X, FS, BAND) first bandpass filters
%   X to BAND = [F_LOW, F_HIGH] before envelope demodulation. This isolates
%   a structural resonance excited by bearing impacts and is the standard
%   pre-processing step for bearing diagnostics.
%
%   The envelope spectrum reveals the modulating fault frequencies (BPFO,
%   BPFI, BSF) that are buried inside the high-frequency carrier.
%
%   Algorithm:
%       1. Bandpass filter via FFT masking (no toolbox required)
%       2. Hilbert transform -> analytic signal
%       3. envelope(t) = |analytic(t)|
%       4. Remove DC component
%       5. FFT -> single-sided amplitude spectrum

    x = x(:);
    N = numel(x);

    if nargin >= 3 && ~isempty(band)
        x = bandpassFFT(x, fs, band);
    end

    analytic = hilbert(x);
    env = abs(analytic);
    env = env - mean(env);          % remove DC

    Y = fft(env);
    P2 = abs(Y) / N;
    P1 = P2(1:floor(N/2)+1);
    P1(2:end-1) = 2 * P1(2:end-1);

    fEnv = (0:floor(N/2)) * (fs/N);
    envSpec = P1;
end


function y = bandpassFFT(x, fs, band)
% Simple frequency-domain bandpass: forward FFT, zero everything outside
% the passband, inverse FFT. Avoids dependency on filter design tools.
    N = numel(x);
    f = (0:N-1) * (fs / N);
    f(f > fs/2) = f(f > fs/2) - fs;
    mask = abs(f) >= band(1) & abs(f) <= band(2);
    Y = fft(x);
    Y(~mask) = 0;
    y = real(ifft(Y));
end
