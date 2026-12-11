% CHECKDATASET  Verify the processed dataset loads with labels and looks right.
if ~exist('results', 'dir'), mkdir('results'); end

ads = audioDatastore(fullfile('data','processed'), ...
    'IncludeSubfolders', true, 'LabelSource', 'foldernames');
disp(countEachLabel(ads))

classes = categories(ads.Labels);
figure;
for i = 1:numel(classes)
    idx = find(ads.Labels == classes{i}, 1);
    [x, fs] = audioread(ads.Files{idx});
    t = (0:numel(x)-1)/fs;
    subplot(numel(classes),1,i); plot(t, x);
    title(classes{i}); xlabel('Time (s)'); ylabel('Amplitude');
end
exportgraphics(gcf, fullfile('results','day2_sample_waveforms.png'), 'Resolution', 200);

% Listen to one clip per class (press a key between clips)
for i = 1:numel(classes)
    idx = find(ads.Labels == classes{i}, 1);
    [x, fs] = audioread(ads.Files{idx});
    fprintf('Playing: %s\n', classes{i});
    sound(x, fs); pause(3.5);
end