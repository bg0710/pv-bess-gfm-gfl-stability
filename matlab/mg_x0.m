function x = mg_x0(cfg)
%MG_X0  Flat-start initial state (capacitor and bus voltages at nominal).
x = zeros(cfg.n, 1);
for k = 1:numel(cfg.inv)
    ix = cfg.ix{k}; x(ix(end-3)) = cfg.inv(k).p.VN;
end
for k = 1:numel(cfg.ixb)
    x(cfg.ixb{k}) = [cfg.inv(1).p.VN; 0];
end
end
