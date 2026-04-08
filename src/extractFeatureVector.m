function [fv, names] = extractFeatureVector(x, fs, rpm)
%EXTRACTFEATUREVECTOR  Combine time-domain and envelope features into a vector.
%
%   [FV, NAMES] = EXTRACTFEATUREVECTOR(X, FS, RPM) computes a row vector of
%   features for use as input to a classifier.
%
%   Time-domain features:
%       rms, peak, crestFactor, kurtosis, skewness,
%       shapeFactor, impulseFactor
%
%   Envelope-spectrum features (peak amplitude at each characteristic
%   bearing fault frequency, normalised by spectrum mean):
%       envBPFO, envBPFI, envBSF
%
%   These ten features form a compact, interpretable signature that a
%   simple classifier (k-NN, SVM, random forest) can separate cleanly.

    td = timeDomainFeatures(x);
    [envSpec, fEnv] = envelopeSpectrum(x, fs, [2000 4000]);
    freqs = bearingFrequencies(rpm);

    envMean = mean(envSpec);
    envBPFO = peakNear(envSpec, fEnv, freqs.BPFO) / envMean;
    envBPFI = peakNear(envSpec, fEnv, freqs.BPFI) / envMean;
    envBSF  = peakNear(envSpec, fEnv, 2*freqs.BSF) / envMean;

    fv = [td.rms, td.peak, td.crestFactor, td.kurtosis, td.skewness, ...
          td.shapeFactor, td.impulseFactor, envBPFO, envBPFI, envBSF];

    names = {'rms', 'peak', 'crestFactor', 'kurtosis', 'skewness', ...
             'shapeFactor', 'impulseFactor', 'envBPFO', 'envBPFI', 'envBSF'};
end


function p = peakNear(spec, f, target)
% Return the maximum spectrum value within +/- 5% of the target frequency.
    tol = 0.05 * target;
    idx = f >= (target - tol) & f <= (target + tol);
    if any(idx)
        p = max(spec(idx));
    else
        p = 0;
    end
end
