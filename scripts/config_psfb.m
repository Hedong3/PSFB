% config_psfb
% Baseline parameters for the PSFB v1 teaching model.

Vin_nom = 400;                 % V
Vout_nom = 48;                 % V
Pout_nom = 1000;               % W
Iout_nom = Pout_nom / Vout_nom;

fsw = 100e3;                   % Hz
Ts_sw = 1 / fsw;               % s
dead_time = 200e-9;            % s
phase_shift = 0.5;             % pu

Np_to_Ns = 25 / 6;
Rload = Vout_nom^2 / Pout_nom; % ohm

Lout = 60e-6;                  % H
Cout = 100e-6;                 % F

Ts = Ts_sw / 100;              % s
simulation_stop_time = 2e-3;   % s

% Near-ideal device defaults for the first SPS model build.
mosfet_Ron = 1e-3;             % ohm
mosfet_Vf = 0;                 % V
diode_Ron = 1e-3;              % ohm
diode_Vf = 0.8;                % V
snubber_Rs = 1e5;              % ohm
snubber_Cs = 1e-9;             % F

assert(Vin_nom > 0)
assert(Vout_nom > 0)
assert(Pout_nom > 0)
assert(fsw > 0)
assert(dead_time > 0 && dead_time < Ts_sw / 2)
assert(phase_shift >= 0 && phase_shift <= 1)
assert(abs(Rload - 2.304) < 1e-12)
