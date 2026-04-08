classdef testSignalGeneration < matlab.unittest.TestCase
%TESTSIGNALGENERATION  Unit tests for synthetic vibration signal generators.

    methods (Test)

        function healthySignalHasCorrectLength(testCase)
            fs = 12000; duration = 1.0; rpm = 1772;
            x = generateHealthySignal(fs, duration, rpm);
            testCase.verifyEqual(numel(x), fs * duration);
        end

        function healthySignalIsLowKurtosis(testCase)
            % A healthy bearing is approximately Gaussian -> kurtosis ~ 3
            rng(1);
            x = generateHealthySignal(12000, 1.0, 1772);
            td = timeDomainFeatures(x);
            testCase.verifyLessThan(td.kurtosis, 4.0);
        end

        function faultSignalIsHighKurtosis(testCase)
            % Bearing faults produce impulsive signals -> kurtosis >> 3
            rng(1);
            x = generateFaultSignal(12000, 1.0, 1772, 'outer', 2.0);
            td = timeDomainFeatures(x);
            testCase.verifyGreaterThan(td.kurtosis, 4.0);
        end

        function unknownFaultTypeThrows(testCase)
            testCase.verifyError( ...
                @() generateFaultSignal(12000, 1.0, 1772, 'banana'), ...
                'vibradiag:badFaultType');
        end

        function bearingFrequenciesArePositive(testCase)
            f = bearingFrequencies(1772);
            testCase.verifyGreaterThan(f.fr,   0);
            testCase.verifyGreaterThan(f.BPFO, 0);
            testCase.verifyGreaterThan(f.BPFI, 0);
            testCase.verifyGreaterThan(f.BSF,  0);
            testCase.verifyGreaterThan(f.FTF,  0);
        end

        function BPFIIsLargerThanBPFO(testCase)
            % Standard relationship for any rolling element bearing.
            f = bearingFrequencies(1772);
            testCase.verifyGreaterThan(f.BPFI, f.BPFO);
        end

    end
end
