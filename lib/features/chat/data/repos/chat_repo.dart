import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../models/chat_message.dart';

/// Help Support Chat replies from Gemini.
///
/// The key is never committed: run with
/// `--dart-define=GEMINI_API_KEY=...` (and optionally
/// `--dart-define=GEMINI_MODEL=...`). A key built into an app can be
/// extracted, so restrict it to the app's package and signing certificate
/// in Google Cloud.
class ChatRepo {
  ChatRepo(this._model);

  /// Built from the `--dart-define` values; without a key the chat
  /// explains that it is not set up instead of calling the API.
  factory ChatRepo.fromEnvironment() {
    const apiKey = String.fromEnvironment('GEMINI_API_KEY');
    const modelName = String.fromEnvironment(
      'GEMINI_MODEL',
      defaultValue: defaultModel,
    );
    return ChatRepo(
      apiKey.isEmpty
          ? null
          : GenerativeModel(
              model: modelName,
              apiKey: apiKey,
              systemInstruction: Content.system(systemPrompt),
            ),
    );
  }

  final GenerativeModel? _model;

  static const String defaultModel = 'gemini-2.5-flash';

  static const String systemPrompt =
      "You are Carzo's support assistant. Carzo is an Egyptian app for "
      "buying and selling new and used cars, browsing car showrooms and "
      "finding insurance, maintenance and rescue companies. Help with cars "
      "and with using the app; keep answers short and practical.";

  static const String notConfiguredMessage =
      "Help Support Chat isn't set up yet. Please try again later or "
      "contact Customer Service.";

  bool get isConfigured => _model != null;

  /// Sends [text] after the earlier [history] and returns the reply.
  Future<ApiResult<String>> sendMessage(
    List<ChatMessage> history,
    String text,
  ) async {
    final model = _model;
    if (model == null) {
      return ApiResult.failure(ApiErrorModel(message: notConfiguredMessage));
    }
    try {
      final response = await model.generateContent([
        for (final message in history.where((m) => !m.isError))
          message.isUser
              ? Content.text(message.text)
              : Content.model([TextPart(message.text)]),
        Content.text(text),
      ]);
      final reply = response.text?.trim();
      if (reply == null || reply.isEmpty) {
        return ApiResult.failure(
          ApiErrorModel(message: "I couldn't answer that, please rephrase."),
        );
      }
      return ApiResult.success(reply);
    } on InvalidApiKey {
      return ApiResult.failure(ApiErrorModel(message: notConfiguredMessage));
    } catch (_) {
      return ApiResult.failure(
        ApiErrorModel(
          message: "Sorry, something went wrong. Please try again.",
        ),
      );
    }
  }
}
