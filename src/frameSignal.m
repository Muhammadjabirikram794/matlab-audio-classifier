function frames = frameSignal(x, frameLen, hop)
% FRAMESIGNAL  Cut a signal into overlapping frames.
%   frames = frameSignal(x, 400, 200)
% Returns a matrix of size frameLen x nFrames (one frame per column).
% Frames that would run past the end of the signal are dropped.
x = x(:);
nFrames = floor((numel(x) - frameLen) / hop) + 1;
idx = (1:frameLen)' + (0:nFrames-1) * hop;   % frameLen x nFrames indices
frames = x(idx);
end