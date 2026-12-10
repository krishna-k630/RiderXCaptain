import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/registration_enums.dart';

class RegistrationStepperHeader extends StatelessWidget {
  const RegistrationStepperHeader({
    super.key,
    required this.currentStep,
    required this.completionPercent,
  });

  final RegistrationStep currentStep;
  final int completionPercent;

  @override
  Widget build(BuildContext context) {
    final steps = RegistrationStep.values;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Step ${currentStep.index + 1} of ${steps.length}',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.primaryDark,
                  ),
            ),
            const Spacer(),
            Text(
              '$completionPercent% complete',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: completionPercent / 100,
            minHeight: 8,
            backgroundColor: AppColors.border,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 34,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: steps.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final step = steps[index];
              final done = step.index < currentStep.index;
              final active = step == currentStep;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: active
                      ? AppColors.primary
                      : done
                          ? AppColors.primaryLight
                          : Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: active || done ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    if (done)
                      const Icon(Icons.check_rounded,
                          size: 14, color: AppColors.primaryDark),
                    if (done) const SizedBox(width: 4),
                    Text(
                      step.shortTitle,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: active
                                ? Colors.white
                                : done
                                    ? AppColors.primaryDark
                                    : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
