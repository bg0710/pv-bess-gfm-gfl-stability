function J = mg_jac(x, cfg, kload, cols)
%MG_JAC  Numerical Jacobian of mg_f by central differences.
%   cols (optional): state indices to keep (rows and columns). Default all.
if nargin < 3 || isempty(kload), kload = 1; end
if nargin < 4 || isempty(cols), cols = 1:cfg.n; end
x = x(:); J = zeros(numel(cols));
for j = 1:numel(cols)
    c = cols(j); h = 1e-6*max(1, abs(x(c)));
    xp = x; xp(c) = xp(c) + h; xm = x; xm(c) = xm(c) - h;
    fp = mg_f(0, xp, cfg, kload); fm = mg_f(0, xm, cfg, kload);
    J(:, j) = (fp(cols) - fm(cols))/(2*h);
end
end
