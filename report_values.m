% report_values.m -- prints every number quoted in the article, from saved runs.
% Nothing is re-simulated. Run heat_rerun.m first so run_heat_1s_60s.mat exists.

if exist('run_1e7_REAL.mat', 'file'), runfile = 'run_1e7_REAL.mat'; else runfile = 'run_1e7.mat'; end
load(runfile);                  % frac_trans, u_time, t, depth2, ...
load('run_heat_1s_60s.mat');    % u_space2, r2b, depth2b

baseline = 37;                  % degC. HeatDiffusionLight returns ABSOLUTE temperature.
dTt  = u_time - baseline;
dsel = depth2 >= 0 & depth2 <= 0.3;     % 0-300 um below the fibre tip

fprintf('--- light (10^7 photon packets) ---\n');
fprintf('peak fractional transport  = %.4g mm^-2 per mW\n', max(frac_trans(:)));
fprintf('peak fluence rate at 10 mW = %.4g mW/mm^2\n', 10*max(frac_trans(:)));

fprintf('\n--- patch average (250 um circles, 0-300 um below the tip) ---\n');
ts  = [1 5 14 60];
avg = zeros(1, 4);
for n = 1:4
  k = find(t <= ts(n), 1, 'last');
  avg(n) = max(dTt(dsel, k));
  fprintf('at %3d s = %.3f degC\n', ts(n), avg(n));
end
fprintf('5 s  = %.1f %% of the 60 s value (paper states 80 %%, quoted at 400 um)\n',  100*avg(2)/avg(4));
fprintf('14 s = %.1f %% of the 60 s value (paper states 90 %%, quoted at 400 um)\n',  100*avg(3)/avg(4));
fprintf('1 s  = %.1f %% of the 60 s value\n', 100*avg(1)/avg(4));

fprintf('\n--- hottest point (single voxel) ---\n');
pk1  = max(max(u_space2(:,:,1))) - baseline;
pk60 = max(max(u_space2(:,:,2))) - baseline;
fprintf('at  1 s = %.3f degC\n', pk1);
fprintf('at 60 s = %.3f degC   (paper Fig 5A, 532 nm panel: 4.1 degC)\n', pk60);

fprintf('\n--- conversion rates at 60 s, 10 mW ---\n');
avg_rate = avg(4)/10;
pk_rate  = pk60/10;
fprintf('patch average = %.4f degC/mW\n', avg_rate);
fprintf('hottest point = %.4f degC/mW\n', pk_rate);
fprintf('hottest / average = %.2f\n', pk_rate/avg_rate);

fprintf('\n--- predicted rise at 60 s, by power ---\n');
for P = [3 10 15 30]
  fprintf('%2d mW: patch average %.3f degC | hottest point %.3f degC\n', P, avg_rate*P, pk_rate*P);
end

fprintf('\n--- power at which the rise reaches 0.1 degC (Owen onset), patch average ---\n');
fprintf('1 s exposure : %.2f mW\n', 0.1/(avg(1)/10));
fprintf('60 s exposure: %.2f mW\n', 0.1/avg_rate);

fprintf('\n--- matched comparison with Owen: 3 mW for 1 s ---\n');
m = avg(1)*3/10;
fprintf('patch average = %.3f degC = %.1f x Owen''s 0.1 degC\n', m, m/0.1);
fprintf('after dividing by 1.5 (fibre-size factor from the paper''s Fig 4B, an approximation for a patch average): %.3f degC = %.1f x\n', m/1.5, m/1.5/0.1);

% --- OPTIONAL: location check. Owen's in vivo thermocouple sat about 1 mm from the fibre tip.
fprintf('\n--- optional: patch average further from the tip ---\n');
k60 = find(t <= 60, 1, 'last');
for d = [0.4 1.0]
  i = find(depth2 >= d, 1);
  fprintf('%.1f mm below tip: 5 s = %.1f %%, 14 s = %.1f %% of its 60 s value | 60 s = %.3f degC\n', ...
          depth2(i), 100*dTt(i, find(t<=5,1,'last'))/dTt(i,k60), ...
          100*dTt(i, find(t<=14,1,'last'))/dTt(i,k60), dTt(i,k60));
end
