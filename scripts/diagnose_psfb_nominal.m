% Diagnose why the nominal PSFB simulation misses the expected output.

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
param_values = cell(size(param_names));
for k = 1:numel(param_names)
    param_values{k} = eval(param_names{k});
end

base_input = Simulink.SimulationInput(model_name);
base_input = base_input.setModelParameter( ...
    'StopTime', num2str(simulation_stop_time, '%.15g'), ...
    'SolverType', 'Fixed-step', ...
    'FixedStep', num2str(Ts, '%.15g'));
base_input = apply_params(base_input, param_names, param_values);

fprintf('\n=== Baseline simulation ===\n');
base_out = sim(base_input);
base = collect_metrics(base_out, simulation_stop_time);
print_metrics(base);

fprintf('\n=== Sensitivity: near-ideal transformer parameters ===\n');
t1_path = [model_name '/T1'];
ideal_t1_input = base_input;
ideal_t1_input = ideal_t1_input.setBlockParameter(t1_path, ...
    'winding1', '[Vin_nom 1e-6 1e-9]');
ideal_t1_input = ideal_t1_input.setBlockParameter(t1_path, ...
    'winding2', '[Vin_nom/Np_to_Ns 1e-6 1e-9]');
ideal_t1_input = ideal_t1_input.setBlockParameter(t1_path, 'RmLm', '[1e9 100]');
ideal_t1_out = sim(ideal_t1_input);
ideal_t1 = collect_metrics(ideal_t1_out, simulation_stop_time);
print_metrics(ideal_t1);

fprintf('\n=== Sensitivity: VinDC amplitude = -Vin_nom ===\n');
flipped_bus_input = base_input.setBlockParameter([model_name '/VinDC'], ...
    'Amplitude', '-Vin_nom');
flipped_bus_out = sim(flipped_bus_input);
flipped_bus = collect_metrics(flipped_bus_out, simulation_stop_time);
print_metrics(flipped_bus);

fprintf('\n=== Sensitivity: VinDC amplitude = -Vin_nom, near-ideal transformer ===\n');
flipped_ideal_input = flipped_bus_input;
flipped_ideal_input = flipped_ideal_input.setBlockParameter(t1_path, ...
    'winding1', '[Vin_nom 1e-6 1e-9]');
flipped_ideal_input = flipped_ideal_input.setBlockParameter(t1_path, ...
    'winding2', '[Vin_nom/Np_to_Ns 1e-6 1e-9]');
flipped_ideal_input = flipped_ideal_input.setBlockParameter(t1_path, 'RmLm', '[1e9 100]');
flipped_ideal_out = sim(flipped_ideal_input);
flipped_ideal = collect_metrics(flipped_ideal_out, simulation_stop_time);
print_metrics(flipped_ideal);

fprintf('\n=== Sensitivity: phase_shift = 1.0 ===\n');
full_phase_input = base_input.setVariable('phase_shift', 1.0);
full_phase_out = sim(full_phase_input);
full_phase = collect_metrics(full_phase_out, simulation_stop_time);
print_metrics(full_phase);

fprintf('\n=== Diagnosis ===\n');
vout_error = 100 * (base.Vout_mean - Vout_nom) / Vout_nom;
primary_ratio = base.v_primary_peak / Vin_nom;
expected_secondary_peak = base.v_primary_peak / Np_to_Ns;
secondary_ratio_error = 100 * (base.v_secondary_peak - expected_secondary_peak) / expected_secondary_peak;
expected_iout = base.Vout_mean / Rload;
iout_error = 100 * (base.Iout_mean - expected_iout) / expected_iout;
ideal_secondary_peak = Vin_nom / Np_to_Ns;
required_rectified_duty = Vout_nom / ideal_secondary_peak;
observed_rectified_duty = base.v_rectified_mean / ideal_secondary_peak;
primary_recovers_with_flip = base.v_primary_peak < 0.95 * Vin_nom ...
    && flipped_bus.v_primary_peak > 0.95 * Vin_nom;
primary_degrades_with_flip = base.v_primary_peak > 0.95 * Vin_nom ...
    && flipped_bus.v_primary_peak < 0.95 * Vin_nom;
vout_pass = abs(base.Vout_mean - Vout_nom) / Vout_nom <= 0.02;
duty_pass = abs(observed_rectified_duty - required_rectified_duty) <= 0.03;

fprintf('Target Vout: %.3f V. Baseline Vout: %.3f V (%+.1f%%).\n', ...
    Vout_nom, base.Vout_mean, vout_error);

