% DAY6_MFCC  Check the MFCC implementation, plot it, and build the feature
% matrix for all clips (saved to features.mat).
% Run from the project root after Days 2-5 files exist.
if ~exist('results', 'dir'), mkdir('results'); end

fs  = 16000;
sos = designBandpass(fs, 80, 7500, 4);

ads = audioDatastore(fullfile('data','processed'), ...
    'IncludeSubfolders', true, 'LabelSource', 'foldernames');
classes = categories(ads.Labels);
nC = numel(classes);

%% A. Mel filterbank plot
nfft = 512;
fb = melFilterbank(26, nfft, fs);
f = (0:nfft/2) * fs / nfft;
figure('Name', 'Mel filterbank');
plot(f, fb'); xlabel('Frequency (Hz)'); ylabel('Weight'); grid on;
title('26 triangular mel filters (narrow at low frequency, wide at high)');
exportgraphics(gcf, fullfile('results', 'day6_mel_filterbank.png'), 'Resolution', 200);

%% B. MFCC images, one clip per class
figure('Name', 'MFCC per class', 'Position', [100 100 900 800]);
firstSpeech = [];
for c = 1:nC
    idx = find(ads.Labels == classes{c}, 1);
    [x, ~] = audioread(ads.Files{idx});
    y = filtfilt(sos, 1, x);
    C = myMFCC(y, fs);
    subplot(nC, 1, c);
    imagesc(C); axis xy; colorbar;
    title([classes{c} ' - MFCC (coefficient vs frame)']);
    ylabel('Coefficient'); if c == nC, xlabel('Frame'); end
    if strcmp(classes{c}, 'speech'), firstSpeech = y; end
end
exportgraphics(gcf, fullfile('results', 'day6_mfcc_images.png'), 'Resolution', 200);

%% C. Compare with MATLAB's built-in mfcc (shape, not exact values)
if ~isempty(firstSpeech)
    try
        Cb = mfcc(firstSpeech, fs, 'NumCoeffs', 13, 'WindowLength', 400, ...
            'OverlapLength', 200, 'LogEnergy', 'Ignore');   % frames x coeffs
        Cm = myMFCC(firstSpeech, fs)';                             % frames x coeffs
        n = min(size(Cb, 1), size(Cm, 1));
        r = zeros(1, 12);
        for k = 2:13
            cc = corrcoef(Cb(1:n, k), Cm(1:n, k));
            r(k-1) = cc(1, 2);
        end
        fprintf('Correlation with built-in mfcc, coefficients 2-13:\n');
        disp(round(r, 2));
        fprintf('Mean correlation = %.2f (the shapes should match; values can differ\n', mean(r));
        fprintf('because the built-in uses a different filterbank and scaling)\n\n');
    catch ME
        fprintf('Built-in mfcc comparison skipped: %s\n\n', ME.message);
    end
end

%% D. Feature matrix for all clips
nFiles = numel(ads.Files);
[~, names] = extractFeatures(zeros(48000, 1) + 1e-3 * randn(48000, 1), fs);
X = zeros(nFiles, numel(names));
tic;
for i = 1:nFiles
    [x, ~] = audioread(ads.Files{i});
    X(i, :) = extractFeatures(x, fs);
    if mod(i, 100) == 0
        fprintf('%d / %d clips done (%.0f s)\n', i, nFiles, toc);
    end
end
y = ads.Labels;
files = ads.Files;
save('features.mat', 'X', 'y', 'names', 'files', 'fs');
fprintf('Saved features.mat: %d clips x %d features\n', size(X, 1), size(X, 2));

%% E. Quick sanity table: class means of a few features
sel = {'zcr_mean','rms_std','voiced_frac','pitch_mean','mfcc1_mean','mfcc2_mean'};
Tm = zeros(nC, numel(sel));
for c = 1:nC
    for s = 1:numel(sel)
        Tm(c, s) = mean(X(y == classes{c}, strcmp(names, sel{s})));
    end
end
disp(array2table(Tm, 'RowNames', classes, 'VariableNames', sel));
disp('Day 6 done. features.mat and plots saved.');