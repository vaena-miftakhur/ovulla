enum ChatSender { ovulla, user }

class OvullaChatMessage {
  final String id;
  final ChatSender sender;
  final String text;
  final DateTime timestamp;

  const OvullaChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
  });
}