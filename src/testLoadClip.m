cd('D:\my_work\5th_semester\signal_and_systems\project')
addpath('src')

% Pick one file from each source
sp = dir(fullfile('data','LibriSpeech','**','*.flac'));
mu = dir(fullfile('data','gtzan','Data','genres_original','**','*.wav'));
no = dir(fullfile('data','UrbanSound8k','fold1','*.wav'));

files = { fullfile(sp(1).folder, sp(1).name), ...
    fullfile(mu(1).folder, mu(1).name), ...
    fullfile(no(1).folder, no(1).name) };
names = {'speech','music','noise'};

for i = 1:3
    x = loadClip(files{i});
    fprintf('%s: length=%d samples, max=%.2f\n', names{i}, numel(x), max(abs(x)));
    subplot(3,1,i); plot((0:numel(x)-1)/16000, x); title(names{i});
    sound(x, 16000); pause(3.5);
end