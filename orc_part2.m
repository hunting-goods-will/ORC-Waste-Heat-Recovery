%% ORC Cycle Analysis - Part 2: Optimized Cycle
% Working Fluid: R1233zd(E)
% T_cond = 303 K (fixed by constraint). Fluid fixed. Subcooling = 0.
% Finding T_evap
% Sweep T_evap to find the PR that maximizes thermal efficiency,
clear; clc;

%% Fixed parameters — same as Part 1
fluid = 'R1233zd(E)';
T_cond = 30 + 273.15;    % 303 K (from 5°C difference)
eff_pump = 0.60;         % Pump isentropic efficiency
eff_exp = 0.80;          % Expander isentropic efficiency
eff_he = 0.90;           % Heat exchanger efficiency
m_dot_source = 10;       % Mass flow rate for both Heat Source & Sink
cp_source = 1000;        % Specific Heat for HS
T_source_in = 150 + 273.15; % Heat Source Inlet

%% Iterate through T_evap to find optimal Pressure Ratio
T_evap_vec  = (35:1:140) + 273.15;
best_eff    = 0; 
best_T_evap = 0;

for i = 1:length(T_evap_vec)
    T_evap = T_evap_vec(i);
    try
        P_low  = double(py.CoolProp.CoolProp.PropsSI('P','T',T_cond, 'Q',0,fluid));
        h1     = double(py.CoolProp.CoolProp.PropsSI('H','T',T_cond, 'Q',0,fluid));
        s1     = double(py.CoolProp.CoolProp.PropsSI('S','T',T_cond, 'Q',0,fluid));
        P_high = double(py.CoolProp.CoolProp.PropsSI('P','T',T_evap, 'Q',1,fluid));
        h2s    = double(py.CoolProp.CoolProp.PropsSI('H','P',P_high,'S',s1,fluid));
        h2     = h1 + (h2s - h1) / eff_pump;
        h3     = double(py.CoolProp.CoolProp.PropsSI('H','T',T_evap, 'Q',1,fluid));
        s3     = double(py.CoolProp.CoolProp.PropsSI('S','T',T_evap, 'Q',1,fluid));
        h4s    = double(py.CoolProp.CoolProp.PropsSI('H','P',P_low, 'S',s3,fluid));
        h4     = h3 - eff_exp * (h3 - h4s);
        W_net  = (h3 - h4) - (h2 - h1);
        Q_in   = eff_he * (h3 - h2);
        eff_th = W_net / Q_in;
        if eff_th > best_eff
            best_eff    = eff_th;
            best_T_evap = T_evap;
        end
    catch
    end
end

fprintf('Part 1 baseline:  T_evap = 95°C\n');
fprintf('Optimal T_evap:   %.1f°C  -->  Peak efficiency = %.2f%%\n\n', ...
        best_T_evap - 273.15, best_eff * 100);

%% Full state-point analysis at optimal T_evap — same code as Part 1
T_evap = best_T_evap;

P_low  = double(py.CoolProp.CoolProp.PropsSI('P','T',T_cond, 'Q',0,fluid));
h1     = double(py.CoolProp.CoolProp.PropsSI('H','T',T_cond, 'Q',0,fluid));
s1     = double(py.CoolProp.CoolProp.PropsSI('S','T',T_cond, 'Q',0,fluid));
P_high = double(py.CoolProp.CoolProp.PropsSI('P','T',T_evap, 'Q',1,fluid));
h2s    = double(py.CoolProp.CoolProp.PropsSI('H','P',P_high,'S',s1,fluid));
h2     = h1 + (h2s - h1) / eff_pump;
T2     = double(py.CoolProp.CoolProp.PropsSI('T','P',P_high,'H',h2,fluid)) - 273.15;
s2     = double(py.CoolProp.CoolProp.PropsSI('S','P',P_high,'H',h2,fluid));
h3     = double(py.CoolProp.CoolProp.PropsSI('H','T',T_evap, 'Q',1,fluid));
s3     = double(py.CoolProp.CoolProp.PropsSI('S','T',T_evap, 'Q',1,fluid));
h4s    = double(py.CoolProp.CoolProp.PropsSI('H','P',P_low, 'S',s3,fluid));
h4     = h3 - eff_exp * (h3 - h4s);
T4     = double(py.CoolProp.CoolProp.PropsSI('T','P',P_low, 'H',h4,fluid)) - 273.15;
s4     = double(py.CoolProp.CoolProp.PropsSI('S','P',P_low, 'H',h4,fluid));

W_exp  = h3 - h4;
W_pump = h2 - h1;
W_net  = W_exp - W_pump;
Q_in   = eff_he * (h3 - h2);
T_source_out = T_source_in - Q_in / (m_dot_source * cp_source);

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
fprintf('Thermal efficiency:    %.2f%%\n',     W_net/Q_in * 100)
fprintf('Pressure ratio:        %.2f\n',        P_high/P_low)
fprintf('Heat source outlet:    %.2f K (%.2f °C)\n', T_source_out, T_source_out - 273.15)
fprintf('\n--- PocketTHERM Inputs ---\n')
fprintf('Condensation temp:          303 K\n')
fprintf('Pressure ratio:             %.2f\n', P_high/P_low)
fprintf('Heat-source outlet temp:    %.2f K\n', T_source_out)
fprintf('Heat-source inlet:          423 K, 10 kg/s, cp = 1000\n')
fprintf('Heat-sink inlet:            298 K, 10 kg/s, cp = 4200\n')
fprintf('Pump efficiency:            60%%\n')
fprintf('Turbine efficiency:         80%%\n')
fprintf('Subcooling / Recuperator:   0\n')
fprintf('Expander inlet parameter:   1\n')
