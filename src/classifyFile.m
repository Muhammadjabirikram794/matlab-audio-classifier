function classifyFile(path)
% CLASSIFYFILE  Classify an audio file (wav, mp3, flac, m4a ...).
%   classifyFile('D:\my_work\test_sounds\my_voice.wav')
% Prints the result and shows the waveform with the class probabilities.
[x, fs] = audioread(path);
[label, probs, segLabels] = classifySignal(x, fs);

classes = {'music', 'noise', 'speech'};
fprintf('\nFile: %s\n', path);
fprintf('Duration: %.1f s, segments classified: %d\n', size(x, 1) / fs, numel(segLabels));
for k = 1:numel(classes)
    fprintf('  %-7s %5.1f %%\n', classes{k}, 100 * probs(k));
end
fprintf('==> Predicted class: %s\n\n', upper(label));

figure('Name', 'Classification result');
subplot(2, 1, 1);
t = (0:size(x, 1) - 1) / fs;
plot(t, mean(x, 2)); xlabel('Time (s)'); ylabel('Amplitude');
title(sprintf('%s  ->  predicted: %s', path, upper(label)), 'Interpreter', 'none');
subplot(2, 1, 2);
bar(categorical(classes), 100 * probs); ylabel('Probability (%)'); ylim([0 100]);
title('Class probabilities');
sound(x, fs);
end