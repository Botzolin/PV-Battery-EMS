# PV–Battery Energy Management System

A MATLAB/Simulink research project comparing **Double Deep Q-Network (DDQN)**, **Rule-Based Control (RBC)**, and **Economic Model Predictive Control (MPC)** for a grid-connected photovoltaic and battery energy storage system under stochastic operating conditions.

## Research objective

Under what operating conditions does reinforcement learning outperform conventional rule-based control and model predictive control in a grid-connected PV–battery energy management system?

The controllers manage battery charging and discharging to reduce net electricity costs while respecting the battery's physical constraints. Their economic performance is evaluated on identical, previously unseen scenarios with variable solar generation, electricity demand, and electricity prices.

## System architecture

```text
PV generation ──┐
                ├── Power balance ── Electrical grid
Electrical load ┘         │
                          │
                   Battery energy model
                          ↑
                  EMS (RBC / DDQN / MPC)
```

The experimental environment uses a discrete-time energy model rather than a detailed electrical simulation. The PV power lookup table is derived from a Simscape model of the Canadian Solar CS3W-435MS module. The battery is based on the Victron Lithium NG 25.6 V / 200 Ah battery.

| System parameter | Value |
| --- | ---: |
| PV array | 6 × 435 W modules (2.61 kWp nominal) |
| Battery capacity | 5.12 kWh |
| SOC operating range | 20–90% |
| Initial SOC | 50% |
| Maximum charging/discharging power | 2 kW |
| Assumed round-trip efficiency | 92% |
| Control interval | 15 minutes |

## Energy management strategies

| Strategy | Implementation |
| --- | --- |
| Baseline | Battery remains inactive; PV generation and load exchange energy with the grid. |
| RBC | Prioritized rules based on SOC, net power, and electricity price thresholds. |
| DDQN | MATLAB Reinforcement Learning Toolbox agent with Double DQN enabled; five discrete battery power commands from −2 to +2 kW. |
| Economic MPC | Linear programming (`linprog`) with a 24-hour prediction horizon, updated every 15 minutes using current measurements and nominal future profiles. |

DDQN observes the battery SOC, PV generation, load, buying price, selling price, and time of day. Its reward combines net electricity cost with penalties for battery throughput, expensive grid charging, operation near SOC limits, and power tracking error. MPC uses continuous power commands and applies only the first action of each optimized sequence.

## Experimental methodology

- DDQN training: 500 episodes, each covering seven simulated days.
- Validation: 20 separate seven-day scenarios for controller selection and evaluation.
- Final testing: 20 independent seven-day scenarios (140 simulated days per strategy).
- Stochastic inputs: daily irradiance attenuation, temporary cloud events, and bounded load and electricity price variations.
- Economic evaluation: net grid electricity cost, imported/exported energy, and final battery SOC. Costs are also adjusted for differences in terminal stored energy using a common reference tariff of 0.55 RON/kWh.

## Results

Mean weekly performance on the independent test set:

| Metric | Baseline | RBC | DDQN | MPC |
| --- | ---: | ---: | ---: | ---: |
| Raw cost (RON/week) | 84.14 | 66.27 | 60.35 | **59.37** |
| SOC-adjusted cost (RON/week) | 84.14 | 66.82 | 61.17 | **60.05** |
| Adjusted savings vs. baseline | 0.00% | 20.59% | 27.31% | **28.64%** |
| Final SOC (%) | 50.00 | 31.24 | 22.11 | 26.94 |

DDQN reduces the adjusted cost by **8.46% compared with RBC** and achieves an average adjusted cost only **1.86% higher than MPC**, without explicit future forecasts or online optimization.

### Operating conditions analysis

Ten weather, load, and electricity price indicators were correlated with the adjusted cost difference between MPC and DDQN. Weather and load indicators showed weak linear associations. Energy arbitrage potential had the strongest observed correlation (Pearson *r* = −0.4992).

| Arbitrage potential | Mean MPC cost advantage over DDQN (RON/week) |
| --- | ---: |
| Low | 0.78 |
| Medium | 0.99 |
| High | 1.56 |

MPC achieved the lowest mean cost in all three categories. No category was identified in which DDQN systematically outperformed MPC. These associations are exploratory and do not establish causality.

## Repository structure

```text
PV-Battery-EMS/
├── agents/                 # Trained RL agents and checkpoints
├── models/                 # Simulink EMS and component models
├── resources/              # Scenario datasets and model data
├── results/
│   ├── validation/         # Controller validation results
│   └── test/               # Final economic evaluation results
├── scripts/
│   ├── evaluation/         # Validation, testing, and comparison
│   ├── scenarios/          # Stochastic profile generation
│   └── training/           # DDQN initialization and training
├── startup.m               # Project path initialization
└── README.md
```

## Running the project

### Requirements

MATLAB and Simulink, with Reinforcement Learning Toolbox, Deep Learning Toolbox, Optimization Toolbox, and Statistics and Machine Learning Toolbox. Use a MATLAB release that supports `linprog` code generation in MATLAB Function blocks. Simscape and Simscape Electrical are needed only to work with the detailed physical component models.

### Reproduce the final analysis

Clone the repository, open its root directory as the MATLAB Current Folder, and run:

```matlab
startup
Compare_EMS_Strategies
```

The comparison script reads the saved results from `results/test/` and the test scenario dataset from `resources/scenarios/`. It generates the economic comparison, cost distributions, grid energy exchange plots, and operating-condition analysis. No agent retraining or Simulink simulation is needed for this step.

### Repeat the final simulations

From the same Current Folder, after running `startup`, execute the following scripts individually:

| Script | Purpose |
| --- | --- |
| `Test_Baseline.m` | Baseline evaluation |
| `Test_RBC.m` | Rule-based controller evaluation |
| `Test_DQN_Stochastic.m` | Evaluation of the trained DDQN agent |
| `Test_MPC.m` | Economic MPC evaluation |

The scripts are located in `scripts/evaluation/`. The MPC simulations are more computationally demanding because an optimization problem is solved at each control step. The final DQN evaluation requires `agents/stochastic/DQN_Stochastic_500_LF96.mat`.

**Known setup issue:** in `Test_RBC.m`, ensure that `mdl` is assigned and `load_system(mdl)` is called before `set_param(mdl,"FastRestart","off")` when starting from an empty MATLAB workspace.

## Limitations

The evaluation uses synthetic operating profiles and a limited number of test scenarios. Battery degradation is not modeled explicitly, and MPC and DDQN differ in their action spaces, predictive information, and optimization objectives. The results characterize the implemented controllers under the tested conditions rather than establishing universal superiority of one method.

---

Developed as an academic research project for the Machine Learning Techniques course at the Faculty of Automatic Control and Computers, POLITEHNICA Bucharest.
