/// Picks a plausible scripted answer to [text]. Demo backend only.
String replyTo(String text, int turn) {
  final lower = text.toLowerCase();
  if (lower.contains('thank')) return 'Anytime!';
  if (RegExp(r'\b(hi|hey|hello)\b').hasMatch(lower)) {
    return 'Hey! Good to hear from you.';
  }
  if (lower.contains('?')) {
    return 'Good question. Let me check and get back to you.';
  }
  const replies = [
    'Sounds good to me.',
    'Got it, noted!',
    'Love that idea.',
    'Perfect, talk soon.',
  ];
  return replies[turn % replies.length];
}
