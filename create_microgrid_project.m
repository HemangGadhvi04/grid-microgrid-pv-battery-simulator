%% create_microgrid_project.m
% Automatically creates GitHub project structure and Simulink model
% Project: Grid-Interactive Solar PV + Battery Microgrid Simulator

clear; clc; close all;

%% ------------------------------------------------------------------------
%  1. Project Folder Setup
% -------------------------------------------------------------------------

projectName = "grid-microgrid-pv-battery-simulator";

% Change this if your folder is somewhere else
projectRoot = fullfile("/Users/hemanggadhvi/Desktop", projectName);

if ~exist(projectRoot, "dir")
    mkdir(projectRoot);
end

folders = ["models", "scripts", "results", "media", "docs"];

for i = 1:length(folders)
    folderPath = fullfile(projectRoot, folders(i));
    if ~exist(folderPath, "dir")
        mkdir(folderPath);
    end
end

cd(projectRoot);

fprintf("Project folder ready:\n%s\n", projectRoot);

%% ------------------------------------------------------------------------
%  2. Create parameters.m
% -------------------------------------------------------------------------

parametersCode = [
"%% Grid-Interactive Solar PV + Battery Microgrid Simulator"
"% Central parameter file for Simulink model"
""
"clear; clc;"
""
"%% Simulation Settings"
"Ts = 1e-3;"
"sim_time = 5;"
""
"%% PV Array Parameters"
"G_ref = 1000;"
"T_ref = 25;"
"Voc = 37;"
"Isc = 8.5;"
"Vmp = 30;"
"Imp = 8;"
"Ns = 5;"
"Np = 1;"
"P_pv_rated = Ns * Np * Vmp * Imp;"
""
"%% Boost Converter Parameters"
"L_boost = 1e-3;"
"C_boost = 1e-3;"
"fsw = 10000;"
"D_init = 0.55;"
""
"%% DC Bus Parameters"
"Vdc_ref = 400;"
"Cdc = 2200e-6;"
""
"%% Battery Parameters"
"V_batt_nom = 120;"
"Capacity_Ah = 10;"
"SOC_init = 0.5;"
"SOC_min = 0.2;"
"SOC_max = 0.9;"
""
"%% Grid Parameters"
"V_grid_rms = 230;"
"f_grid = 50;"
"w_grid = 2*pi*f_grid;"
"V_grid_peak = sqrt(2)*V_grid_rms;"
""
"%% Load Parameters"
"P_load = 700;"
"Q_load = 0;"
""
"%% PI Controller Initial Gains"
"Kp_vdc = 0.05;"
"Ki_vdc = 20;"
"Kp_batt = 0.02;"
"Ki_batt = 5;"
"Kp_pll = 60;"
"Ki_pll = 1400;"
""
"%% Islanding Detection Thresholds"
"V_under = 0.88 * V_grid_rms;"
"V_over  = 1.10 * V_grid_rms;"
"f_under = 49;"
"f_over  = 51;"
];

writelines(parametersCode, fullfile(projectRoot, "scripts", "parameters.m"));

%% ------------------------------------------------------------------------
%  3. Create plot_results.m
% -------------------------------------------------------------------------

plotCode = [
"%% plot_results.m"
"% Generates result plots from To Workspace simulation outputs"
""
"if ~exist('../results', 'dir')"
"    mkdir('../results');"
"end"
""
"figure;"
"plot(Ppv.Time, Ppv.Data, 'LineWidth', 1.5);"
"grid on;"
"xlabel('Time (s)');"
"ylabel('PV Power (W)');"
"title('PV Power Response');"
"saveas(gcf, '../results/pv_response.png');"
""
"figure;"
"plot(Vdc.Time, Vdc.Data, 'LineWidth', 1.5);"
"grid on;"
"xlabel('Time (s)');"
"ylabel('DC Bus Voltage (V)');"
"title('DC Bus Voltage Response');"
"saveas(gcf, '../results/dc_bus_voltage.png');"
""
"figure;"
"plot(SOC.Time, SOC.Data, 'LineWidth', 1.5);"
"grid on;"
"xlabel('Time (s)');"
"ylabel('Battery SOC');"
"title('Battery SOC Response');"
"saveas(gcf, '../results/battery_soc.png');"
""
"figure;"
"plot(Pgrid.Time, Pgrid.Data, 'LineWidth', 1.5);"
"grid on;"
"xlabel('Time (s)');"
"ylabel('Grid Power (W)');"
"title('Grid Power Response');"
"saveas(gcf, '../results/grid_response.png');"
""
"figure;"
"plot(Islanding_Flag.Time, Islanding_Flag.Data, 'LineWidth', 1.5);"
"grid on;"
"xlabel('Time (s)');"
"ylabel('Islanding Flag');"
"title('Islanding Detection Response');"
"saveas(gcf, '../results/islanding_detection.png');"
];

