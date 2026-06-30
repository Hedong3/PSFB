% build_psfb_model
% Generate the PSFB v1 Simulink model from the confirmed connection matrix.

project_root = pwd;
[~, current_folder] = fileparts(project_root);
if strcmpi(current_folder, 'scripts')
    project_root = fileparts(project_root);
end
run(fullfile(project_root, 'scripts', 'config_psfb.m'));

model_name = 'top_level_PSFB';
model_file = fullfile(project_root, 'models', [model_name '.slx']);

if isfile(model_file)
    error('PSFB:ModelExists', ...
        'Model already exists: %s. Move or delete it before rebuilding.', model_file);
end

if bdIsLoaded(model_name)
    close_system(model_name, 0);
end

load_system('simulink');
load_system('sps_lib');
new_system(model_name);

set_param(model_name, ...
    'SolverType', 'Fixed-step', ...
    'Solver', 'FixedStepDiscrete', ...
    'FixedStep', 'Ts', ...
    'StopTime', 'simulation_stop_time', ...
    'InitFcn', ['model_file = get_param(bdroot, ''FileName'');' newline ...
                'if ~isempty(model_file)' newline ...
                '    project_root = fileparts(fileparts(model_file));' newline ...
                '    run(fullfile(project_root, ''scripts'', ''config_psfb.m''));' newline ...
                'end']);

add_block('sps_lib/powergui', blk(model_name, 'powergui'), ...
    'SimulationMode', 'Discrete', ...
    'SampleTime', 'Ts', ...
    'Position', [40 30 130 70]);

add_block('sps_lib/Sources/DC Voltage Source', blk(model_name, 'VinDC'), ...
    'Amplitude', 'Vin_nom', ...
    'Position', [60 210 120 270]);

mosfet_args = {'Ron', 'mosfet_Ron', 'Vfd', 'mosfet_Vf', ...
    'Rs', 'snubber_Rs', 'Cs', 'snubber_Cs', 'Measurements', 'off'};
add_block('sps_lib/Power Electronics/Mosfet', blk(model_name, 'Q1'), mosfet_args{:}, ...
    'Position', [230 120 300 180]);
add_block('sps_lib/Power Electronics/Mosfet', blk(model_name, 'Q2'), mosfet_args{:}, ...
    'Position', [230 300 300 360]);
add_block('sps_lib/Power Electronics/Mosfet', blk(model_name, 'Q3'), mosfet_args{:}, ...
    'Position', [430 120 500 180]);
add_block('sps_lib/Power Electronics/Mosfet', blk(model_name, 'Q4'), mosfet_args{:}, ...
    'Position', [430 300 500 360]);

add_block('sps_lib/Power Grid Elements/Linear Transformer', blk(model_name, 'T1'), ...
    'UNITS', 'SI', ...
    'NominalPower', '[Pout_nom fsw]', ...
    'winding1', '[Vin_nom 1e-3 1e-6]', ...
    'winding2', '[Vin_nom/Np_to_Ns 1e-3 1e-6]', ...
    'ThreeWindings', 'off', ...
    'RmLm', '[1e6 1]', ...
    'Measurements', 'None', ...
    'Position', [610 190 700 300]);

diode_args = {'Ron', 'diode_Ron', 'Vf', 'diode_Vf', ...
    'UseSnubber', '1', 'Rs', 'snubber_Rs', 'Cs', 'snubber_Cs', 'Measurements', 'off'};
add_block('sps_lib/Power Electronics/Diode', blk(model_name, 'D1'), diode_args{:}, ...
    'Position', [800 130 860 180]);
add_block('sps_lib/Power Electronics/Diode', blk(model_name, 'D2'), diode_args{:}, ...
    'Position', [800 300 860 350]);
add_block('sps_lib/Power Electronics/Diode', blk(model_name, 'D3'), diode_args{:}, ...
    'Position', [800 210 860 260]);
add_block('sps_lib/Power Electronics/Diode', blk(model_name, 'D4'), diode_args{:}, ...
    'Position', [800 380 860 430]);

add_block('sps_lib/Sensors and Measurements/Current Measurement', blk(model_name, 'MeasLoutCurrent'), ...
    'Position', [950 210 1010 250]);
add_block('sps_lib/Passives/Series RLC Branch', blk(model_name, 'Lout'), ...
    'BranchType', 'L', 'Inductance', 'Lout', ...
    'Position', [1060 210 1130 250]);
add_block('sps_lib/Passives/Parallel RLC Branch', blk(model_name, 'Cout'), ...
    'BranchType', 'C', 'Capacitance', 'Cout', ...
    'Position', [1190 250 1250 330]);
