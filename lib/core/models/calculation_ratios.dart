/// Calculation Ratios and Industry Standards
/// These ratios can be modified by the user to adjust equipment sizing
class CalculationRatios {
  // SEPARATOR SIZING RATIOS
  /// Retention time for oil phase in 3-phase separator (minutes)
  final double oilRetentionTime;

  /// Retention time for water phase in 3-phase separator (minutes)
  final double waterRetentionTime;

  /// Gas capacity factor (K-value) for separator sizing
  final double gasCapacityFactor;

  /// Liquid level as percentage of diameter (typically 50%)
  final double liquidLevelPercentage;

  /// Seam-to-seam length to diameter ratio (L/D ratio, typically 3-5)
  final double separatorLDRatio;

  // HEAT EXCHANGER SIZING RATIOS
  /// Heat transfer coefficient (BTU/hr-ft²-°F)
  final double heatTransferCoefficient;

  /// Temperature approach for heat exchanger (°F)
  final double temperatureApproach;

  /// Required temperature rise (°F)
  final double requiredTempRise;

  // WATER TREATMENT RATIOS
  /// Hydraulic loading rate for flotation units (gpm/ft²)
  final double flotationLoadingRate;

  /// Retention time for water treatment (minutes)
  final double waterTreatmentRetentionTime;

  /// Surface overflow rate (gpm/ft²)
  final double surfaceOverflowRate;

  // OIL TREATMENT RATIOS
  /// Heater treater residence time (hours)
  final double heaterTreaterResidenceTime;

  /// Electrostatic treater residence time (hours)
  final double electrostaticResidenceTime;

  /// Heat duty for treating (BTU/bbl)
  final double heatingDutyPerBarrel;

  // GAS TREATMENT RATIOS
  /// Glycol circulation rate (gallons TEG per lb H2O removed)
  final double glycolCirculationRate;

  /// Molecular sieve cycle time (hours)
  final double molecularSieveCycleTime;

  /// Gas scrubber retention time (seconds)
  final double gasScrubberRetentionTime;

  // SOLIDS REMOVAL RATIOS
  /// Desander/desilter capacity (gpm per unit)
  final double desanderCapacityGPM;

  /// Hydrocyclone pressure drop (psi)
  final double hydrocyclonePressureDrop;

  // WEIGHT ESTIMATION FACTORS
  /// Weight factor for carbon steel vessels (lbs/ft³)
  final double vesselWeightFactor;

  /// Weight factor for heat exchangers (lbs/MMBTU/hr)
  final double heatExchangerWeightFactor;

  /// Weight factor for compressors (lbs/HP)
  final double compressorWeightFactor;

  /// Weight factor for pumps (lbs/HP)
  final double pumpWeightFactor;

  /// Piping and structural weight factor (% of equipment weight)
  final double pipingStructuralFactor;

  // DESIGN FACTORS
  /// Safety factor for sizing
  final double safetyFactor;

  /// Turndown ratio (minimum operating rate / design rate)
  final double turndownRatio;

  CalculationRatios({
    // Separator defaults
    this.oilRetentionTime = 3.0,
    this.waterRetentionTime = 2.0,
    this.gasCapacityFactor = 0.5,
    this.liquidLevelPercentage = 0.5,
    this.separatorLDRatio = 4.0,

    // Heat exchanger defaults
    this.heatTransferCoefficient = 100.0,
    this.temperatureApproach = 10.0,
    this.requiredTempRise = 60.0,

    // Water treatment defaults
    this.flotationLoadingRate = 2.0,
    this.waterTreatmentRetentionTime = 30.0,
    this.surfaceOverflowRate = 1.5,

    // Oil treatment defaults
    this.heaterTreaterResidenceTime = 0.5,
    this.electrostaticResidenceTime = 0.5,
    this.heatingDutyPerBarrel = 15000.0,

    // Gas treatment defaults
    this.glycolCirculationRate = 3.0,
    this.molecularSieveCycleTime = 8.0,
    this.gasScrubberRetentionTime = 10.0,

    // Solids removal defaults
    this.desanderCapacityGPM = 500.0,
    this.hydrocyclonePressureDrop = 35.0,

    // Weight estimation defaults
    this.vesselWeightFactor = 300.0,
    this.heatExchangerWeightFactor = 15.0,
    this.compressorWeightFactor = 50.0,
    this.pumpWeightFactor = 25.0,
    this.pipingStructuralFactor = 0.30,

    // Design factors
    this.safetyFactor = 1.25,
    this.turndownRatio = 0.5,
  });

