import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/demo_banner.dart';
import '../../../../shared/widgets/rx_button.dart';
import '../../../../shared/widgets/rx_loading.dart';
import '../../../auth/domain/entities/driver.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../registration/presentation/widgets/status_badge.dart';
import '../bloc/approval_bloc.dart';

class ApprovalStatusPage extends StatelessWidget {
  const ApprovalStatusPage({super.key});

  @override
  Widget build(BuildContext context) {
    final driverId = context.read<AuthBloc>().state.session?.driver.id;
    if (driverId == null) {
      return const Scaffold(body: RxLoading());
    }
    return BlocProvider(
      create: (_) => sl<ApprovalBloc>()..add(ApprovalStarted(driverId)),
      child: const _ApprovalView(),
    );
  }
}

class _ApprovalView extends StatelessWidget {
  const _ApprovalView();

  Future<void> _syncAuth(BuildContext context, ApprovalStatus status) async {
    final driver = context.read<AuthBloc>().state.session?.driver;
    if (driver == null) return;
    final app = context.read<ApprovalBloc>().state.application;
    context.read<AuthBloc>().add(
          AuthDriverUpdated(
            driver.copyWith(
              approvalStatus: status,
              applicationReference: app?.referenceNumber,
            ),
          ),
        );
    if (status.isApproved) {
      context.go(RoutePaths.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ApprovalBloc, ApprovalState>(
      listener: (context, state) {
        if (state.message != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message!)));
        }
        if (state.navigateToRegistration) {
          final driver = context.read<AuthBloc>().state.session?.driver;
          if (driver != null) {
            context.read<AuthBloc>().add(
                  AuthDriverUpdated(
                    driver.copyWith(
                      approvalStatus: ApprovalStatus.registrationIncomplete,
                    ),
                  ),
                );
          }
          context.go(RoutePaths.registration);
        }
        final status = state.application?.status;
        if (status != null &&
            context.read<AuthBloc>().state.session?.driver.approvalStatus !=
                status) {
          final driver = context.read<AuthBloc>().state.session?.driver;
          if (driver != null) {
            context.read<AuthBloc>().add(
                  AuthDriverUpdated(
                    driver.copyWith(
                      approvalStatus: status,
                      applicationReference: state.application?.referenceNumber,
                    ),
                  ),
                );
          }
        }
      },
      builder: (context, state) {
        final app = state.application;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Application status'),
            actions: [
              IconButton(
                onPressed: () => context
                    .read<ApprovalBloc>()
                    .add(const ApprovalRefreshed()),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: state.status == ApprovalLoadStatus.loading || app == null
              ? const RxLoading(message: 'Loading application…')
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (AppConfig.isDemoAuthEnabled) ...[
                      const DemoBanner(
                        message:
                            'Demo approval controls — disabled in production builds',
                      ),
                      const SizedBox(height: 12),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Verification progress',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                        StatusBadge(status: app.status),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (app.referenceNumber != null)
                      Text('Reference: ${app.referenceNumber}',
                          style: Theme.of(context).textTheme.titleMedium),
                    if (app.submittedAt != null)
                      Text(
                        'Submitted: ${DateFormat('dd MMM yyyy, hh:mm a').format(app.submittedAt!.toLocal())}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    const SizedBox(height: 20),
                    ...app.timeline.map(
                      (item) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          item.completed
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: item.completed
                              ? AppColors.success
                              : AppColors.border,
                        ),
                        title: Text(item.title),
                        subtitle:
                            item.subtitle != null ? Text(item.subtitle!) : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Documents',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    ...app.documents.map(
                      (doc) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(doc.label),
                        trailing: Text(
                          doc.statusLabel,
                          style: TextStyle(
                            color: doc.accepted
                                ? AppColors.success
                                : doc.rejectionReason != null
                                    ? AppColors.error
                                    : AppColors.textSecondary,
                          ),
                        ),
                        subtitle: doc.rejectionReason != null
                            ? Text(doc.rejectionReason!)
                            : null,
                      ),
                    ),
                    if (app.rejectionReasons.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text('Rejection reasons',
                          style: Theme.of(context).textTheme.titleMedium),
                      ...app.rejectionReasons.map((r) => Text('• $r')),
                    ],
                    if (app.requiredCorrections.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text('Required corrections',
                          style: Theme.of(context).textTheme.titleMedium),
                      ...app.requiredCorrections.map((r) => Text('• $r')),
                    ],
                    const SizedBox(height: 20),
                    if (app.status.needsCorrection)
                      RxButton(
                        label: 'Resubmit documents',
                        onPressed: () => context
                            .read<ApprovalBloc>()
                            .add(const ApprovalResubmitRequested()),
                      ),
                    if (app.status.needsCorrection) const SizedBox(height: 8),
                    RxButton(
                      label: 'Contact support',
                      variant: RxButtonVariant.outline,
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Support chat ships in a later phase. Email support@ridex.example',
                            ),
                          ),
                        );
                      },
                    ),
                    if (AppConfig.isDemoAuthEnabled) ...[
                      const SizedBox(height: 24),
                      Text('Demo controls',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _DemoChip(
                            label: 'Under review',
                            onTap: () async {
                              context.read<ApprovalBloc>().add(
                                    const ApprovalDemoStatusRequested(
                                      ApprovalStatus.underReview,
                                    ),
                                  );
                              await _syncAuth(
                                context,
                                ApprovalStatus.underReview,
                              );
                            },
                          ),
                          _DemoChip(
                            label: 'Approve',
                            onTap: () async {
                              context.read<ApprovalBloc>().add(
                                    const ApprovalDemoStatusRequested(
                                      ApprovalStatus.approved,
                                    ),
                                  );
                              await Future<void>.delayed(
                                const Duration(milliseconds: 300),
                              );
                              if (context.mounted) {
                                await _syncAuth(
                                  context,
                                  ApprovalStatus.approved,
                                );
                              }
                            },
                          ),
                          _DemoChip(
                            label: 'Reject',
                            onTap: () async {
                              context.read<ApprovalBloc>().add(
                                    const ApprovalDemoStatusRequested(
                                      ApprovalStatus.rejected,
                                      rejectionReasons: [
                                        'Driving licence image unclear',
                                      ],
                                    ),
                                  );
                              await _syncAuth(
                                context,
                                ApprovalStatus.rejected,
                              );
                            },
                          ),
                          _DemoChip(
                            label: 'Resubmission',
                            onTap: () async {
                              context.read<ApprovalBloc>().add(
                                    const ApprovalDemoStatusRequested(
                                      ApprovalStatus.resubmissionRequired,
                                    ),
                                  );
                              await _syncAuth(
                                context,
                                ApprovalStatus.resubmissionRequired,
                              );
                            },
                          ),
                          _DemoChip(
                            label: 'Suspend',
                            onTap: () async {
                              context.read<ApprovalBloc>().add(
                                    const ApprovalDemoStatusRequested(
                                      ApprovalStatus.suspended,
                                    ),
                                  );
                              await _syncAuth(
                                context,
                                ApprovalStatus.suspended,
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
        );
      },
    );
  }
}

class _DemoChip extends StatelessWidget {
  const _DemoChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label),
      onPressed: onTap,
      backgroundColor: AppColors.secondary.withValues(alpha: 0.15),
    );
  }
}
