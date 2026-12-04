%% BUILD_SIMULINK_VALIDATION  Builds and runs a Simulink model of Case A and
%  compares a +5 % load step with the linearized model.
%  The Simulink model integrates the same nonlinear equations (mg_f) with
%  Simulink's stiff solver: Integrator -> Interpreted MATLAB Function -> back.
%  A Step block switches the load factor from 1 to 1.05 at t = 0.1 s.
%  Note: the Interpreted MATLAB Function block is slow; expect ~1-3 minutes.
clear; close all; clc;
mg_light();                          % white figures (also on the dark theme)
global MG_CFG
MG_CFG = mg_microgrid({'GFM','GFL','GFL'}, [4000 4000]);
[x0, res] = mg_opoint(MG_CFG); MG_CFG.step_load = 1;
fprintf('operating point residual %.1e\n', res);
n = MG_CFG.n; assignin('base', 'x0', x0);

mdl = 'mg_caseA_sim';
if bdIsLoaded(mdl), close_system(mdl, 0); end
if exist([mdl '.slx'], 'file'), delete([mdl '.slx']); end
new_system(mdl); open_system(mdl);
add_block('simulink/Sources/Step', [mdl '/LoadStep'], 'Time', '0.1', 'Before', '1', 'After', '1.05', 'Position', [30 140 60 170]);
add_block('simulink/Signal Routing/Mux', [mdl '/Mux'], 'Inputs', '2', 'Position', [120 80 125 180]);
add_block('simulink/User-Defined Functions/Interpreted MATLAB Function', [mdl '/f(x,k)'], ...
    'MATLABFcn', 'mg_sl_wrapper(u)', 'OutputDimensions', num2str(n), 'Position', [170 110 270 150]);
add_block('simulink/Continuous/Integrator', [mdl '/Integrator'], 'InitialCondition', 'x0', 'Position', [320 110 350 150]);
add_block('simulink/Sinks/To Workspace', [mdl '/ToWS'], 'VariableName', 'xsim', 'SaveFormat', 'Array', 'Position', [420 110 480 150]);
add_line(mdl, 'Integrator/1', 'Mux/1', 'autorouting', 'on');
add_line(mdl, 'LoadStep/1', 'Mux/2', 'autorouting', 'on');
add_line(mdl, 'Mux/1', 'f(x,k)/1', 'autorouting', 'on');
add_line(mdl, 'f(x,k)/1', 'Integrator/1', 'autorouting', 'on');
add_line(mdl, 'Integrator/1', 'ToWS/1', 'autorouting', 'on');
set_param(mdl, 'Solver', 'ode15s', 'StopTime', '0.5', 'RelTol', '1e-6', 'AbsTol', '1e-6', 'MaxStep', '1e-3');
save_system(mdl);

tic; out = sim(mdl, 'ReturnWorkspaceOutputs', 'on'); toc
t = out.tout; X = out.get('xsim');

% linear prediction of the same step
cfg = MG_CFG; kp = cfg.keep; A = mg_jac(x0, cfg, 1, kp);
d = mg_f(0, x0, cfg, 1.05); d = d(kp);
iP = cfg.ix{1}(2); jP = find(kp == iP);
tl = linspace(0, 0.4, 801); dt = tl(2)-tl(1); N = numel(kp);
E = expm([A d; zeros(1,N+1)]*dt); z = [zeros(N,1); 1]; yl = zeros(size(tl));
for i = 1:numel(tl), yl(i) = z(jP); z = E*z; end
figure('Name','Simulink validation');
plot(t, X(:,iP) - x0(iP), 'b', tl + 0.1, yl, 'r--', 'LineWidth', 1.2); grid on;
xlabel('Time (s)'); ylabel('\DeltaP_{BESS} (W)'); legend('Simulink (nonlinear)', 'Linearized model');
title('Case A: +5 % load step at bus 1 (t = 0.1 s)');
mg_savefig('fig13_simulink_validation');
