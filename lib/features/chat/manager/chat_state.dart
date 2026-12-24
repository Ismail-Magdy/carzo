import 'package:flutter/foundation.dart';

import '../data/models/chat_message.dart';

/// The conversation so far and whether a reply is awaited.
@immutable
class ChatState {
  const ChatState({this.messages = const [], this.isSending = false});

  final List<ChatMessage> messages;
  final bool isSending;

  @override
  bool operator ==(Object other) =>
      other is ChatState &&
      other.isSending == isSending &&
      listEquals(other.messages, messages);

  @override
  int get hashCode => Object.hash(isSending, Object.hashAll(messages));
}
