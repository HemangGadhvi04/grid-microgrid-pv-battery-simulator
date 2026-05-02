function plot_results(out, scenarioName)
%% Plot results from Simulink output with scenario name

if ~exist("../results", "dir")
    mkdir("../results");
end

scenarioFile = lower(strrep(scenarioName, " ", "_"));

Ppv = getSignal(out, "Ppv");
Vdc = getSignal(out, "Vdc");
SOC = getSignal(out, "SOC");
Pgrid = getSignal(out, "Pgrid");
Igrid = getSignal(out, "Igrid");
Islanding_Flag = getSignal(out, "Islanding_Flag");

%% PV Power
figure;
plot(Ppv.Time, Ppv.Data, "LineWidth", 1.5);
grid on;
xlabel("Time (s)");
ylabel("PV Power (W)");
title("PV Power Response - " + scenarioName);
saveas(gcf, "../results/" + scenarioFile + "_pv_response.png");

%% DC Bus Voltage
figure;
plot(Vdc.Time, Vdc.Data, "LineWidth", 1.5);
grid on;
xlabel("Time (s)");
ylabel("DC Bus Voltage (V)");
title("DC Bus Voltage Response - " + scenarioName);
saveas(gcf, "../results/" + scenarioFile + "_dc_bus_voltage.png");

%% Battery SOC
figure;
plot(SOC.Time, SOC.Data, "LineWidth", 1.5);
grid on;
xlabel("Time (s)");
ylabel("Battery SOC");
title("Battery SOC Response - " + scenarioName);
saveas(gcf, "../results/" + scenarioFile + "_battery_soc.png");

%% Grid Power
figure;
plot(Pgrid.Time, Pgrid.Data, "LineWidth", 1.5);
grid on;
xlabel("Time (s)");
ylabel("Grid Power (W)");
title("Grid Power Response - " + scenarioName);
saveas(gcf, "../results/" + scenarioFile + "_grid_response.png");

%% Grid Current
figure;
plot(Igrid.Time, Igrid.Data, "LineWidth", 1.5);
grid on;
xlabel("Time (s)");
ylabel("Grid Current (A)");
title("Grid Current Response - " + scenarioName);
saveas(gcf, "../results/" + scenarioFile + "_grid_current.png");

%% Islanding Flag
figure;
plot(Islanding_Flag.Time, Islanding_Flag.Data, "LineWidth", 1.5);
grid on;
xlabel("Time (s)");
ylabel("Islanding Flag");
title("Islanding Detection Response - " + scenarioName);
saveas(gcf, "../results/" + scenarioFile + "_islanding_detection.png");

disp("All result plots saved successfully for scenario: " + scenarioName);

end

function sig = getSignal(out, signalName)

    try
        sig = out.(signalName);
        return;
    catch
    end

    try
        sig = out.logsout.get(signalName).Values;
        return;
    catch
    end

    error("Signal '%s' was not found. Check To Workspace block name in Simulink.", signalName);

end