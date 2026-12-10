import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../approval/domain/repositories/approval_repository.dart';
import '../../../auth/domain/entities/driver.dart';
import '../../../bank_details/domain/repositories/bank_details_repository.dart';
import '../../../vehicle/domain/repositories/vehicle_repository.dart';
import '../../domain/entities/bank_details.dart';
import '../../domain/entities/document_attachment.dart';
import '../../domain/entities/driving_licence_info.dart';
import '../../domain/entities/identity_documents.dart';
import '../../domain/entities/personal_info.dart';
import '../../domain/entities/registration_draft.dart';
import '../../domain/entities/registration_enums.dart';
import '../../domain/entities/vehicle_documents.dart';
import '../../domain/entities/vehicle_info.dart';
import '../../domain/repositories/registration_repository.dart';

part 'registration_event.dart';
part 'registration_state.dart';

class RegistrationBloc extends Bloc<RegistrationEvent, RegistrationState> {
  RegistrationBloc({
    required RegistrationRepository registrationRepository,
    required ApprovalRepository approvalRepository,
    required VehicleRepository vehicleRepository,
    required BankDetailsRepository bankDetailsRepository,
  })  : _registrationRepository = registrationRepository,
        _approvalRepository = approvalRepository,
        _vehicleRepository = vehicleRepository,
        _bankDetailsRepository = bankDetailsRepository,
        super(const RegistrationState()) {
    on<RegistrationStarted>(_onStarted);
    on<RegistrationStepOpened>(_onStepOpened);
    on<RegistrationPersonalInfoSaved>(_onPersonalSaved);
    on<RegistrationIdentitySaved>(_onIdentitySaved);
    on<RegistrationLicenceSaved>(_onLicenceSaved);
    on<RegistrationVehicleSaved>(_onVehicleSaved);
    on<RegistrationVehicleDocumentsSaved>(_onVehicleDocsSaved);
    on<RegistrationBankDetailsSaved>(_onBankSaved);
    on<RegistrationTermsToggled>(_onTerms);
    on<RegistrationAccuracyToggled>(_onAccuracy);
    on<RegistrationSubmitted>(_onSubmit);
    on<RegistrationDemoPrefillRequested>(_onDemoPrefill);
  }

  final RegistrationRepository _registrationRepository;
  final ApprovalRepository _approvalRepository;
  final VehicleRepository _vehicleRepository;
  final BankDetailsRepository _bankDetailsRepository;

  Future<void> _onStarted(
    RegistrationStarted event,
    Emitter<RegistrationState> emit,
  ) async {
    emit(state.copyWith(status: RegistrationStatus.loading, clearMessage: true));
    final result = await _registrationRepository.loadDraft(event.driverId);
    await result.fold(
      (failure) async => emit(
        state.copyWith(
          status: RegistrationStatus.failure,
          message: failure.message,
        ),
      ),
      (draft) async {
        final resolved = draft ??
            RegistrationDraft(
              driverId: event.driverId,
              personalInfo: PersonalInfo(mobileNumber: event.mobileNumber),
              approvalStatus: ApprovalStatus.registrationIncomplete,
            );
        final withMobile = resolved.copyWith(
          personalInfo: resolved.personalInfo.copyWith(
            mobileNumber: resolved.personalInfo.mobileNumber.isEmpty
                ? event.mobileNumber
                : resolved.personalInfo.mobileNumber,
          ),
        );
        emit(
          state.copyWith(
            status: RegistrationStatus.ready,
            draft: withMobile,
          ),
        );
      },
    );
  }

  Future<void> _onStepOpened(
    RegistrationStepOpened event,
    Emitter<RegistrationState> emit,
  ) async {
    final draft = state.draft;
    if (draft == null) return;
    await _persist(
      emit,
      draft.copyWith(currentStep: event.step),
    );
  }

  Future<void> _onPersonalSaved(
    RegistrationPersonalInfoSaved event,
    Emitter<RegistrationState> emit,
  ) async {
    final draft = state.draft;
    if (draft == null) return;
    await _persist(
      emit,
      draft.copyWith(
        personalInfo: event.info,
        currentStep: RegistrationStep.identity,
        approvalStatus: ApprovalStatus.registrationIncomplete,
      ),
    );
  }

  Future<void> _onIdentitySaved(
    RegistrationIdentitySaved event,
    Emitter<RegistrationState> emit,
  ) async {
    final draft = state.draft;
    if (draft == null) return;
    await _persist(
      emit,
      draft.copyWith(
        identity: event.identity,
        currentStep: RegistrationStep.drivingLicence,
      ),
    );
  }

