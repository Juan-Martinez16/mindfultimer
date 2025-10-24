import 'dart:math';
import '../models/equipment.dart';
import '../models/process_input.dart';
import '../models/calculation_ratios.dart';

/// Equipment Sizing Service
/// Implements industry-standard calculations for oil & gas process equipment
class EquipmentSizingService {
  final CalculationRatios ratios;

  EquipmentSizingService({CalculationRatios? ratios})
      : ratios = ratios ?? CalculationRatios();

  /// Calculate all required equipment based on process input
  List<Equipment> calculateAllEquipment(ProcessInput input) {
    List<Equipment> equipment = [];

    // SEPARATION EQUIPMENT
    equipment.add(_calculate3PhaseSeparator(input));

    // Add test separator (10% of main separator capacity)
    equipment.add(_calculateTestSeparator(input));

    // HEATING EQUIPMENT
    if (input.bswPercent > 5 || input.hasWax) {
      equipment.add(_calculateHeaterTreater(input));
      equipment.add(_calculateHeatExchanger(input));
    }

    // SOLIDS REMOVAL
    if (input.hasSand) {
      equipment.add(_calculateDesander(input));
      equipment.add(_calculateHydrocyclone(input));
    }

    // OIL TREATMENT
    if (input.bswPercent > 1) {
      equipment.add(_calculateFreeWaterKnockout(input));
    }
    if (input.bswPercent > 3) {
      equipment.add(_calculateElectrostaticTreater(input));
    }

    // WATER TREATMENT
    if (input.waterBarrelsPerDay > 100) {
      equipment.add(_calculateFlotationUnit(input));
      equipment.add(_calculateWaterTreater(input));
    }

    // GAS TREATMENT
    if (input.gasProductionMMSCFD > 0.1) {
      equipment.add(_calculateGasScrubber(input));
      equipment.add(_calculateGlycolDehydrator(input));
    }

    // High H2S treatment
    if (input.highH2S) {
      equipment.add(_calculateAmineTreater(input));
      equipment.add(_calculateSulfurRecovery(input));
    }

    // Wax handling
    if (input.hasWax || input.hasParaffin) {
      equipment.add(_calculateDewaxingUnit(input));
      equipment.add(_calculateHotOilSystem(input));
    }

    // AUXILIARIES
    equipment.add(_calculateStorageVessels(input));
    equipment.add(_calculatePumps(input));
    equipment.add(_calculateMeteringSkid(input));

    return equipment;
  }

