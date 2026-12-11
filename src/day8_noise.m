% DAY8_NOISE  Robustness test: Gaussian, Rayleigh and Nakagami-m noise at
% 20, 10, 5 and 0 dB SNR, applied to the TEST clips only.
% Also compares autocorrelation and cepstrum pitch on noisy speech.
% Needs model.mat (Day 7) and features.mat (Day 6). Run from the project root.
% Expect several minutes (features are recomputed for every noisy clip).
if ~exist('results', 'dir'), mkdir('results'); end

load('model.mat', 'net', 'mu', 'sg', 'classes', 'testIdx');
S = load('features.mat', 'y', 'files', 'fs');
fs = S.fs;  y = S.y;  files = S.files;

testFiles = files(testIdx);
testLab   = y(testIdx);
nT = numel(testFiles);
X0 = cell(nT, 1);
for i = 1:nT, X0{i} = audioread(testFiles{i}); end
fprintf('%d test clips loaded.\n\n', nT);

labels = {'Gaussian', 'Rayleigh', 'Nakagami m=0.5', 'Nakagami m=1', 'Nakagami m=3'};
types  = {'gaussian', 'rayleigh', 'nakagami', 'nakagami', 'nakagami'};
mVals  = [NaN NaN 0.5 1 3];
snrs   = [20 10 5 0];

%% 1. Sanity checks on the noise generator
rng(1);
fprintf('--- SNR check on one clip (target 10 dB) ---\n');
for a = 1:numel(types)
    [yy, nn] = addNoise(X0{1}, 10, types{a}, mVals(a));
    fprintf('%-15s measured SNR = %.2f dB\n', labels{a}, 10*log10(mean(X0{1}.^2) / mean(nn.^2)));
end
fprintf('\n');

figure('Name', 'Noise histograms', 'Position', [100 100 1100 600]);
for a = 1:numel(types)
    nn = makeNoise(1e5, types{a}, mVals(a));
    nn = nn / sqrt(mean(nn.^2));                      % unit power for comparison
    subplot(2, 3, a);
    histogram(nn, 100, 'Normalization', 'pdf');
    title(labels{a}); xlim([-5 5]); xlabel('Amplitude'); ylabel('Density');
end
exportgraphics(gcf, fullfile('results', 'day8_noise_histograms.png'), 'Resolution', 200);

%% 2. Clean baseline (should match the Day 7 test accuracy)
predClean = classifyBatch(X0, fs, net, mu, sg, classes);
cleanAcc = mean(predClean == testLab);
fprintf('Clean test accuracy = %.1f %% (should match Day 7 seed 1)\n\n', 100 * cleanAcc);

%% 3. Accuracy vs SNR for each noise model
acc = zeros(numel(types), numel(snrs));
predG0 = [];
for a = 1:numel(types)
    for b = 1:numel(snrs)
        rng(100 * a + b);                             % reproducible noise
        noisy = cell(nT, 1);
        for i = 1:nT
            noisy{i} = addNoise(X0{i}, snrs(b), types{a}, mVals(a));
        end
        pred = classifyBatch(noisy, fs, net, mu, sg, classes);
        acc(a, b) = mean(pred == testLab);
        if a == 1 && snrs(b) == 0, predG0 = pred; end
        fprintf('%-15s SNR %2d dB : accuracy %.1f %%\n', labels{a}, snrs(b), 100 * acc(a, b));
    end
end

R = array2table(100 * acc, 'RowNames', labels, ...
    'VariableNames', {'SNR_20dB', 'SNR_10dB', 'SNR_5dB', 'SNR_0dB'});
disp(R);
writetable(R, fullfile('results', 'day8_accuracy_vs_snr.csv'), 'WriteRowNames', true);

