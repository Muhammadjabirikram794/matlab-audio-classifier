function f0 = autocorrPitch(frame, fs, fmin, fmax, thr)
% AUTOCORRPITCH  Pitch of one frame by autocorrelation (0 = unvoiced).
%   f0 = autocorrPitch(frame, 16000, 60, 400, 0.3)
%   thr : minimum normalized autocorrelation peak to call the frame voiced.
if nargin < 3, fmin = 60;  end
if nargin < 4, fmax = 400; end
if nargin < 5, thr  = 0.3; end

frame = frame(:) - mean(frame);          % remove DC
N = numel(frame);
r = xcorr(frame);                        % lags -(N-1) ... (N-1)
r0 = r(N);                               % zero-lag value (= energy)
if r0 < 1e-8, f0 = 0; return; end        % silent frame
r = r(N:end) / r0;                       % lags 0..N-1, normalized so r(lag 0) = 1

lagMin = floor(fs / fmax);
lagMax = min(ceil(fs / fmin), N - 1);
seg = r(lagMin+1 : lagMax+1);            % r index = lag + 1

[pks, locs] = findpeaks(seg);
if isempty(pks), f0 = 0; return; end
m = max(pks);
if m < thr, f0 = 0; return; end          % weak periodicity -> unvoiced
first = find(pks >= 0.9 * m, 1);         % first strong peak (avoids octave errors)
lag = lagMin + locs(first) - 1;
f0 = fs / lag;
end