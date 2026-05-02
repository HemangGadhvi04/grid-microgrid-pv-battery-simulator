# Grid-Interactive Solar PV + Battery Microgrid Simulator

## Overview

This project simulates a grid-interactive solar photovoltaic and battery energy storage microgrid using MATLAB Simulink.

## Features

- PV array modeling with irradiance input
- Perturb and Observe MPPT controller
- Average-value boost converter model
- DC bus voltage response
- Battery SOC charge/discharge model
- Grid/load power balance
- Basic islanding detection logic

## Project Structure

```text
grid-microgrid-pv-battery-simulator/
├── models/
│   └── microgrid_sim.slx
├── scripts/
│   ├── parameters.m
│   └── plot_results.m
├── results/
├── media/
├── docs/
├── README.md
└── .gitignore
```

## Tools Used

- MATLAB
- Simulink
- Simscape Electrical

## Author

Hemang Gadhvi