  /// Calculate 3-Phase Separator (Primary Separation)
  /// Based on API 12J and GPSA Engineering Data Book
  Equipment _calculate3PhaseSeparator(ProcessInput input) {
    // Design flowrates with margin
    final designLiquid = input.liquidBarrelsPerDay * input.designMargin;
    final designGas = input.gasProductionSCFD * input.designMargin;
    final designOil = input.oilBarrelsPerDay * input.designMargin;
    final designWater = input.waterBarrelsPerDay * input.designMargin;

    // Calculate required liquid volume (oil + water sections)
    // Volume (bbl) = Flow rate (bbl/day) × Retention time (min) / 1440 (min/day)
    final oilVolumeBbl =
        (designOil * ratios.oilRetentionTime) / 1440; // barrels
    final waterVolumeBbl =
        (designWater * ratios.waterRetentionTime) / 1440; // barrels
    final totalLiquidVolumeBbl = oilVolumeBbl + waterVolumeBbl;

    // Convert to cubic feet (1 bbl = 5.615 cu ft)
    final liquidVolumeCuFt = totalLiquidVolumeBbl * 5.615;

    // Calculate gas capacity based on settling velocity (Stokes Law)
    // K = 0.5 for horizontal separators at standard conditions
    final gasVelocityFPS = ratios.gasCapacityFactor *
        sqrt((input.oilSpecificGravity - 0.001) / 0.6); // 0.6 = gas SG

    // Estimate diameter based on liquid volume and L/D ratio
    // V = π × (D/2)² × L, where L = L/D ratio × D
    // V = π × (D/2)² × (L/D × D) = π × D³ × L/D / 4
    final diameterCubed =
        (liquidVolumeCuFt * 4) / (pi * ratios.separatorLDRatio);
    var diameter = pow(diameterCubed, 1 / 3).toDouble();

    // Check gas capacity constraint
    final requiredDiameter = sqrt((designGas * 4) /
        (pi * gasVelocityFPS * 86400)); // 86400 sec/day
    diameter = max(diameter, requiredDiameter);

    // Round up to standard size (12", 18", 24", 30", 36", 42", 48", 54", 60", 72", 84", 96")
    diameter = _roundToStandardSize(diameter);

    // Calculate length based on L/D ratio
    var length = diameter * ratios.separatorLDRatio;

    // Verify liquid capacity and adjust if needed
    final actualLiquidVolume =
        pi * pow(diameter / 2, 2) * length * ratios.liquidLevelPercentage;
    if (actualLiquidVolume < liquidVolumeCuFt) {
      length = liquidVolumeCuFt /
          (pi * pow(diameter / 2, 2) * ratios.liquidLevelPercentage);
    }

    // Calculate weight (empirical formula for carbon steel vessel)
    // Weight = Volume × Weight Factor + Internals + Insulation
    final vesselVolume = pi * pow(diameter / 2, 2) * length;
    final shellWeight = vesselVolume * ratios.vesselWeightFactor / 2000; // tons
    final internalsWeight = shellWeight * 0.25; // 25% for internals
    final totalWeight = shellWeight + internalsWeight;

    return Equipment(
      id: 'SEP-001',
      name: 'Primary 3-Phase Separator',
      type: EquipmentType.threePhaseSeparator,
      category: EquipmentCategory.separation,
      lengthFt: length,
      diameterFt: diameter,
      quantity: 1,
      weightTons: totalWeight,
      specifications: {
        'designPressure': input.operatingPressurePsi * 1.5,
        'operatingPressure': input.operatingPressurePsi,
        'designTemp': input.operatingTempF + 50,
        'operatingTemp': input.operatingTempF,
        'liquidCapacity': totalLiquidVolumeBbl,
        'oilCapacity': oilVolumeBbl,
        'waterCapacity': waterVolumeBbl,
        'gasCapacity': designGas / 1000, // MSCFD
        'oilRetentionTime': ratios.oilRetentionTime,
        'waterRetentionTime': ratios.waterRetentionTime,
        'material': 'Carbon Steel SA-516 Gr 70',
        'internals': 'Vane Inlet, Mist Extractor, Weirs',
      },
      sizingMethod:
          'API 12J / GPSA Method: Sized for ${ratios.oilRetentionTime} min oil retention and ${ratios.waterRetentionTime} min water retention. Gas capacity based on K-value of ${ratios.gasCapacityFactor}. L/D ratio: ${ratios.separatorLDRatio}:1',
      calculations: {
        'liquidVolumeBbl': totalLiquidVolumeBbl,
        'liquidVolumeCuFt': liquidVolumeCuFt,
        'oilVolumeBbl': oilVolumeBbl,
        'waterVolumeBbl': waterVolumeBbl,
        'gasVelocityFPS': gasVelocityFPS,
        'ldRatio': length / diameter,
        'shellWeightTons': shellWeight,
        'internalsWeightTons': internalsWeight,
      },
    );
  }

  /// Calculate Test Separator (smaller capacity for well testing)
  Equipment _calculateTestSeparator(ProcessInput input) {
    final testCapacity = 0.1; // 10% of main separator
    final diameter = 3.0; // Standard 36" test separator
    final length = 10.0; // Standard 10' length
    final weight = 2.5; // Typical weight in tons

    return Equipment(
      id: 'SEP-002',
      name: 'Test Separator',
      type: EquipmentType.testSeparator,
      category: EquipmentCategory.separation,
      lengthFt: length,
      diameterFt: diameter,
      quantity: 1,
      weightTons: weight,
      specifications: {
        'designPressure': input.operatingPressurePsi * 1.5,
        'capacity': input.liquidBarrelsPerDay * testCapacity,
        'material': 'Carbon Steel',
      },
      sizingMethod: 'Standard test separator sized at 10% of production rate',
      calculations: {
        'capacityBPD': input.liquidBarrelsPerDay * testCapacity,
      },
    );
  }