if base.shoot_left == 0 && base.shoot_right == 0
    fprintf('Gate check: PASS. No same-leg shoot-through samples were observed.\n');
else
    fprintf('Gate check: FAIL. Shoot-through samples left=%d, right=%d.\n', ...
        base.shoot_left, base.shoot_right);
end

if base.v_primary_peak < 0.95 * Vin_nom
    fprintf(['First failing stage: primary excitation is low. ', ...
        'v_primary peak is %.3f V, only %.1f%% of Vin_nom %.3f V.\n'], ...
        base.v_primary_peak, 100 * primary_ratio, Vin_nom);
else
    fprintf('Primary excitation check: PASS. v_primary peak is close to Vin_nom.\n');
end

if primary_recovers_with_flip
    fprintf(['VinDC polarity sensitivity: flipping only VinDC amplitude raises v_primary peak ', ...
        'from %.3f V to %.3f V. This points to a DC source polarity / bridge rail convention mismatch.\n'], ...
        base.v_primary_peak, flipped_bus.v_primary_peak);
elseif primary_degrades_with_flip
    fprintf(['VinDC polarity check: PASS. Baseline v_primary peak is %.3f V, ', ...
        'and reversing VinDC drops it to %.3f V.\n'], ...
        base.v_primary_peak, flipped_bus.v_primary_peak);
else
    fprintf(['VinDC polarity sensitivity: flipping VinDC amplitude does not recover primary excitation ', ...
        '(%.3f V -> %.3f V).\n'], base.v_primary_peak, flipped_bus.v_primary_peak);
end

if abs(secondary_ratio_error) < 10
    fprintf(['Transformer ratio check: PASS. v_secondary follows v_primary/Np_to_Ns ', ...
        '(error %+.1f%%), so the turns ratio is not the first mismatch.\n'], ...
        secondary_ratio_error);
else
    fprintf(['Transformer ratio check: FAIL. v_secondary does not follow v_primary/Np_to_Ns ', ...
        '(error %+.1f%%).\n'], secondary_ratio_error);
end

if abs(iout_error) < 2
    fprintf(['Output load check: PASS. Iout matches Vout/Rload ', ...
        '(error %+.2f%%), so the load/output measurement is consistent.\n'], ...
        iout_error);
else
    fprintf(['Output load check: FAIL. Iout does not match Vout/Rload ', ...
        '(error %+.2f%%).\n'], iout_error);
end

if vout_pass
    fprintf(['Transformer impedance sensitivity: near-ideal T1 gives %.3f V; ', ...
        'baseline output is already inside the target window. T1 numerical conditioning remains a separate issue.\n'], ...
        ideal_t1.Vout_mean);
elseif ideal_t1.Vout_mean < 0.9 * Vout_nom
    fprintf(['Transformer impedance sensitivity: reducing T1 impedance only gives %.3f V, ', ...
        'still below %.3f V. Leakage/resistance alone is not the cause.\n'], ...
        ideal_t1.Vout_mean, Vout_nom);
else
    fprintf(['Transformer impedance sensitivity: reducing T1 impedance recovers %.3f V. ', ...
        'T1 impedance/magnetizing settings are the likely cause.\n'], ideal_t1.Vout_mean);
end

fprintf(['Rectified-duty check in current model: v_rectified mean is %.3f V. ', ...
    'That is an effective duty of %.3f, but %.3f is required for %.3f V from a %.3f V secondary peak.\n'], ...
    base.v_rectified_mean, observed_rectified_duty, ...
    required_rectified_duty, Vout_nom, ideal_secondary_peak);

if vout_pass
    fprintf(['Phase range check: phase_shift = %.3f meets nominal output; ', ...
        'phase_shift = 1.0 gives %.3f V.\n'], phase_shift, full_phase.Vout_mean);
elseif full_phase.Vout_mean > Vout_nom
    fprintf(['Phase range check: phase_shift = 1.0 gives %.3f V, so the converter can move above target; ', ...
        'the current phase_shift = %.3f timing is under-commanding nominal output.\n'], ...
        full_phase.Vout_mean, phase_shift);
end

if vout_pass && duty_pass && primary_degrades_with_flip
    fprintf(['Conclusion: PASS. VinDC polarity and GateLogic phase_time mapping are corrected. ', ...
        'Nominal output is %.3f V and effective duty is %.3f versus required %.3f.\n'], ...
        base.Vout_mean, observed_rectified_duty, required_rectified_duty);
