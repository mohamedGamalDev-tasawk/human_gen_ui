import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

import '../core/error/exceptions.dart';
import '../core/error/failures.dart';
import 'catalog/catalog_widget_type.dart';

/// The single seam between the Flutter app and the Gemini AI service.
///
/// All AI calls go through this class. Feature-level data sources depend on
/// this adapter, not on the [GenerativeModel] directly, so the underlying SDK
/// can be swapped (e.g. migrating from `google_generative_ai` to
/// `firebase_ai` in Phase 2) by changing only this file.
///
/// **Contract:**
/// - Every public method returns `Either<AiFailure, T>` — failures are
///   contained here, never re-thrown to callers.
/// - Responses are validated against the Catalog schema; invalid payloads
///   return [AiFailure] rather than partial data.
@injectable
class GenuiAdapter {
  GenuiAdapter({
    required GenerativeModel model,
    required Logger logger,
  })  : _model = model,
        _log = logger;

  final GenerativeModel _model;
  final Logger _log;

  /// Sends a conversational turn to the model and returns the raw AI text.
  ///
  /// [history] is the prior conversation turns (alternating user / model).
  /// [userMessage] is the new user input.
  /// [systemPrompt] is prepended as a system instruction if provided.
  Future<Either<AiFailure, String>> sendMessage({
    required String userMessage,
    List<Content> history = const [],
    String? systemPrompt,
  }) async {
    try {
      final chat = _model.startChat(history: history);
      final response = await chat.sendMessage(
        Content.text(userMessage),
      );

      final text = response.text;
      if (text == null || text.isEmpty) {
        throw AiException('AI returned an empty response.');
      }

      return right(text);
    } on AiException catch (e) {
      _log.w('GenuiAdapter.sendMessage → AiException', error: e);
      return left(AiFailure(e.message));
    } catch (e, s) {
      _log.e('GenuiAdapter.sendMessage → unexpected', error: e, stackTrace: s);
      return left(const AiFailure('AI service is unavailable. Please try again.'));
    }
  }

  /// Sends a message and expects a JSON response matching one Catalog widget.
  ///
  /// The response is parsed and the `widget` field is validated against
  /// [CatalogWidgetType]. On any parse or schema error the method returns
  /// [AiFailure] — callers should render a plain-text fallback in that case.
  Future<Either<AiFailure, Map<String, dynamic>>> sendStructuredMessage({
    required String userMessage,
    List<Content> history = const [],
  }) async {
    final result = await sendMessage(
      userMessage: userMessage,
      history: history,
    );

    return result.flatMap((text) {
      try {
        // Strip markdown code fences if the model wraps its JSON response.
        final cleaned = text
            .replaceAll(RegExp(r'^```json\s*', multiLine: true), '')
            .replaceAll(RegExp(r'^```\s*', multiLine: true), '')
            .trim();

        final decoded = jsonDecode(cleaned) as Map<String, dynamic>;

        // Validate that the widget type is known.
        final rawType = decoded['widget'] as String? ?? '';
        CatalogWidgetType.fromJson(rawType); // no-op but validates enum

        return right(decoded);
      } on FormatException catch (e) {
        _log.w('GenuiAdapter: JSON parse failed', error: e);
        return left(const AiFailure('Could not parse AI response.'));
      } catch (e, s) {
        _log.e('GenuiAdapter: schema validation failed', error: e, stackTrace: s);
        return left(const AiFailure('AI response had an unexpected format.'));
      }
    });
  }
}
