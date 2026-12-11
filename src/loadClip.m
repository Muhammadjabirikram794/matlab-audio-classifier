function x = loadClip(file, startSec)
% LOADCLIP  Read audio, convert to mono 16 kHz, cut/pad to exactly 3 s.
%   x = loadClip(file)            starts at 0 s
%   x = loadClip(file, startSec)  starts at startSec
targetFs = 16000;
len = 3 * targetFs;
if nargin < 2, startSec = 0; end

[x, fs] = audioread(file);
x = mean(x, 2);                          % mono
if fs ~= targetFs
    x = resample(x, targetFs, fs);       % 16 kHz
end

s = round(startSec * targetFs) + 1;
if s > numel(x), s = 1; end
x = x(s:end);

if numel(x) >= len
    x = x(1:len);                        % trim
else
    x = [x; zeros(len - numel(x), 1)];   % pad with zeros
end

x = x / (max(abs(x)) + eps);             % peak normalize
end