  /// Calculate Heater Treater
  /// Used for breaking emulsions and removing water from oil
  Equipment _calculateHeaterTreater(ProcessInput input) {
    // Design capacity with margin
    final designOil = input.oilBarrelsPerDay * input.designMargin;

    // Volume based on residence time
    final volumeBbl = (designOil * ratios.heaterTreaterResidenceTime) / 24;
    final volumeCuFt = volumeBbl * 5.615;

    // Size vessel
    final diameter = _roundToStandardSize(sqrt(volumeCuFt / (pi * 2.5)));
    final length = 2.5 * diameter;

    // Calculate heat duty (BTU/hr)
    // Q = Flow rate × Specific heat × Temperature rise + Heat of vaporization
    final heatDuty = designOil * ratios.heatingDutyPerBarrel / 24; // BTU/hr

    // Weight estimation
    final vesselWeight = volumeCuFt * ratios.vesselWeightFactor / 2000;
    final burnerWeight = heatDuty * 0.001 / 2000; // tons
    final totalWeight = vesselWeight + burnerWeight;

    return Equipment(
      id: 'HT-001',
      name: 'Heater Treater',
      type: EquipmentType.heaterTreater,
      category: EquipmentCategory.heating,
      lengthFt: length,
      diameterFt: diameter,
      quantity: 1,
      weightTons: totalWeight,
      specifications: {
        'capacity': designOil,
        'heatDuty': heatDuty / 1000, // MBTU/hr
        'residenceTime': ratios.heaterTreaterResidenceTime,
        'operatingTemp': input.operatingTempF + ratios.requiredTempRise,
        'material': 'Carbon Steel with insulation',
        'burnerType': 'Indirect fire tube',
      },
      sizingMethod:
          'Sized for ${ratios.heaterTreaterResidenceTime} hour residence time. Heat duty: ${ratios.heatingDutyPerBarrel} BTU/bbl',
      calculations: {
        'volumeBbl': volumeBbl,
        'heatDutyBTUhr': heatDuty,
        'vesselWeightTons': vesselWeight,
        'burnerWeightTons': burnerWeight,
      },
    );
  }

  /// Calculate Heat Exchanger
  Equipment _calculateHeatExchanger(ProcessInput input) {
    final designFlow = input.liquidBarrelsPerDay * input.designMargin;

    // Heat duty calculation (BTU/hr)
    // Q = m × Cp × ΔT, where Cp for oil ≈ 0.5 BTU/lb-°F
    final massRateLbHr = designFlow * 350 / 24; // 350 lb/bbl average
    final heatDuty =
        massRateLbHr * 0.5 * ratios.requiredTempRise; // BTU/hr

    // Heat transfer area (ft²)
    // A = Q / (U × LMTD), where U = heat transfer coefficient
    final lmtd = ratios.temperatureApproach * 1.5; // Log mean temp difference
    final area = heatDuty / (ratios.heatTransferCoefficient * lmtd);

    // Size estimation (shell & tube)
    final diameter = 2.0; // Standard 24" shell
    final length = max(10.0, area / (pi * diameter * 10)); // 10 tubes

    // Weight estimation
    final weight = (heatDuty / 1000000) * ratios.heatExchangerWeightFactor / 2000;

    return Equipment(
      id: 'HX-001',
      name: 'Shell & Tube Heat Exchanger',
      type: EquipmentType.heatExchanger,
      category: EquipmentCategory.heating,
      lengthFt: length,
      diameterFt: diameter,
      quantity: 1,
      weightTons: weight,
      specifications: {
        'heatDuty': heatDuty / 1000000, // MMBTU/hr
        'area': area,
        'shellDia': diameter,
        'tubeLength': length,
        'U-value': ratios.heatTransferCoefficient,
        'material': 'CS shell / CS tubes',
      },
      sizingMethod:
          'Shell & tube design. U-value: ${ratios.heatTransferCoefficient} BTU/hr-ft²-°F, Approach: ${ratios.temperatureApproach}°F',
      calculations: {
        'heatDutyBTUhr': heatDuty,
        'areaFt2': area,
        'lmtd': lmtd,
        'massRateLbHr': massRateLbHr,
      },
    );
  }

