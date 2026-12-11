function n = makeNoise(len, type, m)
% MAKENOISE  Zero-mean noise samples of a given distribution (column vector).
%   n = makeNoise(48000, 'gaussian')
%   n = makeNoise(48000, 'rayleigh')
%   n = makeNoise(48000, 'nakagami', 0.5)      % shape parameter m (2*m must be an integer)
%
% Rayleigh and Nakagami-m values are magnitudes (always >= 0). To make them
% usable as noise we give each sample a random +/- sign, which keeps the
% magnitude distribution exactly and makes the noise zero-mean.
%
% Only base MATLAB is used (no Statistics Toolbox):
%   Rayleigh(sigma=1) magnitude  = sqrt(randn^2 + randn^2)
%   Nakagami(m, Omega=1) magnitude = sqrt(Gamma(shape m, scale 1/m)), and
%   Gamma(m, theta) = (theta/2) * chi-square(2m) = (theta/2) * sum of 2m squared normals.
switch lower(type)
    case 'gaussian'
        n = randn(len, 1);
    case 'rayleigh'
        r = sqrt(randn(len, 1).^2 + randn(len, 1).^2);
        n = r .* sign(randn(len, 1));
    case 'nakagami'
        if nargin < 3, error('Nakagami needs the shape parameter m'); end
        nu = round(2 * m);
        if abs(nu - 2*m) > 1e-9, error('2*m must be an integer (e.g. 0.5, 1, 1.5, 3)'); end
        theta = 1 / m;                                 % Omega = 1
        g = (theta / 2) * sum(randn(len, nu).^2, 2);   % Gamma(m, theta)
        r = sqrt(g);
        n = r .* sign(randn(len, 1));
    otherwise
        error('Unknown noise type: %s', type);
end
end