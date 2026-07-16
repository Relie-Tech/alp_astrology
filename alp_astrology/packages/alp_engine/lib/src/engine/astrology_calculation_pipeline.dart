import 'package:alp_domain/alp_domain.dart';

import '../contracts/contracts.dart';
import '../models/models.dart';
import '../services/pipeline_logger.dart';
import '../validators/validators.dart';

/// Orchestrates the end-to-end astrology calculation sequence.
class AstrologyCalculationPipeline {
  /// Creates [AstrologyCalculationPipeline].
  const AstrologyCalculationPipeline({
    required this.inputValidator,
    required this.licenseValidator,
    required this.lagnamCalculator,
    required this.planetCalculator,
    required this.nakshatraCalculator,
    required this.navamsaCalculator,
    required this.dashaCalculator,
    this.logger,
  });

  /// Input validator for client profile and request data.
  final CalculationInputValidator inputValidator;

  /// License validator for entitlement checks.
  final LicenseValidator licenseValidator;

  /// Lagnam calculator contract.
  final LagnamCalculator lagnamCalculator;

  /// Planet calculator contract.
  final PlanetCalculator planetCalculator;

  /// Nakshatra calculator contract.
  final NakshatraCalculator nakshatraCalculator;

  /// Navamsa calculator contract.
  final NavamsaCalculator navamsaCalculator;

  /// Dasha calculator contract.
  final DashaCalculator dashaCalculator;

  /// Optional pipeline logger.
  final PipelineLogger? logger;

  /// Executes the full pipeline in the defined sequence.
  Future<CalculationOutput> execute(CalculationRequest request) async {
    logger?.info('Pipeline started');
    inputValidator.validate(request.clientProfile);
    licenseValidator.validateLicense(request.clientProfile.licenseInfo);

    final birthDetails = request.clientProfile.birthDetails;

    final lagnamResult = await lagnamCalculator.calculateLagnam(birthDetails);
    final planetPositions = await planetCalculator.calculatePlanets(birthDetails);
    final nakshatraResult =
        await nakshatraCalculator.calculateNakshatra(birthDetails);
    final navamsaResult = await navamsaCalculator.calculateNavamsa(birthDetails);
    final dashaResults = await dashaCalculator.calculateDasha(birthDetails);

    logger?.info('Pipeline completed');
    return CalculationOutput(
      clientId: request.clientProfile.id,
      lagnamResult: lagnamResult,
      planetPositions: planetPositions,
      nakshatraResult: nakshatraResult,
      navamsaResult: navamsaResult,
      dashaResults: dashaResults,
      generatedAt: DateTime.now(),
    );
  }
}
