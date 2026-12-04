function ds = mg_inv_f(s, inv, vb, wcom)
%MG_INV_F  Derivatives of one inverter in its own dq frame.
%   s    : local state vector (13 for GFM, 14 for GFL)
%   inv  : inverter struct (fields type, p, Pset, Qset)
%   vb   : [vD; vQ] bus voltage in the common frame
%   wcom : common-frame angular frequency
%
%   GFM states : [delta P Q phid phiq gamd gamq ild ilq vod voq iod ioq]
%   GFL states : [delta xpll P Q phiP phiQ gamd gamq ild ilq vod voq iod ioq]

p = inv.p;  W0 = p.W0;  d = s(1);
vbd =  vb(1)*cos(d) + vb(2)*sin(d);          % bus voltage in local frame
vbq = -vb(1)*sin(d) + vb(2)*cos(d);
ild = s(end-5); ilq = s(end-4); vod = s(end-3); voq = s(end-2);
iod = s(end-1); ioq = s(end);
pinst = 1.5*(vod*iod + voq*ioq);
qinst = 1.5*(voq*iod - vod*ioq);
ds = zeros(size(s));

if strcmp(inv.type, 'GFM')
    P = s(2); Q = s(3); phd = s(4); phq = s(5); gd = s(6); gq = s(7);
    w   = W0 - p.mp*(P - inv.Pset);                 % P-w droop
    vdr = p.VN - p.nq*(Q - inv.Qset);  vqr = 0;     % Q-V droop
    ildr = p.F*iod - W0*p.Cf*voq + p.Kpv*(vdr-vod) + p.Kiv*phd;
    ilqr = p.F*ioq + W0*p.Cf*vod + p.Kpv*(vqr-voq) + p.Kiv*phq;
    vid = -W0*p.Lf*ilq + p.Kpc*(ildr-ild) + p.Kic*gd;
    viq =  W0*p.Lf*ild + p.Kpc*(ilqr-ilq) + p.Kic*gq;
    ds(1:7) = [w - wcom; p.wc*(pinst-P); p.wc*(qinst-Q); ...
               vdr-vod; vqr-voq; ildr-ild; ilqr-ilq];
else  % GFL
    xp = s(2); P = s(3); Q = s(4); fP = s(5); fQ = s(6); gd = s(7); gq = s(8);
    [kp, ki] = mg_pll_gains(p);
    w = W0 + kp*voq + ki*xp;                         % SRF-PLL
    ildr =   p.Kpp*(inv.Pset-P) + p.Kip*fP;
    ilqr = -(p.Kpq*(inv.Qset-Q) + p.Kiq*fQ);
    vid = p.kff*vod - W0*p.Lf*ilq + p.Kpc*(ildr-ild) + p.Kic*gd;
    viq = p.kff*voq + W0*p.Lf*ild + p.Kpc*(ilqr-ilq) + p.Kic*gq;
    ds(1:8) = [w - wcom; voq; p.wc*(pinst-P); p.wc*(qinst-Q); ...
               inv.Pset-P; inv.Qset-Q; ildr-ild; ilqr-ilq];
end

% LCL filter (average model, inverter voltage = reference)
ds(end-5) = (-p.rf*ild + vid - vod)/p.Lf + w*ilq;
ds(end-4) = (-p.rf*ilq + viq - voq)/p.Lf - w*ild;
ds(end-3) = (ild - iod)/p.Cf + w*voq;
ds(end-2) = (ilq - ioq)/p.Cf - w*vod;
ds(end-1) = (-p.rc*iod + vod - vbd)/p.Lc + w*ioq;
ds(end)   = (-p.rc*ioq + voq - vbq)/p.Lc - w*iod;
end