  Future<void> _onLicenceSaved(
    RegistrationLicenceSaved event,
    Emitter<RegistrationState> emit,
  ) async {
    final draft = state.draft;
    if (draft == null) return;
    await _persist(
      emit,
      draft.copyWith(
        licence: event.licence,
        currentStep: RegistrationStep.vehicleInfo,
      ),
    );
  }

  Future<void> _onVehicleSaved(
    RegistrationVehicleSaved event,
    Emitter<RegistrationState> emit,
  ) async {
    final draft = state.draft;
    if (draft == null) return;
    final docs = draft.vehicleDocuments.items.isEmpty && event.vehicle.category != null
        ? _vehicleRepository.requiredDocumentsFor(event.vehicle.category!)
        : draft.vehicle.category != event.vehicle.category &&
                event.vehicle.category != null
            ? _vehicleRepository.requiredDocumentsFor(event.vehicle.category!)
            : draft.vehicleDocuments;
    await _persist(
      emit,
      draft.copyWith(
        vehicle: event.vehicle,
        vehicleDocuments: docs,
        currentStep: RegistrationStep.vehicleDocuments,
      ),
    );
  }

  Future<void> _onVehicleDocsSaved(
    RegistrationVehicleDocumentsSaved event,
    Emitter<RegistrationState> emit,
  ) async {
    final draft = state.draft;
    if (draft == null) return;
    await _persist(
      emit,
      draft.copyWith(
        vehicleDocuments: event.documents,
        currentStep: RegistrationStep.bankDetails,
      ),
    );
  }

  Future<void> _onBankSaved(
    RegistrationBankDetailsSaved event,
    Emitter<RegistrationState> emit,
  ) async {
    final draft = state.draft;
    if (draft == null) return;
    emit(state.copyWith(status: RegistrationStatus.saving));
    final verify = await _bankDetailsRepository.simulateVerify(event.bankDetails);
    await verify.fold(
      (failure) async => emit(
        state.copyWith(
          status: RegistrationStatus.failure,
          message: failure.message,
        ),
      ),
      (verified) async {
        await _persist(
          emit,
          draft.copyWith(
            bankDetails: verified,
            currentStep: RegistrationStep.review,
          ),
        );
      },
    );
  }

  Future<void> _onTerms(
    RegistrationTermsToggled event,
    Emitter<RegistrationState> emit,
  ) async {
    final draft = state.draft;
    if (draft == null) return;
    emit(
      state.copyWith(
        draft: draft.copyWith(termsAccepted: event.accepted),
        status: RegistrationStatus.ready,
      ),
    );
  }

  Future<void> _onAccuracy(
    RegistrationAccuracyToggled event,
    Emitter<RegistrationState> emit,
  ) async {
    final draft = state.draft;
    if (draft == null) return;
    emit(
      state.copyWith(
        draft: draft.copyWith(accuracyConfirmed: event.confirmed),
        status: RegistrationStatus.ready,
      ),
    );
  }

