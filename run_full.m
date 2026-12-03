% ---------------------------------------------------------------------------
% run_full.m  --  Full version of the edited "smoke test" x100 times its sample
%
% This is the full-resolution run, with the packet argument set to 100.
%
% Source: https://github.com/jmstujenske/Spatiotemporal-Dynamics-Fiber-Optic
% Cite:   Stujenske JM, Spellman T, Gordon JA (2015) Cell Reports 12:525-534.
%         https://doi.org/10.1016/j.celrep.2015.06.036
% ---------------------------------------------------------------------------
more off;
fprintf('=== environment ===\n');
if exist('OCTAVE_VERSION', 'builtin')
  fprintf('GNU Octave %s\n', version());
else
  fprintf('MATLAB %s\n', version());
end
fprintf('nansum available: %d\n', exist('nansum') > 0);

% --- Stage 1: photon transport -------------------------------------------
% Args: (model 1 = Johansson 2010 optical coefficients, fiber radius 0.031 mm
%        = 62 um diameter, NA 0.22, 532 nm, 1 x 100,000 photon packets).
fprintf('\n=== [1] MonteCarloLight: 1e7 packets ===\n');
tic;
[frac_abs, frac_trans, params, r, depth] = MonteCarloLight(1, .031, .22, 532, 100);
fprintf('PASS in %.1f s\n', toc);
fprintf('  grid %d x %d | peak fractional transport %.4g [1/mm^2]\n', ...
        size(frac_trans,1), size(frac_trans,2), max(frac_trans(:)));
fprintf('  interpolated at 532 nm: absorption %.4g /mm, scattering %.4g /mm, g %.4g (dimensionless)\n', ...
        params.absorption, params.scattering, params.g);
% Fluence rate [mW/mm^2] = Power [mW] * frac_trans, per the function header.
fprintf('  => peak fluence rate at 1 mW: %.4g mW/mm^2\n', 1 * max(frac_trans(:)));

% --- Stage 2: bio-heat ----------------------------------------------------
% Args: (frac_abs, params, 0.03 mm step, laser on at 0 s, off at 60 s,
%        simulate to 120 s, 10 mW, save at 6 s, average over 0.25 mm radius).
fprintf('\n=== [2] HeatDiffusionLight: 10 mW, 60 s on ===\n');
tic;
[u_time, u_space, t, r2, depth2] = HeatDiffusionLight(frac_abs, params, .03, 0, 60, 120, 10, 6, .25);
fprintf('PASS in %.1f s\n', toc);
fprintf('  peak ABSOLUTE temperature: %.3f degC\n', max(u_space(:)));
fprintf('  peak temperature RISE:     %.3f degC\n', max(u_space(:)) - 37);
% --- Stage 3: the publication-quality plotter (cosmetic only) -------------
% LightHeatPlotter uses makecform/applycform (MATLAB Image Processing Toolbox)
% to colour the map with the true perceived hue of the wavelength. If this
% stage fails, NOTHING scientific is lost -- stage 4 plots the same data.
fprintf('\n=== [3] LightHeatPlotter (expected to fail without Image Processing Toolbox) ===\n');
try
  figure;
  LightHeatPlotter(r, depth, log10(frac_trans./max(frac_trans(:))), 532);
  caxis([-4 0]);
  fprintf('PASS - plotter works\n');
catch err
  fprintf('FAIL (not fatal): %s\n', err.message);
end

% --- Stage 4: toolbox-free plots -----------------------------------------
fprintf('\n=== [4] fallback plots ===\n');
figure; imagesc(r, depth, log10(frac_trans./max(frac_trans(:)))); caxis([-4 0]);
colormap('hot'); colorbar; xlabel('radial distance (mm)'); ylabel('depth (mm)');
title('log_{10} relative fluence, 532 nm');
print('fig1_intensity.png', '-dpng');

dT_space = u_space(:,:,1) - 37;   % HeatDiffusionLight returns ABSOLUTE temperature
figure; imagesc(r2, depth2, dT_space); caxis([0 4.2]); colormap('hot'); colorbar;
xlabel('radial distance (mm)'); ylabel('depth (mm)');
title('temperature rise (degC), 10 mW continuous, 60 s');
print('fig2_deltaT.png', '-dpng');

dT_time = u_time - 37;
figure; imagesc(t, depth2, dT_time); caxis([0 2.2]); colormap('hot'); colorbar;
xlabel('time (s)'); ylabel('depth (mm)');
title('temperature rise (degC) during 60 s illumination at 10 mW');
print('fig3_timecourse.png', '-dpng');

fprintf('PASS - wrote fig1_intensity.png, fig2_temperature.png, fig3_timecourse.png\n');
fprintf('\n=== smoke test complete ===\n');

save('-v7','run_1e7.mat','frac_abs','frac_trans','params','r','depth','u_time','u_space','t','r2','depth2');
fprintf('saved run_1e7.mat\n');
