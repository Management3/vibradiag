% runTests.m
% Run all unit tests for VibraDiag.
%   >> startup
%   >> runTests

results = runtests('tests', 'IncludeSubfolders', false);
disp(results);

if any([results.Failed])
    error('VibraDiag: %d test(s) failed', sum([results.Failed]));
else
    fprintf('\nAll %d tests passed.\n', numel(results));
end
