function R = mg_continue(makecfg, vals, v0)
%MG_CONTINUE  Parameter sweep with continuation of the operating point.
%   makecfg : @(v) cfg  (builds the configuration for parameter value v)
%   vals    : parameter values;  v0 : start value (must give a stable, solvable case)
%   Starts from a flat-start simulation at v0, then walks up and down from v0
%   using the previous equilibrium as Newton guess (robust also past the
%   stability boundary). If Newton does not converge for a step, the step is
%   split into 2, 4, 8, 16 sub-steps. A direction stops only when even the
%   finest sub-stepping finds no equilibrium (e.g. a static power-transfer limit).
%   R.vals, R.maxre, R.fcrit (Hz of most critical mode), R.lambda{i}, R.M{i}, R.x{i}
vals = sort(vals(:)).';
nv = numel(vals);
R.vals = vals; R.maxre = nan(1,nv); R.fcrit = nan(1,nv);
R.lambda = cell(1,nv); R.M = cell(1,nv); R.x = cell(1,nv);
[x0, ~] = mg_opoint(makecfg(v0));
up = find(vals >= v0); dn = fliplr(find(vals < v0));
for dirn = {up, dn}
    xg = x0; vprev = v0;
    for i = dirn{1}
        [x, res] = track(makecfg, vprev, vals(i), xg);
        if res > 1e-3, break; end
        xg = x; vprev = vals(i);
        cfg = makecfg(vals(i)); M = mg_modal(cfg, x);
        lam = M.lambda(abs(imag(M.lambda)) < 2*pi*2000);   % averaged model valid below ~2 kHz
        [R.maxre(i), j] = max(real(lam));
        R.fcrit(i) = abs(imag(lam(j)))/(2*pi);
        R.lambda{i} = M.lambda; R.M{i} = M; R.x{i} = x;
    end
end
end

function [x, res] = track(makecfg, va, vb, xg)
% Move the operating point from parameter va to vb, sub-stepping if needed.
x = xg; res = Inf;
for nsub = [1 2 4 8 16]
    xs = xg; ok = true;
    for k = 1:nsub
        v = va + (vb - va)*k/nsub;
        [xs, res] = mg_opoint(makecfg(v), xs);
        if res > 1e-3, ok = false; break; end
    end
    if ok, x = xs; return; end
end
end
