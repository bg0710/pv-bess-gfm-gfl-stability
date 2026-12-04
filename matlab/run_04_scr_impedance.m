%% RUN_04_SCR_IMPEDANCE  Grid strength + impedance-based stability (single inverter)
%  (a) Eigenvalue SCR sweep: GFL (with / without voltage feed-forward) and GFM
%      -> GFL loses stability in weak grids, GFM in very strong grids (duality).
%  (b) dq output admittance Y(s) from the state-space model, Bode plots.
%  (c) Generalized Nyquist criterion: Z = P - N, where N = net CCW encirclements
%      of the origin by det(I - Y(jw) Zg(jw)), P = RHP poles of Y.
%      Must agree with the number of unstable eigenvalues.
clear; close all; clc;
mg_light();                          % white figures (also on the dark theme)

%% (a) SCR sweep
scr = [1.5 2 2.5 3 3.5 4 4.5 5 6 7 8 9 10 12 15 20 30 50 80 100 120 150];
Ra = mg_continue(@(v) mg_single('GFL', v, 8000, 'kff', 1), scr, 10);
Rb = mg_continue(@(v) mg_single('GFL', v, 8000, 'kff', 0), scr, 10);
Rc = mg_continue(@(v) mg_single('GFM', v, 8000), scr, 10);
figure('Name','SCR sweep');
semilogx(scr, Ra.maxre, 'o-', scr, Rb.maxre, 's-', scr, Rc.maxre, '^-', 'LineWidth', 1.2);
yline(0, 'r--'); grid on; xlabel('SCR'); ylabel('max Re\lambda (1/s)');
legend('GFL (v feed-forward)', 'GFL (no feed-forward)', 'GFM (droop)', 'Location', 'best');
title('Single 10 kVA inverter: stability vs grid strength'); ylim([-40 60]);
mg_savefig('fig09_scr_sweep');
bnd = @(R) R.vals(find(R.maxre < 0, 1, 'first'));
fprintf('GFL(ff) stable for SCR >= %.1f,  GFL(no ff) stable for SCR >= %.1f\n', bnd(Ra), bnd(Rb));
fprintf('GFM unstable for SCR >= %.0f\n', Rc.vals(find(Rc.maxre > 0, 1, 'first')));

%% (b) admittance Bode (SCR = 10 operating point, both inverters stable)
w = 2*pi*logspace(0, 3.5, 600);
figure('Name','Output admittance', 'Position', [100 100 900 600]);
cases = {{'GFL',1}, {'GFM',1}}; lbl = {'GFL','GFM'};
el = {'dd','qd','dq','qq'};          % order of ind2sub([2 2], e)
for c = 1:2
    cfg = mg_single(cases{c}{1}, 10, 8000, 'kff', cases{c}{2});
    x = mg_opoint(cfg); [A, B, C] = mg_inv_ss(cfg, x);
    Y = zeros(2,2,numel(w));
    for k = 1:numel(w), Y(:,:,k) = C/(1j*w(k)*eye(size(A)) - A)*B; end
    for e = 1:4
        [r, cc] = ind2sub([2 2], e);           % (1,1)=dd (2,1)=qd (1,2)=dq (2,2)=qq
        subplot(2,4,e);   semilogx(w/2/pi, 20*log10(abs(squeeze(Y(r,cc,:))))); hold on; grid on;
        title(['|Y_{' el{e} '}|']);
        subplot(2,4,e+4); semilogx(w/2/pi, angle(squeeze(Y(r,cc,:)))*180/pi); hold on; grid on;
        xlabel('f (Hz)');
    end
end
subplot(2,4,1); ylabel('dB'); legend(lbl); subplot(2,4,5); ylabel('deg');
sgtitle('dq output admittance Y(s) at SCR = 10 (8 kW)');
mg_savefig('fig10_admittance_bode');

