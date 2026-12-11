% DAY3_FILTER  Butterworth band-pass (80 Hz - 7.5 kHz): design, response, and
% before/after plots for one clip per class.
% Run from the project root after buildDataset.
if ~exist('results', 'dir'), mkdir('results'); end

fs = 16000;
f1 = 80;  f2 = 7500;  order = 4;

%% 1. Design the filter and plot its frequency response
sos = designBandpass(fs, f1, f2, order);

[H, f] = freqz(sos, 8192, fs);
figure('Name','Filter response');
subplot(2,1,1);
plot(f, 20*log10(abs(H) + eps), 'LineWidth', 1.2); grid on;
xlim([0 fs/2]); ylim([-80 5]);
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
title(sprintf('Butterworth band-pass, %d-%d Hz, order %d (single pass)', f1, f2, 2*order));
subplot(2,1,2);
semilogx(f(2:end), 20*log10(abs(H(2:end)) + eps), 'LineWidth', 1.2); grid on;
xlim([10 fs/2]); ylim([-80 5]);
xlabel('Frequency (Hz, log scale)'); ylabel('Magnitude (dB)');
title('Same response on a log frequency axis');
exportgraphics(gcf, fullfile('results','day3_filter_response.png'), 'Resolution', 200);

%% 2. Apply the filter to one clip per class
ads = audioDatastore(fullfile('data','processed'), ...
    'IncludeSubfolders', true, 'LabelSource', 'foldernames');
classes = categories(ads.Labels);

for i = 1:numel(classes)
    idx = find(ads.Labels == classes{i}, 1);
    [x, ~] = audioread(ads.Files{idx});
    y = filtfilt(sos, 1, x);                 % zero-phase filtering
    t = (0:numel(x)-1) / fs;

    % Power spectra (Welch)
    [Px, fx] = pwelch(x, hamming(512), 256, 1024, fs);
    [Py, fy] = pwelch(y, hamming(512), 256, 1024, fs);

    figure('Name', ['Before/after: ' classes{i}]);
    subplot(3,1,1); plot(t, x); title([classes{i} ' - original']);
    xlabel('Time (s)'); ylabel('Amplitude'); ylim([-1.1 1.1]);
    subplot(3,1,2); plot(t, y); title([classes{i} ' - filtered']);
    xlabel('Time (s)'); ylabel('Amplitude'); ylim([-1.1 1.1]);
    subplot(3,1,3);
    plot(fx, 10*log10(Px + eps), fy, 10*log10(Py + eps), 'LineWidth', 1);
    grid on; legend('original', 'filtered');
    xlabel('Frequency (Hz)'); ylabel('Power (dB)');
    title([classes{i} ' - spectrum before vs after']);

    exportgraphics(gcf, fullfile('results', ['day3_' classes{i} '_before_after.png']), ...
        'Resolution', 200);
end

disp('Day 3 done. Plots saved in results\');