writelines(plotCode, fullfile(projectRoot, "scripts", "plot_results.m"));

%% ------------------------------------------------------------------------
%  4. Create Simulink Model
% -------------------------------------------------------------------------

modelName = "microgrid_sim";
modelPath = fullfile(projectRoot, "models", modelName + ".slx");

if bdIsLoaded(modelName)
    close_system(modelName, 0);
end

if exist(modelPath, "file")
    delete(modelPath);
end

new_system(modelName);
open_system(modelName);

set_param(modelName, ...
    "StopTime", "5", ...
    "SolverType", "Fixed-step", ...
    "Solver", "FixedStepDiscrete", ...
    "FixedStep", "1e-3", ...
    "ReturnWorkspaceOutputs", "on");

%% ------------------------------------------------------------------------
%  5. Add Main Subsystems
% -------------------------------------------------------------------------

add_block("built-in/Subsystem", modelName + "/Irradiance_Profile", ...
    "Position", [80 180 220 250]);

add_block("built-in/Subsystem", modelName + "/PV_Array_Model", ...
    "Position", [300 160 460 270]);

add_block("built-in/Subsystem", modelName + "/MPPT_PO_Controller", ...
    "Position", [540 90 720 180]);

add_block("built-in/Subsystem", modelName + "/Boost_DC_Bus_Model", ...
    "Position", [820 120 1010 240]);

add_block("built-in/Subsystem", modelName + "/Battery_SOC_Model", ...
    "Position", [1120 300 1310 430]);

add_block("built-in/Subsystem", modelName + "/Grid_Load_Model", ...
    "Position", [1480 170 1670 330]);

add_block("simulink/Sources/Clock", modelName + "/Clock", ...
    "Position", [1210 80 1260 110]);

add_block("simulink/Sources/Constant", modelName + "/Pload_Command", ...
    "Value", "700", ...
    "Position", [870 340 950 370]);

%% ------------------------------------------------------------------------
%  6. Build Subsystems Internally
% -------------------------------------------------------------------------

buildIrradianceProfile(modelName);
buildPVArrayModel(modelName);
buildMPPTController(modelName);
buildBoostDCBusModel(modelName);
buildBatterySOCModel(modelName);
buildGridLoadModel(modelName);

%% ------------------------------------------------------------------------
%  7. Add To Workspace Blocks
% -------------------------------------------------------------------------

addToWorkspace(modelName, "Ppv", [480 300 560 330]);
addToWorkspace(modelName, "Vdc", [1040 100 1120 130]);
addToWorkspace(modelName, "SOC", [1340 310 1420 340]);
addToWorkspace(modelName, "Pgrid", [1700 170 1780 200]);
addToWorkspace(modelName, "Igrid", [1700 220 1780 250]);
addToWorkspace(modelName, "Islanding_Flag", [1700 270 1820 300]);

%% ------------------------------------------------------------------------
%  8. Add Scopes
% -------------------------------------------------------------------------

add_block("simulink/Sinks/Scope", modelName + "/Scope_PV", ...
    "Position", [500 350 560 390]);

add_block("simulink/Sinks/Scope", modelName + "/Scope_DC_Bus", ...
    "Position", [1040 170 1100 210]);

add_block("simulink/Sinks/Scope", modelName + "/Scope_Battery", ...
    "Position", [1340 370 1400 410]);

add_block("simulink/Sinks/Scope", modelName + "/Scope_Grid", ...
    "Position", [1700 330 1760 370]);

%% ------------------------------------------------------------------------
%  9. Connect Main Model Signals
% -------------------------------------------------------------------------

% Irradiance to PV
add_line(modelName, "Irradiance_Profile/1", "PV_Array_Model/1", "autorouting", "on");

% PV outputs
% PV output 1 = Vpv
% PV output 2 = Ipv
% PV output 3 = Ppv

