function [x, res] = mg_opoint(cfg, xguess, tsim)
%MG_OPOINT  Steady-state operating point.
%   No guess  : ode15s from flat start for tsim seconds, then Newton.
%   With guess: Newton from the guess (continuation in parameter sweeps).
%   res = max |f(x)| at the returned point (res > 1e-3 -> no equilibrium found).
%   No toolbox needed (own Newton solver instead of fsolve).
if nargin < 3 || isempty(tsim), tsim = 0.3; end
if nargin < 2 || isempty(xguess)
    opts = odeset('RelTol',1e-6,'AbsTol',1e-6,'Jacobian',@(t,y) mg_jac(y,cfg));
    [~, X] = ode15s(@(t,y) mg_f(t,y,cfg), [0 tsim], mg_x0(cfg), opts);
    x = X(end,:).';
else
    x = xguess(:);
end
kp = cfg.keep;
for it = 1:50                              % damped Newton on kept states
    g = mg_f(0, x, cfg); g = g(kp);
    if max(abs(g)) < 1e-9, break; end
    J = mg_jac(x, cfg, 1, kp);
    dz = -J\g; a = 1;
    for ls = 1:20                           % backtracking line search
        xn = x; xn(kp) = xn(kp) + a*dz;
        gn = mg_f(0, xn, cfg); gn = gn(kp);
        if norm(gn) < norm(g), break; end
        a = a/2;
    end
    x = xn;
end
g = mg_f(0, x, cfg); res = max(abs(g(kp)));
end
