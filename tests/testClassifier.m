classdef testClassifier < matlab.unittest.TestCase
%TESTCLASSIFIER  Unit tests for the rule-based and k-NN classifiers.

    methods (Test)

        function ruleBasedDetectsHealthy(testCase)
            rng(11);
            x = generateHealthySignal(12000, 1.0, 1772);
            r = ruleBasedClassify(x, 12000, 1772);
            testCase.verifyEqual(r.label, 'healthy');
        end

        function ruleBasedDetectsOuterRaceFault(testCase)
            rng(12);
            x = generateFaultSignal(12000, 1.0, 1772, 'outer', 2.0);
            r = ruleBasedClassify(x, 12000, 1772);
            testCase.verifyEqual(r.label, 'outer');
        end

        function ruleBasedDetectsInnerRaceFault(testCase)
            rng(13);
            x = generateFaultSignal(12000, 1.0, 1772, 'inner', 2.0);
            r = ruleBasedClassify(x, 12000, 1772);
            testCase.verifyEqual(r.label, 'inner');
        end

        function knnTrainsAndPredicts(testCase)
            % Tiny synthetic dataset: two well-separated clusters
            rng(20);
            X = [randn(20, 2); randn(20, 2) + 5];
            y = [repmat({'A'}, 20, 1); repmat({'B'}, 20, 1)];
            model = trainKNNClassifier(X, y, 3);
            testCase.verifyEqual(model.predict([0 0]), 'A');
            testCase.verifyEqual(model.predict([5 5]), 'B');
        end

    end
end
