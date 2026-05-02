%% Grid Outage / Islanding Scenario

clear; clc;
run("parameters.m");

sim_time = 5;

G_profile = timeseries([800 800], [0 sim_time]);
T_profile = timeseries([25 25], [0 sim_time]);

grid_status = timeseries([1 1 0 0], [0 2 2.01 sim_time]);

P_load = 500;
SOC_init = 0.8;

out = sim("../models/microgrid_sim.slx", "StopTime", num2str(sim_time));

plot_results(out, "Grid Outage");