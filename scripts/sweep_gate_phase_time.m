% Find the phase_time gain that makes phase_shift=0.5 produce 48 V output.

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

in = Simulink.SimulationInput(model_name);
in = in.setModelParameter( ...
    'StopTime', num2str(simulation_stop_time, '%.15g'), ...
    'SolverType', 'Fixed-step', ...
    'FixedStep', num2str(Ts, '%.15g'));
for k = 1:numel(param_names)
    in = in.setVariable(param_names{k}, param_values{k});
end

low_gain = 0.5;
high_gain = 1.0;
best = struct('gain', NaN, 'Vout', Inf, 'duty', NaN, 'err', Inf);

fprintf('gain, phase_time_us, Vout_mean, duty, abs_error\n');
for iter = 1:9
    gain = (low_gain + high_gain) / 2;
    result = run_case(in, model_name, gain, phase_shift, Ts_sw, simulation_stop_time, Vin_nom, Np_to_Ns);
    fprintf('%.9f, %.6f, %.6f, %.6f, %.6f\n', ...
        gain, result.phase_time * 1e6, result.Vout, result.duty, abs(result.Vout - Vout_nom));

    if abs(result.Vout - Vout_nom) < best.err
        best.gain = gain;
        best.Vout = result.Vout;
        best.duty = result.duty;
        best.err = abs(result.Vout - Vout_nom);
    end

    if result.Vout < Vout_nom
        low_gain = gain;
    else
        high_gain = gain;
    end
end

fprintf('\nBest gain: %.9f\n', best.gain);
fprintf('Recommended phase_time expression: %.9f*phase_shift*Ts_sw\n', best.gain);
fprintf('Best Vout mean: %.6f V, effective duty: %.6f, error: %.6f V\n', ...
    best.Vout, best.duty, best.err);

function result = run_case(in, model_name, gain, phase_shift, Ts_sw, simulation_stop_time, Vin_nom, Np_to_Ns)
phase_time = gain * phase_shift * Ts_sw;
case_input = in.setBlockParameter([model_name '/GateLogic/phase_time'], ...
    'Value', num2str(phase_time, '%.15g'));
out = sim(case_input);

steady = out.tout >= simulation_stop_time - 0.5e-3;
vout = out.get('Vout').signals.values(:);
vrect = out.get('v_rectified').signals.values(:);

result.phase_time = phase_time;
result.Vout = mean(vout(steady));
result.duty = mean(vrect(steady)) / (Vin_nom / Np_to_Ns);
end
