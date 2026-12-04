function [kp, ki] = mg_pll_gains(p)
%MG_PLL_GAINS  PI gains of the SRF-PLL from bandwidth fpll and damping zpll.
wn = 2*pi*p.fpll;
kp = 2*p.zpll*wn/p.VN;
ki = wn^2/p.VN;
end
