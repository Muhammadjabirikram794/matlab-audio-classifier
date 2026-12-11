% MAIN  Run the whole audio classification pipeline from a fresh start.
%
%   1. Put this file in project\src\ (with all the other .m files).
%   2. In MATLAB:   run('D:\my_work\5th_semester\signal_and_systems\project\src\main.m')
%
% Raw datasets are expected here (see buildDataset.m):
%   data\LibriSpeech, data\gtzan\Data\genres_original, data\UrbanSound8k
% Total run time is roughly 15-30 minutes (feature extraction and the noise
% experiments dominate). Set a step's flag to false to skip it, e.g. when
% data\processed already exists.

projectRoot = 'D:\my_work\5th_semester\signal_and_systems\project';

doBuildDataset = true;    % Day 2: 300 clips per class -> data\processed
doFilter       = true;    % Day 3: band-pass filter plots
doTimeFeatures = true;    % Day 4: ZCR, RMS, energy
doPitch        = true;    % Day 5: autocorrelation and cepstrum pitch
doFeatures     = true;    % Day 6: MFCC + feature matrix -> features.mat
doClassifier   = true;    % Day 7: neural network -> model.mat
doNoise        = true;    % Day 8: Gaussian / Rayleigh / Nakagami-m tests

cd(projectRoot);
addpath(fullfile(projectRoot, 'src'));

steps = {'buildDataset',  doBuildDataset; ...
    'day3_filter',   doFilter; ...
    'day4_features', doTimeFeatures; ...
    'day5_pitch',    doPitch; ...
    'day6_mfcc',     doFeatures; ...
    'day7_classifier', doClassifier; ...
    'day8_noise',    doNoise};

tStart = tic;
for k = 1:size(steps, 1)
    name = steps{k, 1};
    if ~steps{k, 2}
        fprintf('\n=== Skipping %s ===\n', name);
        continue;
    end
    fprintf('\n=== Running %s ===\n', name);
    tStep = tic;
    close all;
    clearvars -except steps k tStart tStep name projectRoot;   % keep scripts from clashing
    if strcmp(name, 'buildDataset')
        buildDataset();                             % this one is a function
    else
        run(name);
    end
    fprintf('=== %s finished in %.0f s ===\n', name, toc(tStep));
end
fprintf('\nAll steps finished in %.1f minutes. Results are in %s\\results\n', ...
    toc(tStart) / 60, projectRoot);