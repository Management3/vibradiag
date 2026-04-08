%% demo_trainAndEvaluate.m
% Generate a small dataset of healthy and faulty signals, train a k-NN
% classifier on extracted features, and evaluate it on a held-out test set.

clearvars; close all; clc;

fs       = 12000;
duration = 1.0;
rpm      = 1772;
classes  = {'healthy', 'outer', 'inner', 'ball'};
nPerClass = 25;

rng(123);

X = [];
y = {};

fprintf('Generating training data (%d samples per class)...\n', nPerClass);
for c = 1:numel(classes)
    for i = 1:nPerClass
        if strcmp(classes{c}, 'healthy')
            x = generateHealthySignal(fs, duration, rpm);
        else
            severity = 0.5 + rand;        % vary severity 0.5..1.5
            x = generateFaultSignal(fs, duration, rpm, classes{c}, severity);
        end
        fv = extractFeatureVector(x, fs, rpm);
        X = [X; fv];                     %#ok<AGROW>
        y = [y; classes(c)];             %#ok<AGROW>
    end
end

% --- 70/30 train/test split --------------------------------------------
N = size(X, 1);
idx = randperm(N);
nTrain = round(0.7 * N);
trainIdx = idx(1:nTrain);
testIdx  = idx(nTrain+1:end);

Xtr = X(trainIdx, :);  ytr = y(trainIdx);
Xte = X(testIdx, :);   yte = y(testIdx);

fprintf('Training k-NN (k=5) on %d samples...\n', nTrain);
model = trainKNNClassifier(Xtr, ytr, 5);

% --- predict and score --------------------------------------------------
pred = cell(numel(yte), 1);
for i = 1:numel(yte)
    pred{i} = model.predict(Xte(i, :));
end

correct = sum(strcmp(pred, yte));
acc = correct / numel(yte);
fprintf('\nTest accuracy: %.1f%% (%d / %d)\n', 100*acc, correct, numel(yte));

% --- confusion matrix ---------------------------------------------------
fprintf('\nConfusion matrix:\n');
fprintf('%10s', '');
for c = 1:numel(classes); fprintf('%10s', classes{c}); end
fprintf('\n');
for ci = 1:numel(classes)
    fprintf('%10s', classes{ci});
    for cj = 1:numel(classes)
        n = sum(strcmp(yte, classes{ci}) & strcmp(pred, classes{cj}));
        fprintf('%10d', n);
    end
    fprintf('\n');
end
