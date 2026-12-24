import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/models/chat_message.dart';
import '../data/repos/chat_repo.dart';
import 'chat_state.dart';

/// Help Support Chat conversation. Each screen visit starts a new chat.
class ChatCubit extends Cubit<ChatState> {
  final ChatRepo _repo;
  ChatCubit(this._repo) : super(const ChatState());

  Future<void> send(String input) async {
    final text = input.trim();
    if (text.isEmpty || state.isSending) return;

    final history = state.messages;
    emit(
      ChatState(
        messages: [
          ...history,
          ChatMessage(text: text, isUser: true),
        ],
        isSending: true,
      ),
    );

    final result = await _repo.sendMessage(history, text);
    if (isClosed) return;

    final reply = result.when(
      success: (String reply) => ChatMessage(text: reply, isUser: false),
      failure: (ApiErrorModel error) => ChatMessage(
        text: error.message ?? "Sorry, something went wrong.",
        isUser: false,
        isError: true,
      ),
    );
    emit(ChatState(messages: [...state.messages, reply]));
  }
}
