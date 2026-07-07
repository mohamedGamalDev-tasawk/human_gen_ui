import 'package:flutter/services.dart';
import 'package:logger/logger.dart';

/// Loads versioned system prompts from the Flutter asset bundle.
///
/// Prompts are stored in `assets/prompts/` and tracked in version control
/// like code — a prompt change is a product change. Callers specify the
/// version explicitly so old app builds remain decoupled from prompt evolution.
class SystemPromptLoader {
  SystemPromptLoader({Logger? logger}) : _log = logger ?? Logger();

  final Logger _log;

  /// Loads the system prompt for [version] (e.g. `'v1'`).
  ///
  /// Returns `null` and logs a warning if the asset is missing, so callers
  /// can fall back to a minimal inline instruction rather than crashing.
  Future<String?> load(String version) async {
    final path = 'assets/prompts/system_prompt_$version.md';
    try {
      return await rootBundle.loadString(path);
    } catch (e) {
      _log.w('SystemPromptLoader: could not load $path', error: e);
      return null;
    }
  }
}