figure('Name', 'Accuracy vs SNR');
plot(snrs, 100 * acc', '-o', 'LineWidth', 1.5); hold on;
yline(100 * cleanAcc, '--k', 'clean');
hold off; grid on; set(gca, 'XDir', 'reverse');
xlabel('SNR (dB)'); ylabel('Test accuracy (%)');
legend(labels, 'Location', 'southwest');
title('Classifier accuracy under different noise models');
exportgraphics(gcf, fullfile('results', 'day8_accuracy_vs_snr.png'), 'Resolution', 200);

figure('Name', 'Confusion, Gaussian 0 dB');
confusionchart(testLab, predG0);
title('Gaussian noise at 0 dB SNR');
exportgraphics(gcf, fullfile('results', 'day8_confusion_gaussian_0dB.png'), 'Resolution', 200);

%% 4. Pitch methods on noisy speech (Gaussian noise)
sp = find(testLab == 'speech');
sp = sp(1:min(30, numel(sp)));
sos = designBandpass(fs, 80, 7500, 4);
frameLen = round(0.040 * fs);  hop = round(0.010 * fs);

pitchAcc = zeros(2, numel(snrs));       % rows: autocorr, cepstrum
cnt = zeros(1, numel(snrs));
okA = zeros(1, numel(snrs));  okC = zeros(1, numel(snrs));
for k = 1:numel(sp)
    xc = X0{sp(k)};
    yc = filtfilt(sos, 1, xc);
    fbuilt = pitch(yc, fs, 'Method', 'NCF', 'Range', [60 400], ...
        'WindowLength', frameLen, 'OverlapLength', frameLen - hop);
    fref0 = pitchTrack(yc, fs, 'autocorr', frameLen, hop);    % clean voicing decision
    n0 = min(numel(fref0), numel(fbuilt));
    ref = fbuilt(1:n0)';
    useFrames = fref0(1:n0) > 0;                              % frames that are clearly voiced when clean

    for b = 1:numel(snrs)
        rng(1000 + 10 * k + b);
        yn = filtfilt(sos, 1, addNoise(xc, snrs(b), 'gaussian'));
        fa = pitchTrack(yn, fs, 'autocorr', frameLen, hop);
        fc = pitchTrack(yn, fs, 'cepstrum', frameLen, hop);
        n1 = min([n0 numel(fa) numel(fc)]);
        u = useFrames(1:n1);
        r = ref(1:n1);
        okA(b) = okA(b) + sum(abs(fa(u(:)') - r(u(:)')) ./ r(u(:)') < 0.05 & fa(u(:)') > 0);
        okC(b) = okC(b) + sum(abs(fc(u(:)') - r(u(:)')) ./ r(u(:)') < 0.05 & fc(u(:)') > 0);
        cnt(b) = cnt(b) + sum(u);
    end
end
pitchAcc(1, :) = 100 * okA ./ cnt;
pitchAcc(2, :) = 100 * okC ./ cnt;

PT = array2table(pitchAcc, 'RowNames', {'Autocorrelation', 'Cepstrum'}, ...
    'VariableNames', {'SNR_20dB', 'SNR_10dB', 'SNR_5dB', 'SNR_0dB'});
fprintf('\nPitch accuracy on noisy speech (%% of clean-voiced frames within 5%% of reference):\n');
disp(PT);
writetable(PT, fullfile('results', 'day8_pitch_vs_snr.csv'), 'WriteRowNames', true);

figure('Name', 'Pitch accuracy vs SNR');
plot(snrs, pitchAcc', '-o', 'LineWidth', 1.5); grid on; set(gca, 'XDir', 'reverse');
xlabel('SNR (dB)'); ylabel('Pitch accuracy (%)');
legend('Autocorrelation', 'Cepstrum', 'Location', 'southwest');
title('Pitch detection on noisy speech (Gaussian noise)');
exportgraphics(gcf, fullfile('results', 'day8_pitch_vs_snr.png'), 'Resolution', 200);

disp('Day 8 done. Tables and plots saved in results\');

%% ---------------------------------------------------------------- local function
function pred = classifyBatch(clips, fs, net, mu, sg, classes)
    F = zeros(numel(clips), 35);
    for i = 1:numel(clips)
        F(i, :) = extractFeatures(clips{i}, fs);
    end
    Fn = (F - mu) ./ sg;
    scores = net(Fn');
    [~, k] = max(scores, [], 1);
    pred = categorical(classes(k(:)), classes);
end