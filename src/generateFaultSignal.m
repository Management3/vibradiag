function [x, t] = generateFaultSignal(fs, duration, rpm, faultType, severity)
%GENERATEFAULTSIGNAL  Synthesize the vibration of a faulty bearing.
%
%   [X, T] = GENERATEFAULTSIGNAL(FS, DURATION, RPM, FAULTTYPE) returns a
%   synthetic vibration signal containing impulsive responses at the
%   characteristic fault frequency of the requested fault.
%
%   FAULTTYPE is one of:
%       'outer'  - outer race fault (impulses at BPFO, no AM)
%       'inner'  - inner race fault (impulses at BPFI, AM at shaft freq)
%       'ball'   - ball / rolling element fault (impulses at 2*BSF, AM at FTF)
%
%   [X, T] = GENERATEFAULTSIGNAL(..., SEVERITY) scales the impulse amplitude.
%   SEVERITY = 1 (default) is a clearly diagnosable fault. Try 0.3 for an
%   incipient fault and 3 for a severe one.
%
%   The model follows Randall & Antoni (2011): each impact excites a
%   structural resonance at FC = 3000 Hz that decays exponentially. The
%   inter-impulse spacing has a small random jitter (slip). Background
%   white noise is added on top.

    if nargin < 5
        severity = 1.0;
    end

    t = (0:1/fs:duration - 1/fs).';
    N = numel(t);

    freqs = bearingFrequencies(rpm);

    switch lower(faultType)
        case 'outer'
            ff = freqs.BPFO;
            modFreq = 0;          % no amplitude modulation
        case 'inner'
            ff = freqs.BPFI;
            modFreq = freqs.fr;   % AM at shaft frequency
        case 'ball'
            ff = 2 * freqs.BSF;
            modFreq = freqs.FTF;  % AM at cage frequency
        otherwise
            error('vibradiag:badFaultType', ...
                  'faultType must be ''outer'', ''inner'', or ''ball''.');
    end

    % --- impulse train -------------------------------------------------
    fc      = 3000;        % structural resonance frequency, Hz
    decay   = 800;         % exponential decay rate
    jitter  = 0.01;        % 1% slip
    nominalPeriod = 1 / ff;

    impulseTimes = 0:nominalPeriod:duration;
    impulseTimes = impulseTimes + jitter * nominalPeriod * randn(size(impulseTimes));
    impulseTimes = impulseTimes(impulseTimes > 0 & impulseTimes < duration);

    x = zeros(N, 1);
    for k = 1:numel(impulseTimes)
        ti  = impulseTimes(k);
        idx = t >= ti;
        tau = t(idx) - ti;
        amp = severity;
        if modFreq > 0
            amp = amp * (1 + 0.5 * sin(2*pi*modFreq*ti));
        end
        x(idx) = x(idx) + amp * exp(-decay*tau) .* sin(2*pi*fc*tau);
    end

    % --- baseline contributions ---------------------------------------
    fr = freqs.fr;
    shaftTone  = 0.10 * sin(2*pi*fr*t);
    background = 0.10 * randn(N, 1);

    x = x + shaftTone + background;
end
