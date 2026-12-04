%% RUN_02_BASECASE  Eigenvalues + participation factors of the PV-BESS microgrid
%  Case A : BESS-GFM (bus 1) + PV-GFL (bus 2) + PV-GFL (bus 3)   <- base case
%  Case B : BESS-GFM (bus 1) + PV-GFL (bus 2) + BESS-GFM (bus 3)
%  Case C : all GFM
clear; close all; clc;
mg_light();                          % white figures (also on the dark theme)

cfg = mg_microgrid({'GFM','GFL','GFL'}, [4000 4000]);
[x, res] = mg_opoint(cfg); fprintf('Case A residual %.1e\n', res);
M = mg_modal(cfg, x);

%% eigenvalue map
figure('Name','Case A eigenvalues');
subplot(1,2,1); plot(real(M.lambda), imag(M.lambda)/2/pi, 'x', 'Color', [0 0.45 0.74], 'MarkerSize', 8, 'LineWidth', 1.5); grid on;
xlabel('\sigma (1/s)'); ylabel('f (Hz)'); title('Case A - all modes');
subplot(1,2,2); plot(real(M.lambda), imag(M.lambda)/2/pi, 'x', 'Color', [0 0.45 0.74], 'MarkerSize', 8, 'LineWidth', 1.5); grid on;
xlim([-300 5]); ylim([-200 200]); xlabel('\sigma (1/s)'); ylabel('f (Hz)'); title('zoom: dominant modes');
mg_savefig('fig03_caseA_eigen');

%% mode table: 10 least-damped modes below 2 kHz (one of each conjugate pair)
sel = find(imag(M.lambda) >= 0 & imag(M.lambda) < 2*pi*2000);   % modes below 2 kHz (averaged-model range)
[~, o] = sort(real(M.lambda(sel)), 'descend'); sel = sel(o(1:min(10,end)));
fprintf('\n%-4s %10s %9s %7s   %s\n','Mode','sigma','f (Hz)','zeta','dominant states (PF)');
for k = 1:numel(sel)
    i = sel(k); [pf, j] = sort(M.PF(:,i), 'descend');
    s = sprintf('%s(%.2f) ', M.names{j(1)}, pf(1), M.names{j(2)}, pf(2), M.names{j(3)}, pf(3));
    fprintf('%-4d %10.2f %9.2f %7.3f   %s\n', k, real(M.lambda(i)), M.f_Hz(i), M.zeta(i), s);
end

%% participation-factor heatmap (states with PF > 0.05 in the selected modes)
P = M.PF(:, sel); rows = find(max(P, [], 2) > 0.05);
figure('Name','Participation factors', 'Position', [100 100 700 600]);
imagesc(P(rows,:)); colormap(flipud(gray)); colorbar;
set(gca, 'YTick', 1:numel(rows), 'YTickLabel', M.names(rows), 'XTick', 1:numel(sel), ...
    'XTickLabel', arrayfun(@(i) sprintf('%.1f Hz', abs(M.f_Hz(i))), sel, 'UniformOutput', false));
xtickangle(45); title('Participation factors - Case A dominant modes');
mg_savefig('fig04_caseA_participation');

%% configuration comparison
cases = {{'GFM','GFL','GFL'}, {'GFM','GFL','GFM'}, {'GFM','GFM','GFM'}};
labels = {'A: GFM+GFL+GFL', 'B: GFM+GFL+GFM', 'C: GFM+GFM+GFM'};
fprintf('\nConfiguration comparison (least-damped oscillatory mode):\n');
figure('Name','Configuration comparison'); hold on; mk = {'o','s','^'};
for c = 1:3
    nG = sum(strcmp(cases{c}, 'GFL'));
    cf = mg_microgrid(cases{c}, 4000*ones(1,nG));
    [xc, ~] = mg_opoint(cf); Mc = mg_modal(cf, xc);
    osc = Mc.lambda(imag(Mc.lambda) > 0.5 & imag(Mc.lambda) < 2*pi*2000);
    [~, j] = max(real(osc));
    fprintf('  %-16s  sigma = %7.2f  f = %6.2f Hz  zeta = %.3f\n', labels{c}, ...
        real(osc(j)), imag(osc(j))/2/pi, -real(osc(j))/abs(osc(j)));
    plot(real(Mc.lambda), imag(Mc.lambda)/2/pi, mk{c}, 'MarkerSize', 7, 'LineWidth', 1.2);
end
grid on; xlim([-150 5]); ylim([-50 50]); legend(labels);
xlabel('\sigma (1/s)'); ylabel('f (Hz)'); title('Dominant modes for three control configurations');
mg_savefig('fig05_config_comparison');
