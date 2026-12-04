%% RUN_03_SWEEPS  Sensitivity (root-locus) studies
%  S1: GFM droop gain mp in Case B (two GFM units) -> droop-mode instability
%  S2: PLL bandwidth in Case A on a weak feeder (lines x20) -> PLL-mode damping
%  S3: hybrid grid-tied plant on its stability limit (SCR 8, 90 % PV, 50 Hz PLL):
%      lambda = f(H, D, f_PLL, P_BESS)
clear; close all; clc;
mg_light();                          % white figures (also on the dark theme)

%% S1 droop gain
mpv = [9.4e-5 2e-4 3e-4 4e-4 5e-4 6e-4 7e-4 8e-4 1e-3];
R1 = mg_continue(@(v) mg_microgrid({'GFM','GFL','GFM'}, 4000, 'mp', v), mpv, 9.4e-5);
plot_locus(R1, 'm_p (rad/s/W)', 'S1: droop gain, Case B', [-60 5], [0 20], 'fig06_mp_locus');
fprintf('S1 droop gain:  '); fprintf('%.1e:%.2f  ', [R1.vals; R1.maxre]); fprintf('\n');

%% S2 PLL bandwidth on a weak feeder
fv = [5 10 20 40 60 80 100 125 150 175 200];
R2 = mg_continue(@(v) mg_microgrid({'GFM','GFL','GFL'}, [4000 4000], 'fpll', v, 'line_scale', 20), fv, 20);
plot_locus(R2, 'f_{PLL} (Hz)', 'S2: PLL bandwidth, Case A, weak feeder', [-1500 5], [0 300], 'fig07_pll_locus');
% damping of the PLL mode (mode with the largest participation of xpll3)
fprintf('S2 PLL mode:\n');
for i = 1:numel(fv)
    M = R2.M{i}; if isempty(M), continue; end
    r = find(strcmp(M.names, 'xpll3')); pf = M.PF(r,:).*(imag(M.lambda).' > 0);
    [~, j] = max(pf);
    fprintf('  fpll %4d Hz: lambda = %8.1f%+8.1fj  zeta = %.3f\n', fv(i), real(M.lambda(j)), imag(M.lambda(j)), M.zeta(j));
end

%% S3 hybrid plant sensitivity  lambda = f(H, D, PLL, P_BESS)
SCR = 8; pv = 0.9; F = 50; p0 = mg_params(); [H0, D0] = mg_droop2HD(p0.mp, p0.wc, p0);
mk = @(varargin) mg_plant({'GFM','GFL'}, SCR, pv, 'fpll', F, varargin{:});
RH = mg_continue(@(v) mk('H', v),   [0.5 1 2 3 4 H0 7 10 20 40], H0);
RD = mg_continue(@(v) mk('Dpu', v), [50 100 200 D0 400 500 600 1000 2000], D0);
RF = mg_continue(@(v) mg_plant({'GFM','GFL'}, SCR, pv, 'fpll', v), [10 20 30 40 50 60 80 120], F);
RP = mg_continue(@(v) mk('Pbess', v), 0:400:1600, 1200);
figure('Name','Hybrid plant sensitivity', 'Position', [100 100 900 600]);
subplot(2,2,1); semilogx(RH.vals, RH.maxre, 'o-'); grid on; yline(0,'r--'); xlabel('H (s)'); ylabel('max Re\lambda (1/s)'); title('Virtual inertia H');
subplot(2,2,2); semilogx(RD.vals, RD.maxre, 'o-'); grid on; yline(0,'r--'); xlabel('D (pu)'); ylabel('max Re\lambda (1/s)'); title('Damping D');
subplot(2,2,3); plot(RF.vals, RF.maxre, 'o-'); grid on; yline(0,'r--'); xlabel('f_{PLL} (Hz)'); ylabel('max Re\lambda (1/s)'); title('PLL bandwidth');
subplot(2,2,4); plot(RP.vals/1e3, RP.maxre, 'o-'); grid on; yline(0,'r--'); xlabel('P_{BESS} (kW)'); ylabel('max Re\lambda (1/s)'); title('BESS power (rated 2 kVA)');
sgtitle('Hybrid PV-BESS plant, SCR = 8, 90 % PV, f_{PLL} = 50 Hz');
mg_savefig('fig08_hybrid_sensitivity');
fprintf('S3 critical-mode frequency (Hz) along H sweep: '); fprintf('%.0f ', RH.fcrit); fprintf('\n');
mg_savemat('results_sweeps', struct('R1', R1, 'R2', R2, 'RH', RH, 'RD', RD, 'RF', RF, 'RP', RP));

function plot_locus(R, pname, ttl, xl, yl, fname)
figure('Name', ttl); hold on; cm = parula(numel(R.vals));
for i = 1:numel(R.vals)
    if isempty(R.lambda{i}), continue; end
    l = R.lambda{i}; plot(real(l), imag(l)/2/pi, '.', 'Color', cm(i,:), 'MarkerSize', 12);
end
colormap(cm); cb = colorbar; caxis([1 numel(R.vals)]);
cb.Ticks = 1:numel(R.vals); cb.TickLabels = compose('%g', R.vals); cb.Label.String = pname;
xline(0, 'r--'); grid on; xlim(xl); ylim(yl); xlabel('\sigma (1/s)'); ylabel('f (Hz)'); title(ttl);
mg_savefig(fname);
end
