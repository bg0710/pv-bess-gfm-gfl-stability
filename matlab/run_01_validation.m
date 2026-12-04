%% RUN_01_VALIDATION  Model validation
%  (a) All-GFM 3-inverter microgrid vs Pogaku et al. (2007): dominant
%      low-frequency mode should be ~7 Hz, poorly damped.
%  (b) Linear vs nonlinear response to a +5 % load step (Case A).
clear; close all; clc;
mg_light();                          % white figures (also on the dark theme)

%% (a) Benchmark against Pogaku 2007
cfg = mg_microgrid({'GFM','GFM','GFM'});
[x, res] = mg_opoint(cfg);  fprintf('All-GFM operating point residual %.1e\n', res);
M = mg_modal(cfg, x);
osc = M.lambda(imag(M.lambda) > 0.5 & imag(M.lambda) < 2*pi*2000 & real(M.lambda) > -200);
[~, o] = sort(real(osc), 'descend');
fprintf('\nAll-GFM dominant oscillatory modes (Pogaku reports ~7.2 Hz):\n');
for k = o(1:min(4,end)).'
    fprintf('  %8.2f %+8.2fj   f = %5.2f Hz   zeta = %.3f\n', real(osc(k)), imag(osc(k)), ...
        imag(osc(k))/2/pi, -real(osc(k))/abs(osc(k)));
end
figure('Name','All-GFM eigenvalues');
plot(real(M.lambda), imag(M.lambda), 'x', 'Color', [0 0.45 0.74], 'MarkerSize', 8, 'LineWidth', 1.5); grid on; xlim([-300 10]); ylim([-600 600]);
xlabel('Real part (1/s)'); ylabel('Imag part (rad/s)');
title('All-GFM microgrid (Pogaku benchmark) - low-frequency region');
mg_savefig('fig01_allGFM_benchmark');

%% (b) Linear vs nonlinear, Case A (BESS-GFM + 2 PV-GFL), +5 % load at bus 1
cfg = mg_microgrid({'GFM','GFL','GFL'}, [4000 4000]);
[x, ~] = mg_opoint(cfg); cfg.step_load = 1; kl = 1.05;
kp = cfg.keep; A = mg_jac(x, cfg, 1, kp);
T = 0.4; t = linspace(0, T, 801).';
opts = odeset('RelTol',1e-6,'AbsTol',1e-6,'Jacobian',@(tt,y) mg_jac(y,cfg,kl));
[~, Xn] = ode15s(@(tt,y) mg_f(tt,y,cfg,kl), t, x, opts);
% linear model: d(dx)/dt = A dx + d,  d = f(x0, step) (exact discretization)
d = mg_f(0, x, cfg, kl); d = d(kp); n = numel(kp); dt = t(2)-t(1);
E = expm([A d; zeros(1,n+1)]*dt); z = [zeros(n,1); 1]; Xl = zeros(numel(t), n);
for i = 1:numel(t), Xl(i,:) = z(1:n).'; z = E*z; end
iP = cfg.ix{1}(2);  jP = find(kp == iP);          % filtered P of BESS (unit 1)
iV = cfg.ix{2}(end-3); jV = find(kp == iV);       % vod of PV unit 2
figure('Name','Load step validation');
subplot(2,1,1); plot(t, Xn(:,iP)-x(iP), 'b', t, Xl(:,jP), 'r--', 'LineWidth', 1.2); grid on;
ylabel('\DeltaP_{BESS} (W)'); legend('Nonlinear (ode15s)','Linearized'); title('+5% load step at bus 1');
subplot(2,1,2); plot(t, Xn(:,iV)-x(iV), 'b', t, Xl(:,jV), 'r--', 'LineWidth', 1.2); grid on;
ylabel('\Deltav_{od,PV2} (V)'); xlabel('Time (s)');
mg_savefig('fig02_linear_vs_nonlinear');
fprintf('\nMax |error| in dP_BESS: %.1f W (final change %.1f W)\n', ...
    max(abs(Xn(:,iP)-x(iP)-Xl(:,jP))), Xn(end,iP)-x(iP));
