function [dx, vref] = mg_sl_gfl_ctrl(vo, il, io, x, t, prm)
%MG_SL_GFL_CTRL  Grid-following (PV) controller for the Simscape circuit model.
%   Inputs : vo, il, io = measured abc capacitor voltage, inverter-side and
%            grid-side currents [3x1]; x = controller states; t = time;
%            prm = [Pset Qset kff fpll Ten T0 TR]
%   States : x = [theta xpll P Q phiP phiQ gamd gamq]  (theta = absolute PLL angle)
%   Outputs: dx = state derivatives (integrated by an Integrator block)
%            vref = abc inverter voltage reference (to the controlled sources)
%   Start-up: for t < Ten the inverter output just follows the capacitor
%   voltage (no current flows) while the PLL locks; the current and power
%   loops are frozen. Then they are enabled and P ramps from 0 to Pset over
%   [T0, T0+TR]. Same control law as mg_inv_f (GFL branch) once enabled.
p = mg_params();
p.kff = prm(3); p.fpll = prm(4);
Ten = prm(5); T0 = prm(6); TR = prm(7);
W0 = p.W0;
Pset = prm(1)*min(max((t - T0)/TR, 0), 1);
Qset = prm(2);

th = x(1); xp = x(2); P = x(3); Q = x(4); fP = x(5); fQ = x(6); gd = x(7); gq = x(8);
[vod, voq] = park(vo, th); [ild, ilq] = park(il, th); [iod, ioq] = park(io, th);
pinst = 1.5*(vod*iod + voq*ioq);
qinst = 1.5*(voq*iod - vod*ioq);

[kp, ki] = mg_pll_gains(p);
w = W0 + kp*voq + ki*xp;                                  % SRF-PLL
ildr =   p.Kpp*(Pset - P) + p.Kip*fP;                     % power loops
ilqr = -(p.Kpq*(Qset - Q) + p.Kiq*fQ);
if t >= Ten
    vid = p.kff*vod - W0*p.Lf*ilq + p.Kpc*(ildr - ild) + p.Kic*gd;   % current loop
    viq = p.kff*voq + W0*p.Lf*ild + p.Kpc*(ilqr - ilq) + p.Kic*gq;
    vref = invpark(vid, viq, th);
    g = 1;
else
    vref = vo(:);                                         % follow capacitor voltage
    g = 0;
end
dx = [w; voq; p.wc*(pinst - P); p.wc*(qinst - Q); ...
      g*(Pset - P); g*(Qset - Q); g*(ildr - ild); g*(ilqr - ilq)];
end

function [d, q] = park(xabc, th)
a = 2*pi/3;
d =  (2/3)*(xabc(1)*cos(th) + xabc(2)*cos(th - a) + xabc(3)*cos(th + a));
q = -(2/3)*(xabc(1)*sin(th) + xabc(2)*sin(th - a) + xabc(3)*sin(th + a));
end

function xabc = invpark(d, q, th)
a = 2*pi/3;
xabc = [d*cos(th) - q*sin(th); d*cos(th - a) - q*sin(th - a); d*cos(th + a) - q*sin(th + a)];
end
