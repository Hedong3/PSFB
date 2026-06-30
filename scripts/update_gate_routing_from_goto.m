% update_gate_routing_from_goto
% Replace top-level Simulink signal wires with local Goto/From routing.

project_root = pwd;
[~, current_folder] = fileparts(project_root);
if strcmpi(current_folder, 'scripts')
    project_root = fileparts(project_root);
end
run(fullfile(project_root, 'scripts', 'config_psfb.m'));

model_name = 'top_level_PSFB';
model_file = fullfile(project_root, 'models', [model_name '.slx']);
load_system(model_file);

gate_tags = {'gate_Q1', 'gate_Q2', 'gate_Q3', 'gate_Q4'};
switches = {'Q1', 'Q2', 'Q3', 'Q4'};
goto_y = [445 485 525 565];
from_x = [145 145 345 345];
from_y = [130 310 130 310];

consumers = [switches, ...
    {'ToWorkspace_gate_Q1', 'ToWorkspace_gate_Q2', 'ToWorkspace_gate_Q3', 'ToWorkspace_gate_Q4', ...
     'ToWorkspace_v_primary', 'ToWorkspace_v_secondary', 'ToWorkspace_v_rectified', ...
     'ToWorkspace_iLout', 'ToWorkspace_Vout', 'ToWorkspace_Iout'}];
for k = 1:numel(consumers)
    delete_inport_line(model_name, consumers{k}, 1);
end
scope_lines = get_param([model_name '/Scope'], 'LineHandles');
for k = 1:numel(scope_lines.Inport)
    if scope_lines.Inport(k) ~= -1
        delete_line(scope_lines.Inport(k));
    end
end

gate_lines = get_param([model_name '/GateLogic'], 'LineHandles');
for k = 1:numel(gate_lines.Outport)
    if gate_lines.Outport(k) ~= -1
        delete_line(gate_lines.Outport(k));
    end
end

measurement_sources = {'MeasPrimary', 'MeasSecondary', 'MeasRectified', 'MeasLoutCurrent', 'MeasVout', 'MeasIout'};
measurement_tags = {'v_primary', 'v_secondary', 'v_rectified', 'iLout', 'Vout', 'Iout'};
for k = 1:numel(measurement_sources)
    measurement_lines = get_param([model_name '/' measurement_sources{k}], 'LineHandles');
    if measurement_lines.Outport(1) ~= -1
        delete_line(measurement_lines.Outport(1));
    end
end

all_tags = [gate_tags measurement_tags];
for k = 1:numel(all_tags)
    delete_if_exists(model_name, ['Goto_' all_tags{k}]);
    delete_if_exists(model_name, ['From_' all_tags{k} '_log']);
end
for k = 1:numel(gate_tags)
    delete_if_exists(model_name, ['From_' gate_tags{k} '_' switches{k}]);
end

for k = 1:numel(gate_tags)
    tag = gate_tags{k};
    goto_name = ['Goto_' tag];
    switch_from = ['From_' tag '_' switches{k}];
    log_from = ['From_' tag '_log'];

    add_block('simulink/Signal Routing/Goto', [model_name '/' goto_name], ...
        'GotoTag', tag, ...
        'TagVisibility', 'local', ...
        'Position', [245 goto_y(k) 335 goto_y(k) + 25]);
    add_block('simulink/Signal Routing/From', [model_name '/' switch_from], ...
        'GotoTag', tag, ...
        'Position', [from_x(k) from_y(k) from_x(k) + 70 from_y(k) + 25]);
    add_block('simulink/Signal Routing/From', [model_name '/' log_from], ...
        'GotoTag', tag, ...
        'Position', [1460 455 + 45 * k 1530 480 + 45 * k]);

    add_named_line(model_name, 'GateLogic', k, goto_name, 1, tag);
    add_named_line(model_name, switch_from, 1, switches{k}, 1, '');
    add_named_line(model_name, log_from, 1, 'Scope', k, tag);
    add_named_line(model_name, log_from, 1, ['ToWorkspace_' tag], 1, tag);
end

measurement_goto_x = [650 810 1020 1040 1390 1280];
measurement_goto_y = [95 95 95 215 255 165];
for k = 1:numel(measurement_tags)
    tag = measurement_tags{k};
    goto_name = ['Goto_' tag];
    log_from = ['From_' tag '_log'];
    scope_port = k + 4;

    add_block('simulink/Signal Routing/Goto', [model_name '/' goto_name], ...
        'GotoTag', tag, ...
        'TagVisibility', 'local', ...
        'Position', [measurement_goto_x(k) measurement_goto_y(k) measurement_goto_x(k) + 90 measurement_goto_y(k) + 25]);
    add_block('simulink/Signal Routing/From', [model_name '/' log_from], ...
        'GotoTag', tag, ...
        'Position', [1460 430 + 45 * scope_port 1530 455 + 45 * scope_port]);

    add_named_line(model_name, measurement_sources{k}, 1, goto_name, 1, tag);
    add_named_line(model_name, log_from, 1, 'Scope', scope_port, tag);
    add_named_line(model_name, log_from, 1, ['ToWorkspace_' tag], 1, tag);
end

set_param(model_name, 'SimulationCommand', 'update');
save_system(model_name);
fprintf('Updated top-level signal routing to local Goto/From tags.\n');

function delete_if_exists(model_name, block_name)
path = [model_name '/' block_name];
if ~isempty(find_system(model_name, 'SearchDepth', 1, 'Name', block_name))
    delete_block(path);
end
end

function delete_inport_line(model_name, block_name, port_number)
handles = get_param([model_name '/' block_name], 'LineHandles');
if handles.Inport(port_number) ~= -1
    delete_line(handles.Inport(port_number));
end
end

function add_named_line(model_name, src, src_port, dst, dst_port, name)
line = add_line(model_name, sprintf('%s/%d', src, src_port), ...
    sprintf('%s/%d', dst, dst_port), 'autorouting', 'on');
if strlength(name) > 0
    set_param(line, 'Name', name);
end
end
