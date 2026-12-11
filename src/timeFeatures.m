function [zcr, rmsVal, energy] = timeFeatures(frames)
% TIMEFEATURES  Short-time zero-crossing rate, RMS and energy per frame.
%   frames : frameLen x nFrames matrix from frameSignal
%   Each output is a 1 x nFrames row vector.
%
%   ZCR    = (1/(2N)) * sum |sign(x[n]) - sign(x[n-1])|   (raw frame)
%   RMS    = sqrt( mean( (w.*x).^2 ) )                    (Hamming-windowed)
%   energy = sum( (w.*x).^2 )                             (Hamming-windowed)
N = size(frames, 1);

s = sign(frames);
s(s == 0) = 1;                                 % treat exact zeros as positive
zcr = sum(abs(diff(s, 1, 1)), 1) / (2 * N);

w  = hamming(N);
fw = frames .* w;                              % windowed frames
energy = sum(fw .^ 2, 1);
rmsVal = sqrt(mean(fw .^ 2, 1));
end