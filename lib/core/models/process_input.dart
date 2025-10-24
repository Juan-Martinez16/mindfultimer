/// Process Input Parameters
/// This model contains all the input parameters for oil & gas equipment sizing
class ProcessInput {
  // Primary inputs
  final double liquidBarrelsPerDay; // bbl/day
  final double bswPercent; // Basic Sediment & Water %
  final double gasProductionMMSCFD; // Million Standard Cubic Feet per Day
  final double apiGravity; // API gravity of oil

  // Optional contaminants and conditions
  final bool highH2S; // High H2S content
  final bool hasSand; // Sand presence
  final bool hasWax; // Wax presence
  final bool hasParaffin; // Paraffin presence

  // Operating conditions
  final double operatingPressurePsi; // Operating pressure (psi)
  final double operatingTempF; // Operating temperature (°F)
  final double designMargin; // Design margin factor (typically 1.25 or 25%)

  ProcessInput({
    required this.liquidBarrelsPerDay,
    required this.bswPercent,
    required this.gasProductionMMSCFD,
    required this.apiGravity,
    this.highH2S = false,
    this.hasSand = false,
    this.hasWax = false,
    this.hasParaffin = false,
    this.operatingPressurePsi = 100.0,
    this.operatingTempF = 80.0,
    this.designMargin = 1.25,
  });

  // Calculated properties
  double get oilBarrelsPerDay => liquidBarrelsPerDay * (1 - bswPercent / 100);
  double get waterBarrelsPerDay => liquidBarrelsPerDay * (bswPercent / 100);
  double get oilSpecificGravity => 141.5 / (131.5 + apiGravity);
  double get gasProductionSCFD => gasProductionMMSCFD * 1000000;

  ProcessInput copyWith({
    double? liquidBarrelsPerDay,
    double? bswPercent,
    double? gasProductionMMSCFD,
    double? apiGravity,
    bool? highH2S,
    bool? hasSand,
    bool? hasWax,
    bool? hasParaffin,
    double? operatingPressurePsi,
    double? operatingTempF,
    double? designMargin,
  }) {
    return ProcessInput(
      liquidBarrelsPerDay: liquidBarrelsPerDay ?? this.liquidBarrelsPerDay,
      bswPercent: bswPercent ?? this.bswPercent,
      gasProductionMMSCFD: gasProductionMMSCFD ?? this.gasProductionMMSCFD,
      apiGravity: apiGravity ?? this.apiGravity,
      highH2S: highH2S ?? this.highH2S,
      hasSand: hasSand ?? this.hasSand,
      hasWax: hasWax ?? this.hasWax,
      hasParaffin: hasParaffin ?? this.hasParaffin,
      operatingPressurePsi: operatingPressurePsi ?? this.operatingPressurePsi,
      operatingTempF: operatingTempF ?? this.operatingTempF,
      designMargin: designMargin ?? this.designMargin,
    );
  }
}
