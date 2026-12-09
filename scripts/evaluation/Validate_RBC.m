startup

load("resources/scenarios/Validation_Scenarios.mat");
set_param(mdl,"FastRestart","off"); %[output:7293886b]
mdl = "Microgrid_EMS_RBC";
load_system(mdl);

numScenarios = size(weatherTest,2);

totalCost = zeros(numScenarios,1);
totalImport = zeros(numScenarios,1);
totalExport = zeros(numScenarios,1);
initialSOC = zeros(numScenarios,1);
finalSOC = zeros(numScenarios,1);

for i = 1:numScenarios

    weatherProfile = timeseries(weatherTest(:,i),t);
    loadProfile = timeseries(loadTest(:,i),t);
    priceProfile = timeseries(priceTest(:,i),t);

    out = sim(mdl, "StopTime", "604800");

    % Exclude the terminal sample from energy calculations
    idx = out.cost_log.Time < 604800;

    totalCost(i) = sum(out.cost_log.Data(idx));
    totalImport(i) = sum(out.import_log.Data(idx));
    totalExport(i) = sum(out.export_log.Data(idx));

    assert(sum(idx) == 672);
    assert(out.soc_log.Time(end) == 604800);

    initialSOC(i) = out.soc_log.Data(1)*100;
    finalSOC(i) = out.soc_log.Data(end)*100;

    fprintf("Scenario %d/%d: Cost = %.4f RON\n", ...
        i,numScenarios,totalCost(i));

end

results = table((1:numScenarios)',totalCost,totalImport, ...
    totalExport,initialSOC,finalSOC, ...
    'VariableNames',{'Scenario','Cost_RON','Import_kWh', ...
    'Export_kWh','Initial_SOC','Final_SOC'});

disp(results);


fprintf("Mean weekly cost: %.4f RON\n",mean(totalCost));
fprintf("Mean daily cost: %.4f RON\n",mean(totalCost)/7);
fprintf("Standard deviation: %.4f RON\n",std(totalCost));
fprintf("Minimum cost: %.4f RON\n",min(totalCost));
fprintf("Maximum cost: %.4f RON\n",max(totalCost));

fprintf("Mean imported energy: %.4f kWh\n",mean(totalImport));
fprintf("Mean exported energy: %.4f kWh\n",mean(totalExport));

fprintf("Mean initial SOC: %.2f %%\n",mean(initialSOC));
fprintf("Mean final SOC: %.2f %%\n",mean(finalSOC));
figure;

subplot(2,1,1);
bar(totalCost);
yline(mean(totalCost),'r--','Mean');
xlabel("Scenario");
ylabel("Cost [RON]");
title("RBC Weekly Cost");
grid on;

subplot(2,1,2);
bar(finalSOC);
yline(50,'r--','Initial SOC');
xlabel("Scenario");
ylabel("SOC [%]");
title("RBC Final SOC");
ylim([0 100]);
grid on;

save("results/validation/Validation_RBC_3.mat","results");

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"onright","rightPanelPercent":53.3}
%---
%[output:7293886b]
%   data: {"dataType":"error","outputData":{"errorType":"runtime","text":"Unrecognized function or variable 'mdl'."}}
%---