add_block('sps_lib/Sensors and Measurements/Current Measurement', blk(model_name, 'MeasIout'), ...
    'Position', [1180 160 1240 200]);
add_block('sps_lib/Passives/Series RLC Branch', blk(model_name, 'Rload'), ...
    'BranchType', 'R', 'Resistance', 'Rload', ...
    'Position', [1300 160 1370 200]);

add_voltage_measurement(model_name, 'MeasPrimary', [560 90 620 140]);
add_voltage_measurement(model_name, 'MeasSecondary', [720 90 780 140]);
add_voltage_measurement(model_name, 'MeasRectified', [930 90 990 140]);
add_voltage_measurement(model_name, 'MeasVout', [1300 250 1360 300]);

add_gate_logic(model_name);

connect(model_name, 'VinDC', 'RConn', 1, 'Q1', 'LConn', 1);
connect(model_name, 'VinDC', 'RConn', 1, 'Q3', 'LConn', 1);
connect(model_name, 'VinDC', 'LConn', 1, 'Q2', 'RConn', 1);
connect(model_name, 'VinDC', 'LConn', 1, 'Q4', 'RConn', 1);

connect(model_name, 'Q1', 'RConn', 1, 'Q2', 'LConn', 1);
connect(model_name, 'Q1', 'RConn', 1, 'T1', 'LConn', 1);
connect(model_name, 'Q3', 'RConn', 1, 'Q4', 'LConn', 1);
connect(model_name, 'Q3', 'RConn', 1, 'T1', 'LConn', 2);

connect(model_name, 'T1', 'RConn', 1, 'D1', 'LConn', 1);
connect(model_name, 'T1', 'RConn', 2, 'D2', 'LConn', 1);
connect(model_name, 'T1', 'RConn', 1, 'D3', 'RConn', 1);
connect(model_name, 'T1', 'RConn', 2, 'D4', 'RConn', 1);

connect(model_name, 'D1', 'RConn', 1, 'D2', 'RConn', 1);
connect(model_name, 'D1', 'RConn', 1, 'MeasLoutCurrent', 'LConn', 1);
connect(model_name, 'D3', 'LConn', 1, 'D4', 'LConn', 1);

connect(model_name, 'MeasLoutCurrent', 'RConn', 1, 'Lout', 'LConn', 1);
connect(model_name, 'Lout', 'RConn', 1, 'Cout', 'LConn', 1);
connect(model_name, 'Lout', 'RConn', 1, 'MeasIout', 'LConn', 1);
connect(model_name, 'MeasIout', 'RConn', 1, 'Rload', 'LConn', 1);
connect(model_name, 'Rload', 'RConn', 1, 'Cout', 'RConn', 1);
connect(model_name, 'D3', 'LConn', 1, 'Cout', 'RConn', 1);

connect(model_name, 'Q1', 'RConn', 1, 'MeasPrimary', 'LConn', 1);
connect(model_name, 'Q3', 'RConn', 1, 'MeasPrimary', 'LConn', 2);
connect(model_name, 'T1', 'RConn', 1, 'MeasSecondary', 'LConn', 1);
connect(model_name, 'T1', 'RConn', 2, 'MeasSecondary', 'LConn', 2);
connect(model_name, 'D1', 'RConn', 1, 'MeasRectified', 'LConn', 1);
connect(model_name, 'D3', 'LConn', 1, 'MeasRectified', 'LConn', 2);
connect(model_name, 'Lout', 'RConn', 1, 'MeasVout', 'LConn', 1);
connect(model_name, 'D3', 'LConn', 1, 'MeasVout', 'LConn', 2);

add_gate_from_goto_routing(model_name);
add_measurement_from_goto_routing(model_name);

signal_sources = {
    'From_gate_Q1_log', 1, 'gate_Q1';
    'From_gate_Q2_log', 1, 'gate_Q2';
    'From_gate_Q3_log', 1, 'gate_Q3';
    'From_gate_Q4_log', 1, 'gate_Q4';
    'From_v_primary_log', 1, 'v_primary';
    'From_v_secondary_log', 1, 'v_secondary';
    'From_v_rectified_log', 1, 'v_rectified';
    'From_iLout_log', 1, 'iLout';
    'From_Vout_log', 1, 'Vout';
    'From_Iout_log', 1, 'Iout'};

add_block('simulink/Sinks/Scope', blk(model_name, 'Scope'), ...
    'NumInputPorts', num2str(size(signal_sources, 1)), ...
    'Position', [1600 180 1660 260]);

