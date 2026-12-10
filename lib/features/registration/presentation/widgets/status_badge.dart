import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/domain/entities/driver.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final ApprovalStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      ApprovalStatus.approved => AppColors.success,
      ApprovalStatus.rejected ||
      ApprovalStatus.suspended =>
        AppColors.error,
      ApprovalStatus.resubmissionRequired ||
      ApprovalStatus.documentsPending =>
        AppColors.secondary,
      ApprovalStatus.underReview ||
      ApprovalStatus.submitted =>
        AppColors.primary,
      _ => AppColors.textSecondary,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
