function sos = designBandpass(fs, f1, f2, order)
% DESIGNBANDPASS  Butterworth band-pass as second-order sections (stable).
%   sos = designBandpass(16000, 80, 7500, 4)
% order is the low-pass/high-pass prototype order; band-pass is 2*order.
if nargin < 2, f1 = 80;   end
if nargin < 3, f2 = 7500; end
if nargin < 4, order = 4; end
Wn = [f1 f2] / (fs/2);                    % normalized (must be < 1)
[z, p, k] = butter(order, Wn, 'bandpass');
[sos, g] = zp2sos(z, p, k);
sos(1, 1:3) = sos(1, 1:3) * g;            % fold the gain into section 1
end