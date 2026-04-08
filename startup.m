% startup.m
% Run this from the project root before using VibraDiag.
% It adds the source and test folders to the MATLAB path.

projectRoot = fileparts(mfilename('fullpath'));
addpath(fullfile(projectRoot, 'src'));
addpath(fullfile(projectRoot, 'tests'));
addpath(fullfile(projectRoot, 'scripts'));
fprintf('VibraDiag paths added.\n');
