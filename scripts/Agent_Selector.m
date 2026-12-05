%[text] # Load model and trained agent of your choice
mdl = "Microgrid_EMS_variabil";
load_system(mdl);

load("agents/DQN_500_agent_only.mat", "agentDQN");

%%\ Recreate environment

obsInfo = getObservationInfo(agentDQN);
actInfo = getActionInfo(agentDQN);

envDQN = rlSimulinkEnv( ...
    mdl, mdl + "/RL Agent", obsInfo, actInfo);

envDQN.UseFastRestart = "off";

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"inline"}
%---
