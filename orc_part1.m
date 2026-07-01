
%% NOTE: CoolProp calls return Python objects in some MATLAB versions.
%  If type errors occur, wrap each PropsSI call with double(), as in orc_part2.m.%% 
ORC Cycle Analysis - Part 1
% Working Fluid: R1233zd(E);
% Heat Source: 150°C, Heat Sink: 25°C
% Pump efficiency: 60%, Expander efficiency: 80%, HE efficiency: 90%

clear; clc;

%% Define fluid and cycle parameters
fluid = 'R1233zd(E)';

T_evap = 95 + 273.15;   % Evaporating temperature [K](Chosen)
T_cond = 30 + 273.15;   % Condensing temperature [K] (25°C + 5°C delta)

eff_pump = 0.60;         % Pump isentropic efficiency
eff_exp  = 0.80;         % Expander isentropic efficiency
eff_he  = 0.90;         % Heat exchanger efficiency

%% State 1 - Pump inlet (saturated liquid at condensing temperature)
P_low = py.CoolProp.CoolProp.PropsSI('P','T',T_cond,'Q',0,fluid);
h1    = py.CoolProp.CoolProp.PropsSI('H','T',T_cond,'Q',0,fluid);
s1    = py.CoolProp.CoolProp.PropsSI('S','T',T_cond,'Q',0,fluid);

%% State 2s - Ideal pump outlet (isentropic compression)
P_high = py.CoolProp.CoolProp.PropsSI('P','T',T_evap,'Q',1,fluid);
h2s    = py.CoolProp.CoolProp.PropsSI('H','P',P_high,'S',s1,fluid);

%% State 2 - Actual pump outlet
h2 = h1 + (h2s - h1) / eff_pump;
T2 = py.CoolProp.CoolProp.PropsSI('T','P',P_high,'H',h2,fluid) - 273.15;
s2 = py.CoolProp.CoolProp.PropsSI('S','P',P_high,'H',h2,fluid);

%% State 3 - Expander inlet (saturated vapor at evaporating temperature)
h3 = py.CoolProp.CoolProp.PropsSI('H','T',T_evap,'Q',1,fluid);
s3 = py.CoolProp.CoolProp.PropsSI('S','T',T_evap,'Q',1,fluid);

%% State 4s - Ideal expander outlet (isentropic expansion)
h4s = py.CoolProp.CoolProp.PropsSI('H','P',P_low,'S',s3,fluid);

%% State 4 - Actual expander outlet
h4 = h3 - eff_exp * (h3 - h4s);
T4 = py.CoolProp.CoolProp.PropsSI('T','P',P_low,'H',h4,fluid) - 273.15;
s4 = py.CoolProp.CoolProp.PropsSI('S','P',P_low,'H',h4,fluid);

%% Energy balance
W_exp  = h3 - h4;           % Expander work output [J/kg]
W_pump = h2 - h1;           % Pump work input [J/kg]
W_net  = W_exp - W_pump;    % Net work output [J/kg]

Q_in   = eff_he * (h3 - h2);  % Heat input with HX effectiveness [J/kg]

eff_thermal = W_net / Q_in;    % Thermal efficiency

%% %% Heat source outlet temperature
m_dot_source = 10;        % kg/s (must match PocketTHERM)
cp_source = 1000;        % J/kg·K (must match PocketTHERM)
T_source_in = 150 + 273.15;  % K

% Energy balance: Q_in = m_dot * cp * (T_in - T_out)
T_source_out = T_source_in - Q_in / (m_dot_source * cp_source);

%% Display results
fprintf('--- Property Values ---\n')
fprintf('State 1: h1 = %.2f J/kg,  s1 = %.4f J/kg·K,  P = %.4f kPa\n', h1, s1, P_low/1000)
fprintf('State 2: h2 = %.2f J/kg, h2s = %.2f J/kg, T2 = %.2f °C, s2 = %.4f J/kg·K\n', h2, h2s, T2, s2)
fprintf('State 3: h3 = %.2f J/kg,  s3 = %.4f J/kg·K,  P = %.4f kPa\n', h3, s3, P_high/1000)
fprintf('State 4: h4 = %.2f J/kg, h4s = %.2f J/kg, T4 = %.2f °C, s4 = %.4f J/kg·K\n', h4, h4s, T4, s4)
fprintf('\n--- Performance ---\n')
fprintf('Expander work output:  %.2f J/kg\n', W_exp)
fprintf('Pump work input:       %.2f J/kg\n', W_pump)
fprintf('Net work output:       %.2f J/kg\n', W_net)
fprintf('Heat input (Q_in):     %.2f J/kg\n', Q_in)
fprintf('Thermal efficiency:    %.2f%%\n', eff_thermal * 100)
fprintf('Pressure ratio:        %.2f\n', P_high/P_low)
fprintf('Heat source outlet temperature: %.2f K (%.2f °C)\n', T_source_out, T_source_out - 273.15)
