import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../registration/domain/entities/registration_enums.dart';
import '../../../registration/domain/entities/vehicle_documents.dart';
import '../../domain/repositories/vehicle_repository.dart';

class VehicleRepositoryImpl implements VehicleRepository {
  static const _catalog = <VehicleCategory, Map<String, List<String>>>{
    VehicleCategory.bike: {
      'Honda': ['Activa 6G', 'Shine', 'Unicorn'],
      'TVS': ['Jupiter', 'Ntorq', 'Apache'],
      'Bajaj': ['Pulsar 150', 'CT 100'],
      'Hero': ['Splendor Plus', 'HF Deluxe'],
    },
    VehicleCategory.auto: {
      'Bajaj': ['RE Compact', 'Maxima Z'],
      'Piaggio': ['Ape City', 'Ape Xtra'],
      'Mahindra': ['Treo', 'Alfa'],
    },
    VehicleCategory.miniCab: {
      'Maruti Suzuki': ['WagonR', 'Alto K10', 'Celerio'],
      'Tata': ['Tiago', 'Punch'],
      'Hyundai': ['Grand i10 Nios', 'Santro'],
    },
    VehicleCategory.sedan: {
      'Maruti Suzuki': ['Dzire', 'Ciaz'],
      'Honda': ['Amaze', 'City'],
      'Hyundai': ['Aura', 'Verna'],
      'Toyota': ['Etios', 'Yaris'],
    },
    VehicleCategory.suv: {
      'Mahindra': ['XUV300', 'Bolero'],
      'Tata': ['Nexon', 'Safari'],
      'Hyundai': ['Creta', 'Venue'],
      'Kia': ['Seltos', 'Carens'],
    },
  };

  @override
  List<VehicleCategory> getSupportedCategories() => VehicleCategory.values;

  @override
  List<String> manufacturersFor(VehicleCategory category) =>
      _catalog[category]?.keys.toList() ?? const [];

  @override
  List<String> modelsFor({
    required VehicleCategory category,
    required String manufacturer,
  }) =>
      _catalog[category]?[manufacturer] ?? const [];

  @override
  VehicleDocuments requiredDocumentsFor(VehicleCategory category) =>
      VehicleDocuments.forCategory(category);

  @override
  ResultFuture<bool> validateRegistrationNumber(String number) async {
    final cleaned = number.trim().toUpperCase();
    if (cleaned.length < 6) {
      return const Error(ValidationFailure('Invalid registration number'));
    }
    return const Success(true);
  }
}
