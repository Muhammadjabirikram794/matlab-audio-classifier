function [label, probs, segLabels] = classifySignal(x, fsIn)
% CLASSIFYSIGNAL  Classify any audio signal as speech, music or noise.
%   [label, probs, segLabels] = classifySignal(x, fs)
% Uses the trained network in model.mat (run from the project root folder).
% Long signals are cut into 3 s segments; probs is the average probability
% over segments, label the most likely class, segLabels the class of each segment.
persistent M
if isempty(M)
    if ~isfile('model.mat')
        error(['model.mat not found. Run from the project folder: ' ...
            'cd(''D:\my_work\5th_semester\signal_and_systems\project'')']);
    end
    M = load('model.mat');            % net, mu, sg, classes
end

fs  = 16000;
len = 3 * fs;
x = mean(x, 2);                       % mono
if fsIn ~= fs
    x = resample(x, fs, fsIn);
end
n = numel(x);

starts = 0:len:max(n - 1, 0);
P = [];
for s = starts
    seg = x(s + 1 : min(s + len, n));
    if numel(seg) < 1.5 * fs && ~isempty(P)
        continue;                     % ignore a short leftover piece
    end
    if numel(seg) < len
        seg = [seg; zeros(len - numel(seg), 1)];
    end
    seg = seg / (max(abs(seg)) + eps);            % same peak normalisation as training
    feat = extractFeatures(seg, fs);
    fn = (feat - M.mu) ./ M.sg;
    p = M.net(fn')';                               % 1 x classes (softmax probabilities)
    P = [P; p]; %#ok<AGROW>
end

probs = mean(P, 1);
[~, k] = max(probs);
label = M.classes{k};
[~, kk] = max(P, [], 2);
segLabels = M.classes(kk);
end