import 'dart:math';

/// Equipment Type Enum
enum EquipmentType {
  threePhaseSeparator,
  twoPhaseSeparator,
  testSeparator,
  heatExchanger,
  heaterTreater,
  freeWaterKnockout,
  desander,
  desilter,
  hydrocyclone,
  oilTreater,
  electrostatic,
  gunBarrel,
  waterTreater,
  flotationUnit,
  nutshellFilter,
  gasCompressor,
  gasScrubber,
  glycolDehydrator,
  molecularSieve,
  dewaxingUnit,
  hotOilSystem,
  pumps,
  meteringSkid,
  storageVessel,
  flareSeparator,
}

/// Equipment Category
enum EquipmentCategory {
  separation,
  heating,
  waterTreatment,
  oilTreatment,
  gasTreatment,
  solidsRemoval,
  auxiliaries,
}

/// Equipment Model
class Equipment {
  final String id;
  final String name;
  final EquipmentType type;
  final EquipmentCategory category;
  final double lengthFt;
  final double diameterFt;
  final int quantity;
  final double weightTons;
  final Map<String, dynamic> specifications;
  final String sizingMethod;
  final Map<String, double> calculations;

  Equipment({
    required this.id,
    required this.name,
    required this.type,
    required this.category,
    required this.lengthFt,
    required this.diameterFt,
    this.quantity = 1,
    required this.weightTons,
    required this.specifications,
    required this.sizingMethod,
    required this.calculations,
  });

  double get totalWeightTons => weightTons * quantity;
  double get volumeCuFt => pi * pow(diameterFt / 2, 2) * lengthFt;
  double get volumeBarrels => volumeCuFt / 5.615; // 1 bbl = 5.615 cu ft

  String get categoryName {
    switch (category) {
      case EquipmentCategory.separation:
        return 'Separation';
      case EquipmentCategory.heating:
        return 'Heating & Treating';
      case EquipmentCategory.waterTreatment:
        return 'Water Treatment';
      case EquipmentCategory.oilTreatment:
        return 'Oil Treatment';
      case EquipmentCategory.gasTreatment:
        return 'Gas Treatment';
      case EquipmentCategory.solidsRemoval:
        return 'Solids Removal';
      case EquipmentCategory.auxiliaries:
        return 'Auxiliaries';
    }
  }

  String get typeName {
    switch (type) {
      case EquipmentType.threePhaseSeparator:
        return '3-Phase Separator';
      case EquipmentType.twoPhaseSeparator:
        return '2-Phase Separator';
      case EquipmentType.testSeparator:
        return 'Test Separator';
      case EquipmentType.heatExchanger:
        return 'Heat Exchanger';
      case EquipmentType.heaterTreater:
        return 'Heater Treater';
      case EquipmentType.freeWaterKnockout:
        return 'Free Water Knockout';
      case EquipmentType.desander:
        return 'Desander';
      case EquipmentType.desilter:
        return 'Desilter';
      case EquipmentType.hydrocyclone:
        return 'Hydrocyclone';
      case EquipmentType.oilTreater:
        return 'Oil Treater';
      case EquipmentType.electrostatic:
        return 'Electrostatic Treater';
      case EquipmentType.gunBarrel:
        return 'Gun Barrel';
      case EquipmentType.waterTreater:
        return 'Water Treater';
      case EquipmentType.flotationUnit:
        return 'Flotation Unit';
      case EquipmentType.nutshellFilter:
        return 'Nutshell Filter';
      case EquipmentType.gasCompressor:
        return 'Gas Compressor';
      case EquipmentType.gasScrubber:
        return 'Gas Scrubber';
      case EquipmentType.glycolDehydrator:
        return 'Glycol Dehydrator';
      case EquipmentType.molecularSieve:
        return 'Molecular Sieve';
      case EquipmentType.dewaxingUnit:
        return 'Dewaxing Unit';
      case EquipmentType.hotOilSystem:
        return 'Hot Oil System';
      case EquipmentType.pumps:
        return 'Pumps';
      case EquipmentType.meteringSkid:
        return 'Metering Skid';
      case EquipmentType.storageVessel:
        return 'Storage Vessel';
      case EquipmentType.flareSeparator:
        return 'Flare Separator';
    }
  }
}