  /// Calculate Free Water Knockout (FWKO)
  Equipment _calculateFreeWaterKnockout(ProcessInput input) {
    final designLiquid = input.liquidBarrelsPerDay * input.designMargin;
    final retentionTime = 5.0; // minutes for FWKO

    final volumeBbl = (designLiquid * retentionTime) / 1440;
    final volumeCuFt = volumeBbl * 5.615;

    final diameter = _roundToStandardSize(sqrt(volumeCuFt / (pi * 3)));
    final length = 3 * diameter;

    final weight = volumeCuFt * ratios.vesselWeightFactor * 0.8 / 2000;

    return Equipment(
      id: 'FWKO-001',
      name: 'Free Water Knockout',
      type: EquipmentType.freeWaterKnockout,
      category: EquipmentCategory.oilTreatment,
      lengthFt: length,
      diameterFt: diameter,
      quantity: 1,
      weightTons: weight,
      specifications: {
        'capacity': designLiquid,
        'retentionTime': retentionTime,
        'material': 'Carbon Steel',
      },
      sizingMethod: '5 minute retention time for gravity separation',
      calculations: {
        'volumeBbl': volumeBbl,
        'retentionTimeMin': retentionTime,
      },
    );
  }

  /// Calculate Electrostatic Treater
  Equipment _calculateElectrostaticTreater(ProcessInput input) {
    final designOil = input.oilBarrelsPerDay * input.designMargin;

    final volumeBbl =
        (designOil * ratios.electrostaticResidenceTime) / 24;
    final volumeCuFt = volumeBbl * 5.615;

    final diameter = _roundToStandardSize(sqrt(volumeCuFt / (pi * 2)));
    final length = 2 * diameter;

    // Additional weight for electrodes and transformer
    final vesselWeight = volumeCuFt * ratios.vesselWeightFactor / 2000;
    final electricalWeight = 1.5; // tons for electrical equipment
    final totalWeight = vesselWeight + electricalWeight;

    return Equipment(
      id: 'ET-001',
      name: 'Electrostatic Treater',
      type: EquipmentType.electrostatic,
      category: EquipmentCategory.oilTreatment,
      lengthFt: length,
      diameterFt: diameter,
      quantity: 1,
      weightTons: totalWeight,
      specifications: {
        'capacity': designOil,
        'retentionTime': ratios.electrostaticResidenceTime,
        'voltage': '16-20 kV',
        'material': 'Carbon Steel with electrodes',
      },
      sizingMethod:
          'Electrostatic coalescence with ${ratios.electrostaticResidenceTime} hr retention',
      calculations: {
        'volumeBbl': volumeBbl,
        'vesselWeightTons': vesselWeight,
        'electricalWeightTons': electricalWeight,
      },
    );
  }

  /// Calculate Desander
  Equipment _calculateDesander(ProcessInput input) {
    final designLiquid = input.liquidBarrelsPerDay * input.designMargin;
    final flowGPM = designLiquid * 0.0292; // Convert BPD to GPM

    // Number of hydrocyclone units needed
    final unitsNeeded = (flowGPM / ratios.desanderCapacityGPM).ceil();

    final diameter = 4.0; // 48" typical desander vessel
    final length = 12.0; // 12' typical
    final weight = 3.5; // tons per unit

    return Equipment(
      id: 'DS-001',
      name: 'Desander Unit',
      type: EquipmentType.desander,
      category: EquipmentCategory.solidsRemoval,
      lengthFt: length,
      diameterFt: diameter,
      quantity: unitsNeeded,
      weightTons: weight,
      specifications: {
        'capacity': flowGPM,
        'cones': unitsNeeded * 4,
        'efficiency': '90% removal of 40+ micron solids',
        'material': 'Carbon Steel with polyurethane cones',
      },
      sizingMethod:
          'Hydrocyclone desander: ${ratios.desanderCapacityGPM} GPM per cone',
      calculations: {
        'flowGPM': flowGPM,
        'conesNeeded': unitsNeeded * 4,
      },
    );
  }

  /// Calculate Hydrocyclone
  Equipment _calculateHydrocyclone(ProcessInput input) {
    final designLiquid = input.liquidBarrelsPerDay * input.designMargin;
    final flowGPM = designLiquid * 0.0292;

    final diameter = 2.0;
    final length = 8.0;
    final weight = 1.5;

    return Equipment(
      id: 'HC-001',
      name: 'Hydrocyclone Package',
      type: EquipmentType.hydrocyclone,
      category: EquipmentCategory.solidsRemoval,
      lengthFt: length,
      diameterFt: diameter,
      quantity: 1,
      weightTons: weight,
      specifications: {
        'capacity': flowGPM,
        'pressureDrop': ratios.hydrocyclonePressureDrop,
        'efficiency': '85% removal of 10+ micron solids',
      },
      sizingMethod:
          'Hydrocyclone for fine solids removal, ${ratios.hydrocyclonePressureDrop} psi ΔP',
      calculations: {
        'flowGPM': flowGPM,
      },
    );
  }

