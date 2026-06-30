% run_psfb_nominal
% Run the nominal PSFB model and save the simulation output.

project_root = pwd;
[~, current_folder] = fileparts(project_root);
if strcmpi(current_folder, 'scripts')
    project_root = fileparts(project_root);
end
workspace_dir = fullfile(project_root, 'workspace');
model_name = 'top_level_PSFB';
model_file = fullfile(project_root, 'models', [model_name '.slx']);

run(fullfile(project_root, 'scripts', 'config_psfb.m'));

if ~isfile(model_file)
    error('PSFB:MissingModel', ...
        'Model file not found: %s. Complete Task 3.4 before running this script.', ...
        model_file);
end

if ~isfolder(workspace_dir)
    mkdir(workspace_dir);
end

load_system(model_file);
set_param(model_name, 'StopTime', num2str(simulation_stop_time, '%.15g'));
set_param(model_name, 'FixedStep', num2str(Ts, '%.15g'));

sim_out = sim(model_name, ...
    'StopTime', num2str(simulation_stop_time, '%.15g'), ...
    'SrcWorkspace', 'current');

params = struct( ...
    'Vin_nom', Vin_nom, ...
    'Vout_nom', Vout_nom, ...
    'Pout_nom', Pout_nom, ...
    'Iout_nom', Iout_nom, ...
    'fsw', fsw, ...
    'dead_time', dead_time, ...
    'phase_shift', phase_shift, ...
    'Np_to_Ns', Np_to_Ns, ...
    'Rload', Rload, ...
    'Lout', Lout, ...
    'Cout', Cout, ...
    'Ts', Ts, ...
    'simulation_stop_time', simulation_stop_time);

timestamp = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
result_name = sprintf('%s_results_%s.mat', model_name, timestamp);
result_file = fullfile(workspace_dir, result_name);
save(result_file, 'sim_out', 'params');

log_file = fullfile(workspace_dir, 'simulation_log.md');
fid = fopen(log_file, 'a');
if fid < 0
    error('PSFB:LogOpenFailed', 'Cannot open simulation log: %s', log_file);
end
log_cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '| %s | `%s` | %.6g s | `Vin=%.6g V, Vout=%.6g V, Pout=%.6g W, phase=%.6g` | Saved `%s` |\n', ...
    char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), ...
    model_name, simulation_stop_time, Vin_nom, Vout_nom, Pout_nom, phase_shift, result_name);

fprintf('Saved nominal PSFB simulation result: %s\n', result_file);
