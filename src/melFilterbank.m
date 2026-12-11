function fb = melFilterbank(nFilt, nfft, fs, fLow, fHigh)
% MELFILTERBANK  Triangular mel-spaced filterbank.
%   fb = melFilterbank(26, 512, 16000)
% Returns nFilt x (nfft/2+1). Multiply by a power spectrum column to get
% the energy in each mel band.
if nargin < 4, fLow  = 0;     end
if nargin < 5, fHigh = fs/2;  end

hz2mel = @(f) 2595 * log10(1 + f / 700);
mel2hz = @(m) 700 * (10 .^ (m / 2595) - 1);

melPts = linspace(hz2mel(fLow), hz2mel(fHigh), nFilt + 2);
hzPts  = mel2hz(melPts);                 % filter edges and centres in Hz
f = (0:nfft/2) * fs / nfft;              % FFT bin frequencies

fb = zeros(nFilt, numel(f));
for m = 1:nFilt
    lo = hzPts(m);  ce = hzPts(m+1);  hi = hzPts(m+2);
    up   = (f - lo) / (ce - lo);         % rising edge
    down = (hi - f) / (hi - ce);         % falling edge
    fb(m, :) = max(0, min(up, down));
end
end