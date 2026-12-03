% plot_figures.m -- regenerates the article's figures from saved runs. No re-simulation.
%
% Needs: the .mat written by run_full.m (or saved by hand), and run_heat_1s_60s.mat
% from heat_rerun.m.
% Two different grids are in play and must not be mixed:
%   light model  -> r, depth                (0.01 mm step)
%   heat solver  -> r2b, depth2b / depth2   (0.03 mm step)
% On Windows, close any image viewer showing fig*.png before running: an open
% viewer locks the file and print() fails.
% Version 1 = as the model returns it. Version 2 = mirrored and cropped as in the paper.

if exist('run_1e7_REAL.mat', 'file'), runfile = 'run_1e7_REAL.mat'; else runfile = 'run_1e7.mat'; end
load(runfile);
load('run_heat_1s_60s.mat');
baseline = 37;      % degC. HeatDiffusionLight returns ABSOLUTE temperature.

% ---------------- Figure 1: light distribution (532 nm) ----------------
M     = log10(frac_trans ./ max(frac_trans(:)));
rv    = r(:)';
rfull = [-rv(end:-1:2), rv];                 % mirror: radius is >= 0 in the model
Mfull = [M(:,end:-1:2), M];
drows = find(depth >= -4 & depth <= 3);

figure; imagesc(r, depth, M); caxis([-4 0]); colormap('hot'); colorbar;
set(gca,'YDir','reverse'); xlabel('radial distance, r (mm)'); ylabel('depth (mm)');
title('log_{10} relative fluence, 532 nm');
print('fig1_v1_raw.png','-dpng');

figure; imagesc(rfull, depth(drows), Mfull(drows,:)); caxis([-4 0]); colormap('hot'); colorbar;
xlim([-3 3]); set(gca,'YDir','reverse'); xlabel('radial distance, r (mm)'); ylabel('depth (mm)');
title('log_{10} relative fluence, 532 nm');
print('fig1_v2_paper_view.png','-dpng');

% ---------------- Figure 2: spatial temperature rise at 60 s ----------------
dT2     = u_space2(:,:,2) - baseline;        % slice 2 = 60 s
rv2     = r2b(:)';
r2full  = [-rv2(end:-1:2), rv2];
dT2full = [dT2(:,end:-1:2), dT2];
drows2  = find(depth2b >= -2 & depth2b <= 2);

figure; imagesc(r2b, depth2b, dT2); caxis([0 4.2]); colormap('hot'); colorbar;
set(gca,'YDir','reverse'); xlabel('radial distance, r (mm)'); ylabel('depth (mm)');
title('temperature rise (degC), 532 nm, 10 mW, 60 s');
print('fig2_v1_raw.png','-dpng');

figure; imagesc(r2full, depth2b(drows2), dT2full(drows2,:)); caxis([0 4.2]); colormap('hot'); colorbar;
xlim([-2 2]); set(gca,'YDir','reverse'); xlabel('radial distance, r (mm)'); ylabel('depth (mm)');
title('temperature rise (degC), 532 nm, 10 mW, 60 s');
print('fig2_v2_paper_view.png','-dpng');

% ---------------- Figure 3: time course (250 um circle averages) ----------------
dTt = u_time - baseline;

% u_time has tens of thousands of time columns, more than OpenGL will render, so thin it.
step = max(1, ceil(size(u_time,2)/2000));
idx  = 1:step:size(u_time,2);
figure; imagesc(t(idx), depth2, dTt(:,idx)); caxis([0 2.2]); colormap('hot'); colorbar;
set(gca,'YDir','reverse'); xlabel('time (s)'); ylabel('depth (mm)');
title('temperature rise (degC) during 60 s illumination at 10 mW');
print('fig3_v1_raw.png','-dpng');

keep   = find(t <= 60);                      % illumination window only
step2  = max(1, ceil(numel(keep)/2000));
idx2   = keep(1:step2:end);
drows3 = find(depth2 >= -1 & depth2 <= 3);
figure; imagesc(t(idx2), depth2(drows3), dTt(drows3, idx2)); caxis([0 2.2]); colormap('hot'); colorbar;
set(gca,'YDir','reverse'); xlabel('time (s)'); ylabel('depth (mm)');
title('temperature rise (degC) during 60 s illumination at 10 mW');
print('fig3_v2_paper_view.png','-dpng');

% ---------------- Figure 4: predicted heating against optical power ----------------
% Rates come from the saved runs, not typed in. Temperature rise is proportional to power.
dsel        = depth2 >= 0 & depth2 <= 0.3;   % 0-300 um below the tip
k60         = find(t <= 60, 1, 'last');
avg_per_mW  = max(dTt(dsel, k60)) / 10;                      % patch average, 60 s
peak_per_mW = (max(max(u_space2(:,:,2))) - baseline) / 10;   % hottest point, 60 s
fprintf('patch average %.4f degC/mW | hottest point %.4f degC/mW\n', avg_per_mW, peak_per_mW);

P = logspace(log10(0.1), log10(30), 400);
figure('Position',[100 100 900 620]); set(gcf,'PaperPositionMode','auto');
ax = axes('Position',[0.11 0.13 0.85 0.78]); hold on; box on;
h1 = fill([0.1 30 30 0.1], [0.2 0.2 2 2], [0.88 0.88 0.92], 'EdgeColor','none');
h2 = plot(P, avg_per_mW*P,  '-',  'LineWidth', 2);
h3 = plot(P, peak_per_mW*P, '--', 'LineWidth', 2);
h4 = plot([0.1 30], [0.1 0.1], 'k:', 'LineWidth', 2);
set(ax,'XScale','log','YScale','log','FontSize',11);
xlim([0.1 30]); ylim([0.02 20]);
xlabel('optical power (mW)'); ylabel('temperature rise (degC)');
title('Predicted heating vs power (532 nm, 62 um fibre, 60 s)');
legend([h1 h2 h3 h4], {'Owen: 0.2-2 degC', 'model: patch average', ...
                       'model: hottest point', 'Owen: 0.1 degC onset'}, ...
       'Location','northwest', 'FontSize', 8);
plot([3 3],  [0.02 20], '-', 'Color',[0.6 0.6 0.6], 'HandleVisibility','off');
plot([15 15],[0.02 20], '-', 'Color',[0.6 0.6 0.6], 'HandleVisibility','off');
text(3.2,  0.028, '3 mW',  'Color',[0.4 0.4 0.4], 'FontSize', 10);
text(15.6, 0.028, '15 mW', 'Color',[0.4 0.4 0.4], 'FontSize', 10);
print('fig4_power_vs_heating.png','-dpng');
