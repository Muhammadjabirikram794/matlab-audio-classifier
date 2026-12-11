function [f0, tFrame] = pitchTrack(x, fs, method, frameLen, hop)
% PITCHTRACK  Frame-by-frame pitch of a signal.
%   [f0, t] = pitchTrack(x, 16000, 'autocorr')     or 'cepstrum'
%   f0 is 0 where the frame is unvoiced.
if nargin < 4, frameLen = round(0.040 * fs); end   % 40 ms: >= 2 periods at 60 Hz
if nargin < 5, hop = round(0.010 * fs); end        % 10 ms hop

frames = frameSignal(x, frameLen, hop);
nF = size(frames, 2);
f0 = zeros(1, nF);
for k = 1:nF
    switch lower(method)
        case 'autocorr'
            f0(k) = autocorrPitch(frames(:, k), fs);
        case 'cepstrum'
            f0(k) = cepstrumPitch(frames(:, k), fs);
        otherwise
            error('Unknown method: %s', method);
    end
end
tFrame = ((0:nF-1) * hop + frameLen/2) / fs;
end