% MPPT should use Vpv and Ipv
add_line(modelName, "PV_Array_Model/1", "MPPT_PO_Controller/1", "autorouting", "on");
add_line(modelName, "PV_Array_Model/2", "MPPT_PO_Controller/2", "autorouting", "on");

% Boost should use Vpv, Ipv, and D
add_line(modelName, "PV_Array_Model/1", "Boost_DC_Bus_Model/1", "autorouting", "on");
add_line(modelName, "PV_Array_Model/2", "Boost_DC_Bus_Model/2", "autorouting", "on");

add_line(modelName, "PV_Array_Model/3", "Ppv/1", "autorouting", "on");
add_line(modelName, "PV_Array_Model/3", "Scope_PV/1", "autorouting", "on");

% MPPT duty to boost
add_line(modelName, "MPPT_PO_Controller/1", "Boost_DC_Bus_Model/3", "autorouting", "on");

% Boost outputs
% Boost output 1 = Vdc
% Boost output 2 = Pdc
% Boost output 3 = Vdc_error
add_line(modelName, "Boost_DC_Bus_Model/1", "Vdc/1", "autorouting", "on");
add_line(modelName, "Boost_DC_Bus_Model/1", "Scope_DC_Bus/1", "autorouting", "on");

add_line(modelName, "Boost_DC_Bus_Model/2", "Battery_SOC_Model/1", "autorouting", "on");
add_line(modelName, "Boost_DC_Bus_Model/2", "Grid_Load_Model/1", "autorouting", "on");

add_line(modelName, "Boost_DC_Bus_Model/1", "Grid_Load_Model/3", "autorouting", "on");

% Load command to battery
add_line(modelName, "Pload_Command/1", "Battery_SOC_Model/2", "autorouting", "on");

% Battery outputs
% Battery output 1 = SOC
% Battery output 2 = Pbatt
% Battery output 3 = Ibatt
% Battery output 4 = Battery_Mode
add_line(modelName, "Battery_SOC_Model/1", "SOC/1", "autorouting", "on");
add_line(modelName, "Battery_SOC_Model/1", "Scope_Battery/1", "autorouting", "on");

add_line(modelName, "Battery_SOC_Model/2", "Grid_Load_Model/2", "autorouting", "on");

% Clock to grid/load model
add_line(modelName, "Clock/1", "Grid_Load_Model/4", "autorouting", "on");

% Grid outputs
% Grid output 1 = Pload
% Grid output 2 = Pgrid
% Grid output 3 = Vgrid
% Grid output 4 = Igrid
% Grid output 5 = Islanding_Flag
add_line(modelName, "Grid_Load_Model/2", "Pgrid/1", "autorouting", "on");
add_line(modelName, "Grid_Load_Model/4", "Igrid/1", "autorouting", "on");
add_line(modelName, "Grid_Load_Model/5", "Islanding_Flag/1", "autorouting", "on");
add_line(modelName, "Grid_Load_Model/5", "Scope_Grid/1", "autorouting", "on");

%% ------------------------------------------------------------------------
%  10. Save Model
% -------------------------------------------------------------------------

save_system(modelName, modelPath);

fprintf("\nSimulink model created successfully:\n%s\n", modelPath);

%% ------------------------------------------------------------------------
%  11. Create README.md
% -------------------------------------------------------------------------

readmeCode = [
"# Grid-Interactive Solar PV + Battery Microgrid Simulator"
""
"## Overview"
""
"This project simulates a grid-interactive solar photovoltaic and battery energy storage microgrid using MATLAB Simulink."
""
"## Features"
""
"- PV array modeling with irradiance input"
"- Perturb and Observe MPPT controller"
"- Average-value boost converter model"
"- DC bus voltage response"
"- Battery SOC charge/discharge model"
"- Grid/load power balance"
"- Basic islanding detection logic"
""
"## Project Structure"
""
"```text"
"grid-microgrid-pv-battery-simulator/"
"├── models/"
"│   └── microgrid_sim.slx"
"├── scripts/"
"│   ├── parameters.m"
"│   └── plot_results.m"
"├── results/"
"├── media/"
"├── docs/"
"├── README.md"
"└── .gitignore"
"```"
""
"## Tools Used"
""
"- MATLAB"
"- Simulink"
"- Simscape Electrical"
""
"## Author"
""
"Hemang Gadhvi"
];