  Future<void> _onSubmit(
    RegistrationSubmitted event,
    Emitter<RegistrationState> emit,
  ) async {
    final draft = state.draft;
    if (draft == null) return;
    if (state.isSubmitting || state.status == RegistrationStatus.submitted) {
      return;
    }
    if (!draft.canSubmit) {
      emit(
        state.copyWith(
          status: RegistrationStatus.failure,
          message: 'Complete all steps and accept terms before submitting.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: RegistrationStatus.submitting,
        isSubmitting: true,
        clearMessage: true,
      ),
    );

    final result = await _registrationRepository.submit(draft);
    await result.fold(
      (failure) async => emit(
        state.copyWith(
          status: RegistrationStatus.failure,
          message: failure.message,
          isSubmitting: false,
        ),
      ),
      (submitted) async {
        await _approvalRepository.demoSetStatus(
          driverId: submitted.driverId,
          status: ApprovalStatus.underReview,
        );
        // Persist underReview application snapshot for approval screen.
        emit(
          state.copyWith(
            status: RegistrationStatus.submitted,
            draft: submitted.copyWith(approvalStatus: ApprovalStatus.underReview),
            isSubmitting: false,
          ),
        );
      },
    );
  }

  Future<void> _onDemoPrefill(
    RegistrationDemoPrefillRequested event,
    Emitter<RegistrationState> emit,
  ) async {
    if (!AppConfig.isDemoAuthEnabled) {
      emit(
        state.copyWith(
          status: RegistrationStatus.failure,
          message: 'Demo prefill is disabled in production.',
        ),
      );
      return;
    }
    final draft = state.draft;
    if (draft == null) return;

    final prefilled = draft.copyWith(
      personalInfo: PersonalInfo(
        fullName: 'Rahul Sharma',
        mobileNumber: draft.personalInfo.mobileNumber,
        email: 'rahul.captain.demo@ridex.in',
        dateOfBirth: DateTime(1994, 5, 12),
        gender: Gender.male,
        address: '12, Demo Residency, Andheri East',
        city: 'Mumbai',
        state: 'Maharashtra',
        pincode: '400069',
        emergencyContact: '9876501234',
        profilePhotoDemoKey: 'demo_profile',
      ),
      identity: IdentityDocuments(
        aadhaarNumber: '4321',
        panNumber: 'ABCDE1234F',
        aadhaar: DocumentAttachment(
          type: DocumentType.aadhaar,
          demoAssetKey: 'demo_aadhaar',
          fileName: 'demo_aadhaar.jpg',
          status: DocumentSlotStatus.uploaded,
          uploadedAt: DateTime.now().toUtc(),
        ),
        pan: DocumentAttachment(
          type: DocumentType.pan,
          demoAssetKey: 'demo_pan',
          fileName: 'demo_pan.jpg',
          status: DocumentSlotStatus.uploaded,
          uploadedAt: DateTime.now().toUtc(),
        ),
        profilePhoto: DocumentAttachment(
          type: DocumentType.profilePhoto,
          demoAssetKey: 'demo_profile',
          fileName: 'demo_profile.jpg',
          status: DocumentSlotStatus.uploaded,
          uploadedAt: DateTime.now().toUtc(),
        ),
      ),
      licence: DrivingLicenceInfo(
        licenceNumber: 'MH1420110001234',
        holderName: 'Rahul Sharma',
        issueDate: DateTime(2019, 1, 15),
        expiryDate: DateTime(2029, 1, 14),
        front: DocumentAttachment(
          type: DocumentType.licenceFront,
          demoAssetKey: 'demo_dl_front',
          fileName: 'demo_dl_front.jpg',
          status: DocumentSlotStatus.uploaded,
          uploadedAt: DateTime.now().toUtc(),
        ),
        back: DocumentAttachment(
          type: DocumentType.licenceBack,
          demoAssetKey: 'demo_dl_back',
          fileName: 'demo_dl_back.jpg',
          status: DocumentSlotStatus.uploaded,
          uploadedAt: DateTime.now().toUtc(),
        ),
      ),
      vehicle: VehicleInfo(
        category: VehicleCategory.bike,
        manufacturer: 'Honda',
        model: 'Activa 6G',
        registrationNumber: 'MH01AB1234',
        manufacturingYear: 2022,
        colour: 'Black',
        fuelType: FuelType.petrol,
        passengerCapacity: 1,
        photos: [
          DocumentAttachment(
            type: DocumentType.vehiclePhoto,
            demoAssetKey: 'demo_vehicle',
            fileName: 'demo_vehicle.jpg',
            status: DocumentSlotStatus.uploaded,
            uploadedAt: DateTime.now().toUtc(),
          ),
        ],
      ),
      vehicleDocuments: VehicleDocuments.forCategory(VehicleCategory.bike).copyWith(
        items: VehicleDocuments.forCategory(VehicleCategory.bike)
            .items
            .map(
              (item) => item.copyWith(
                documentNumber: 'DEMO-${item.type.name.toUpperCase()}',
                issueDate: DateTime(2023, 1, 1),
                expiryDate: DateTime(2027, 1, 1),
                attachment: DocumentAttachment(
                  type: item.type,
                  demoAssetKey: 'demo_${item.type.name}',
                  fileName: 'demo_${item.type.name}.jpg',
                  status: DocumentSlotStatus.uploaded,
                  uploadedAt: DateTime.now().toUtc(),
                ),
              ),
            )
            .toList(),
      ),
      bankDetails: const BankDetails(
        accountHolderName: 'Rahul Sharma',
        bankName: 'HDFC Bank',
        accountNumber: '50100234567890',
        confirmAccountNumber: '50100234567890',
        ifscCode: 'HDFC0001234',
        upiId: 'rahul@okhdfcbank',
        verificationStatus: BankVerificationStatus.verified,
      ),
      termsAccepted: true,
      accuracyConfirmed: true,
      currentStep: RegistrationStep.review,
      approvalStatus: ApprovalStatus.registrationIncomplete,
    );

    await _persist(emit, prefilled, message: 'Demo sample data loaded.');
  }

  Future<void> _persist(
    Emitter<RegistrationState> emit,
    RegistrationDraft draft, {
    String? message,
  }) async {
    emit(state.copyWith(status: RegistrationStatus.saving, clearMessage: true));
    final result = await _registrationRepository.saveDraft(draft);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: RegistrationStatus.failure,
          message: failure.message,
        ),
      ),
      (saved) => emit(
        state.copyWith(
          status: RegistrationStatus.ready,
          draft: saved,
          message: message,
        ),
      ),
    );
  }
}
