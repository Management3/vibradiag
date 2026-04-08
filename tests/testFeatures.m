classdef testFeatures < matlab.unittest.TestCase
%TESTFEATURES  Unit tests for time- and frequency-domain features.

    methods (Test)

        function rmsOfSineWaveIsCorrect(testCase)
            fs = 1000; t = (0:1/fs:1-1/fs).';
            x = sin(2*pi*50*t);
            td = timeDomainFeatures(x);
            % RMS of unit sine = 1/sqrt(2)
            testCase.verifyEqual(td.rms, 1/sqrt(2), 'AbsTol', 1e-3);
        end

        function crestFactorOfSineWaveIsCorrect(testCase)
            fs = 1000; t = (0:1/fs:1-1/fs).';
            x = sin(2*pi*50*t);
            td = timeDomainFeatures(x);
            % Crest factor of sine = sqrt(2)
            testCase.verifyEqual(td.crestFactor, sqrt(2), 'AbsTol', 1e-3);
        end

        function featureVectorHasExpectedLength(testCase)
            x = randn(12000, 1);
            [fv, names] = extractFeatureVector(x, 12000, 1772);
            testCase.verifyEqual(numel(fv), 10);
            testCase.verifyEqual(numel(names), 10);
        end

        function envelopeSpectrumLength(testCase)
            x = randn(2048, 1);
            [es, f] = envelopeSpectrum(x, 1000);
            testCase.verifyEqual(numel(es), numel(f));
            testCase.verifyEqual(numel(es), 1024 + 1);
        end

        function envelopeSpectrumDetectsModulation(testCase)
            % Build a signal: 200 Hz carrier, 30 Hz modulation -> envelope
            % spectrum should peak at 30 Hz.
            fs = 4000; t = (0:1/fs:1-1/fs).';
            carrier = sin(2*pi*200*t);
            mod = (1 + 0.8 * sin(2*pi*30*t));
            x = mod .* carrier;
            [es, f] = envelopeSpectrum(x, fs);
            % Find peak frequency in 5..100 Hz range
            mask = f > 5 & f < 100;
            [~, idx] = max(es(mask));
            fSub = f(mask);
            testCase.verifyEqual(fSub(idx), 30, 'AbsTol', 2);
        end

    end
end