writelines(readmeCode, fullfile(projectRoot, "README.md"));

%% ------------------------------------------------------------------------
%  12. Create .gitignore
% -------------------------------------------------------------------------

gitignoreCode = [
"*.asv"
"*.m~"
"*.slx.autosave"
"*.mdl.autosave"
"slprj/"
"*.slxc"
"*.mex*"
"codegen/"
"simulink_cache/"
"simulink_codegen/"
".DS_Store"
"Thumbs.db"
];

writelines(gitignoreCode, fullfile(projectRoot, ".gitignore"));

fprintf("\nProject generation complete.\n");
fprintf("Now open this model:\nmodels/microgrid_sim.slx\n");

%% =========================================================================
%  LOCAL FUNCTIONS
% =========================================================================




function addToWorkspace(modelName, varName, pos)
    add_block("simulink/Sinks/To Workspace", modelName + "/" + varName, ...
        "VariableName", varName, ...
        "SaveFormat", "Timeseries", ...
        "Position", pos);
end

function setMATLABFunctionCode(blockPath, codeText)
    rt = sfroot;
    chart = rt.find("-isa", "Stateflow.EMChart", "Path", blockPath);
    chart.Script = codeText;
end

function buildIrradianceProfile(modelName)

    ss = modelName + "/Irradiance_Profile";
    clearSubsystem(ss);

    add_block("simulink/Sources/From Workspace", ss + "/Irradiance", ...
        "VariableName", "G_profile", ...
        "Position", [80 80 230 120]);

    add_block("simulink/Sinks/Out1", ss + "/G", ...
        "Position", [330 85 360 115]);

    add_line(ss, "Irradiance/1", "G/1", "autorouting", "on");

end

function buildPVArrayModel(modelName)

    ss = modelName + "/PV_Array_Model";
    clearSubsystem(ss);

    add_block("simulink/Sources/In1", ss + "/G", ...
        "Position", [60 120 90 140]);

    add_block("simulink/User-Defined Functions/MATLAB Function", ss + "/PV_Function", ...
        "Position", [180 80 340 180]);

    code = [
"function [Vpv, Ipv, Ppv] = PV_Function(G)"
"% Simple PV array model based on irradiance scaling"
"Voc = 37;"
"Isc = 8.5;"
"Vmp = 30;"
"Imp = 8;"
"Ns = 5;"
"Np = 1;"
"G_ref = 1000;"
"irr_factor = G / G_ref;"
"if irr_factor < 0"
"    irr_factor = 0;"
"end"
"Vpv = Ns * Vmp;"
"Ipv = Np * Imp * irr_factor;"
"Ppv = Vpv * Ipv;"
"if G < 50"
"    Ipv = 0;"
"    Ppv = 0;"
"end"
"end"
];

    setMATLABFunctionCode(ss + "/PV_Function", strjoin(code, newline));

    add_block("simulink/Sinks/Out1", ss + "/Vpv", ...
        "Position", [430 80 460 100]);

    add_block("simulink/Sinks/Out1", ss + "/Ipv", ...
        "Position", [430 125 460 145]);

    add_block("simulink/Sinks/Out1", ss + "/Ppv", ...
        "Position", [430 170 460 190]);

    set_param(ss + "/Vpv", "Port", "1");
    set_param(ss + "/Ipv", "Port", "2");
    set_param(ss + "/Ppv", "Port", "3");

    add_line(ss, "G/1", "PV_Function/1", "autorouting", "on");
    add_line(ss, "PV_Function/1", "Vpv/1", "autorouting", "on");
    add_line(ss, "PV_Function/2", "Ipv/1", "autorouting", "on");
    add_line(ss, "PV_Function/3", "Ppv/1", "autorouting", "on");

end

