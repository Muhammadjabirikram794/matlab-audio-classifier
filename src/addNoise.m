function [y, n] = addNoise(x, snrDb, type, m)
% ADDNOISE  Add noise to a signal at an exact SNR (in dB).
%   y = addNoise(x, 10, 'gaussian')
%   y = addNoise(x, 5,  'nakagami', 3)
% SNR = 10*log10( P_signal / P_noise ), so the noise is scaled by
%   sqrt( P_signal / (P_noise * 10^(SNR/10)) ).
if nargin < 4, m = 1; end
x = x(:);
n = makeNoise(numel(x), type, m);
Ps = mean(x .^ 2);
Pn = mean(n .^ 2);
n = n * sqrt(Ps / (Pn * 10 ^ (snrDb / 10)));
y = x + n;
end