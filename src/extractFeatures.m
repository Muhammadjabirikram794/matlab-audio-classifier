function [feat, names] = extractFeatures(x, fs)
% EXTRACTFEATURES  One feature vector (1 x 35) for a 3 s clip.
%   [feat, names] = extractFeatures(x, 16000)
% x is the raw clip (as saved by buildDataset, or the same clip with noise
% added). The band-pass filter is applied here, so you can pass noisy
% clips straight in on Day 8.
%
% Features (35):
%   ZCR mean/std, RMS mean/std, log10-energy mean/std        (6)
%   pitch mean/std over voiced frames, voiced fraction        (3)
%   13 MFCC means and 13 MFCC stds                            (26)
frameLen = round(0.025 * fs);     % 400 samples
hop      = frameLen / 2;          % 200 samples

sos = designBandpass(fs, 80, 7500, 4);
y = filtfilt(sos, 1, x(:));

% Time-domain features (Day 4)
frames = frameSignal(y, frameLen, hop);
[zcr, rmsV, en] = timeFeatures(frames);
logEn = log10(en + 1e-10);

% Pitch (Day 5, autocorrelation)
f0 = pitchTrack(y, fs, 'autocorr');
v = f0(f0 > 0);
voicedFrac = mean(f0 > 0);
if isempty(v), pm = 0; ps = 0; else, pm = mean(v); ps = std(v); end

% MFCC (Day 6)
C = myMFCC(y, fs, 13, frameLen, hop, 26);

feat = [mean(zcr) std(zcr) mean(rmsV) std(rmsV) mean(logEn) std(logEn) ...
    pm ps voicedFrac mean(C, 2)' std(C, 0, 2)'];

if nargout > 1
    names = {'zcr_mean','zcr_std','rms_mean','rms_std','logE_mean','logE_std', ...
        'pitch_mean','pitch_std','voiced_frac'};
    for k = 1:13, names{end+1} = sprintf('mfcc%d_mean', k); end %#ok<AGROW>
    for k = 1:13, names{end+1} = sprintf('mfcc%d_std',  k); end %#ok<AGROW>
end
end