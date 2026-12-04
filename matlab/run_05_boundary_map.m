%% RUN_05_BOUNDARY_MAP  Stability boundary map: when should a PV-BESS plant run
%  in all-GFL, hybrid (BESS-GFM + PV-GFL) or all-GFM mode?
%  Axes: grid strength (SCR) x PV share of the plant rating.
%  For each point the stability margin sigma = max Re(lambda) is computed for
%  the three modes; the map shows the mode with the largest margin (most
%  negative sigma) and marks where all-GFL is unstable. Run for two PLL bandwidths.
%  Runtime: a few minutes per PLL bandwidth.
clear; close all; clc;
mg_light();                          % white figures (also on the dark theme)
SCR = [1.5 2 2.5 3 3.5 4 5 6 8 10 15 20 30 50];
PV  = [0.1 0.25 0.4 0.5 0.6 0.75 0.9];
modes = {{'GFL','GFL'}, {'GFM','GFL'}, {'GFM','GFM'}};
names = {'all-GFL', 'hybrid', 'all-GFM'};
fpll_list = [20 50];
figure('Name','Boundary map', 'Position', [100 100 1100 420]);
for f = 1:numel(fpll_list)
    sig = nan(3, numel(PV), numel(SCR));
    for m = 1:3
        for b = 1:numel(PV)
            R = mg_continue(@(v) mg_plant(modes{m}, v, PV(b), 'fpll', fpll_list(f)), SCR, 20);
            sig(m, b, :) = R.maxre;
            fprintf('fpll %d  %-8s  PV %.2f done\n', fpll_list(f), names{m}, PV(b));
        end
    end
    sig(isnan(sig)) = Inf;                         % no equilibrium = not admissible
    [best, idx] = min(sig, [], 1); idx = squeeze(idx); best = squeeze(best);
    idx(~isfinite(best) | best >= 0) = 0;          % nothing stable
    subplot(1, numel(fpll_list), f);
    imagesc(1:numel(SCR), 1:numel(PV), idx); set(gca, 'YDir', 'normal');
    colormap([0.85 0.85 0.85; 0.30 0.55 0.90; 0.95 0.60 0.20; 0.35 0.75 0.40]); caxis([0 3]);
    hold on;                                        % hatch where all-GFL is unstable
    [bb, cc] = find(squeeze(sig(1,:,:)) >= 0);
    plot(cc, bb, 'kx', 'MarkerSize', 9, 'LineWidth', 1.5);
    set(gca, 'XTick', 1:numel(SCR), 'XTickLabel', compose('%g', SCR), ...
        'YTick', 1:numel(PV), 'YTickLabel', compose('%g', PV*100));
    xlabel('SCR'); ylabel('PV share of plant rating (%)');
    title(sprintf('Best mode, f_{PLL} = %d Hz  (x = all-GFL unstable)', fpll_list(f)));
    cb = colorbar; cb.Ticks = 0:3; cb.TickLabels = [{'unstable'}, names];
    mg_savemat(sprintf('results_map_%dHz', fpll_list(f)), struct('SCR', SCR, 'PV', PV, 'sig', sig, 'idx', idx));
end
mg_savefig('fig12_boundary_map');
