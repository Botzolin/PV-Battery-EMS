function [weather, loadVariation, priceVariation] = GenerateEMSProfiles()

N = 96;

%%\ 1. Irradiance variation

% Daily weather conditions
weatherFactor = 0.3 + 0.7*rand();
weather = weatherFactor*ones(N,1);

% Random cloud events
numClouds = randi([0,5]);

for i = 1:numClouds

    startIdx = randi([25,65]);
    duration = randi([2,8]);
    attenuation = 0.3 + 0.5*rand();

    endIdx = min(startIdx + duration - 1,N);

    weather(startIdx:endIdx) = weatherFactor*attenuation;

end

%%\ 2. Load variation

% Daily consumption level
loadFactor = 0.8 + 0.4*rand();

% Consumption fluctuations
loadVariation = 1 + 0.2*randn(N,1);
loadVariation = movmean(loadVariation,5);
loadVariation = loadFactor*loadVariation;

loadVariation = min(max(loadVariation,0.6),1.4);

%%\ 3. Price variation

% Daily price volatility
volatility = 0.1 + 0.4*rand();

% Price fluctuations
priceVariation = 1 + volatility*randn(N,1);
priceVariation = movmean(priceVariation,7);

% Variable evening peak
peakFactor = 0.8 + 0.4*rand();
priceVariation(69:88) = peakFactor*priceVariation(69:88);

priceVariation = min(max(priceVariation,0.6),1.4);

end


%[appendix]{"version":"1.0"}
%---
