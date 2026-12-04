function q = mg_scale(p, S)
%MG_SCALE  Same per-unit design for a unit of rating S [VA]:
%   impedances and current-loop gains scale with 1/S, capacitance and
%   voltage-loop gains with S, droop gains with 1/S.
k = S/p.S_unit; q = p;
for n = {'Lf','rf','Lc','rc','Kpc','Kic','nq','mp'}, q.(n{1}) = p.(n{1})/k; end
for n = {'Cf','Kpv','Kiv'},                           q.(n{1}) = p.(n{1})*k; end
q.S = S;
end
