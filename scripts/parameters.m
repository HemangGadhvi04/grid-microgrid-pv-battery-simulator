%% Grid-Interactive Solar PV + Battery Microgrid Simulator
% Central parameter file for Simulink model

clear; clc;

%% Simulation Settings
Ts = 1e-3;
sim_time = 5;

%% PV Array Parameters
G_ref = 1000;
T_ref = 25;
Voc = 37;
Isc = 8.5;
Vmp = 30;
Imp = 8;
Ns = 5;
Np = 1;
P_pv_rated = Ns * Np * Vmp * Imp;

%% Boost Converter Parameters
L_boost = 1e-3;
C_boost = 1e-3;
fsw = 10000;
D_init = 0.55;

%% DC Bus Parameters
Vdc_ref = 400;
Cdc = 2200e-6;

%% Battery Parameters
V_batt_nom = 120;
Capacity_Ah = 10;
SOC_init = 0.5;
SOC_min = 0.2;
SOC_max = 0.9;

%% Grid Parameters
V_grid_rms = 230;
f_grid = 50;
w_grid = 2*pi*f_grid;
V_grid_peak = sqrt(2)*V_grid_rms;

%% Load Parameters
P_load = 700;
Q_load = 0;

%% PI Controller Initial Gains
Kp_vdc = 0.05;
Ki_vdc = 20;
Kp_batt = 0.02;
Ki_batt = 5;
Kp_pll = 60;
Ki_pll = 1400;

%% Islanding Detection Thresholds
V_under = 0.88 * V_grid_rms;
V_over  = 1.10 * V_grid_rms;
f_under = 49;
f_over  = 51;
