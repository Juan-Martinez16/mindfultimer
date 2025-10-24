# Oil & Gas Equipment Sizing Calculator

## Overview

A comprehensive, interactive tool for calculating and sizing process equipment for oil and gas production facilities. This calculator follows industry-standard methodologies from API, GPSA, and vendor standards.

## Features

### 1. **Comprehensive Equipment Coverage**
   - **Separation Equipment**: 3-phase separators, test separators, free water knockouts
   - **Heating Equipment**: Heater treaters, heat exchangers, hot oil systems
   - **Water Treatment**: Flotation units, water treaters, filtration
   - **Oil Treatment**: Electrostatic treaters, dewaxing units
   - **Gas Treatment**: Gas scrubbers, glycol dehydrators, amine treating, sulfur recovery
   - **Solids Removal**: Desanders, desilters, hydrocyclones
   - **Auxiliaries**: Storage vessels, pumps, metering skids

### 2. **Input Parameters**
   - Total liquid production (BPD - Barrels Per Day)
   - BSW% (Basic Sediment and Water percentage)
   - Gas production (MMSCFD - Million Standard Cubic Feet per Day)
   - API gravity of crude oil
   - Operating pressure and temperature
   - Special conditions:
     - High H2S content
     - Sand production
     - Wax content
     - Paraffin issues

### 3. **Calculation Methods**

#### Separator Sizing (API 12J / GPSA Method)
- **Oil Retention Time**: Default 3 minutes (configurable)
- **Water Retention Time**: Default 2 minutes (configurable)
- **Gas Capacity Factor**: K-value of 0.5 (configurable)
- **L/D Ratio**: Length to diameter ratio of 4:1 (configurable)
- **Vessel Volume**: V = Flow rate × Retention time / 1440
- **Gas Velocity**: Based on Stokes Law settling velocity

#### Heat Exchanger Sizing
- **Heat Transfer Equation**: Q = m × Cp × ΔT
- **Area Calculation**: A = Q / (U × LMTD)
- **U-value**: 100 BTU/hr-ft²-°F (configurable)
- **Temperature Approach**: 10°F (configurable)

#### Water Treatment Sizing
- **Flotation Loading Rate**: 2 GPM/ft² (configurable)
- **Retention Time**: 30 minutes (configurable)
- **Surface Overflow Rate**: 1.5 GPM/ft² (configurable)

#### Tonnage Estimation
- **Vessel Weight Factor**: 300 lbs/ft³ for carbon steel vessels
- **Heat Exchanger Factor**: 15 lbs/MMBTU/hr
- **Compressor Factor**: 50 lbs/HP
- **Pump Factor**: 25 lbs/HP
- **Piping & Structural**: 30% of equipment weight

### 4. **Interactive Visualizations**

#### List View
- Equipment grouped by category
- Detailed specifications for each item
- Tonnage breakdown by category

#### Chart View
- **Pie Chart**: Tonnage distribution across equipment categories
- **Bar Chart**: Equipment count by category
- **Process Flow Summary**: Step-by-step process overview

#### Flow Diagram View
- Simple process flow visualization
- Shows oil, water, and gas treatment trains
- Color-coded by process stream

### 5. **Detailed Equipment Information**

Each equipment item includes:
- Physical specifications (length, diameter, volume)
- Process specifications (capacity, pressure, temperature)
- Sizing methodology and standards used
- Detailed calculations with all intermediate values
- Unit weight and total weight
- Quantity required

### 6. **Customizable Calculation Ratios**

All calculation ratios can be viewed and adjusted:
- Retention times
- Design margins
- Heat transfer coefficients
- Loading rates
- Weight factors
- Safety factors

## Industry Standards Referenced

1. **API 12J** - Specification for Oil and Gas Separators
2. **GPSA Engineering Data Book** - Gas Processors Suppliers Association
3. **API Standard 521** - Pressure-relieving and Depressuring Systems
4. **ASME Section VIII** - Pressure Vessel Code
5. **Claus Process** - Sulfur recovery (for H2S treatment)

## Usage Guide

### Basic Workflow

1. **Enter Production Data**
   - Input total liquid production (BPD)
   - Enter BSW percentage
   - Specify gas production (MMSCFD)
   - Enter API gravity of crude

2. **Set Operating Conditions**
   - Operating pressure (PSI)
   - Operating temperature (°F)

3. **Select Special Conditions**
   - Check boxes for: High H2S, Sand, Wax, Paraffin

4. **Calculate**
   - Press "CALCULATE EQUIPMENT" button
   - System automatically sizes all required equipment

5. **Review Results**
   - **List View**: See all equipment with specifications
   - **Chart View**: Visualize tonnage distribution
   - **Flow View**: Understand process flow

6. **View Details**
   - Tap any equipment card for detailed specifications
   - View sizing methodology
   - Review detailed calculations

### Example Scenarios

#### Scenario 1: Standard Production Facility
```
Liquid: 5,000 BPD
BSW: 10%
Gas: 2.5 MMSCFD
API: 35°
Pressure: 100 PSI
Temperature: 80°F
```
**Result**: 15-20 equipment items, ~150-200 tons total

