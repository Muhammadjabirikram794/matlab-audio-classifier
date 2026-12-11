function [C, logMel] = myMFCC(x, fs, nCoef, frameLen, hop, nFilt)
% MYMFCC  MFCCs computed step by step.
%   C = myMFCC(x, 16000)                    13 coefficients, 25 ms frames, 12.5 ms hop
%   [C, logMel] = myMFCC(x, fs, 13, 400, 200, 26)
% C is nCoef x nFrames. logMel is nFilt x nFrames (log filterbank energies).
if nargin < 3, nCoef    = 13;                end
if nargin < 4, frameLen = round(0.025 * fs); end
if nargin < 5, hop      = frameLen / 2;      end
if nargin < 6, nFilt    = 26;                end

% 1. Framing and windowing
frames = frameSignal(x, frameLen, hop);
frames = frames .* hamming(frameLen);

% 2. FFT -> power spectrum (one-sided)
nfft = 2 ^ nextpow2(frameLen);
X = fft(frames, nfft, 1);
P = abs(X(1:nfft/2 + 1, :)) .^ 2 / nfft;

% 3. Mel filterbank energies
fb = melFilterbank(nFilt, nfft, fs);
melE = fb * P;

% 4. Log
logMel = log(melE + eps);

% 5. DCT, keep the first nCoef coefficients
allC = dct(logMel);                      % DCT along each column (frame)
C = allC(1:nCoef, :);
end