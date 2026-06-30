% Fix GateLogic phase_time mapping for the existing PSFB Simulink model.

clearvars;
clc;

script_dir = fileparts(mfilename('fullpath'));
project_root = fileparts(script_dir);
model_name = 'top_level_PSFB';
model_file = fullfile(project_root, 'models', [model_name '.slx']);
phase_time_expr = '0.65625*phase_shift*Ts_sw';

load_system(model_file);
set_param([model_name '/GateLogic/phase_time'], 'Value', phase_time_expr);
set_param(model_name, 'SimulationCommand', 'update');
save_system(model_name, model_file);

fprintf('Fixed GateLogic phase_time mapping to %s. Saved %s\n', phase_time_expr, model_file);
