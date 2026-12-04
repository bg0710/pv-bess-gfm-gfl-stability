function cfg = mg_single(type, SCR, P, varargin)
%MG_SINGLE  One 10 kVA inverter (GFM or GFL) on an infinite bus through Zg.
%   Used for the grid-strength (SCR) duality study and the impedance study.
p = mg_params(); XR = 10;
for i = 1:2:numel(varargin)
    if strcmp(varargin{i}, 'XR'), XR = varargin{i+1};
    else, p.(varargin{i}) = varargin{i+1}; end
end
if nargin < 3 || isempty(P), P = 8000; end
Zb = 380^2/p.S_unit; Z = Zb/SCR; R = Z/sqrt(1+XR^2); X = R*XR;
cfg.inv = struct('type', type, 'bus', 1, 'p', p, 'Pset', P, 'Qset', 0);
cfg.nbus = 1; cfg.rN = 1000; cfg.ref = 0; cfg.Vg = p.VN;
cfg.lines = [1 0 R X/p.W0]; cfg.loads = zeros(0,3);
cfg = mg_build(cfg);
end
