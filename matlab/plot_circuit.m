% PLOT_CIRCUIT  Plot the Simscape circuit run (run after the model has simulated).
%   Works whether the To Workspace blocks saved as Array, Structure (With Time)
%   or Timeseries. Saves the figure as figures/fig14_circuit.png.

[t1, X] = getsig(xc);
[t2, V] = getsig(vabc);
fprintf('xc: %d samples x %d signals,  vabc: %d samples x %d signals\n', size(X,1), size(X,2), size(V,1), size(V,2));

fig = figure('Color','w');
subplot(2,1,1); plot(t1, X(:,3)/1e3, 'LineWidth',1.2); grid on
ylabel('P (kW)'); title('Filtered active power'); xline(1.2,'--r','breaker opens');
subplot(2,1,2); plot(t2, V, 'LineWidth',0.8); grid on
xlim([1.1 1.6]); xlabel('t (s)'); ylabel('v_{abc} (V)'); title('Capacitor voltage around the step');

% oscillation after the step: peak-to-peak P in successive 0.1 s windows
for a = 1.25:0.1:2.35
    k = t1 >= a & t1 < a + 0.1;
    if any(k), fprintf('  P ripple %.2f-%.2f s : %8.1f W\n', a, a + 0.1, max(X(k,3)) - min(X(k,3))); end
end

if exist('mg_savefig','file'), figure(fig); mg_savefig('fig14_circuit'); end

function [t, y] = getsig(s)
if isa(s,'timeseries')
    t = s.Time; y = squeeze(s.Data);
elseif isstruct(s)
    t = s.time; y = squeeze(s.signals.values);
else
    t = evalin('base','tout'); y = s;
end
t = t(:);
sz = size(y);
fprintf('  logged data size: [%s], time samples: %d\n', num2str(sz), numel(t));
d = find(sz == numel(t), 1, 'last');                % which dimension is time
if isempty(d), error('No dimension of the data matches the time vector length'); end
y = permute(y, [d, setdiff(1:numel(sz), d)]);       % put time first
y = reshape(y, numel(t), []);                       % flatten the rest into columns
end
