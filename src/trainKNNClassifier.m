function model = trainKNNClassifier(X, y, k)
%TRAINKNNCLASSIFIER  Train a simple k-Nearest-Neighbors classifier.
%
%   MODEL = TRAINKNNCLASSIFIER(X, Y) trains on feature matrix X (n x d) and
%   label vector Y (n x 1, cell array of strings or categorical).
%
%   MODEL = TRAINKNNCLASSIFIER(X, Y, K) sets the number of neighbours
%   (default K = 5).
%
%   The returned MODEL is a struct with a `predict` function handle:
%       label = model.predict(featureRow)
%
%   Features are z-score normalised on the training set; the same mean and
%   std are reused at prediction time. Distance metric is Euclidean.
%
%   This is a deliberately small implementation so the toolbox dependency
%   is zero — anyone with base MATLAB can train and run it.

    if nargin < 3
        k = 5;
    end

    mu    = mean(X, 1);
    sigma = std(X, 0, 1);
    sigma(sigma == 0) = 1;
    Xn = (X - mu) ./ sigma;

    model.k       = k;
    model.mu      = mu;
    model.sigma   = sigma;
    model.X       = Xn;
    model.y       = y;
    model.predict = @(row) knnPredict(model, row);
end


function label = knnPredict(model, row)
    rowN = (row - model.mu) ./ model.sigma;
    diffs = model.X - rowN;
    dists = sqrt(sum(diffs.^2, 2));
    [~, order] = sort(dists);
    nearest = model.y(order(1:model.k));
    label = majorityVote(nearest);
end


function label = majorityVote(labels)
    unique_labels = unique(labels);
    counts = zeros(size(unique_labels));
    for i = 1:numel(unique_labels)
        counts(i) = sum(strcmp(labels, unique_labels{i}));
    end
    [~, idx] = max(counts);
    label = unique_labels{idx};
end
