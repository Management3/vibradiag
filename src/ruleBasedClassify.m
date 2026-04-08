function result = ruleBasedClassify(x, fs, rpm)
%RULEBASEDCLASSIFY  Diagnose a bearing using envelope-spectrum peak ratios.
%
%   RESULT = RULEBASEDCLASSIFY(X, FS, RPM) returns a struct with fields:
%       label    - 'healthy' | 'outer' | 'inner' | 'ball'
%       scores   - struct of dimensionless ratios at each fault frequency
%       envSpec  - the envelope spectrum used (for plotting)
%       fEnv     - frequency vector matching envSpec
%
%   The decision rule:
%       - Compute the envelope spectrum (resonance band 2-4 kHz)
%       - At each characteristic frequency, take the peak amplitude divided
%         by the local spectrum noise floor.
%       - If the largest score exceeds a threshold, label the bearing with
%         the corresponding fault. Otherwise label it 'healthy'.
%
%   This is the standard "expert system" approach used in commercial
%   condition monitoring tools before machine learning became common.

    [envSpec, fEnv] = envelopeSpectrum(x, fs, [2000 4000]);
    freqs = bearingFrequencies(rpm);

    noiseFloor = median(envSpec);
    if noiseFloor == 0
        noiseFloor = eps;
    end

    scores.outer = peakNear(envSpec, fEnv, freqs.BPFO) / noiseFloor;
    scores.inner = peakNear(envSpec, fEnv, freqs.BPFI) / noiseFloor;
    scores.ball  = peakNear(envSpec, fEnv, 2*freqs.BSF) / noiseFloor;

    threshold = 200.0;
    [bestScore, idx] = max([scores.outer, scores.inner, scores.ball]);

    if bestScore < threshold
        label = 'healthy';
    else
        labels = {'outer', 'inner', 'ball'};
        label = labels{idx};
    end

    result.label   = label;
    result.scores  = scores;
    result.envSpec = envSpec;
    result.fEnv    = fEnv;
end


function p = peakNear(spec, f, target)
    tol = 0.05 * target;
    idx = f >= (target - tol) & f <= (target + tol);
    if any(idx)
        p = max(spec(idx));
    else
        p = 0;
    end
end
