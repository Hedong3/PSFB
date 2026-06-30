% Acceptance check for the PSFB GateLogic phase_time fix.

clearvars;
clc;

script_dir = fileparts(mfilename('fullpath'));
project_root = fileparts(script_dir);
model_name = 'top_level_PSFB';
model_file = fullfile(project_root, 'models', [model_name '.slx']);
config_file = fullfile(project_root, 'scripts', 'config_psfb.m');

run(config_file);
load_system(model_file);

param_names = {
    'Vin_nom'
    'Vout_nom'
    'Pout_nom'
    'Iout_nom'
    'fsw'
    'Ts_sw'
    'Ts'
    'dead_time'
    'phase_shift'
    'Np_to_Ns'
    'Rload'
    'Lout'
    'Cout'
    'simulation_stop_time'
    'mosfet_Ron'
    'mosfet_Vf'
    'diode_Ron'
    'diode_Vf'
    'snubber_Rs'
    'snubber_Cs'
    };

in = Simulink.SimulationInput(model_name);
in = in.setModelParameter( ...
    'StopTime', num2str(simulation_stop_time, '%.15g'), ...
    'SolverType', 'Fixed-step', ...
    'FixedStep', num2str(Ts, '%.15g'));
for k = 1:numel(param_names)
    in = in.setVariable(param_names{k}, eval(param_names{k}));
end

out = sim(in);
steady = out.tout >= simulation_stop_time - 0.5e-3;

vout = out.get('Vout').signals.values(:);
iout = out.get('Iout').signals.values(:);
v_primary = out.get('v_primary').signals.values(:);
v_rectified = out.get('v_rectified').signals.values(:);
gate_q1 = out.get('gate_Q1').signals.values(:) > 0.5;
gate_q2 = out.get('gate_Q2').signals.values(:) > 0.5;
gate_q3 = out.get('gate_Q3').signals.values(:) > 0.5;
gate_q4 = out.get('gate_Q4').signals.values(:) > 0.5;

metrics.Vout_mean = mean(vout(steady));
metrics.Iout_mean = mean(iout(steady));
metrics.v_primary_peak = max(abs(v_primary(steady)));
metrics.duty = mean(v_rectified(steady)) / (Vin_nom / Np_to_Ns);
metrics.required_duty = Vout_nom / (Vin_nom / Np_to_Ns);
metrics.shoot_left = nnz(gate_q1 & gate_q2);
metrics.shoot_right = nnz(gate_q3 & gate_q4);
metrics.load_error = abs(metrics.Iout_mean - metrics.Vout_mean / Rload) / (metrics.Vout_mean / Rload);

fprintf('Vout_mean: %.6f V\n', metrics.Vout_mean);
fprintf('Iout_mean: %.6f A\n', metrics.Iout_mean);
fprintf('v_primary_peak: %.6f V\n', metrics.v_primary_peak);
fprintf('effective duty: %.6f, required duty: %.6f\n', metrics.duty, metrics.required_duty);
fprintf('shoot-through left/right: %d / %d\n', metrics.shoot_left, metrics.shoot_right);
fprintf('load relation error: %.6f\n', metrics.load_error);

assert(abs(metrics.Vout_mean - Vout_nom) / Vout_nom <= 0.02, 'Vout is outside 48 V +/- 2%%.');
assert(abs(metrics.v_primary_peak - Vin_nom) / Vin_nom <= 0.02, 'Primary voltage peak is not close to Vin_nom.');
assert(abs(metrics.duty - metrics.required_duty) <= 0.03, 'Effective duty is not close to required duty.');
assert(metrics.shoot_left == 0 && metrics.shoot_right == 0, 'Shoot-through detected.');
assert(metrics.load_error <= 0.02, 'Iout does not match Vout/Rload.');

fprintf('Gate phase mapping acceptance: PASS\n');
