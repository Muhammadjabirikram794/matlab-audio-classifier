% DAY4_FEATURES  Frame the filtered signal and compute ZCR, RMS and energy.
% Part A: one clip per class (plots for the report).
% Part B: average features over 50 clips per class (shows the classes differ).
% Run from the project root after buildDataset and Day 3 files exist.
if ~exist('results', 'dir'), mkdir('results'); end

fs       = 16000;
frameLen = round(0.025 * fs);     % 25 ms = 400 samples
hop      = frameLen / 2;          % 50 % overlap = 200 samples
sos      = designBandpass(fs, 80, 7500, 4);

ads = audioDatastore(fullfile('data','processed'), ...
    'IncludeSubfolders', true, 'LabelSource', 'foldernames');
classes = categories(ads.Labels);
nC = numel(classes);

%% Part A: one clip per class
figure('Name', 'Time-domain features', 'Position', [100 100 1200 800]);
for c = 1:nC
    idx = find(ads.Labels == classes{c}, 1);
    [x, ~] = audioread(ads.Files{idx});
    y = filtfilt(sos, 1, x);                       % Day 3 band-pass

    frames = frameSignal(y, frameLen, hop);
    [zcr, rmsVal, energy] = timeFeatures(frames);

    nF = size(frames, 2);
    tFrame = ((0:nF-1) * hop + frameLen/2) / fs;   % frame centre times (s)
    t = (0:numel(y)-1) / fs;
    fprintf('%s: %d frames of %d samples (hop %d)\n', classes{c}, nF, frameLen, hop);

    subplot(4, nC, c);           plot(t, y);          title(classes{c});
    ylabel('Amplitude'); ylim([-1.1 1.1]);
    subplot(4, nC, nC + c);      plot(tFrame, rmsVal);    ylabel('RMS');
    subplot(4, nC, 2*nC + c);    plot(tFrame, zcr);       ylabel('ZCR');
    subplot(4, nC, 3*nC + c);    plot(tFrame, energy);    ylabel('Energy');
    xlabel('Time (s)');
end
exportgraphics(gcf, fullfile('results', 'day4_time_features.png'), 'Resolution', 200);

%% Part B: average over 50 clips per class
nClips = 50;
meanZCR = zeros(nC, 1); meanRMS = zeros(nC, 1); stdRMS = zeros(nC, 1);
for c = 1:nC
    files = ads.Files(ads.Labels == classes{c});
    nUse = min(nClips, numel(files));
    z = zeros(nUse, 1); r = zeros(nUse, 1); rs = zeros(nUse, 1);
    for k = 1:nUse
        [x, ~] = audioread(files{k});
        y = filtfilt(sos, 1, x);
        [zc, rm, ~] = timeFeatures(frameSignal(y, frameLen, hop));
        z(k) = mean(zc);  r(k) = mean(rm);  rs(k) = std(rm);
    end
    meanZCR(c) = mean(z);  meanRMS(c) = mean(r);  stdRMS(c) = mean(rs);
end

summary = table(classes, meanZCR, meanRMS, stdRMS, ...
    'VariableNames', {'Class','MeanZCR','MeanRMS','RMS_variation'});
disp(summary);
writetable(summary, fullfile('results', 'day4_feature_summary.csv'));

figure('Name', 'Average features per class', 'Position', [100 100 1000 350]);
subplot(1,3,1); bar(categorical(classes), meanZCR);  title('Mean ZCR');
subplot(1,3,2); bar(categorical(classes), meanRMS);  title('Mean RMS');
subplot(1,3,3); bar(categorical(classes), stdRMS);   title('RMS variation (std over frames)');
exportgraphics(gcf, fullfile('results', 'day4_class_averages.png'), 'Resolution', 200);

disp('Day 4 done. Plots and table saved in results\');