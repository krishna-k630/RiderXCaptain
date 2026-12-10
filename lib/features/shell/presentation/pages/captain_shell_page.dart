import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../account/presentation/pages/account_page.dart';
import '../../../dashboard/presentation/pages/captain_home_page.dart';
import '../../../earnings/presentation/pages/earnings_placeholder_page.dart';
import '../../../rides/presentation/pages/rides_placeholder_page.dart';
import '../../../wallet/presentation/pages/wallet_placeholder_page.dart';

class CaptainShellPage extends StatefulWidget {
  const CaptainShellPage({super.key});

  @override
  State<CaptainShellPage> createState() => _CaptainShellPageState();
}

class _CaptainShellPageState extends State<CaptainShellPage> {
  int _index = 0;

  static const _pages = <Widget>[
    CaptainHomePage(),
    RidesPlaceholderPage(),
    EarningsPlaceholderPage(),
    WalletPlaceholderPage(),
    AccountPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          height: 68,
          elevation: 0,
          backgroundColor: Colors.transparent,
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          indicatorColor: AppColors.primary.withValues(alpha: 0.14),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon:
                  Icon(Icons.home_rounded, color: AppColors.primaryDark),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.route_outlined),
              selectedIcon: Icon(Icons.route, color: AppColors.primaryDark),
              label: 'Rides',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon:
                  Icon(Icons.bar_chart_rounded, color: AppColors.primaryDark),
              label: 'Earnings',
            ),
            NavigationDestination(
              icon: Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: Icon(
                Icons.account_balance_wallet_rounded,
                color: AppColors.primaryDark,
              ),
              label: 'Wallet',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon:
                  Icon(Icons.person_rounded, color: AppColors.primaryDark),
              label: 'Account',
            ),
          ],
        ),
      ),
    );
  }
}
