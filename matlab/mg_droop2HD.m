function [H, Dpu] = mg_droop2HD(mp, wc, p)
%MG_DROOP2HD  Equivalent VSG inertia H [s] and damping Dpu [pu] of a droop GFM.
H   = p.W0/(2*p.S_unit*mp*wc);
Dpu = p.W0/(p.S_unit*mp);
end
