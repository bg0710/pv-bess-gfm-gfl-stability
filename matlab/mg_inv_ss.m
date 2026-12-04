function [A, B, C] = mg_inv_ss(cfg, x)
%MG_INV_SS  State-space model of the single inverter of a mg_single case,
%   input = bus voltage [vD; vQ] (grid frame), output = current [ioD; ioQ].
%   Output admittance:  Y(s) = C (sI - A)^-1 B,   io = Y(s) vb
inv = cfg.inv(1); s0 = x(cfg.ix{1}); W0 = inv.p.W0;
% bus voltage at the operating point
if cfg.Cb > 0
    vb0 = x(cfg.ixb{1});                         % bus voltage state
else
    io0 = mg_inv_out(s0, inv); il = x(cfg.ixl{1});
    vb0 = cfg.rN*(io0 - il);
end
n = numel(s0); A = zeros(n); B = zeros(n,2); C = zeros(2,n);
for j = 1:n
    h = 1e-6*max(1, abs(s0(j))); sp = s0; sp(j) = sp(j)+h; sm = s0; sm(j) = sm(j)-h;
    A(:,j) = (mg_inv_f(sp,inv,vb0,W0) - mg_inv_f(sm,inv,vb0,W0))/(2*h);
    C(:,j) = (mg_inv_out(sp,inv) - mg_inv_out(sm,inv))/(2*h);
end
for j = 1:2
    h = 1e-4; vp = vb0; vp(j) = vp(j)+h; vm = vb0; vm(j) = vm(j)-h;
    B(:,j) = (mg_inv_f(s0,inv,vp,W0) - mg_inv_f(s0,inv,vm,W0))/(2*h);
end
end
