function in = resetEMS(in)

numDays = 7;

weather = [];
loadVariation = [];
priceVariation = [];

%%\ Generate profiles for consecutive days

for i = 1:numDays

    [w, l, p] = GenerateEMSProfiles();

    weather = [weather; w];
    loadVariation = [loadVariation; l];
    priceVariation = [priceVariation; p];

end

%%\ Create time series

t = (0:numDays*96-1)' * 900;

weatherProfile = timeseries(weather,t);
loadProfile = timeseries(loadVariation,t);
priceProfile = timeseries(priceVariation,t);

%%\ Update simulation variables

in = setVariable(in,"weatherProfile",weatherProfile);
in = setVariable(in,"loadProfile",loadProfile);
in = setVariable(in,"priceProfile",priceProfile);

end


%[appendix]{"version":"1.0"}
%---
