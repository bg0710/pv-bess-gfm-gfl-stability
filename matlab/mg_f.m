function dx = mg_f(~, x, cfg, kload)
%MG_F  Full nonlinear microgrid model dx/dt = f(x).
%   kload (optional): scales the conductance of load cfg.step_load
%   (kload = 1.05 means +5 % load). Used for the load-step test.
if nargin < 4, kload = 1; end
x = x(:);
W0 = cfg.inv(1).p.W0;

% reference frame
if cfg.ref == 0
    wcom = W0;                                   % grid frame
else
    k = cfg.ref; [~, wcom] = mg_inv_out(x(cfg.ix{k}), cfg.inv(k));
end

% net current injected into each bus
inj = zeros(2, cfg.nbus);
for k = 1:numel(cfg.inv)
    b = cfg.inv(k).bus;
    inj(:,b) = inj(:,b) + mg_inv_out(x(cfg.ix{k}), cfg.inv(k));
end
for k = 1:size(cfg.lines,1)
    a = cfg.lines(k,1); b = cfg.lines(k,2); i = x(cfg.ixl{k});
    inj(:,a) = inj(:,a) - i;
    if b > 0, inj(:,b) = inj(:,b) + i; end
end
for k = 1:size(cfg.loads,1)
    a = cfg.loads(k,1); inj(:,a) = inj(:,a) - x(cfg.ixd{k});
end
if cfg.Cb > 0
    vb = zeros(2, cfg.nbus);                     % bus voltages are states (shunt Cb)
    for k = 1:cfg.nbus, vb(:,k) = x(cfg.ixb{k}); end
else
    vb = cfg.rN*inj;                             % virtual resistor (Pogaku eq. 69-71)
end

dx = zeros(size(x));
if cfg.Cb > 0                                    % Cb dv/dt = inj (+ frame rotation)
    for k = 1:cfg.nbus
        v = vb(:,k);
        dx(cfg.ixb{k}) = [inj(1,k)/cfg.Cb + wcom*v(2);
                          inj(2,k)/cfg.Cb - wcom*v(1)];
    end
end
for k = 1:numel(cfg.inv)
    dx(cfg.ix{k}) = mg_inv_f(x(cfg.ix{k}), cfg.inv(k), vb(:,cfg.inv(k).bus), wcom);
end
for k = 1:size(cfg.lines,1)        % RL lines [from to R L]; to = 0 -> infinite grid
    a = cfg.lines(k,1); b = cfg.lines(k,2); r = cfg.lines(k,3); L = cfg.lines(k,4);
    i = x(cfg.ixl{k});
    if b > 0, vto = vb(:,b); else, vto = [cfg.Vg; 0]; end
    dx(cfg.ixl{k}) = [(-r*i(1) + vb(1,a) - vto(1))/L + wcom*i(2);
                      (-r*i(2) + vb(2,a) - vto(2))/L - wcom*i(1)];
end
for k = 1:size(cfg.loads,1)        % RL loads [bus R L]
    a = cfg.loads(k,1); R = cfg.loads(k,2); L = cfg.loads(k,3);
    if k == cfg.step_load, R = R/kload; end
    i = x(cfg.ixd{k});
    dx(cfg.ixd{k}) = [(-R*i(1) + vb(1,a))/L + wcom*i(2);
                      (-R*i(2) + vb(2,a))/L - wcom*i(1)];
end
if cfg.ref > 0
    dx(cfg.ix{cfg.ref}(1)) = 0;    % reference angle is fixed
end
end
