import '../../../../core/usecases/usecase.dart';
import '../../../registration/domain/entities/registration_enums.dart';
import '../../../registration/domain/entities/vehicle_documents.dart';

abstract class VehicleRepository {
  List<VehicleCategory> getSupportedCategories();

  List<String> manufacturersFor(VehicleCategory category);

  List<String> modelsFor({
    required VehicleCategory category,
    required String manufacturer,
  });

  VehicleDocuments requiredDocumentsFor(VehicleCategory category);

  ResultFuture<bool> validateRegistrationNumber(String number);
}
