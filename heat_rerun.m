% heat_rerun.m -- re-run the heat solver ONLY, reusing the saved light simulation.
%
% Why this exists: the authors' example saves the spatial temperature field at
% 6 s (the 8th argument of HeatDiffusionLight, t_save = 6). That is not the
% steady state, so here the field is saved at 1 s and at 60 s instead.
% The light simulation (about 35 min) is NOT repeated; this takes about 6 min.
%
% Needs: the .mat file written by run_full.m, containing frac_abs and params.
% Writes: run_heat_1s_60s.mat   (slice 1 = 1 s, slice 2 = 60 s)

if exist('run_1e7_REAL.mat', 'file')
  runfile = 'run_1e7_REAL.mat';   % saved by hand after run_full crashed while plotting
else
  runfile = 'run_1e7.mat';        % written by run_full.m
end
fprintf('loading %s\n', runfile);
load(runfile, 'frac_abs', 'params');

% Arguments: absorbed-light map, model parameters, 0.03 mm heat grid step,
% laser on at 0 s, off at 60 s, simulate to 120 s, 10 mW,
% save the spatial field at [1 60] s, average over 0.25 mm radius.
[u_time2, u_space2, t2, r2b, depth2b] = ...
    HeatDiffusionLight(frac_abs, params, .03, 0, 60, 120, 10, [1 60], .25);

save('-v7', 'run_heat_1s_60s.mat', 'u_time2', 'u_space2', 't2', 'r2b', 'depth2b');
fprintf('\nsaved run_heat_1s_60s.mat\n');
