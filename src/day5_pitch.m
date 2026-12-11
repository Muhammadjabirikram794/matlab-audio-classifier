% DAY5_PITCH  Pitch detection: own autocorrelation and cepstrum methods,
% compared with MATLAB's built-in pitch() function.
% Run from the project root after Days 2-4 files exist.
if ~exist('results', 'dir'), mkdir('results'); end

fs       = 16000;
frameLen = round(0.040 * fs);     % 640 samples
hop      = round(0.010 * fs);     % 160 samples
sos      = designBandpass(fs, 80, 7500, 4);

%% 0. Sanity test on synthetic signals
t  = (0:frameLen-1)' / fs;
sine = sin(2*pi*200*t);                                  % pure 200 Hz tone
harm = zeros(size(t));
for k = 1:10, harm = harm + sin(2*pi*200*k*t) / k; end   % 200 Hz + 9 harmonics
fprintf('--- Sanity test (true pitch = 200 Hz) ---\n');
fprintf('autocorr on pure sine     : %.1f Hz\n', autocorrPitch(sine, fs));
fprintf('autocorr on harmonic tone : %.1f Hz\n', autocorrPitch(harm, fs));
fprintf('cepstrum on harmonic tone : %.1f Hz\n', cepstrumPitch(harm, fs));
fprintf('(a pure sine has no harmonics, so the cepstrum method is not meant for it)\n\n');

%% A. Pitch tracks on one clip per class (own methods vs built-in)
ads = audioDatastore(fullfile('data','processed'), ...
    'IncludeSubfolders', true, 'LabelSource', 'foldernames');
classes = categories(ads.Labels);
nC = numel(classes);

figure('Name', 'Pitch tracks', 'Position', [100 100 1000 800]);
for c = 1:nC
    idx = find(ads.Labels == classes{c}, 1);
    [x, ~] = audioread(ads.Files{idx});
    y = filtfilt(sos, 1, x);

    [fa, tt] = pitchTrack(y, fs, 'autocorr', frameLen, hop);
    [fc, ~]  = pitchTrack(y, fs, 'cepstrum', frameLen, hop);
    [fb, loc] = pitch(y, fs, 'Method', 'NCF', 'Range', [60 400], ...
        'WindowLength', frameLen, 'OverlapLength', frameLen - hop);

    fa(fa == 0) = NaN;  fc(fc == 0) = NaN;     % NaN = unvoiced (not plotted)

    subplot(nC, 1, c);
    plot(tt, fa, '.', 'MarkerSize', 8); hold on;
    plot(tt, fc, 'x', 'MarkerSize', 5);
    plot(loc / fs, fb, '-', 'LineWidth', 1);
    hold off; grid on; ylim([0 450]);
    ylabel('Pitch (Hz)'); title(classes{c});
    if c == 1, legend('autocorrelation', 'cepstrum', 'built-in (NCF)', 'Location', 'best'); end
    if c == nC, xlabel('Time (s)'); end

    % Agreement of own autocorrelation with built-in on this clip
    n = min(numel(fa), numel(fb));
    a = fa(1:n);
    b = fb(1:n);  b = b(:)';
    both = ~isnan(a) & (b > 0);
    if any(both)
        agree = mean(abs(a(both) - b(both)) ./ b(both) < 0.05);
        fprintf('%s: own autocorr agrees with built-in (within 5%%) on %.0f%% of %d shared voiced frames\n', ...
            classes{c}, 100 * agree, nnz(both));
    else
        fprintf('%s: no frames where both methods found a pitch\n', classes{c});
    end
end
exportgraphics(gcf, fullfile('results', 'day5_pitch_tracks.png'), 'Resolution', 200);

%% B. Statistics over 30 clips per class (own methods)
nClips = 30;
vf = zeros(nC, 2);      % voiced fraction: [autocorr cepstrum]
med = zeros(nC, 2);     % median pitch of voiced frames
for c = 1:nC
    files = ads.Files(ads.Labels == classes{c});
    nUse = min(nClips, numel(files));
    va = zeros(nUse, 1); vc = zeros(nUse, 1);
    pa = []; pc = [];
    for k = 1:nUse
        [x, ~] = audioread(files{k});
        y = filtfilt(sos, 1, x);
        fa = pitchTrack(y, fs, 'autocorr', frameLen, hop);
        fc = pitchTrack(y, fs, 'cepstrum', frameLen, hop);
        va(k) = mean(fa > 0);  vc(k) = mean(fc > 0);
        pa = [pa fa(fa > 0)]; %#ok<AGROW>
        pc = [pc fc(fc > 0)]; %#ok<AGROW>
    end
    vf(c, :) = [mean(va) mean(vc)];
    med(c, 1) = median(pa);  med(c, 2) = median(pc);
end

summary = table(classes, vf(:,1), vf(:,2), med(:,1), med(:,2), ...
    'VariableNames', {'Class','VoicedFrac_Autocorr','VoicedFrac_Cepstrum', ...
    'MedianPitch_Autocorr','MedianPitch_Cepstrum'});
disp(summary);
writetable(summary, fullfile('results', 'day5_pitch_summary.csv'));

figure('Name', 'Voiced fraction', 'Position', [100 100 600 350]);
bar(categorical(classes), vf); ylabel('Fraction of voiced frames');
legend('autocorrelation', 'cepstrum'); title('How often each method finds a pitch');
exportgraphics(gcf, fullfile('results', 'day5_voiced_fraction.png'), 'Resolution', 200);

disp('Day 5 done. Plots and table saved in results\');