function buildMPPTController(modelName)

    ss = modelName + "/MPPT_PO_Controller";
    clearSubsystem(ss);

    add_block("simulink/Sources/In1", ss + "/Vpv", ...
        "Position", [60 80 90 100]);

    add_block("simulink/Sources/In1", ss + "/Ipv", ...
        "Position", [60 150 90 170]);

    set_param(ss + "/Vpv", "Port", "1");
    set_param(ss + "/Ipv", "Port", "2");

    add_block("simulink/User-Defined Functions/MATLAB Function", ss + "/MPPT_Function", ...
        "Position", [180 90 360 180]);

    code = [
"function D = MPPT_Function(Vpv, Ipv)"
"% Perturb and Observe MPPT Controller"
"% Inputs: PV voltage and PV current"
"% Output: Boost converter duty cycle"
""
"persistent Vprev Pprev Dprev direction"
""
"Ppv = Vpv * Ipv;"
""
"if isempty(Vprev)"
"    Vprev = Vpv;"
"    Pprev = Ppv;"
"    Dprev = 0.55;"
"    direction = 1;"
"end"
""
"deltaD = 0.002;"
""
"dP = Ppv - Pprev;"
"dV = Vpv - Vprev;"
""
"if dP > 0"
"    if dV > 0"
"        direction = -1;"
"    else"
"        direction = 1;"
"    end"
"elseif dP < 0"
"    if dV > 0"
"        direction = 1;"
"    else"
"        direction = -1;"
"    end"
"end"
""
"D = Dprev + direction * deltaD;"
""
"if D > 0.85"
"    D = 0.85;"
"elseif D < 0.10"
"    D = 0.10;"
"end"
""
"Vprev = Vpv;"
"Pprev = Ppv;"
"Dprev = D;"
"end"
];

    setMATLABFunctionCode(ss + "/MPPT_Function", strjoin(code, newline));

    add_block("simulink/Sinks/Out1", ss + "/D", ...
        "Position", [450 120 480 140]);

    add_line(ss, "Vpv/1", "MPPT_Function/1", "autorouting", "on");
    add_line(ss, "Ipv/1", "MPPT_Function/2", "autorouting", "on");
    add_line(ss, "MPPT_Function/1", "D/1", "autorouting", "on");

end

function buildBoostDCBusModel(modelName)

    ss = modelName + "/Boost_DC_Bus_Model";
    clearSubsystem(ss);

    add_block("simulink/Sources/In1", ss + "/Vpv", ...
        "Position", [50 70 80 90]);

    add_block("simulink/Sources/In1", ss + "/Ipv", ...
        "Position", [50 130 80 150]);

    add_block("simulink/Sources/In1", ss + "/D", ...
        "Position", [50 190 80 210]);

    set_param(ss + "/Vpv", "Port", "1");
    set_param(ss + "/Ipv", "Port", "2");
    set_param(ss + "/D", "Port", "3");

    add_block("simulink/User-Defined Functions/MATLAB Function", ss + "/Boost_Function", ...
        "Position", [190 90 370 190]);

    code = [
"function [Vdc, Pdc, Vdc_error] = Boost_Function(Vpv, Ipv, D)"
"% Average boost converter and DC bus model"
"% Inputs: PV voltage, PV current, duty cycle"
"% Outputs: DC bus voltage, DC power, DC bus error"
""
"Vdc_ref = 400;"
""
"if D >= 0.95"
"    D = 0.95;"
"elseif D <= 0.05"
"    D = 0.05;"
"end"
""
"Ppv = Vpv * Ipv;"
""
"Vdc_raw = Vpv / (1 - D);"
""
"% Controlled average DC bus behavior"
"alpha = 0.85;"
"Vdc = alpha * Vdc_ref + (1 - alpha) * Vdc_raw;"
""
"% Realistic voltage limits"
"if Vdc > 430"
"    Vdc = 430;"
"elseif Vdc < 300"
"    Vdc = 300;"
"end"
""
"% Boost converter efficiency"
"eta_boost = 0.96;"
"Pdc = Ppv * eta_boost;"
""
"Vdc_error = ((Vdc_ref - Vdc) / Vdc_ref) * 100;"
"end"
];

    setMATLABFunctionCode(ss + "/Boost_Function", strjoin(code, newline));

    add_block("simulink/Sinks/Out1", ss + "/Vdc", ...
        "Position", [460 80 490 100]);

    add_block("simulink/Sinks/Out1", ss + "/Pdc", ...
        "Position", [460 135 490 155]);

    add_block("simulink/Sinks/Out1", ss + "/Vdc_error", ...
        "Position", [460 190 490 210]);

    set_param(ss + "/Vdc", "Port", "1");
    set_param(ss + "/Pdc", "Port", "2");
    set_param(ss + "/Vdc_error", "Port", "3");

    add_line(ss, "Vpv/1", "Boost_Function/1", "autorouting", "on");
    add_line(ss, "Ipv/1", "Boost_Function/2", "autorouting", "on");
    add_line(ss, "D/1", "Boost_Function/3", "autorouting", "on");

    add_line(ss, "Boost_Function/1", "Vdc/1", "autorouting", "on");
    add_line(ss, "Boost_Function/2", "Pdc/1", "autorouting", "on");
    add_line(ss, "Boost_Function/3", "Vdc_error/1", "autorouting", "on");

