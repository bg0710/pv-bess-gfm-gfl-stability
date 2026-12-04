function [io, w] = mg_inv_out(s, inv)
%MG_INV_OUT  Output current in the common frame and frequency of one inverter.
d = s(1); iod = s(end-1); ioq = s(end);
io = [iod*cos(d) - ioq*sin(d); iod*sin(d) + ioq*cos(d)];
p = inv.p;
if strcmp(inv.type, 'GFM')
    w = p.W0 - p.mp*(s(2) - inv.Pset);
else
    [kp, ki] = mg_pll_gains(p);
    w = p.W0 + kp*s(end-2) + ki*s(2);
end
end