  CalculationRatios copyWith({
    double? oilRetentionTime,
    double? waterRetentionTime,
    double? gasCapacityFactor,
    double? liquidLevelPercentage,
    double? separatorLDRatio,
    double? heatTransferCoefficient,
    double? temperatureApproach,
    double? requiredTempRise,
    double? flotationLoadingRate,
    double? waterTreatmentRetentionTime,
    double? surfaceOverflowRate,
    double? heaterTreaterResidenceTime,
    double? electrostaticResidenceTime,
    double? heatingDutyPerBarrel,
    double? glycolCirculationRate,
    double? molecularSieveCycleTime,
    double? gasScrubberRetentionTime,
    double? desanderCapacityGPM,
    double? hydrocyclonePressureDrop,
    double? vesselWeightFactor,
    double? heatExchangerWeightFactor,
    double? compressorWeightFactor,
    double? pumpWeightFactor,
    double? pipingStructuralFactor,
    double? safetyFactor,
    double? turndownRatio,
  }) {
    return CalculationRatios(
      oilRetentionTime: oilRetentionTime ?? this.oilRetentionTime,
      waterRetentionTime: waterRetentionTime ?? this.waterRetentionTime,
      gasCapacityFactor: gasCapacityFactor ?? this.gasCapacityFactor,
      liquidLevelPercentage:
          liquidLevelPercentage ?? this.liquidLevelPercentage,
      separatorLDRatio: separatorLDRatio ?? this.separatorLDRatio,
      heatTransferCoefficient:
          heatTransferCoefficient ?? this.heatTransferCoefficient,
      temperatureApproach: temperatureApproach ?? this.temperatureApproach,
      requiredTempRise: requiredTempRise ?? this.requiredTempRise,
      flotationLoadingRate: flotationLoadingRate ?? this.flotationLoadingRate,
      waterTreatmentRetentionTime:
          waterTreatmentRetentionTime ?? this.waterTreatmentRetentionTime,
      surfaceOverflowRate: surfaceOverflowRate ?? this.surfaceOverflowRate,
      heaterTreaterResidenceTime:
          heaterTreaterResidenceTime ?? this.heaterTreaterResidenceTime,
      electrostaticResidenceTime:
          electrostaticResidenceTime ?? this.electrostaticResidenceTime,
      heatingDutyPerBarrel: heatingDutyPerBarrel ?? this.heatingDutyPerBarrel,
      glycolCirculationRate:
          glycolCirculationRate ?? this.glycolCirculationRate,
      molecularSieveCycleTime:
          molecularSieveCycleTime ?? this.molecularSieveCycleTime,
      gasScrubberRetentionTime:
          gasScrubberRetentionTime ?? this.gasScrubberRetentionTime,
      desanderCapacityGPM: desanderCapacityGPM ?? this.desanderCapacityGPM,
      hydrocyclonePressureDrop:
          hydrocyclonePressureDrop ?? this.hydrocyclonePressureDrop,
      vesselWeightFactor: vesselWeightFactor ?? this.vesselWeightFactor,
      heatExchangerWeightFactor:
          heatExchangerWeightFactor ?? this.heatExchangerWeightFactor,
      compressorWeightFactor:
          compressorWeightFactor ?? this.compressorWeightFactor,
      pumpWeightFactor: pumpWeightFactor ?? this.pumpWeightFactor,
      pipingStructuralFactor:
          pipingStructuralFactor ?? this.pipingStructuralFactor,
      safetyFactor: safetyFactor ?? this.safetyFactor,
      turndownRatio: turndownRatio ?? this.turndownRatio,
    );
  }

  Map<String, String> getRatioDescriptions() {
    return {
      'oilRetentionTime': 'Oil retention time in separator (minutes)',
      'waterRetentionTime': 'Water retention time in separator (minutes)',
      'gasCapacityFactor': 'Gas capacity K-value for separator sizing',
      'liquidLevelPercentage': 'Liquid level as % of diameter',
      'separatorLDRatio': 'Separator length to diameter ratio',
      'heatTransferCoefficient': 'Heat transfer coefficient (BTU/hr-ft²-°F)',
      'temperatureApproach': 'Temperature approach for HX (°F)',
      'requiredTempRise': 'Required temperature rise (°F)',
      'flotationLoadingRate': 'Flotation unit loading rate (gpm/ft²)',
      'waterTreatmentRetentionTime': 'Water treatment retention (minutes)',
      'surfaceOverflowRate': 'Surface overflow rate (gpm/ft²)',
      'heaterTreaterResidenceTime': 'Heater treater residence time (hours)',
      'electrostaticResidenceTime': 'Electrostatic treater time (hours)',
      'heatingDutyPerBarrel': 'Heat duty per barrel (BTU/bbl)',
      'glycolCirculationRate': 'Glycol circulation (gal TEG/lb H2O)',
      'molecularSieveCycleTime': 'Molecular sieve cycle time (hours)',
      'gasScrubberRetentionTime': 'Gas scrubber retention (seconds)',
      'desanderCapacityGPM': 'Desander capacity (gpm per unit)',
      'hydrocyclonePressureDrop': 'Hydrocyclone pressure drop (psi)',
      'vesselWeightFactor': 'Vessel weight factor (lbs/ft³)',
      'heatExchangerWeightFactor': 'HX weight factor (lbs/MMBTU/hr)',
      'compressorWeightFactor': 'Compressor weight factor (lbs/HP)',
      'pumpWeightFactor': 'Pump weight factor (lbs/HP)',
      'pipingStructuralFactor': 'Piping & structural (% of equipment)',
      'safetyFactor': 'Safety/design margin factor',
      'turndownRatio': 'Turndown ratio (min/design)',
    };
  }
}
