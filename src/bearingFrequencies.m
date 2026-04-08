function freqs = bearingFrequencies(rpm, geometry)
%BEARINGFREQUENCIES  Compute characteristic fault frequencies of a bearing.
%
%   FREQS = BEARINGFREQUENCIES(RPM) returns the standard fault frequencies
%   for an SKF 6205 deep-groove ball bearing (the bearing used in the
%   Case Western Reserve University benchmark dataset) running at RPM
%   revolutions per minute.
%
%   FREQS = BEARINGFREQUENCIES(RPM, GEOMETRY) lets you supply a custom
%   bearing as a struct with fields:
%       n  - number of rolling elements
%       d  - rolling element (ball) diameter
%       D  - pitch diameter
%       theta - contact angle in radians
%
%   The returned struct has fields:
%       fr   - shaft (rotation) frequency, Hz
%       BPFO - ball pass frequency, outer race, Hz
%       BPFI - ball pass frequency, inner race, Hz
%       BSF  - ball spin frequency, Hz
%       FTF  - fundamental train (cage) frequency, Hz
%
%   References: Randall & Antoni, "Rolling element bearing diagnostics —
%   A tutorial", Mech. Syst. Signal Process., 25(2), 2011.

    if nargin < 2
        % SKF 6205 default geometry (CWRU benchmark)
        geometry.n     = 9;
        geometry.d     = 7.94e-3;       % ball diameter, m
        geometry.D     = 39.04e-3;      % pitch diameter, m
        geometry.theta = 0;             % contact angle, rad
    end

    fr = rpm / 60;                       % shaft frequency, Hz
    ratio = (geometry.d / geometry.D) * cos(geometry.theta);

    freqs.fr   = fr;
    freqs.BPFO = (geometry.n / 2) * fr * (1 - ratio);
    freqs.BPFI = (geometry.n / 2) * fr * (1 + ratio);
    freqs.BSF  = (geometry.D / (2 * geometry.d)) * fr * (1 - ratio^2);
    freqs.FTF  = (fr / 2) * (1 - ratio);
end
