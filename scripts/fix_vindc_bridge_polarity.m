% Fix VinDC rail polarity for the existing PSFB Simulink model.

clearvars;
clc;

script_dir = fileparts(mfilename('fullpath'));
project_root = fileparts(script_dir);
model_name = 'top_level_PSFB';
model_file = fullfile(project_root, 'models', [model_name '.slx']);

load_system(model_file);

disconnect_port(model_name, 'Q1', 'LConn', 1);
disconnect_port(model_name, 'Q3', 'LConn', 1);
disconnect_port(model_name, 'Q2', 'RConn', 1);
disconnect_port(model_name, 'Q4', 'RConn', 1);

connect_physical(model_name, 'VinDC', 'RConn', 1, 'Q1', 'LConn', 1);
connect_physical(model_name, 'VinDC', 'RConn', 1, 'Q3', 'LConn', 1);
connect_physical(model_name, 'VinDC', 'LConn', 1, 'Q2', 'RConn', 1);
connect_physical(model_name, 'VinDC', 'LConn', 1, 'Q4', 'RConn', 1);

set_param(model_name, 'SimulationCommand', 'update');
save_system(model_name, model_file);

fprintf('Fixed VinDC polarity: RConn -> Q1/Q3 high rail, LConn -> Q2/Q4 low rail. Saved %s\n', model_file);

function disconnect_port(model_name, block_name, port_kind, port_index)
handles = get_param([model_name '/' block_name], 'PortHandles');
line = get_param(handles.(port_kind)(port_index), 'Line');
if line ~= -1
    delete_line(line);
end
end

function connect_physical(model_name, source_block, source_kind, source_index, target_block, target_kind, target_index)
source_handles = get_param([model_name '/' source_block], 'PortHandles');
target_handles = get_param([model_name '/' target_block], 'PortHandles');
add_line(model_name, source_handles.(source_kind)(source_index), ...
    target_handles.(target_kind)(target_index), 'autorouting', 'on');
end
