# ORC-Waste-Heat-Recovery
MATLAB optimization of an Organic Rankine Cycle for industrial waste heat recovery.  Swept evaporator temperature to maximize thermal efficiency from 12.82% baseline to 17.01% optimum using CoolProp thermophysical properties.

# Organic Rankine Cycle — Waste Heat Recovery Optimization

**Course:** MECH 3312 Thermodynamics · University of Texas at El Paso · Spring 2026  
**Role:** Systems Analyst & MATLAB Developer  
**Tools:** MATLAB, CoolProp (open-source thermophysical property library), PocketTHERM

---

## What This Does

This MATLAB model designs and optimizes an Organic Rankine Cycle (ORC) to recover 
waste heat from an industrial process fluid at 150°C, rejecting heat to a 25°C 
cooling water sink.

ORCs convert low-to-medium temperature waste heat into useful work using organic 
working fluids instead of steam — practical for temperature ranges where conventional 
steam cycles are inefficient.

**Part 1** (`orc_part1.m`) establishes a baseline design with an assumed evaporating 
temperature of 95°C.

**Part 2** (`orc_part2.m`) sweeps evaporator temperature from 35°C to 140°C in 1°C 
increments to find the thermodynamically optimal operating point.

---

## Key Results

| Parameter | Part 1 Baseline | Part 2 Optimized |
|-----------|----------------|-----------------|
| Evaporating Temperature | 95°C | 140°C |
| Thermal Efficiency | 12.82% | **17.01%** |
| Pressure Ratio | 6.03 | **14.82** |
| Net Work Output | 26.49 kJ/kg | **37.79 kJ/kg** |
| Working Fluid | R1233zd(E) | R1233zd(E) |

Results cross-validated against PocketTHERM. The 1.66 percentage-point divergence 
between tools was traced to differences in heat exchanger modeling methodology — 
MATLAB applies effectiveness as a simple multiplier; PocketTHERM enforces pinch-point 
constraints across full temperature profiles.

---

## System Constraints

- Heat source: 150°C process fluid, 10 kg/s, cp = 1000 J/kg·K  
- Heat sink: 25°C cooling water, 10 kg/s, cp = 4200 J/kg·K  
- Pump isentropic efficiency: 60%  
- Expander isentropic efficiency: 80%  
- Heat exchanger effectiveness: 90%  
- Minimum condenser ΔT: 5°C (fixes condensing temperature at 30°C)

---

## Working Fluid Selection

R1233zd(E) was selected via a weighted decision matrix across three candidates 
(R1233zd(E), N-pentane, MM/hexamethyldisiloxane) and five criteria:

| Criterion | Weight | R1233zd(E) | N-pentane | MM |
|-----------|--------|------------|-----------|-----|
| Temperature Suitability | 30% | 4 | 4 | 2 |
| Environmental Impact | 25% | 5 | 4 | 4 |
| Safety | 25% | 5 | 3 | 4 |
| Efficiency Potential | 10% | 4 | 4 | 4 |
| Tool Availability | 10% | 5 | 5 | 5 |
| **Weighted Total** | | **4.60** | 3.85 | 3.50 |

R1233zd(E) is non-flammable, has a GWP of 1, zero ODP, and is optimal for 
80–130°C ORC applications — well-matched to this temperature regime.

---

## Key Engineering Findings

**Optimization result:** Thermal efficiency increases monotonically with evaporating 
temperature up to the feasibility limit of 140°C (enforced by a minimum 10°C approach 
temperature between working fluid and 150°C heat source).

**Pinch-point finding:** At 1 kg/s cooling water flow, the condenser cold-end pinch 
point went negative — thermodynamically infeasible. Increasing to 10 kg/s resolved 
this, but the resulting 1.019 K pinch margin is practically borderline, implying 
prohibitive heat exchanger surface area in a real installation.

**Cross-validation:** MATLAB and PocketTHERM agree within ~10% on work outputs but 
diverge on efficiency due to heat exchanger modeling differences — not an error, but 
an expected consequence of modeling fidelity differences.

---

## Requirements

- MATLAB R2021a or later  
- [CoolProp](http://www.coolprop.org/) Python wrapper accessible from MATLAB  
  (`py.CoolProp.CoolProp.PropsSI` interface)
- Python 3.x with CoolProp installed: `pip install CoolProp`

---

## Files
orc_part1.m
orc_part2.m
