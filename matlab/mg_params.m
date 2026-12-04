function p = mg_params()
%MG_PARAMS  Base inverter / controller parameters (SI units).
%   Filter, droop and inner-loop values follow Pogaku, Prodanovic & Green,
%   IEEE TPEL 2007 (10 kVA units, 380 V L-L, 50 Hz).
%   GFL (PV) uses the same LCL filter and current loop, plus an SRF-PLL and
%   PI active/reactive power loops (Markovic 2021, Gao 2025).

p.W0  = 2*pi*50;      % nominal angular frequency [rad/s]
p.VN  = 311;          % nominal phase-peak voltage (380 V L-L rms) [V]

% LCL filter
p.Lf = 1.35e-3;  p.rf = 0.1;  p.Cf = 50e-6;
p.Lc = 0.35e-3;  p.rc = 0.03;

% GFM (droop) power controller -- equivalent to a VSG, see mg_droop2HD
p.mp = 9.4e-5;        % P-w droop [rad/s/W]
p.nq = 1.3e-3;        % Q-V droop [V/var]
p.wc = 31.41;         % power-measurement filter [rad/s]

% GFM voltage loop + current loop (shared by GFL)
p.Kpv = 0.05;  p.Kiv = 390;  p.F = 0.75;
p.Kpc = 10.5;  p.Kic = 16e3;

% GFL (PV) controller
p.fpll = 20;          % PLL bandwidth [Hz]
p.zpll = 0.707;       % PLL damping ratio
p.Kpp = 1e-3; p.Kip = 0.05;   % active-power PI  [A/W, A/(W s)]
p.Kpq = 1e-3; p.Kiq = 0.05;   % reactive-power PI
p.kff = 1.0;          % PCC-voltage feed-forward gain in current loop (1 = on)

p.S_unit = 10e3;      % unit rating [VA]
end
