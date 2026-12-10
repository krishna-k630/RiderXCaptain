import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../shared/widgets/rx_button.dart';
import '../../../domain/entities/registration_enums.dart';
import '../../bloc/registration_bloc.dart';

class ReviewStep extends StatelessWidget {
  const ReviewStep({
    super.key,
    required this.onEditStep,
    required this.onBack,
  });

  final ValueChanged<RegistrationStep> onEditStep;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegistrationBloc, RegistrationState>(
      builder: (context, state) {
        final draft = state.draft;
        if (draft == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final submitting = state.status == RegistrationStatus.submitting;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text('Review & submit',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Confirm your details. You can edit any section before submitting.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            _SummaryCard(
              title: 'Personal information',
              lines: [
                draft.personalInfo.fullName,
                draft.personalInfo.email,
                '${draft.personalInfo.city}, ${draft.personalInfo.state}',
              ],
              onEdit: () => onEditStep(RegistrationStep.personalInfo),
            ),
            _SummaryCard(
              title: 'Identity documents',
              lines: [
                'Aadhaar ****${draft.identity.aadhaarNumber}',
                'PAN ${draft.identity.panNumber}',
                'Docs: ${draft.identity.isComplete ? 'Complete' : 'Incomplete'}',
              ],
              onEdit: () => onEditStep(RegistrationStep.identity),
            ),
            _SummaryCard(
              title: 'Driving licence',
              lines: [
                draft.licence.licenceNumber,
                draft.licence.holderName,
                draft.licence.isExpired ? 'Expired' : 'Valid',
              ],
              onEdit: () => onEditStep(RegistrationStep.drivingLicence),
            ),
            _SummaryCard(
              title: 'Vehicle',
              lines: [
                draft.vehicle.category?.label ?? '-',
                '${draft.vehicle.manufacturer} ${draft.vehicle.model}',
                draft.vehicle.registrationNumber,
              ],
              onEdit: () => onEditStep(RegistrationStep.vehicleInfo),
            ),
            _SummaryCard(
              title: 'Vehicle documents',
              lines: [
                '${draft.vehicleDocuments.items.where((e) => e.isComplete).length}/${draft.vehicleDocuments.items.length} complete',
              ],
              onEdit: () => onEditStep(RegistrationStep.vehicleDocuments),
            ),
            _SummaryCard(
              title: 'Bank details',
              lines: [
                draft.bankDetails.accountHolderName,
                draft.bankDetails.bankName,
                draft.bankDetails.maskedAccountNumber,
                'IFSC ${draft.bankDetails.ifscCode}',
              ],
              onEdit: () => onEditStep(RegistrationStep.bankDetails),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              value: draft.termsAccepted,
              onChanged: submitting
                  ? null
                  : (v) => context
                      .read<RegistrationBloc>()
                      .add(RegistrationTermsToggled(v ?? false)),
              title: const Text('I accept RideX Captain Terms & Conditions'),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            CheckboxListTile(
              value: draft.accuracyConfirmed,
              onChanged: submitting
                  ? null
                  : (v) => context
                      .read<RegistrationBloc>()
                      .add(RegistrationAccuracyToggled(v ?? false)),
              title: const Text(
                'I confirm the information provided is accurate',
              ),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 16),
            RxButton(
              label: 'Submit application',
              isLoading: submitting,
              onPressed: submitting
                  ? null
                  : () => context
                      .read<RegistrationBloc>()
                      .add(const RegistrationSubmitted()),
            ),
            const SizedBox(height: 8),
            RxButton(
              label: 'Back',
              variant: RxButtonVariant.outline,
              onPressed: submitting ? null : onBack,
            ),
          ],
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.lines,
    required this.onEdit,
  });

  final String title;
  final List<String> lines;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: Theme.of(context).textTheme.titleMedium),
              ),
              TextButton(onPressed: onEdit, child: const Text('Edit')),
            ],
          ),
          ...lines.map(
            (line) => Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(line, style: Theme.of(context).textTheme.bodyMedium),
            ),
          ),
        ],
      ),
    );
  }
}