for k = 1:size(signal_sources, 1)
    src = signal_sources{k, 1};
    port = signal_sources{k, 2};
    name = signal_sources{k, 3};
    y = 430 + 45 * k;
    add_block('simulink/Sinks/To Workspace', blk(model_name, ['ToWorkspace_' name]), ...
        'VariableName', name, ...
        'SaveFormat', 'Structure With Time', ...
        'Position', [1590 y 1700 y + 30]);
    connect_signal(model_name, src, port, 'Scope', k, name);
    connect_signal(model_name, src, port, ['ToWorkspace_' name], 1, name);
end

set_param(model_name, 'SimulationCommand', 'update');
save_system(model_name, model_file);
fprintf('Created PSFB model: %s\n', model_file);

function path = blk(model_name, block_name)
path = [model_name '/' block_name];
end

function add_voltage_measurement(model_name, block_name, position)
add_block('sps_lib/Sensors and Measurements/Voltage Measurement', ...
    blk(model_name, block_name), ...
    'Position', position);
end

function add_gate_from_goto_routing(model_name)
tags = {'gate_Q1', 'gate_Q2', 'gate_Q3', 'gate_Q4'};
switches = {'Q1', 'Q2', 'Q3', 'Q4'};
goto_y = [445 485 525 565];
from_x = [145 145 345 345];
from_y = [130 310 130 310];

for k = 1:numel(tags)
    tag = tags{k};
    goto_name = ['Goto_' tag];
    switch_from = ['From_' tag '_' switches{k}];
    log_from = ['From_' tag '_log'];

    add_block('simulink/Signal Routing/Goto', blk(model_name, goto_name), ...
        'GotoTag', tag, ...
        'TagVisibility', 'local', ...
        'Position', [245 goto_y(k) 335 goto_y(k) + 25]);
    add_block('simulink/Signal Routing/From', blk(model_name, switch_from), ...
        'GotoTag', tag, ...
        'Position', [from_x(k) from_y(k) from_x(k) + 70 from_y(k) + 25]);
    add_block('simulink/Signal Routing/From', blk(model_name, log_from), ...
        'GotoTag', tag, ...
        'Position', [1460 455 + 45 * k 1530 480 + 45 * k]);

    connect_signal(model_name, 'GateLogic', k, goto_name, 1, tag);
    connect_signal(model_name, switch_from, 1, switches{k}, 1, '');
end
end

function add_measurement_from_goto_routing(model_name)
sources = {'MeasPrimary', 'MeasSecondary', 'MeasRectified', 'MeasLoutCurrent', 'MeasVout', 'MeasIout'};
tags = {'v_primary', 'v_secondary', 'v_rectified', 'iLout', 'Vout', 'Iout'};
goto_x = [650 810 1020 1040 1390 1280];
goto_y = [95 95 95 215 255 165];

for k = 1:numel(tags)
    tag = tags{k};
    goto_name = ['Goto_' tag];
    log_from = ['From_' tag '_log'];
    log_index = k + 4;

    add_block('simulink/Signal Routing/Goto', blk(model_name, goto_name), ...
        'GotoTag', tag, ...
        'TagVisibility', 'local', ...
        'Position', [goto_x(k) goto_y(k) goto_x(k) + 90 goto_y(k) + 25]);
    add_block('simulink/Signal Routing/From', blk(model_name, log_from), ...
        'GotoTag', tag, ...
        'Position', [1460 430 + 45 * log_index 1530 455 + 45 * log_index]);

    connect_signal(model_name, sources{k}, 1, goto_name, 1, tag);
end
end

function add_gate_logic(model_name)
gate_path = blk(model_name, 'GateLogic');
add_block('built-in/Subsystem', gate_path, 'Position', [60 430 190 600]);
Simulink.SubSystem.deleteContents(gate_path);

add_block('simulink/Sources/Clock', [gate_path '/Clock'], ...
    'Position', [35 130 65 160]);
add_block('simulink/Sources/Constant', [gate_path '/Ts_sw_const_A'], ...
    'Value', 'Ts_sw', ...
    'Position', [100 185 155 215]);
add_block('simulink/Math Operations/Math Function', [gate_path '/mod_A'], ...
    'Operator', 'mod', ...
    'Position', [210 125 260 170]);
add_line(gate_path, 'Clock/1', 'mod_A/1', 'autorouting', 'on');
add_line(gate_path, 'Ts_sw_const_A/1', 'mod_A/2', 'autorouting', 'on');

add_block('simulink/Sources/Constant', [gate_path '/phase_time'], ...
    'Value', '0.65625*phase_shift*Ts_sw', ...
    'Position', [90 330 175 360]);
