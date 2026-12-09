startup

load("resources/scenarios/Test_Scenarios.mat");
set_param(mdl,"FastRestart","off");
mdl = "Microgrid_EMS_RBC";
load_system(mdl);

numScenarios = size(weatherTest,2);

totalCost = zeros(numScenarios,1);
totalImport = zeros(numScenarios,1);
totalExport = zeros(numScenarios,1);
initialSOC = zeros(numScenarios,1);
finalSOC = zeros(numScenarios,1);

for i = 1:numScenarios %[output:group:76c73208]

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

    fprintf("Scenario %d/%d: Cost = %.4f RON\n", ... %[output:81bd6142]
        i,numScenarios,totalCost(i)); %[output:81bd6142]

end %[output:group:76c73208]

results = table((1:numScenarios)',totalCost,totalImport, ...
    totalExport,initialSOC,finalSOC, ...
    'VariableNames',{'Scenario','Cost_RON','Import_kWh', ...
    'Export_kWh','Initial_SOC','Final_SOC'});

disp(results); %[output:8f3c0a0e]


fprintf("Mean weekly cost: %.4f RON\n",mean(totalCost)); %[output:972f00f9]
fprintf("Mean daily cost: %.4f RON\n",mean(totalCost)/7); %[output:92f0646c]
fprintf("Standard deviation: %.4f RON\n",std(totalCost)); %[output:6e5d3308]
fprintf("Minimum cost: %.4f RON\n",min(totalCost)); %[output:5c9af06d]
fprintf("Maximum cost: %.4f RON\n",max(totalCost)); %[output:8e039157]

fprintf("Mean imported energy: %.4f kWh\n",mean(totalImport)); %[output:9ddcbd5b]
fprintf("Mean exported energy: %.4f kWh\n",mean(totalExport)); %[output:3e5c4f51]

fprintf("Mean initial SOC: %.2f %%\n",mean(initialSOC)); %[output:4f78ec54]
fprintf("Mean final SOC: %.2f %%\n",mean(finalSOC)); %[output:7bb82fdc]
figure; %[output:5a86015e]

subplot(2,1,1); %[output:5a86015e]
bar(totalCost); %[output:5a86015e]
yline(mean(totalCost),'r--','Mean'); %[output:5a86015e]
xlabel("Scenario"); %[output:5a86015e]
ylabel("Cost [RON]"); %[output:5a86015e]
title("RBC Weekly Cost"); %[output:5a86015e]
grid on; %[output:5a86015e]

subplot(2,1,2); %[output:5a86015e]
bar(finalSOC); %[output:5a86015e]
yline(50,'r--','Initial SOC'); %[output:5a86015e]
xlabel("Scenario"); %[output:5a86015e]
ylabel("SOC [%]"); %[output:5a86015e]
title("RBC Final SOC"); %[output:5a86015e]
ylim([0 100]); %[output:5a86015e]
grid on; %[output:5a86015e]

