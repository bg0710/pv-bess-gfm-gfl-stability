function cfg = mg_build(cfg)
%MG_BUILD  Assign state indices and names for a configuration struct.
ns = struct('GFM', 13, 'GFL', 14);
idx = 0; cfg.ix = {}; names = {};
for k = 1:numel(cfg.inv)
    t = cfg.inv(k).type; n = ns.(t);
    cfg.ix{k} = idx + (1:n); idx = idx + n;
    if strcmp(t, 'GFM')
        nm = {'delta','P','Q','phid','phiq','gamd','gamq'};
    else
        nm = {'delta','xpll','P','Q','phiP','phiQ','gamd','gamq'};
    end
    nm = [nm, {'ild','ilq','vod','voq','iod','ioq'}];
    names = [names, strcat(nm, num2str(k))]; %#ok<AGROW>
end
for k = 1:size(cfg.lines,1)
    cfg.ixl{k} = idx + (1:2); idx = idx + 2;
    names = [names, {sprintf('iline%dD',k), sprintf('iline%dQ',k)}]; %#ok<AGROW>
end
cfg.ixd = {};
for k = 1:size(cfg.loads,1)
    cfg.ixd{k} = idx + (1:2); idx = idx + 2;
    names = [names, {sprintf('iload%dD',k), sprintf('iload%dQ',k)}]; %#ok<AGROW>
end
% Bus voltages: by default each bus has a small shunt capacitance Cb (1 uF)
% and its dq voltage is a state. Set cfg.Cb = 0 to use Pogaku's virtual
% resistor cfg.rN instead -- NOT recommended: rN = 1 kOhm adds artificial
% damping and overstates GFL weak-grid stability (see report, Section III-D).
if ~isfield(cfg, 'Cb'), cfg.Cb = 1e-6; end
cfg.ixb = {};
if cfg.Cb > 0
    for k = 1:cfg.nbus
        cfg.ixb{k} = idx + (1:2); idx = idx + 2;
        names = [names, {sprintf('vbus%dD',k), sprintf('vbus%dQ',k)}]; %#ok<AGROW>
    end
end
cfg.n = idx; cfg.names = names;
if ~isfield(cfg, 'step_load'), cfg.step_load = 0; end
if ~isfield(cfg, 'Vg'), cfg.Vg = cfg.inv(1).p.VN; end
% states kept in the linear model (reference angle removed)
keep = true(1, cfg.n);
if cfg.ref > 0, keep(cfg.ix{cfg.ref}(1)) = false; end
cfg.keep = find(keep);
end