end

function buildBatterySOCModel(modelName)

    ss = modelName + "/Battery_SOC_Model";
    clearSubsystem(ss);

    add_block("simulink/Sources/In1", ss + "/Pdc", ...
        "Position", [50 80 80 100]);

    add_block("simulink/Sources/In1", ss + "/Pload", ...
        "Position", [50 150 80 170]);

    set_param(ss + "/Pdc", "Port", "1");
    set_param(ss + "/Pload", "Port", "2");

    add_block("simulink/User-Defined Functions/MATLAB Function", ss + "/Battery_Function", ...
        "Position", [190 80 390 190]);

    code = [
"function [SOC, Pbatt, Ibatt, Battery_Mode] = Battery_Function(Pdc, Pload)"
"% Battery SOC model with limited charge/discharge power"
"% Pbatt > 0 = battery discharging"
"% Pbatt < 0 = battery charging"
""
"persistent SOC_prev"
""
"if isempty(SOC_prev)"
"    SOC_prev = 0.5;"
"end"
""
"V_batt = 120;"
"Capacity_Ah = 10;"
"Capacity_Wh = V_batt * Capacity_Ah;"
"Ts = 1e-3;"
""
"SOC_min = 0.20;"
"SOC_max = 0.90;"
""
"P_charge_max = 150;"
"P_discharge_max = 150;"
""
"P_surplus = Pdc - Pload;"
""
"if P_surplus > 50 && SOC_prev < SOC_max"
"    Pbatt = -min(P_surplus, P_charge_max);"
"    Battery_Mode = 1;"
"elseif P_surplus < -50 && SOC_prev > SOC_min"
"    Pbatt = min(abs(P_surplus), P_discharge_max);"
"    Battery_Mode = -1;"
"else"
"    Pbatt = 0;"
"    Battery_Mode = 0;"
"end"
""
"Ibatt = Pbatt / V_batt;"
""
"delta_SOC = -(Pbatt * Ts) / (Capacity_Wh * 3600);"
"SOC = SOC_prev + delta_SOC;"
""
"if SOC > SOC_max"
"    SOC = SOC_max;"
"elseif SOC < SOC_min"
"    SOC = SOC_min;"
"end"
""
"SOC_prev = SOC;"
"end"
];
    setMATLABFunctionCode(ss + "/Battery_Function", strjoin(code, newline));

    add_block("simulink/Sinks/Out1", ss + "/SOC", ...
        "Position", [470 60 500 80]);

    add_block("simulink/Sinks/Out1", ss + "/Pbatt", ...
        "Position", [470 110 500 130]);

    add_block("simulink/Sinks/Out1", ss + "/Ibatt", ...
        "Position", [470 160 500 180]);

    add_block("simulink/Sinks/Out1", ss + "/Battery_Mode", ...
        "Position", [470 210 500 230]);

    set_param(ss + "/SOC", "Port", "1");
    set_param(ss + "/Pbatt", "Port", "2");
    set_param(ss + "/Ibatt", "Port", "3");
    set_param(ss + "/Battery_Mode", "Port", "4");

    add_line(ss, "Pdc/1", "Battery_Function/1", "autorouting", "on");
    add_line(ss, "Pload/1", "Battery_Function/2", "autorouting", "on");

    add_line(ss, "Battery_Function/1", "SOC/1", "autorouting", "on");
    add_line(ss, "Battery_Function/2", "Pbatt/1", "autorouting", "on");
    add_line(ss, "Battery_Function/3", "Ibatt/1", "autorouting", "on");
    add_line(ss, "Battery_Function/4", "Battery_Mode/1", "autorouting", "on");

end