%% (c) GNC check vs eigenvalues
tests = {{'GFL',1,[10 9 8 5]}, {'GFL',0,[4 3.5 3 2.8]}, {'GFM',1,[30 80 100 120]}};
fprintf('\n%-4s %3s %6s | %-9s | %-3s %-6s %-3s\n', 'type','ff','SCR','eig unst.','P','N','Z');
figure('Name','Generalized Nyquist', 'Position', [100 100 900 400]); sp = 0;
for t = 1:numel(tests)
    ty = tests{t}{1}; ff = tests{t}{2}; S = tests{t}{3};
    R = mg_continue(@(v) mg_single(ty, v, 8000, 'kff', ff), S, S(1));   % S(1) is a stable case
    for i = 1:numel(R.vals)
        if isempty(R.M{i}), continue; end
        cfg = mg_single(ty, R.vals(i), 8000, 'kff', ff); x = R.x{i};
        [P, N, L] = gnc(cfg, x);
        nu = sum(real(R.lambda{i}) > 0);
        fprintf('%-4s %3d %6.1f | %9d | %3d %6.2f %3d\n', ty, ff, R.vals(i), nu, P, N, round(P - N));
        if t == 1 && any(abs(R.vals(i) - [9 8]) < 1e-9)   % plot eigenloci GFL(ff) SCR 9 vs 8
            sp = sp + 1; subplot(1,2,sp);
            plot(real(L(1,:)), imag(L(1,:)), 'b', real(L(2,:)), imag(L(2,:)), 'm'); hold on;
            plot(-1, 0, 'r+', 'MarkerSize', 14, 'LineWidth', 2); grid on; axis([-1.4 -0.6 -0.2 0.2]);
            cr = [];                                   % real-axis crossings left of the origin
            for k = 1:2
                l = L(k,:); id = find(sign(imag(l(1:end-1))) ~= sign(imag(l(2:end))));
                r = real(l(id)); cr = [cr, r(r > -3 & r < -0.3)]; %#ok<AGROW>
            end
            if isempty(cr), ttl = ''; elseif min(cr) < -1, ttl = sprintf(': crosses at %.2f, encircles -1', min(cr));
            else, ttl = sprintf(': crosses at %.2f, does not encircle -1', min(cr)); end
            title(sprintf('GFL, SCR = %.1f%s', R.vals(i), ttl)); xlabel('Re'); ylabel('Im');
            legend('\lambda_1(L)', '\lambda_2(L)');
        end
    end
end
sgtitle('Eigenloci of L(j\omega) = -Y(j\omega) Z_g(j\omega), zoom near -1');
mg_savefig('fig11_gnc_eigenloci');

function [P, N, L] = gnc(cfg, x)
[A, B, C] = mg_inv_ss(cfg, x);
P = sum(real(eig(A)) > 0);
wmax = 2*pi*1e5; w = [-fliplr(logspace(-1, log10(wmax), 30000)) logspace(-1, log10(wmax), 30000)];   % beyond the ~9 kHz bus-capacitor resonance
R = cfg.lines(1,3); Lg = cfg.lines(1,4); W0 = cfg.inv(1).p.W0; n = size(A,1);
dt = zeros(1, numel(w)); L = zeros(2, numel(w));
for k = 1:numel(w)
    Zg = [R+1j*w(k)*Lg, -W0*Lg; W0*Lg, R+1j*w(k)*Lg];
    if cfg.Cb > 0                                  % grid impedance || bus capacitance
        Ysh = [1j*w(k)*cfg.Cb, -W0*cfg.Cb; W0*cfg.Cb, 1j*w(k)*cfg.Cb];
    else                                           % or || virtual resistor
        Ysh = eye(2)/cfg.rN;
    end
    Ze = inv(inv(Zg) + Ysh);
    Y = C/(1j*w(k)*eye(n) - A)*B;
    dt(k) = det(eye(2) - Y*Ze);
    L(:,k) = eig(-Y*Ze);
end
ph = unwrap(angle(dt)); N = (ph(end) - ph(1))/(2*pi);   % CCW encirclements of origin
end