save("results/test/Test_RBC.mat","results");

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"onright","rightPanelPercent":60.4}
%---
%[output:81bd6142]
%   data: {"dataType":"text","outputData":{"text":"Scenario 1\/20: Cost = 70.7646 RON\nScenario 2\/20: Cost = 67.2628 RON\nScenario 3\/20: Cost = 57.2077 RON\nScenario 4\/20: Cost = 64.4015 RON\nScenario 5\/20: Cost = 73.0185 RON\nScenario 6\/20: Cost = 66.0872 RON\nScenario 7\/20: Cost = 74.0242 RON\nScenario 8\/20: Cost = 72.8639 RON\nScenario 9\/20: Cost = 63.5583 RON\nScenario 10\/20: Cost = 59.8403 RON\nScenario 11\/20: Cost = 67.6024 RON\nScenario 12\/20: Cost = 75.9214 RON\nScenario 13\/20: Cost = 59.9829 RON\nScenario 14\/20: Cost = 63.8028 RON\nScenario 15\/20: Cost = 72.3544 RON\nScenario 16\/20: Cost = 64.4630 RON\nScenario 17\/20: Cost = 65.4657 RON\nScenario 18\/20: Cost = 73.3745 RON\nScenario 19\/20: Cost = 55.6832 RON\nScenario 20\/20: Cost = 57.6227 RON\n","truncated":false}}
%---
%[output:8f3c0a0e]
%   data: {"dataType":"text","outputData":{"text":"    <strong>Scenario<\/strong>    <strong>Cost_RON<\/strong>    <strong>Import_kWh<\/strong>    <strong>Export_kWh<\/strong>    <strong>Initial_SOC<\/strong>    <strong>Final_SOC<\/strong>\n    <strong>________<\/strong>    <strong>________<\/strong>    <strong>__________<\/strong>    <strong>__________<\/strong>    <strong>___________<\/strong>    <strong>_________<\/strong>\n\n        1        70.765       80.493        20.352          50              20  \n        2        67.263       84.981        31.616          50          66.834  \n        3        57.208       74.885        24.463          50              20  \n        4        64.402       79.092         22.47          50              20  \n        5        73.018       86.505        11.107          50              20  \n        6        66.087       85.382        28.611          50          48.101  \n        7        74.024       87.109        15.352          50          38.734  \n        8        72.864       88.636        21.988          50          38.734  \n        9        63.558       76.368        33.095          50              20  \n       10         59.84       75.473        34.889          50          66.834  \n       11        67.602       84.405        25.215          50              20  \n       12        75.921       87.869        15.357          50          57.467  \n       13        59.983       76.739        30.837          50          29.367  \n       14        63.803       80.202        30.045          50              20  \n       15        72.354       83.953        19.533          50              20  \n       16        64.463        84.11        38.117          50          38.734  \n       17        65.466       80.688        15.263          50              20  \n       18        73.375       86.181          15.8          50              20  \n       19        55.683       73.965        25.864          50              20  \n       20        57.623       74.222        32.091          50              20  \n\n","truncated":false}}
%---
%[output:972f00f9]
%   data: {"dataType":"text","outputData":{"text":"Mean weekly cost: 66.2651 RON\n","truncated":false}}
%---
%[output:92f0646c]
%   data: {"dataType":"text","outputData":{"text":"Mean daily cost: 9.4664 RON\n","truncated":false}}
%---
%[output:6e5d3308]
%   data: {"dataType":"text","outputData":{"text":"Standard deviation: 6.1707 RON\n","truncated":false}}
%---
%[output:5c9af06d]
%   data: {"dataType":"text","outputData":{"text":"Minimum cost: 55.6832 RON\n","truncated":false}}
%---
%[output:8e039157]
%   data: {"dataType":"text","outputData":{"text":"Maximum cost: 75.9214 RON\n","truncated":false}}
%---
%[output:9ddcbd5b]
%   data: {"dataType":"text","outputData":{"text":"Mean imported energy: 81.5630 kWh\n","truncated":false}}
%---
%[output:3e5c4f51]
%   data: {"dataType":"text","outputData":{"text":"Mean exported energy: 24.6033 kWh\n","truncated":false}}
%---
%[output:4f78ec54]
%   data: {"dataType":"text","outputData":{"text":"Mean initial SOC: 50.00 %\n","truncated":false}}
%---
%[output:7bb82fdc]
%   data: {"dataType":"text","outputData":{"text":"Mean final SOC: 31.24 %\n","truncated":false}}
%---
%[output:5a86015e]
%   data: {"dataType":"image","outputData":{"dataUri":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAGQAAABkCAYAAABw4pVUAAAQAElEQVR4AeydCZCVxRGAexdYcDnlEBASFkVQsgYDgpAEUESDgsYCAolWiiKKIVAasBAKyuBCJaVSGLeQS02KepaCByhRNBgjsKSiHIsmgqAop4uIgrCcy7GQ\/qa2X35+39t3sO\/tjzyL3pnpubune3r6nzdmN27c+EwGgkODbMn8FygKZBgSKHaIZBiSYUjAKBCw4WQkJMOQ1FOg06lTsmX\/fll86JDUPXPmrA7vLyuTfd98I7OOHDkLH5TEd1ZCDmRlSUNlRrvy8jCtYU6fkyfD6SBGkmbIddddJ2+\/\/ba89957ZwE48phsKBQ6K8\/K3nfffWSHwV\/uscceC+dZhDrUJwRHH\/QVCTdlyhQpzc6W0qws6a3SQnmgnjKI8F+1ahF8C0I6XtqkbW\/mkCFDpKioSCKNy1suUpw6jNGAPiKVM1zSDLEGNm\/eLD169HAwZswYhx41apQL+XP48GEBb2Uof\/vttwuTbtu2rSxatEguvfTScJknnnhCunfvLv6B79mzR06cOCGtW7emWWnTpo3k5OS4+LXXXutCw+3bt8+l\/6b5SASSAeJHKi27lFEAaQNTcQNuu0063XCDtCsttSyn8sa8\/rrkX3213DNihBQfOCDNT592+ag91CI41CBqkrZcpv4JhUJuLsyJ+UMH5sqcmbsW+da\/c2aIt8WvvvpKDh48KPXq1ZNoHX755ZeOkBBvwIABjhmvvfaarF692jX10ksvSe\/evWXYsGEubX927NjhGNKuXTvXdpcuXVw75Ner6A8c6U2bNrm8Xylzwa1QgrJSb1OGvq5MuvLKK+XWW2910rtiwQJ5XqVotLaxRMttV+ma+J\/\/yJOTJrn8hX36yH7N27B+vYRmzpTa7dvLsuHDBamhry7K4NPaxl+eeUaWattTjh1zTCQ\/Ly9PVq1aJcyJsszxpptukkGDBsm2bdtAOakz6UE6q5Qhl1xyiTRo0ECQCuvQ9VrxByZBUFY6BGZlU3bNmjUVJaIHTOaLL75w7bdXotAO6bVr10rTpk2la9eu0qJFC8e03bt3O0bntGkj737+uayeNUv6XHWV9GrcWPJvvlkgFBJ35513ihQXS50OHeRzZTS9H1JpK2veXH5Su7YgzbcsXy4hlRryaqlBUEvHQBxGE+7ShXGsY0dZt26dfFKjBigHlg\/eISL8YZGgDZAgxsJiPmeGQBzjcGFhoUAk7+pm9YKnzPz58x2hvBIRYZxRUSZd9NlAGf\/ZZ5\/Jp59+6qThsssuE\/piUjColu4TlP+3WlvNVq6UM8o4adhQLq0gLmqNRXPs\/ffl4g8+kJUKqKxrevaUtrp6yzdskIKCAumnRsCcuXOdyho0ebKcOH5cjh49KiwI+qlfv77s3btXWBhRBx4hwxan1WUsK1asOPeTOqsI\/UhIvxCB0AAJQHdSBlipxGE1sDqsTLxhSUmJIz6SBfFJI130gYQYk2BGVlaWXH755TL8uefkp40aScsXX5RS3ZuaqNRkq5rpqKuaRdKqb185ogbKmLvvFlTW5k8+EeDUAw\/IQJWmkSoVr2o9VNYL06bJVt0\/ICJ9wZA6deoICwOCxjsPykXTJtlkVgXMnj3bqSpEEP0ZrU1EGJVFfrGqCwjbrVs3kjHBiI+EwATStm+xWdIWTEJlnVGLasuWLfJTJfRaNTxO6B41+pVXhAVzWom6ceNGZ4jcNHGifKXS87XuXQyghu4f3+vUSWq8+ab0VGmB4C1Vyshr+fHH0lMlZteuXW5hwBDwzInQC4Yz1eXNI27jZsxICzigyhiCjn9fxR\/Lp3\/\/\/rQdERggZSDckiVLnIozq4sKMLNITUwsFNJesEmAQzWRZmWyQsHBaPaGDapuTirhWuiekq+ru0yNhByVgr6jRztdT9kmTZo442D2q6\/KN3PmyBxVQ6isy4cOlQUqRct1I2+uEvaZGh7dVWqwstrq\/F7QvaWWqkmTkjKVoEjqio18+\/btzspiTvSJZcnGjZVFmnHDVKQbplx\/\/fXnrrJo2GCu6lr2EFawnRdYAYWFhc5iQUX06tVLUFtPPvmkszSwOKhjZcaOHSvbdSLefcjah\/hIBmkmQ5o4qxFmQCSI89+aNeVG3S\/2qdVDu210U5+vkvL4U085i6fwmmvkzLx5wp6G6vnD4sXSVsujst7XzXmh7kc2l5b33iuTVIpQWUVqXY2uW1eGqfTR\/5ePPipLBg9282AcM1R93aF7yhFVl6SZwyq1spgTc2csLKRx48a5OhMmTHBWGPmMhTpJSwgSgQlHpzQEbNPNEAKzV0Bw8oj7gYFQ3sBfjrTl+UPyaM\/bBquxt0oBfTMG6hCSpizgLc\/YwAHMgblQh7YtbfVp4yllJO1726A8i4DFQDwaUId+DGiPtq28N5+8pBliDV5oIeoHlYqks\/pZDFVJg7QyBDWG6ALJWFlVOfFk24IBSAsrntWdbDvR6qWNIWxo\/fr1Ew5BQH5+voCLNrAI+AsClTaGYNpiXXFCZ+PFOgFnVG7ZsqW01k04HqCsH+KpZ2X8dUlbXqyQsn6IVYd8m2esMG0MYSBYGJiqxAFzFBLHt\/SuujfigVf0POGHeOpZGX9d0pYXK6SsH2LVIX+sumOYZyxIK0MqG8ybehAboge5eGC0nif8EE89K+OvS9ryYoWU9UOsOuS\/XHG4rIwG5KWVIdj8uAzoGOBwSAhwul6lrvp4gAOoH+KpZ2X8dUlbXqyQsn6IVYf8EvU0M89YkDaG4ObAbsftzskUlwS4WAO80PLTxhAOX0uXLhVOpQBxcBcawWPNN20MYSDeEzJxcECqzyf4ifAf0Q\/9AcQ5DwFVcSayPmgPCIVCdOMgkb7SyhA3Ot8fziKpPJ\/Q\/tNPP+2+w1jX4Kq6z5EjRzpvNwdGPjfgfYbRifZV7QzhLFLZ+cSImEzIquX7\/jP6edWckrSTij45teMLo31UMQ5T4on2Ve0MYdCVnU\/ITxZw4kEkDqP+NsJ9VmR4z0QVqKQDpAK3ujkeE+krEAxJeuYBrIhUjh8\/XjBa8HslOsRAMKSy80miE4q3fCr6RDJmzpwpL+rnYq\/Rkkhf1c4QziLpPp+kok+YgWRMnTrVfQSzhZFoX9XOEDZAxJuzCUAcnE0oFSHt0w\/9AcTBnUtfGA9YVnwVxOwFsLJol\/bpByAOLlpf1c4QBoZ4Yy4CxMFVJUAAvgR62yZOfwDxc+0P44G2vIDlRbu0b3ji4KJBIBgSbXAXIj7DkIBx\/bxgiH3HRi8DuEEwL6uLloznjTfeSMkXz8AzhMnz\/WHhwoXuYhu6mFP39OnT3b2q6mAK54v+\/fuHL4hX5RgCz5Dm+qUNsxjz0SbO6sS2x40PDqYVFRW5u19e6cHBh0QBWDxWlvqUAw\/g\/CMPqfPiiYOjfS64GXCvijYwdakXoR\/QSUHgGWKMmDZtWvgnAKxQrCZCiIKFM2vWLCdBSM9IdfTBAC7pcY+YSxVccTXCg+eiG9LGnWRuDEL4goKCsxyEMJ2fTEBZ\/G1cEqffnTt3gnJAP5i7OBT9\/bgCCf4JPEPMZOUOFHY8KxppYNUyV5x3XJjg4gRpmMOtQ26nQ3T8WTCO25Dmr0LizM\/E\/WLqAdQFiPPtHx8UcYA6XFMl7gWuq\/IFkXFaP1wG95ZJJB54hthksOlZ0QD7yYgRI9ymakS2ct6Qy2wwEOB6K8QjH+JGcjjCZJhNea52svIpD0SqQ3tIG\/kGXOa2eDJh4BmCSgC8k0ONQSA+B3u\/y3vLEIeoMNDAVj95fmjVqpUMHTrU3bWlPKrOXOj+spaG+KhISxPCJMJkIfAMQbV07tw5vH8w0YEDB7qfA7DKUSPoetvg2WDZC1BXtjewz7Ah+xlLW9GAvcMrIdHKwRTGRx9IWF5ennjVYLR60fCBZwh6mQ9MmL6oEgACPPTQQ87sJJ\/N1vYXVAgMQcWxepES\/EusdnDRCMFvPlasWCGm5tgH2PArU4m0RZu0TR+Mgb0ulnuEetEg8Axh4BDd7tOiTrB02ETJAyAAeIAb5Gzk4FFR4ADi4GjLe4agrtUhTlmA8gAE99fxpylHHYDy9JMsnBcMSXZy52O9DEMCxrUMQ84nhgRsrBfEcDISEjA2p5QhPIXEWyD21khlc5915EjEJ5N4O2TdgQNCWFl98qK1QR5jYCy8SWLAowDkecFfzv9+ibcs\/VlbhJHa85aPJ55ShsQzgEhlmCgQKS8ZHER+\/vBh4dGZJo0bC9CxUSP5oy4CLxF5VKaotFSW1arlylBuYP368sqhQ8Lisr5pD+a2On1avn\/xxa5snwYNZJb24W3PyicSpoQhnFjxCXGY43fpy5YtO8s1zqmWkzOHPIPOH34o7d991\/mnbAKUm758uZzYtEnmrl3rnkiibcv3hqFQyD0oww9\/rE36oI2\/FhZKN3Xjf5KfH66yJztbnq1TR3iQxpCTjx2T1coMft5sOH5izcM0DzZsKDxUQ3s9T52S1uXl8tu6dcV+At1r7Fg5NW6cPPODH8jqd94R8yxbO4zPxkVI2vIsxJOQEoZYB1u3bnU\/1O\/Tp48smjRJfvzrX8tCXVVv\/v3v0rlLF8kdNcq5zDlQ7dQybR5+WB5Xwv3y+HEB5ufkyJGVKyXnqqtkZNeuzs808eabpeToUfcqHGrCK0k8FoCfi\/YAO0DePWaMrNmzRzps2GBDcyGEH61EJYF0XHfypPBaEGkvfFCjhkvmbtzoQpgI42AqCJjE4weL27eXXtpGiapY0uBx6\/NdBTcMLnrGRUgaPPm0AYP4RJBShtCRAT\/IqXHwoNRUlXHrLbfIx889J81Xr3aPu1AGFzoE3TNsmCxp0kRKbrxRtk6eLC+\/\/DLZDqaOHy871AF4j65i1AlqorsSINb+MvvZZ6XZvHkyQBcDTAT+qYwtqvioxcpsoXlZ2ssvfv97J82sYvKRyMNZWXK0WTOps22bXKSSgaryvvyDk5PvJbj8tQn3\/JItBvOJ4d4x7wIhaZhCPn3gA8PtkjaG8EPJctWzxT16MGY5qRM8qfrZJfQPd2H5EQ\/+J8KLLrrIPbvBMxma7f6hHngpYakyBETLM2ekkQLxWHBUpWxI375SoFK498EH5UcvvOBe+CnVhYFvLF\/VGX4wHqxhBQN4lPEAQ6xY7ZMPgblpj2SQBvCJ0Q5OUNIGpMHjK0Otg8eRmlKG8GQSnS3TPeSuu+6S46qKZsyYQd8OeLWHL4Gsxo4dO0p5ebnwiI3LjPIHFcUKB\/6kmzJvK1pR2uODFe0BrHzL84bf3HOP8ODYlNxc6TB3ruSWlkpuu3ZySDflR++\/X\/Am4yyEQdTL1XHlfv21lLVtK8dUfWEcdFAceQC+LVY3cepQ19s3hMczTb4BafB+d31KGcIe8tFHHwnqioGc0s2Q0AAVxfVL9Crvn5CGQXxHtzLeENWEikJVobJ+U6+eN1uo791DJkyY4PKbr1kjV+hnXdSNQ+gfvqNsVuJq1P0rVeaUXn21zFEpQvUgL4J1MAAABaJJREFUIXhxyeyoexbhUV00hOwz7DfsO6QB+npH96o8rV9Tmcd+gCoiD3WGWiNuQBo87nvDEaaUIXTA3sDmBbFyddL5+fmgvwWoqkNqXpJxRFf+MbV4UAGoEnAGqChUFel7VeJIE68MDujqz9m9W36ni8PK5Zw4ISPLymTPFVfIKVWf4L9+4AGprdbcVmUen3DB1d+8WQp079jxs5\/JyaZNQcm\/ataUEmXmUzpOTGCQMKffW2\/JI\/v2yTK1CiE2C4tvIxannAF54FkYqCrwaJOUM4SO+F03q42Hw7C4wPmhnq72+rqnIMZvaby1mo4d1Ar75c9\/Hi565+OPS\/Ydd8jzyjhUVrESZr9uuMagcEFf5LgaEpsWLJBmyoCCKVOkfYcOMumRR9x5o2j48HDpHcqkLYsWyU9UdRWvWyfX33CDdBo3Tkar9bRl0KBwOdvLUF079+8XxrLxwAFZpQYHlhsFmQf7hD1BNXjw4PBHNiSHNDQhH5W3fft295RTNpVTBR\/26ydswkzgkX\/8Q9YvXiztdNA8DMZqK9EPQg8XFzurhjPI3unThY9RM3RFopJ+oYSsoyrAziF8PPrzD3\/oDmLkz6tdW67VA55t8juU2ORHms9plc6J3bq5TZ0X49jcjXhWnoVTpkzO0j1vw\/r1wlNNH+oY9+XlWZGzQkxmxgHwtFOXggI3F8bJd38IzbeZQcpMCM4HLPY2QtLgyadRvqmwD6WEIQykd+\/egl6lMwBTD1MQPJfciLN3eIE86lIesDreMnxEIs8PTIg2qVNZHvVpj5ByjNH6pS5tkA+OOAC+svZph3zqGVj75AH+fNLgvcBYUsIQbyeZeGIUSCtDcCcgsoDXLExsyN\/t0mljCIelqv4p8neRNWljCAc2zDwORNwyxBwGZ0TlJM8zRvEAZf0QTz0r469L2vJihZT1Q6w65Ns8Y4VpYwgD4Wqm2fekcRsQAnhpecYoHsAa8kM89ayMvy5py4sVUtYPseqQn3meqZKnnvgs4AeeUIoH\/PVIx1PvgnueiSeQ4gUuR\/sh1XUzzzOhB89DSNsewuGKnwRzSgWIgzsPaZbSIaeNIcyC02ukk2yqzyd8lcPBST+MAyDOeQioijOR9UF7QCgUohsHifSVVoa40fn+pPp8Qvt8NMJzbF2Dq+ozEb\/awmPNgsN1T38wOtG+qp0hnEUqO58YEZMJWbW8sIDDEmJZG6noEz+U+adQxXhy6S\/RvqqdIQy6svMJ+ckCnlSIxGHU30aq+qQfpIJP0vadI5G+AsEQJvFdAaSSr6AYLV7PdbzzCwRD+AVUtOdj451IouVS0SeSkXmeKVFOaHm+u\/NFj+\/a\/BSOWy7gNCvpfzADyZiaeZ4pcRqy6aJSOA8BxMF9u6X4MRgPWFaFhf\/\/n9dgZdEu7dMPQBxctJYDobKinU+iDTpRPATgyx\/9WF3imKgAccMnG2I80JYXsLxoj\/YNTxxcNAgEQ6IN7kLEZxgSMK6fFwzh2kxRxT1c3BK4QTAvq4uWjOeNzPNMC8M35Tl1c3OlupjC+aJ\/5nmmNWGBYHVyjsBkBcmKNQnySg8OPiQKwOKxstSnHHgA5x95MNiLJw6O9vmtiUHmeSalFnd+IYxG3TOsWE2sVOx\/LJzM80xQJg1gJiu3+rDjWdFIgzEH5x0XJrg4wXBgTuZ5JiiRYsCmN1uea5qZ55lSTPBozaP7AW8+bg5zfXB73JvnjfPwjDGREOnx5nvj6XyeyduvPx54sxcXNr9wMhXFBPhBjX1D4Ya5d4NnIy8oKJDM80xQKgXAxs0HJq7bsH8AMCjzPFMKiB1vkzCF2+ioHQALi83e6uMfAg\/4r\/iDA0xd0Zb3DEFdq0OcsgDlAfYufx1\/mnLUAShv40omDLzKSmZS53OdDEMCxr0MQzIMCRgFAjacjIQEjCH\/AwAA\/\/9dyyzCAAAABklEQVQDANLqCG1lkNjnAAAAAElFTkSuQmCC","height":337,"width":560}}
%---
