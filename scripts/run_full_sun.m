%% Full Sun Charging Scenario

clear; clc;
run("parameters.m");

sim_time = 5;

G_profile = timeseries([1000 1000], [0 sim_time]);
T_profile = timeseries([25 25], [0 sim_time]);

P_load = 700;
SOC_init = 0.5;

out = sim("../models/microgrid_sim.slx", "StopTime", num2str(sim_time));
plot_results(out, "Full Sun");