function buildGridLoadModel(modelName)

    ss = modelName + "/Grid_Load_Model";
    clearSubsystem(ss);

    add_block("simulink/Sources/In1", ss + "/Pdc", ...
        "Position", [50 60 80 80]);

    add_block("simulink/Sources/In1", ss + "/Pbatt", ...
        "Position", [50 110 80 130]);

    add_block("simulink/Sources/In1", ss + "/Vdc", ...
        "Position", [50 160 80 180]);

    add_block("simulink/Sources/In1", ss + "/t", ...
        "Position", [50 210 80 230]);

    set_param(ss + "/Pdc", "Port", "1");
    set_param(ss + "/Pbatt", "Port", "2");
    set_param(ss + "/Vdc", "Port", "3");
    set_param(ss + "/t", "Port", "4");

    add_block("simulink/User-Defined Functions/MATLAB Function", ss + "/Grid_Function", ...
        "Position", [190 90 390 220]);

  code = [
"function [Pload, Pgrid, Vgrid, Igrid, Islanding_Flag] = Grid_Function(Pdc, Pbatt, Vdc, t)"
"% Grid/load model with power balance and islanding detection"
""
"Pload = 700;"
"Vgrid_nom = 230;"
"fgrid = 50;"
""
"if t < 3"
"    grid_available = 1;"
"else"
"    grid_available = 0;"
"end"
""
"if grid_available == 1"
"    Vgrid = Vgrid_nom;"
"else"
"    Vgrid = 0;"
"end"
""
"P_available = Pdc + Pbatt;"
""
"if grid_available == 1"
"    Pgrid = P_available - Pload;"
"else"
"    Pgrid = 0;"
"end"
""
"if Vgrid > 10"
"    Igrid = Pgrid / Vgrid;"
"else"
"    Igrid = 0;"
"end"
""
"if Vgrid < 0.88 * Vgrid_nom || Vgrid > 1.10 * Vgrid_nom || fgrid < 49 || fgrid > 51"
"    Islanding_Flag = 1;"
"else"
"    Islanding_Flag = 0;"
"end"
"end"
];

    setMATLABFunctionCode(ss + "/Grid_Function", strjoin(code, newline));

    add_block("simulink/Sinks/Out1", ss + "/Pload", ...
        "Position", [470 50 500 70]);

    add_block("simulink/Sinks/Out1", ss + "/Pgrid", ...
        "Position", [470 100 500 120]);

    add_block("simulink/Sinks/Out1", ss + "/Vgrid", ...
        "Position", [470 150 500 170]);

    add_block("simulink/Sinks/Out1", ss + "/Igrid", ...
        "Position", [470 200 500 220]);

    add_block("simulink/Sinks/Out1", ss + "/Islanding_Flag", ...
        "Position", [470 250 500 270]);

    set_param(ss + "/Pload", "Port", "1");
    set_param(ss + "/Pgrid", "Port", "2");
    set_param(ss + "/Vgrid", "Port", "3");
    set_param(ss + "/Igrid", "Port", "4");
    set_param(ss + "/Islanding_Flag", "Port", "5");

    add_line(ss, "Pdc/1", "Grid_Function/1", "autorouting", "on");
    add_line(ss, "Pbatt/1", "Grid_Function/2", "autorouting", "on");
    add_line(ss, "Vdc/1", "Grid_Function/3", "autorouting", "on");
    add_line(ss, "t/1", "Grid_Function/4", "autorouting", "on");

    add_line(ss, "Grid_Function/1", "Pload/1", "autorouting", "on");
    add_line(ss, "Grid_Function/2", "Pgrid/1", "autorouting", "on");
    add_line(ss, "Grid_Function/3", "Vgrid/1", "autorouting", "on");
    add_line(ss, "Grid_Function/4", "Igrid/1", "autorouting", "on");
    add_line(ss, "Grid_Function/5", "Islanding_Flag/1", "autorouting", "on");

end
function clearSubsystem(ss)
    % Clear all blocks and lines inside a subsystem safely

    open_system(ss);

    % Delete all lines first
    lines = find_system(ss, ...
        "FindAll", "on", ...
        "SearchDepth", 1, ...
        "Type", "line");

    if ~isempty(lines)
        delete_line(lines);
    end

    % Delete all blocks inside subsystem, but not the subsystem itself
    blocks = find_system(ss, ...
        "SearchDepth", 1, ...
        "Type", "Block");

    for i = numel(blocks):-1:1
        if ~strcmp(blocks{i}, ss)
            delete_block(blocks{i});
        end
    end
end
