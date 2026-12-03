function y = nansum(x, dim)
% NANSUM  Drop-in replacement for MATLAB's Statistics Toolbox nansum.
% Needed because HeatDiffusionLight.m calls nansum, which ships in MATLAB's
% Statistics and Machine Learning Toolbox and in Octave's 'statistics' Forge
% package -- neither is guaranteed to be present.
% Place this file in the same folder as the Stujenske scripts.
  if nargin < 2
    if isvector(x)
      dim = find(size(x) > 1, 1, 'first');
      if isempty(dim), dim = 1; end
    else
      dim = 1;
    end
  end
  x(isnan(x)) = 0;
  y = sum(x, dim);
end
