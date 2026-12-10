import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/rx_empty_state.dart';

class RidesPlaceholderPage extends StatelessWidget {
  const RidesPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rides')),
      body: const RxEmptyState(
        title: 'Ride history coming in Phase 6',
        message:
            'Completed, cancelled, and rejected rides will appear here. Phase 4 adds live ride requests.',
        icon: Icons.route_outlined,
      ),
    );
  }
}
