import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/rx_button.dart';
import '../bloc/onboarding_cubit.dart';
import '../widgets/onboarding_slide.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();

  static const _slides = [
    OnboardingSlideData(
      title: 'Go online on your terms',
      subtitle:
          'Toggle availability when you are ready and receive nearby ride requests instantly.',
      icon: Icons.power_settings_new_rounded,
    ),
    OnboardingSlideData(
      title: 'Navigate with confidence',
      subtitle:
          'Use live GPS, clear pickup details, and road routes designed for captains on the move.',
      icon: Icons.navigation_rounded,
    ),
    OnboardingSlideData(
      title: 'Track every rupee',
      subtitle:
          'See daily earnings, incentives, and wallet activity with transparent fare breakdowns.',
      icon: Icons.account_balance_wallet_rounded,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await context.read<OnboardingCubit>().complete();
    if (mounted) context.go(RoutePaths.login);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, state) {
        final isLast = state.pageIndex == _slides.length - 1;
        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _finish,
                      child: const Text('Skip'),
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: _slides.length,
                      onPageChanged: context.read<OnboardingCubit>().setPage,
                      itemBuilder: (context, index) {
                        return OnboardingSlide(data: _slides[index]);
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (index) {
                      final active = index == state.pageIndex;
                      return AnimatedContainer(
                        duration: AppDurations.shortAnimation,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.primary
                              : AppColors.border,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 28),
                  RxButton(
                    label: isLast ? 'Get started' : 'Next',
                    onPressed: () {
                      if (isLast) {
                        _finish();
                      } else {
                        _controller.nextPage(
                          duration: AppDurations.pageTransition,
                          curve: Curves.easeOutCubic,
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
