function [x, t] = generateHealthySignal(fs, duration, rpm, noiseLevel)
%GENERATEHEALTHYSIGNAL  Synthesize the vibration of a healthy bearing.
%
%   [X, T] = GENERATEHEALTHYSIGNAL(FS, DURATION, RPM) returns a synthetic
%   vibration signal X (m/s^2) sampled at FS Hz over DURATION seconds for a
%   shaft rotating at RPM revolutions per minute.
%
%   [X, T] = GENERATEHEALTHYSIGNAL(FS, DURATION, RPM, NOISELEVEL) sets the
%   white-noise standard deviation. Default is 0.05.
%
%   A healthy bearing produces a near-flat spectrum: a small tone at the
%   shaft frequency (residual unbalance), a smaller tone at 2x (residual
%   misalignment), and broadband background noise.

    if nargin < 4
        noiseLevel = 0.05;
    end

    t = (0:1/fs:duration - 1/fs).';
    fr = rpm / 60;

    shaftTone   = 0.10 * sin(2*pi*fr*t);
    secondHarm  = 0.04 * sin(2*pi*2*fr*t + pi/3);
    background  = noiseLevel * randn(size(t));

    x = shaftTone + secondHarm + background;
end
