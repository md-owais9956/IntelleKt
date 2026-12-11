import 'package:flutter/material.dart';

import '../../../shared/widgets/responsive_body.dart';
import '../../../shared/widgets/state_views.dart';

/// Entry point for the games section, reached from the "Play games" card on
/// the Home dashboard via the `/games` route.
///
/// HAND-OFF NOTE: this is only a placeholder so the navigation works. The
/// games UI is owned by the games teammate — replace the body of this screen
/// (or point the `/games` route in `app/router.dart` at your own widget).
/// The route is full-screen (no bottom navigation bar) and is opened with
/// `context.push`, so the back button returns to wherever the user came from.
class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Games')),
      body: const ResponsiveBody(
        child: EmptyStateView(
          icon: Icons.sports_esports_outlined,
          title: 'Games coming soon',
          message: 'Learning games are on their way. Check back later!',
        ),
      ),
    );
  }
}