#### Scenario 2: High Water Cut with Sand
```
Liquid: 10,000 BPD
BSW: 60%
Gas: 5.0 MMSCFD
API: 28°
Special: Sand production enabled
```
**Result**: Additional desanding equipment, increased water treatment capacity

#### Scenario 3: Sour Gas with Wax
```
Liquid: 3,000 BPD
BSW: 15%
Gas: 8.0 MMSCFD
API: 40°
Special: High H2S, Wax enabled
```
**Result**: Amine treating, sulfur recovery, dewaxing units included

## Technical Details

### File Structure

```
lib/
├── core/
│   ├── models/
│   │   ├── process_input.dart           # Input parameters model
│   │   ├── equipment.dart                # Equipment model with enums
│   │   └── calculation_ratios.dart       # Configurable calculation factors
│   └── services/
│       └── equipment_sizing_service.dart # Core calculation engine
└── presentation/
    └── equipment_calculator_screen/
        ├── equipment_calculator_screen.dart    # Input form
        ├── calculator_results_screen.dart      # Results with charts
        └── equipment_detail_screen.dart        # Equipment details
```

### Key Classes

#### `ProcessInput`
Stores all input parameters and provides calculated properties:
- `oilBarrelsPerDay`: Oil flow rate
- `waterBarrelsPerDay`: Water flow rate
- `oilSpecificGravity`: Calculated from API gravity

#### `Equipment`
Represents a single equipment item with:
- Physical dimensions
- Weight and tonnage
- Specifications map
- Sizing methodology description
- Detailed calculations

#### `CalculationRatios`
Configurable parameters for all calculations:
- 25+ adjustable ratios
- Industry-standard defaults
- Full descriptions for each ratio

#### `EquipmentSizingService`
Core calculation engine that:
- Calculates all required equipment
- Applies industry-standard formulas
- Generates tonnage summaries
- Supports customizable ratios

## Design Considerations

### Safety Factors
- Default design margin: 25% (1.25 safety factor)
- Pressure vessels designed to 1.5× operating pressure
- Equipment sized for continuous operation

### Material Selection
- Carbon steel (SA-516 Gr 70) for most vessels
- Corrosion allowance included in weight calculations
- Special materials noted for high H2S service

### Standardization
- Vessel diameters rounded to standard sizes
- Standard L/D ratios applied
- Industry-standard components specified

### Modular Design
- Each equipment calculation is independent
- Easy to add new equipment types
- Configurable calculation methods

## Formulas Reference

### Three-Phase Separator
```
Oil Volume (bbl) = (Oil Flow × Retention Time) / 1440
Water Volume (bbl) = (Water Flow × Retention Time) / 1440
Total Volume (ft³) = Total Volume (bbl) × 5.615

Diameter (ft) = ∛(Volume × 4 / (π × L/D ratio))
Length (ft) = Diameter × L/D ratio

Gas Velocity (ft/s) = K × √((ρL - ρG) / ρG)
```

### Heat Exchanger
```
Heat Duty (BTU/hr) = Mass Rate × Cp × ΔT
Area (ft²) = Q / (U × LMTD)
where:
  - Cp for oil ≈ 0.5 BTU/lb-°F
  - U = Heat transfer coefficient
  - LMTD = Log mean temperature difference
```

### Flotation Unit
```
Area (ft²) = Flow (GPM) / Loading Rate (GPM/ft²)
Diameter (ft) = √(Area × 4 / π)
```

### Weight Estimation
```
Vessel Weight (lbs) = Volume (ft³) × Weight Factor
Total Weight (tons) = (Equipment Weight + Internals + Piping) / 2000
Piping & Structural (tons) = Equipment Weight × 0.30
```

## Future Enhancements

Potential additions for future versions:
1. PDF report generation
2. Equipment cost estimation
3. Plot plan layout generator
4. P&ID diagram generation
5. Material requisition lists
6. Multiple facility comparison
7. Export to Excel/CSV
8. Save/load project functionality
9. Custom equipment templates
10. Integration with procurement systems

## Limitations & Assumptions

1. **Simplified Models**: Uses empirical correlations suitable for preliminary sizing
2. **Standard Conditions**: Assumes typical oil & gas field conditions
3. **Material**: Primarily carbon steel (special alloys not included)
4. **Pressure Range**: Designed for typical production pressures (< 1500 PSI)
5. **Scale**: Best suited for small to medium production facilities
6. **Detailed Design**: This is preliminary sizing; detailed engineering required for construction

## Technical Support

For questions or issues with the calculator:
1. Review this documentation
2. Check calculation methodology in the code
3. Verify input parameters are within reasonable ranges
4. Consult relevant API/GPSA standards for specific cases

## License & Disclaimer

This calculator is for preliminary engineering estimates only. Actual equipment sizing should be performed by qualified engineers with detailed process conditions and site-specific requirements. Always consult relevant codes, standards, and regulations for final design.

---

**Version**: 1.0
**Last Updated**: October 2025
**Framework**: Flutter/Dart
**Standards**: API 12J, GPSA Engineering Data Book, ASME Section VIII
