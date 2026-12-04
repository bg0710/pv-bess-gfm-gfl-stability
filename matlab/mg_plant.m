function cfg = mg_plant(types, SCR, pv_share, varargin)
%MG_PLANT  Grid-tied PV-BESS plant (used for sensitivity study and boundary map).
%   PCC = bus 1, BESS at bus 2 (unit 1), PV at bus 3 (unit 2); each unit has a
%   short cable to the PCC; PCC connects to the grid through Zg (X/R = 10).
%   The plant rating Stot (default 20 kVA) is split PV : BESS = pv_share : (1-pv_share);
%   each unit uses the same per-unit design (mg_scale) and exports 'load' pu
%   (default 0.6) of its own rating.  SCR is defined on Stot.
%   types : {'GFM','GFL'} hybrid, {'GFL','GFL'} all-GFL, {'GFM','GFM'} all-GFM
%   name/value: 'Stot','load','XR','H','Dpu' (VSG inertia/damping of GFM units),
%               'Pbess' (override BESS set-point, W), any mg_params field.
p = mg_params(); Stot = 20e3; ld = 0.6; XR = 10; H = []; Dpu = []; Pb_over = [];
for i = 1:2:numel(varargin)
    switch varargin{i}
        case 'Stot',  Stot = varargin{i+1};
        case 'load',  ld = varargin{i+1};
        case 'XR',    XR = varargin{i+1};
        case 'H',     H = varargin{i+1};
        case 'Dpu',   Dpu = varargin{i+1};
        case 'Pbess', Pb_over = varargin{i+1};
        otherwise,    p.(varargin{i}) = varargin{i+1};
    end
end
if ~isempty(H) || ~isempty(Dpu)
    [H0, D0] = mg_droop2HD(p.mp, p.wc, p);
    if isempty(H), H = H0; end
    if isempty(Dpu), Dpu = D0; end
    [p.mp, p.wc] = mg_HD2droop(H, Dpu, p);
end
Sb = (1-pv_share)*Stot; Spv = pv_share*Stot;
Zb = 380^2/Stot; Z = Zb/SCR; R = Z/sqrt(1+XR^2); X = R*XR;
Pb = ld*Sb; if ~isempty(Pb_over), Pb = Pb_over; end
inv(1) = struct('type', types{1}, 'bus', 2, 'p', mg_scale(p,Sb),  'Pset', Pb,     'Qset', 0);
inv(2) = struct('type', types{2}, 'bus', 3, 'p', mg_scale(p,Spv), 'Pset', ld*Spv, 'Qset', 0);
cab = @(S) [0.1, 0.5e-3]*p.S_unit/S;
cfg.inv = inv; cfg.nbus = 3; cfg.rN = 1000; cfg.ref = 0; cfg.Vg = p.VN;
cfg.lines = [1 0 R X/p.W0;
             2 1 cab(Sb);
             3 1 cab(Spv)];
cfg.loads = zeros(0,3);
cfg = mg_build(cfg);
end