  /// Calculate Flotation Unit (IGF - Induced Gas Flotation)
  Equipment _calculateFlotationUnit(ProcessInput input) {
    final designWater = input.waterBarrelsPerDay * input.designMargin;
    final flowGPM = designWater * 0.0292;

    // Cell area based on hydraulic loading rate
    final areaSqFt = flowGPM / ratios.flotationLoadingRate;
    final diameter = _roundToStandardSize(sqrt(areaSqFt * 4 / pi));

    final length = diameter * 1.5; // Typical aspect ratio
    final volume = pi * pow(diameter / 2, 2) * length;
    final weight = volume * ratios.vesselWeightFactor * 0.7 / 2000;

    return Equipment(
      id: 'FL-001',
      name: 'Induced Gas Flotation Unit',
      type: EquipmentType.flotationUnit,
      category: EquipmentCategory.waterTreatment,
      lengthFt: length,
      diameterFt: diameter,
      quantity: 1,
      weightTons: weight,
      specifications: {
        'capacity': flowGPM,
        'loadingRate': ratios.flotationLoadingRate,
        'area': areaSqFt,
        'efficiency': '95% oil removal to <30 ppm',
      },
      sizingMethod:
          'IGF design: ${ratios.flotationLoadingRate} GPM/ft² hydraulic loading',
      calculations: {
        'flowGPM': flowGPM,
        'areaSqFt': areaSqFt,
      },
    );
  }

  /// Calculate Water Treater
  Equipment _calculateWaterTreater(ProcessInput input) {
    final designWater = input.waterBarrelsPerDay * input.designMargin;

    final volumeBbl =
        (designWater * ratios.waterTreatmentRetentionTime) / 1440;
    final volumeCuFt = volumeBbl * 5.615;

    final diameter = _roundToStandardSize(sqrt(volumeCuFt / (pi * 2)));
    final length = 2 * diameter;
    final weight = volumeCuFt * ratios.vesselWeightFactor * 0.6 / 2000;

    return Equipment(
      id: 'WT-001',
      name: 'Water Treatment Vessel',
      type: EquipmentType.waterTreater,
      category: EquipmentCategory.waterTreatment,
      lengthFt: length,
      diameterFt: diameter,
      quantity: 1,
      weightTons: weight,
      specifications: {
        'capacity': designWater,
        'retentionTime': ratios.waterTreatmentRetentionTime,
        'internals': 'Coalescing media',
      },
      sizingMethod:
          '${ratios.waterTreatmentRetentionTime} min retention with media packing',
      calculations: {
        'volumeBbl': volumeBbl,
      },
    );
  }

  /// Calculate Gas Scrubber
  Equipment _calculateGasScrubber(ProcessInput input) {
    final designGas = input.gasProductionSCFD * input.designMargin;

    // Gas velocity typically 3-5 ft/sec
    final gasVelocity = 4.0; // ft/sec
    final requiredArea = designGas / (gasVelocity * 86400);
    final diameter = _roundToStandardSize(sqrt(requiredArea * 4 / pi));

    // Retention time for liquid knockout
    final length = max(8.0, diameter * 2);

    final volume = pi * pow(diameter / 2, 2) * length;
    final weight = volume * ratios.vesselWeightFactor * 0.5 / 2000;

    return Equipment(
      id: 'GS-001',
      name: 'Gas Scrubber',
      type: EquipmentType.gasScrubber,
      category: EquipmentCategory.gasTreatment,
      lengthFt: length,
      diameterFt: diameter,
      quantity: 1,
      weightTons: weight,
      specifications: {
        'capacity': designGas / 1000, // MSCFD
        'retentionTime': ratios.gasScrubberRetentionTime,
        'gasVelocity': gasVelocity,
        'internals': 'Vane pack mist eliminator',
      },
      sizingMethod:
          '${ratios.gasScrubberRetentionTime} sec gas retention, ${gasVelocity} ft/sec velocity',
      calculations: {
        'gasFlowSCFD': designGas,
        'areaSqFt': requiredArea,
      },
    );
  }