elseif primary_recovers_with_flip
    fprintf(['Conclusion: the nominal result is low for two reasons. ', ...
        'First, the DC source polarity/bridge rail convention is inconsistent, which limits the transformer primary peak. ', ...
        'Second, after correcting that and idealizing T1, the present GateLogic phase_shift mapping still produces ', ...
        'only %.3f effective rectified duty instead of the %.3f duty assumed by the 48 V design point.\n'], ...
        observed_rectified_duty, required_rectified_duty);
elseif primary_degrades_with_flip
    fprintf(['Conclusion: VinDC polarity/bridge rail connection is now corrected. ', ...
        'The remaining low output is from the present GateLogic phase_shift mapping: ', ...
        'it produces only %.3f effective rectified duty instead of the %.3f duty assumed by the 48 V design point.\n'], ...
        observed_rectified_duty, required_rectified_duty);
else
    fprintf(['Conclusion: primary excitation is no longer the only suspect. ', ...
        'The present effective rectified duty is %.3f instead of the %.3f duty assumed by the 48 V design point.\n'], ...
        observed_rectified_duty, required_rectified_duty);
end

function in = apply_params(in, names, values)
for idx = 1:numel(names)
    in = in.setVariable(names{idx}, values{idx});
end
end

function metrics = collect_metrics(out, simulation_stop_time)
gate_q1 = get_logged_signal(out, 'gate_Q1');
gate_q2 = get_logged_signal(out, 'gate_Q2');
gate_q3 = get_logged_signal(out, 'gate_Q3');
gate_q4 = get_logged_signal(out, 'gate_Q4');
v_primary = get_logged_signal(out, 'v_primary');
v_secondary = get_logged_signal(out, 'v_secondary');
v_rectified = get_logged_signal(out, 'v_rectified');
i_lout = get_logged_signal(out, 'iLout');
vout = get_logged_signal(out, 'Vout');
iout = get_logged_signal(out, 'Iout');

t = vout.time(:);
steady_start = max(0, simulation_stop_time - 0.5e-3);
steady = t >= steady_start;
if nnz(steady) < 2
    error('Not enough steady-state samples. Increase simulation_stop_time.');
end

metrics.Vout_mean = mean(vout.values(steady));
metrics.Vout_min = min(vout.values(steady));
metrics.Vout_max = max(vout.values(steady));
metrics.Vout_final = vout.values(end);
metrics.Iout_mean = mean(iout.values(steady));
metrics.Pout_mean = mean(vout.values(steady) .* iout.values(steady));
metrics.iLout_mean = mean(i_lout.values(steady));
metrics.v_primary_peak = max(abs(v_primary.values(steady)));
metrics.v_secondary_peak = max(abs(v_secondary.values(steady)));
metrics.v_rectified_mean = mean(v_rectified.values(steady));
metrics.v_rectified_min = min(v_rectified.values(steady));
metrics.v_rectified_max = max(v_rectified.values(steady));
metrics.gate_q1_duty = mean(gate_q1.values(steady) > 0.5);
metrics.gate_q2_duty = mean(gate_q2.values(steady) > 0.5);
metrics.gate_q3_duty = mean(gate_q3.values(steady) > 0.5);
metrics.gate_q4_duty = mean(gate_q4.values(steady) > 0.5);
metrics.shoot_left = nnz(gate_q1.values > 0.5 & gate_q2.values > 0.5);
metrics.shoot_right = nnz(gate_q3.values > 0.5 & gate_q4.values > 0.5);
end

function signal = get_logged_signal(out, name)
raw = out.get(name);
if isempty(raw)
    error('Missing logged signal "%s".', name);
end
signal.time = raw.time(:);
signal.values = raw.signals.values(:);
end

function print_metrics(metrics)
fprintf('Vout mean/final: %.3f / %.3f V\n', metrics.Vout_mean, metrics.Vout_final);
fprintf('Iout mean, Pout mean: %.3f A, %.3f W\n', metrics.Iout_mean, metrics.Pout_mean);
fprintf('v_primary peak, v_secondary peak: %.3f V, %.3f V\n', ...
    metrics.v_primary_peak, metrics.v_secondary_peak);
fprintf('v_rectified mean/min/max: %.3f / %.3f / %.3f V\n', ...
    metrics.v_rectified_mean, metrics.v_rectified_min, metrics.v_rectified_max);
fprintf('Gate duty Q1/Q2/Q3/Q4: %.4f / %.4f / %.4f / %.4f\n', ...
    metrics.gate_q1_duty, metrics.gate_q2_duty, ...
    metrics.gate_q3_duty, metrics.gate_q4_duty);
fprintf('Shoot-through samples left/right: %d / %d\n', ...
    metrics.shoot_left, metrics.shoot_right);
end
