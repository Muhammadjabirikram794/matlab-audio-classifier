function buildDataset()
% BUILDDATASET  Create 300 clips (3 s, 16 kHz, mono) per class:
%   speech (LibriSpeech), music (GTZAN), noise (UrbanSound8K).
% Run from the project root:  cd('D:\my_work\5th_semester\signal_and_systems\project')
rng(1);                                   % reproducible random picks
nPerClass = 300;
fs = 16000;

speechDir = fullfile('data','LibriSpeech');
musicDir  = fullfile('data','gtzan','Data','genres_original');
urbanDir  = fullfile('data','UrbanSound8k');
outDir    = fullfile('data','processed');

% ---- SPEECH ----
f = dir(fullfile(speechDir, '**', '*.flac'));
speech = fullfile({f.folder}, {f.name});
makeClass(speech, 'speech');

% ---- MUSIC ----
f = dir(fullfile(musicDir, '**', '*.wav'));
music = fullfile({f.folder}, {f.name});
music = music(~contains(music, 'jazz.00054'));   % known corrupted file
makeClass(music, 'music');

% ---- NOISE ----
T = readtable(fullfile(urbanDir, 'UrbanSound8K.csv'));
keep = {'air_conditioner','drilling','engine_idling', ...
    'jackhammer','siren','car_horn','dog_bark'};
T = T(ismember(T.class, keep), :);
noise = cell(height(T), 1);
for i = 1:height(T)
    noise{i} = fullfile(urbanDir, sprintf('fold%d', T.fold(i)), char(T.slice_file_name(i)));
end
noise = noise(cellfun(@isfile, noise));          % only files you have
makeClass(noise, 'noise');

fprintf('Done. Clips saved in %s\n', outDir);

% ---------- nested helper ----------
    function makeClass(files, label)
        files = files(randperm(numel(files)));
        d = fullfile(outDir, label);
        if ~exist(d, 'dir'), mkdir(d); end
        count = 0;
        for k = 1:numel(files)
            if count >= nPerClass, break; end
            try
                info = audioinfo(files{k});
                dur = info.TotalSamples / info.SampleRate;
                if dur < 2, continue; end           % skip very short clips
                startSec = rand * max(dur - 3, 0);  % random 3 s window
                x = loadClip(files{k}, startSec);
                count = count + 1;
                audiowrite(fullfile(d, sprintf('%s_%03d.wav', label, count)), x, fs);
            catch ME
                warning('Skipped %s: %s', files{k}, ME.message);
            end
        end
        fprintf('%s: %d clips\n', label, count);
    end
end