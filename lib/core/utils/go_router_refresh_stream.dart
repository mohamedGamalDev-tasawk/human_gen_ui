import 'dart:async';

import 'package:flutter/foundation.dart';

/// Bridges a [Stream] into a [Listenable] so that [GoRouter.refreshListenable]
/// can trigger a route re-evaluation whenever the stream emits a new event
/// (e.g. an [AuthBloc] state change).
///
/// Dispose this object when the router is disposed to cancel the subscription.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    // Notify immediately so the initial redirect logic runs on first build.
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
      (_) => notifyListeners(),
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
