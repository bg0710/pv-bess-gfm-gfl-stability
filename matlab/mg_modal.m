function M = mg_modal(cfg, x)
%MG_MODAL  Linearize at x and return eigenvalues, damping, frequency and
%   normalized participation factors (Kundur / Pogaku eq. 74).
%   M.A, M.lambda, M.zeta, M.f_Hz, M.PF (states x modes), M.names
A = mg_jac(x, cfg, 1, cfg.keep);
[V, D] = eig(A); lam = diag(D);
W = inv(V);                                   % left eigenvectors (rows)
PF = abs(V .* W.');                           % p_ki = |phi_ki * psi_ik|
PF = PF ./ sum(PF, 1);
M.A = A; M.lambda = lam; M.PF = PF;
M.zeta = -real(lam)./abs(lam);
M.f_Hz = imag(lam)/(2*pi);
M.names = cfg.names(cfg.keep);
end
