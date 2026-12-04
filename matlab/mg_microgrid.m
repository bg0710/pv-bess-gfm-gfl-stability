function cfg = mg_microgrid(types, Ppv, varargin)
%MG_MICROGRID  Islanded 3-bus microgrid (Pogaku 2007 topology).
%   types : cell array, e.g. {'GFM','GFL','GFL'}  (unit k sits at bus k)
%           unit 1 = BESS (always GFM, frame reference)
%   Ppv   : active-power set-points of the GFL (PV) units [W]
%   name/value pairs override parameters, e.g. 'mp',6e-4,'fpll',60
%   'line_scale',k multiplies both line impedances (weaker feeder)
if nargin < 1 || isempty(types), types = {'GFM','GFL','GFL'}; end
if nargin < 2 || isempty(Ppv),   Ppv = [4000 4000]; end
p = mg_params(); ls = 1;
for i = 1:2:numel(varargin)
    if strcmp(varargin{i}, 'line_scale'), ls = varargin{i+1};
    else, p.(varargin{i}) = varargin{i+1}; end
end
j = 0;
for b = 1:numel(types)
    inv(b).type = types{b}; inv(b).bus = b; inv(b).p = p; %#ok<AGROW>
    inv(b).Pset = 0; inv(b).Qset = 0;                      %#ok<AGROW>
    if strcmp(types{b}, 'GFL'), j = j + 1; inv(b).Pset = Ppv(j); end %#ok<AGROW>
end
cfg.inv = inv; cfg.nbus = 3; cfg.rN = 1000; cfg.ref = 1;
cfg.lines = [1 2 0.23*ls 0.318e-3*ls;      % [from to R L]
             2 3 0.35*ls 1.847e-3*ls];
cfg.loads = [1 25 10e-3;                    % [bus R L]  ~5.8 kW
             3 20 10e-3];                   %            ~7.3 kW
cfg = mg_build(cfg);
end
