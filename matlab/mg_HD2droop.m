function [mp, wc] = mg_HD2droop(H, Dpu, p)
%MG_HD2DROOP  Droop + low-pass filter equivalent of a VSG with inertia H [s]
%   and damping Dpu [pu].  The GFM swing equation
%       J' dw/dt = Pset - P - D'(w - w0),  J' = 1/(mp*wc),  D' = 1/mp
%   gives H = J'*w0/(2S) and Dpu = D'*w0/S.
mp = p.W0/(p.S_unit*Dpu);
wc = p.W0/(2*p.S_unit*mp*H);
end
