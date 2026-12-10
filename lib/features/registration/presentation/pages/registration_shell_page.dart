import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../shared/widgets/demo_banner.dart';
import '../../../../shared/widgets/rx_loading.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../bank_details/presentation/bloc/bank_details_bloc.dart';
import '../../../kyc/domain/repositories/kyc_repository.dart';
import '../../../kyc/presentation/bloc/kyc_bloc.dart';
import '../../../vehicle/domain/repositories/vehicle_repository.dart';
import '../../../vehicle/presentation/bloc/vehicle_documents_bloc.dart';
import '../../../vehicle/presentation/bloc/vehicle_registration_bloc.dart';
import '../../domain/entities/registration_enums.dart';
import '../bloc/driving_licence_bloc.dart';
import '../bloc/registration_bloc.dart';
import '../cubits/personal_information_cubit.dart';
import '../widgets/registration_stepper_header.dart';
import 'steps/bank_details_step.dart';
import 'steps/identity_step.dart';
import 'steps/licence_step.dart';
import 'steps/personal_info_step.dart';
import 'steps/review_step.dart';
import 'steps/vehicle_documents_step.dart';
import 'steps/vehicle_info_step.dart';

class RegistrationShellPage extends StatelessWidget {
  const RegistrationShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthBloc>().state.session?.driver;
    if (auth == null) {
      return const Scaffold(body: RxLoading(message: 'Restoring session…'));
    }

    return BlocProvider(
      create: (_) => sl<RegistrationBloc>()
        ..add(
          RegistrationStarted(
            driverId: auth.id,
            mobileNumber: auth.mobileNumber,
          ),
        ),
      child: const _RegistrationView(),
    );
  }
}

class _RegistrationView extends StatelessWidget {
  const _RegistrationView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegistrationBloc, RegistrationState>(
      listenWhen: (p, c) =>
          p.status != c.status || p.message != c.message,
      listener: (context, state) {
        if (state.message != null &&
            state.status != RegistrationStatus.submitted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message!)));
        }
        if (state.status == RegistrationStatus.submitted) {
          final driver = context.read<AuthBloc>().state.session?.driver;
          if (driver != null && state.draft != null) {
            context.read<AuthBloc>().add(
                  AuthDriverUpdated(
                    driver.copyWith(
                      fullName: state.draft!.personalInfo.fullName,
                      email: state.draft!.personalInfo.email,
                      approvalStatus: state.draft!.approvalStatus,
                      applicationReference:
                          state.draft!.applicationReference,
                      isNewDriver: false,
                    ),
                  ),
                );
          }
          context.go(RoutePaths.registrationSuccess);
        }
      },
      builder: (context, state) {
        if (state.status == RegistrationStatus.loading ||
            state.status == RegistrationStatus.initial ||
            state.draft == null) {
          return const Scaffold(
            body: RxLoading(message: 'Loading registration…'),
          );
        }

        final draft = state.draft!;
        final step = draft.currentStep;

        return MultiBlocProvider(
          key: ValueKey('reg-${draft.driverId}-$step'),
          providers: [
            BlocProvider(
              create: (_) => PersonalInformationCubit(draft.personalInfo),
            ),
            BlocProvider(
              create: (_) => KycBloc(
                kycRepository: sl<KycRepository>(),
                initial: draft.identity,
              ),
            ),
            BlocProvider(
              create: (_) => DrivingLicenceBloc(
                initial: draft.licence,
                kycRepository: sl(),
              ),
            ),
            BlocProvider(
              create: (_) => VehicleRegistrationBloc(
                initial: draft.vehicle,
                vehicleRepository: sl<VehicleRepository>(),
                kycRepository: sl(),
              ),
            ),
            BlocProvider(
              create: (_) => VehicleDocumentsBloc(
                initial: draft.vehicleDocuments.items.isEmpty &&
                        draft.vehicle.category != null
                    ? sl<VehicleRepository>()
                        .requiredDocumentsFor(draft.vehicle.category!)
                    : draft.vehicleDocuments,
                kycRepository: sl(),
              ),
            ),
            BlocProvider(
              create: (_) => BankDetailsBloc(draft.bankDetails),
            ),
          ],
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Captain registration'),
              actions: [
                if (state.draft != null)
                  TextButton(
                    onPressed: () => context.read<RegistrationBloc>().add(
                          const RegistrationDemoPrefillRequested(),
                        ),
                    child: const Text('Demo fill'),
                  ),
              ],
            ),
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: Column(
                      children: [
                        const DemoBanner(
                          message:
                              'Demo registration — sample documents & test bank details only',
                        ),
                        const SizedBox(height: 12),
                        RegistrationStepperHeader(
                          currentStep: step,
                          completionPercent: draft.completionPercent,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: AppDurations.pageTransition,
                      child: KeyedSubtree(
                        key: ValueKey(step),
                        child: _stepBody(context, step),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _stepBody(BuildContext context, RegistrationStep step) {
    final bloc = context.read<RegistrationBloc>();
    switch (step) {
      case RegistrationStep.personalInfo:
        return PersonalInfoStep(
          onContinue: () {
            final info = context.read<PersonalInformationCubit>().state.info;
            bloc.add(RegistrationPersonalInfoSaved(info));
          },
        );
      case RegistrationStep.identity:
        return IdentityStep(
          onBack: () =>
              bloc.add(const RegistrationStepOpened(RegistrationStep.personalInfo)),
          onContinue: () {
            bloc.add(
              RegistrationIdentitySaved(
                context.read<KycBloc>().state.identity,
              ),
            );
          },
        );
      case RegistrationStep.drivingLicence:
        return LicenceStep(
          onBack: () =>
              bloc.add(const RegistrationStepOpened(RegistrationStep.identity)),
          onContinue: () {
            bloc.add(
              RegistrationLicenceSaved(
                context.read<DrivingLicenceBloc>().state,
              ),
            );
          },
        );
      case RegistrationStep.vehicleInfo:
        return VehicleInfoStep(
          onBack: () => bloc.add(
            const RegistrationStepOpened(RegistrationStep.drivingLicence),
          ),
          onContinue: () {
            bloc.add(
              RegistrationVehicleSaved(
                context.read<VehicleRegistrationBloc>().state,
              ),
            );
          },
        );
      case RegistrationStep.vehicleDocuments:
        return VehicleDocumentsStep(
          onBack: () => bloc.add(
            const RegistrationStepOpened(RegistrationStep.vehicleInfo),
          ),
          onContinue: () {
            bloc.add(
              RegistrationVehicleDocumentsSaved(
                context.read<VehicleDocumentsBloc>().state,
              ),
            );
          },
        );
      case RegistrationStep.bankDetails:
        return BankDetailsStep(
          onBack: () => bloc.add(
            const RegistrationStepOpened(RegistrationStep.vehicleDocuments),
          ),
          onContinue: () {
            bloc.add(
              RegistrationBankDetailsSaved(
                context.read<BankDetailsBloc>().state,
              ),
            );
          },
        );
      case RegistrationStep.review:
        return ReviewStep(
          onBack: () => bloc.add(
            const RegistrationStepOpened(RegistrationStep.bankDetails),
          ),
          onEditStep: (s) => bloc.add(RegistrationStepOpened(s)),
        );
    }
  }
}
