function features = timeDomainFeatures(x)
%TIMEDOMAINFEATURES  Compute classical statistical features of a vibration signal.
%
%   FEATURES = TIMEDOMAINFEATURES(X) returns a struct of features that are
%   widely used as bearing health indicators. Bearing faults produce
%   impulsive signals, so kurtosis and crest factor in particular rise
%   sharply when a fault develops.
%
%   Fields:
%       rms          - root mean square
%       peak         - maximum absolute value
%       crestFactor  - peak / rms (impulsiveness measure)
%       kurtosis     - 4th standardized moment (impulsiveness measure)
%       skewness     - 3rd standardized moment (asymmetry)
%       shapeFactor  - rms / mean(|x|)
%       impulseFactor- peak / mean(|x|)
%       std          - standard deviation
%       variance     - variance
%
%   Reference: Lei et al., "Machinery health prognostics: A systematic
%   review", Mech. Syst. Signal Process., 104, 2018.

    x = x(:);
    absx = abs(x);

    features.rms          = sqrt(mean(x.^2));
    features.peak         = max(absx);
    features.crestFactor  = features.peak / features.rms;
    features.kurtosis     = kurtosisLocal(x);
    features.skewness     = skewnessLocal(x);
    features.shapeFactor  = features.rms / mean(absx);
    features.impulseFactor= features.peak / mean(absx);
    features.std          = std(x);
    features.variance     = var(x);
end


function k = kurtosisLocal(x)
% Local kurtosis (4th standardized moment) so the function does not depend
% on the Statistics Toolbox.
    m = mean(x);
    s = std(x);
    if s == 0
        k = 0;
    else
        k = mean(((x - m) / s).^4);
    end
end


function s = skewnessLocal(x)
% Local skewness (3rd standardized moment).
    m = mean(x);
    sd = std(x);
    if sd == 0
        s = 0;
    else
        s = mean(((x - m) / sd).^3);
    end
end