  /// Calculate Glycol Dehydrator
  Equipment _calculateGlycolDehydrator(ProcessInput input) {
    final designGas = input.gasProductionMMSCFD * input.designMargin;

    // Typical water removal: 7 lb H2O per MMSCF
    final waterRemovalLbDay = designGas * 7;

    // Glycol circulation rate
    final glycolGPM =
        (waterRemovalLbDay * ratios.glycolCirculationRate) / (24 * 60);

    final diameter = 5.0; // 60" typical contactor
    final length = 16.0; // 16' typical height
    final weight = 12.0; // Includes reboiler and pumps

    return Equipment(
      id: 'GD-001',
      name: 'Glycol Dehydration Unit',
      type: EquipmentType.glycolDehydrator,
      category: EquipmentCategory.gasTreatment,
      lengthFt: length,
      diameterFt: diameter,
      quantity: 1,
      weightTons: weight,
      specifications: {
        'gasCapacity': designGas,
        'glycolRate': glycolCirculationRate,
        'waterRemoval': waterRemovalLbDay / 24, // lb/hr
        'glycolType': 'TEG (Triethylene Glycol)',
      },
      sizingMethod:
          'TEG system: ${ratios.glycolCirculationRate} gal TEG per lb H2O removed',
      calculations: {
        'waterRemovalLbHr': waterRemovalLbDay / 24,
        'glycolGPM': glycolGPM,
      },
    );
  }

  /// Calculate Amine Treater (for H2S removal)
  Equipment _calculateAmineTreater(ProcessInput input) {
    final designGas = input.gasProductionMMSCFD * input.designMargin;

    final diameter = 6.0;
    final length = 20.0;
    final weight = 18.0;

    return Equipment(
      id: 'AM-001',
      name: 'Amine Treating Unit',
      type: EquipmentType.gasScrubber, // Using scrubber type as proxy
      category: EquipmentCategory.gasTreatment,
      lengthFt: length,
      diameterFt: diameter,
      quantity: 1,
      weightTons: weight,
      specifications: {
        'gasCapacity': designGas,
        'amineType': 'DEA or MDEA',
        'h2sRemoval': '>99%',
      },
      sizingMethod: 'Amine contactor for H2S removal to pipeline spec',
      calculations: {
        'gasFlowMMSCFD': designGas,
      },
    );
  }

  /// Calculate Sulfur Recovery Unit
  Equipment _calculateSulfurRecovery(ProcessInput input) {
    final diameter = 8.0;
    final length = 25.0;
    final weight = 35.0;

    return Equipment(
      id: 'SRU-001',
      name: 'Sulfur Recovery Unit',
      type: EquipmentType.gasScrubber, // Using as proxy
      category: EquipmentCategory.gasTreatment,
      lengthFt: length,
      diameterFt: diameter,
      quantity: 1,
      weightTons: weight,
      specifications: {
        'processType': 'Claus Process',
        'recovery': '>98%',
      },
      sizingMethod: 'Claus process for sulfur recovery from acid gas',
      calculations: {},
    );
  }

  /// Calculate Dewaxing Unit
  Equipment _calculateDewaxingUnit(ProcessInput input) {
    final designOil = input.oilBarrelsPerDay * input.designMargin;

    final diameter = 6.0;
    final length = 15.0;
    final weight = 8.5;

    return Equipment(
      id: 'DW-001',
      name: 'Dewaxing Unit',
      type: EquipmentType.dewaxingUnit,
      category: EquipmentCategory.oilTreatment,
      lengthFt: length,
      diameterFt: diameter,
      quantity: 1,
      weightTons: weight,
      specifications: {
        'capacity': designOil,
        'method': 'Solvent dewaxing',
      },
      sizingMethod: 'Solvent dewaxing for paraffin removal',
      calculations: {
        'oilCapacityBPD': designOil,
      },
    );
  }

  /// Calculate Hot Oil System
  Equipment _calculateHotOilSystem(ProcessInput input) {
    final heatDuty = input.liquidBarrelsPerDay * 5000 / 24; // BTU/hr

    final diameter = 4.0;
    final length = 12.0;
    final weight = 6.5;

    return Equipment(
      id: 'HO-001',
      name: 'Hot Oil System',
      type: EquipmentType.hotOilSystem,
      category: EquipmentCategory.heating,
      lengthFt: length,
      diameterFt: diameter,
      quantity: 1,
      weightTons: weight,
      specifications: {
        'heatDuty': heatDuty / 1000000,
        'circulation': 'Thermal fluid',
      },
      sizingMethod: 'Hot oil circulation for wax prevention',
      calculations: {
        'heatDutyMMBTUhr': heatDuty / 1000000,
      },
    );
  }

