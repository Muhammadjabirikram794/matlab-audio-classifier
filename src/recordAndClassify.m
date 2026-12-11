function recordAndClassify(seconds)
% RECORDANDCLASSIFY  Record from the microphone and classify what it hears.
%   recordAndClassify        % records 3 s
%   recordAndClassify(5)     % records 5 s
% Speak, play music, or make a noise when it says "Recording...".
if nargin < 1, seconds = 3; end
fs = 16000;
rec = audiorecorder(fs, 16, 1);

disp('Get ready...');  pause(1);
disp('Recording...');
recordblocking(rec, seconds);
disp('Done.');
x = getaudiodata(rec);

if max(abs(x)) < 0.005
    warning('The recording is almost silent. Check the microphone and Windows microphone permission.');
end

[label, probs, segLabels] = classifySignal(x, fs); %#ok<ASGLU>
classes = {'music', 'noise', 'speech'};
for k = 1:numel(classes)
    fprintf('  %-7s %5.1f %%\n', classes{k}, 100 * probs(k));
end
fprintf('==> Predicted class: %s\n\n', upper(label));

figure('Name', 'Live test');
subplot(2, 1, 1);
plot((0:numel(x) - 1) / fs, x); xlabel('Time (s)'); ylabel('Amplitude');
title(['Recorded sound  ->  predicted: ' upper(label)]);
subplot(2, 1, 2);
bar(categorical(classes), 100 * probs); ylabel('Probability (%)'); ylim([0 100]);
title('Class probabilities');
sound(x, fs);
end