add_block('simulink/Math Operations/Sum', [gate_path '/subtract_phase'], ...
    'Inputs', '+-', ...
    'Position', [210 295 240 345]);
add_block('simulink/Sources/Constant', [gate_path '/Ts_sw_const_B'], ...
    'Value', 'Ts_sw', ...
    'Position', [260 360 315 390]);
add_block('simulink/Math Operations/Math Function', [gate_path '/mod_B'], ...
    'Operator', 'mod', ...
    'Position', [360 300 410 345]);
add_line(gate_path, 'Clock/1', 'subtract_phase/1', 'autorouting', 'on');
add_line(gate_path, 'phase_time/1', 'subtract_phase/2', 'autorouting', 'on');
add_line(gate_path, 'subtract_phase/1', 'mod_B/1', 'autorouting', 'on');
add_line(gate_path, 'Ts_sw_const_B/1', 'mod_B/2', 'autorouting', 'on');

add_gate_window(gate_path, 'mod_A', 'gate_Q1', 1, 'dead_time', 'Ts_sw/2 - dead_time', 35);
add_gate_window(gate_path, 'mod_A', 'gate_Q2', 2, 'Ts_sw/2 + dead_time', 'Ts_sw - dead_time', 125);
add_gate_window(gate_path, 'mod_B', 'gate_Q3', 3, 'dead_time', 'Ts_sw/2 - dead_time', 255);
add_gate_window(gate_path, 'mod_B', 'gate_Q4', 4, 'Ts_sw/2 + dead_time', 'Ts_sw - dead_time', 345);
end

function add_gate_window(gate_path, time_block, gate_name, port_number, low_expr, high_expr, y)
add_block('simulink/Sources/Constant', [gate_path '/' gate_name '_low'], ...
    'Value', low_expr, ...
    'Position', [470 y + 5 550 y + 30]);
add_block('simulink/Sources/Constant', [gate_path '/' gate_name '_high'], ...
    'Value', high_expr, ...
    'Position', [470 y + 45 550 y + 70]);
add_block('simulink/Logic and Bit Operations/Relational Operator', [gate_path '/' gate_name '_ge'], ...
    'Operator', '>=', ...
    'OutDataTypeStr', 'boolean', ...
    'Position', [610 y 650 y + 35]);
add_block('simulink/Logic and Bit Operations/Relational Operator', [gate_path '/' gate_name '_lt'], ...
    'Operator', '<', ...
    'OutDataTypeStr', 'boolean', ...
    'Position', [610 y + 45 650 y + 80]);
add_block('simulink/Logic and Bit Operations/Logical Operator', [gate_path '/' gate_name '_and'], ...
    'Operator', 'AND', ...
    'Inputs', '2', ...
    'OutDataTypeStr', 'boolean', ...
    'Position', [720 y + 20 760 y + 65]);
add_block('simulink/Sinks/Out1', [gate_path '/' gate_name], ...
    'Port', num2str(port_number), ...
    'Position', [830 y + 30 860 y + 50]);

add_line(gate_path, [time_block '/1'], [gate_name '_ge/1'], 'autorouting', 'on');
add_line(gate_path, [time_block '/1'], [gate_name '_lt/1'], 'autorouting', 'on');
add_line(gate_path, [gate_name '_low/1'], [gate_name '_ge/2'], 'autorouting', 'on');
add_line(gate_path, [gate_name '_high/1'], [gate_name '_lt/2'], 'autorouting', 'on');
add_line(gate_path, [gate_name '_ge/1'], [gate_name '_and/1'], 'autorouting', 'on');
add_line(gate_path, [gate_name '_lt/1'], [gate_name '_and/2'], 'autorouting', 'on');
gate_line = add_line(gate_path, [gate_name '_and/1'], [gate_name '/1'], 'autorouting', 'on');
set_param(gate_line, 'Name', gate_name);
end

function connect(model_name, source_block, source_kind, source_index, target_block, target_kind, target_index)
source_handles = get_param(blk(model_name, source_block), 'PortHandles');
target_handles = get_param(blk(model_name, target_block), 'PortHandles');
add_line(model_name, source_handles.(source_kind)(source_index), ...
    target_handles.(target_kind)(target_index), 'autorouting', 'on');
end

function connect_signal(model_name, source_block, source_index, target_block, target_index, signal_name)
line_handle = add_line(model_name, sprintf('%s/%d', source_block, source_index), ...
    sprintf('%s/%d', target_block, target_index), 'autorouting', 'on');
if strlength(signal_name) > 0
    set_param(line_handle, 'Name', signal_name);
end
end
