%% Cloudy Intermittent Irradiance Scenario

clear; clc;
run("parameters.m");

sim_time = 5;

G_profile = timeseries([1000 600 800 400 900], [0 1 2 3 4]);
T_profile = timeseries([25 25 25 25 25], [0 1 2 3 4]);

P_load = 700;
SOC_init = 0.7;

out = sim("../models/microgrid_sim.slx", "StopTime", num2str(sim_time));

plot_results(out, "Cloudy Case");