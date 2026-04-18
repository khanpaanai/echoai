enum MessageRole { user, assistant, system }

enum ExecutionStatus { success, error, permissionDenied }

class ChatMessage {
  final String text;
  final MessageRole role;
  final DateTime timestamp;
  final ExecutionStatus? executionStatus;
  final String? executionDetail;

  ChatMessage({
    required this.text,
    required this.role,
    DateTime? timestamp,
    this.executionStatus,
    this.executionDetail,
  }) : timestamp = timestamp ?? DateTime.now();

  factory ChatMessage.user(String text) =>
      ChatMessage(text: text, role: MessageRole.user);

  factory ChatMessage.assistant(String text,
          {ExecutionStatus? executionStatus, String? executionDetail}) =>
      ChatMessage(
        text: text,
        role: MessageRole.assistant,
        executionStatus: executionStatus,
        executionDetail: executionDetail,
      );

  factory ChatMessage.error(String text) => ChatMessage(
        text: text,
        role: MessageRole.assistant,
        executionStatus: ExecutionStatus.error,
      );
}