  /// Calculate Storage Vessels
  Equipment _calculateStorageVessels(ProcessInput input) {
    // 2 days storage capacity
    final storageBbl = input.liquidBarrelsPerDay * 2;
    final volumeCuFt = storageBbl * 5.615;

    final diameter = _roundToStandardSize(sqrt(volumeCuFt / (pi * 1.5)));
    final length = 1.5 * diameter;

    final weight = volumeCuFt * 150 / 2000; // Lighter atmospheric tanks

    return Equipment(
      id: 'TK-001',
      name: 'Production Storage Tanks',
      type: EquipmentType.storageVessel,
      category: EquipmentCategory.auxiliaries,
      lengthFt: length,
      diameterFt: diameter,
      quantity: 2,
      weightTons: weight,
      specifications: {
        'capacity': storageBbl / 2,
        'type': 'Atmospheric vertical',
        'days': 2,
      },
      sizingMethod: '2 days storage capacity, atmospheric tanks',
      calculations: {
        'totalStorageBbl': storageBbl,
      },
    );
  }

  /// Calculate Pumps
  Equipment _calculatePumps(ProcessInput input) {
    final designLiquid = input.liquidBarrelsPerDay * input.designMargin;
    final flowGPM = designLiquid * 0.0292;

    // Hydraulic HP = (GPM × Head × SG) / 3960
    final head = 150.0; // feet typical
    final hydraulicHP = (flowGPM * head * input.oilSpecificGravity) / 3960;
    final brakeHP = hydraulicHP / 0.75; // 75% efficiency

    final weight = brakeHP * ratios.pumpWeightFactor / 2000;

    return Equipment(
      id: 'P-001',
      name: 'Transfer Pumps',
      type: EquipmentType.pumps,
      category: EquipmentCategory.auxiliaries,
      lengthFt: 4.0,
      diameterFt: 1.5,
      quantity: 3, // 2 duty + 1 standby
      weightTons: weight,
      specifications: {
        'flow': flowGPM,
        'head': head,
        'power': brakeHP,
        'type': 'Centrifugal',
      },
      sizingMethod: 'Centrifugal pumps: 2 operating + 1 standby',
      calculations: {
        'flowGPM': flowGPM,
        'hydraulicHP': hydraulicHP,
        'brakeHP': brakeHP,
      },
    );
  }

  /// Calculate Metering Skid
  Equipment _calculateMeteringSkid(ProcessInput input) {
    return Equipment(
      id: 'MS-001',
      name: 'Metering & LACT Unit',
      type: EquipmentType.meteringSkid,
      category: EquipmentCategory.auxiliaries,
      lengthFt: 20.0,
      diameterFt: 8.0, // Width
      quantity: 1,
      weightTons: 5.0,
      specifications: {
        'oilMeter': 'Coriolis or turbine',
        'waterMeter': 'Magnetic',
        'gasMeter': 'Orifice or ultrasonic',
        'includes': 'PLC, flow computers, sampling system',
      },
      sizingMethod: 'Standard LACT unit with fiscal metering',
      calculations: {},
    );
  }

  /// Round diameter to standard vessel sizes
  double _roundToStandardSize(double diameter) {
    final standardSizes = [
      1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 4.5, 5.0, 6.0, 7.0, 8.0, 10.0, 12.0
    ];

    for (var size in standardSizes) {
      if (diameter <= size) return size;
    }
    return (diameter / 2).ceil() * 2.0; // Round to next even number
  }

  /// Get total tonnage summary
  Map<String, double> getTonnageSummary(List<Equipment> equipment) {
    final Map<String, double> summary = {};

    for (var category in EquipmentCategory.values) {
      final categoryEquipment =
          equipment.where((e) => e.category == category).toList();
      final totalTonnage = categoryEquipment.fold<double>(
          0, (sum, e) => sum + e.totalWeightTons);
      summary[categoryEquipment.isNotEmpty
          ? categoryEquipment.first.categoryName
          : category.toString()] = totalTonnage;
    }

    // Add piping and structural
    final equipmentWeight =
        equipment.fold<double>(0, (sum, e) => sum + e.totalWeightTons);
    summary['Piping & Structural'] =
        equipmentWeight * ratios.pipingStructuralFactor;

    summary['Total'] = equipmentWeight * (1 + ratios.pipingStructuralFactor);

    return summary;
  }
}
