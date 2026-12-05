rng(42);

mdl = "Microgrid_EMS_Stochastic";
load_system(mdl);

%%\ Observation and action spaces

obsInfo = rlNumericSpec([6 1], ...
    LowerLimit=[0.2; 0; 0; 0; 0; 0], ...
    UpperLimit=[0.9; 2500; 2100; 1.89; 1.19; 24]);

actInfo = rlFiniteSetSpec([-2000 -1000 0 1000 2000]);

%%\ Agent initialization

initOpts = rlAgentInitializationOptions( ...
    NumHiddenUnit=64, ...
    Normalization="rescale-symmetric");

dqnOpts = rlDQNAgentOptions( ...
    SampleTime=900, ...
    DiscountFactor=0.99, ...
    ExperienceBufferLength=10000, ...
    MiniBatchSize=64, ...
    UseDoubleDQN=true);

dqnOpts.CriticOptimizerOptions.LearnRate = 1e-4;
dqnOpts.CriticOptimizerOptions.GradientThreshold = 1;

dqnOpts.EpsilonGreedyExploration.Epsilon = 1;
dqnOpts.EpsilonGreedyExploration.EpsilonMin = 0.05;
dqnOpts.EpsilonGreedyExploration.EpsilonDecay = 0.0002;

agentDQN_stochastic = rlDQNAgent(obsInfo,actInfo,initOpts,dqnOpts);

%%\ Environment initialization

envDQN_stochastic = rlSimulinkEnv( ...
    mdl,mdl+"/RL Agent",obsInfo,actInfo);

envDQN_stochastic.ResetFcn = @resetEMS;
envDQN_stochastic.UseFastRestart = "off";


%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"inline"}
%---
