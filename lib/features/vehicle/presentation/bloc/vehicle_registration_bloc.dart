import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/validators.dart';
import '../../../kyc/domain/repositories/kyc_repository.dart';
import '../../../registration/domain/entities/registration_enums.dart';
import '../../../registration/domain/entities/vehicle_info.dart';
import '../../domain/repositories/vehicle_repository.dart';

class VehicleRegistrationBloc extends Cubit<VehicleInfo> {
  VehicleRegistrationBloc({
    required VehicleInfo initial,
    required VehicleRepository vehicleRepository,
    required KycRepository kycRepository,
  })  : _vehicleRepository = vehicleRepository,
        _kycRepository = kycRepository,
        super(initial);

  final VehicleRepository _vehicleRepository;
  final KycRepository _kycRepository;

  VehicleRepository get repository => _vehicleRepository;

  void update(VehicleInfo info) => emit(info);

  void selectCategory(VehicleCategory category) {
    emit(
      state.copyWith(
        category: category,
        manufacturer: '',
        model: '',
        passengerCapacity: category.defaultCapacity,
        photos: const [],
      ),
    );
  }

  String? validate() {
    if (state.category == null) return 'Select a vehicle category';
    return Validators.requiredField(state.manufacturer, field: 'Manufacturer') ??
        Validators.requiredField(state.model, field: 'Model') ??
        Validators.vehicleRegistration(state.registrationNumber) ??
        (state.manufacturingYear == null ? 'Select manufacturing year' : null) ??
        Validators.requiredField(state.colour, field: 'Colour') ??
        (state.fuelType == null ? 'Select fuel type' : null) ??
        ((state.passengerCapacity ?? 0) <= 0
            ? 'Enter passenger capacity'
            : null) ??
        (!state.photos.any((p) => p.hasFile)
            ? 'Add at least one vehicle photo'
            : null);
  }

  Future<void> addPhoto({
    required String fileName,
    String? localPath,
    bool useDemoSample = false,
  }) async {
    final result = await _kycRepository.simulateUpload(
      type: DocumentType.vehiclePhoto,
      fileName: fileName,
      localPath: localPath,
      useDemoSample: useDemoSample,
    );
    result.fold((_) {}, (attachment) {
      emit(state.copyWith(photos: [...state.photos, attachment]));
    });
  }

  void removePhotoAt(int index) {
    final next = [...state.photos]..removeAt(index);
    emit(state.copyWith(photos: next));
  }
}
