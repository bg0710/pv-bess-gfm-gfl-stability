function dx = mg_sl_wrapper(u)
%MG_SL_WRAPPER  Called by the Interpreted MATLAB Function block.
%   u = [x; kload]
global MG_CFG
n = MG_CFG.n;
dx = mg_f(0, u(1:n), MG_CFG, u(n+1));
end
