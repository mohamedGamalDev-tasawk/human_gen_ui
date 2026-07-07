import 'dart:async';

/// Merges multiple streams into a single broadcast stream.
/// Each emission from any source stream is forwarded.
Stream<dynamic> mergeStreams(List<Stream<dynamic>> streams) {
  final controller = StreamController<dynamic>.broadcast();
  final subs = <StreamSubscription<dynamic>>[];
  for (final stream in streams) {
    subs.add(stream.listen(
      controller.add,
      onError: controller.addError,
    ));
  }
  controller.onCancel = () {
    for (final sub in subs) {
      sub.cancel();
    }
  };
  return controller.stream;
}
