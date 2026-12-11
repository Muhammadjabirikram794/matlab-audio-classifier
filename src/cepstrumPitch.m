function f0 = cepstrumPitch(frame, fs, fmin, fmax, thr)
% CEPSTRUMPITCH  Pitch of one frame by the real cepstrum (0 = unvoiced).
%   f0 = cepstrumPitch(frame, 16000, 60, 400, 0.1)
%   thr : minimum cepstral peak height to call the frame voiced (tune it!).
if nargin < 3, fmin = 60;  end
if nargin < 4, fmax = 400; end
if nargin < 5, thr  = 0.1; end

frame = frame(:) - mean(frame);
N = numel(frame);
if sum(frame.^2) < 1e-8, f0 = 0; return; end

nfft = 2^nextpow2(4 * N);
X = fft(frame .* hamming(N), nfft);
c = real(ifft(log(abs(X) + eps)));       % real cepstrum

qMin = floor(fs / fmax);
qMax = min(ceil(fs / fmin), N - 1);
seg = c(qMin+1 : qMax+1);                % cepstrum index = quefrency + 1
[pk, i] = max(seg);
if pk < thr, f0 = 0; return; end
q = qMin + i - 1;
f0 = fs / q;
end