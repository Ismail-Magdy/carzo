/// One bubble of Help Support Chat.
class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.isUser,
    this.isError = false,
  });

  final String text;

  /// True for the user's own messages (right, white); false for replies
  /// (left, teal).
  final bool isUser;

  /// A local notice (no key, failed request) rather than a real reply;
  /// never sent back to the model as history.
  final bool isError;

  @override
  bool operator ==(Object other) =>
      other is ChatMessage &&
      other.text == text &&
      other.isUser == isUser &&
      other.isError == isError;

  @override
  int get hashCode => Object.hash(text, isUser, isError);
}
