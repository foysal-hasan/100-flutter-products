/// Patterns common in dating scams and oversharing.
enum MessageRisk {
  money(
    'Talk about money',
    'Never send money, gift cards or crypto to someone you met online, '
        'whatever the story is.',
  ),
  link(
    'Outside link',
    'Links can lead to fake sign-in pages. Keep chatting here until you have '
        'met.',
  ),
  contact(
    'Contact details',
    'Phone numbers and addresses are hard to take back. Share them once you '
        'trust each other.',
  );

  const MessageRisk(this.title, this.advice);

  final String title;
  final String advice;
}

final _money = RegExp(
  r'\b(bank transfer|wire (me|money)|gift ?cards?|crypto|bitcoin|invest(ment|ing)?'
  r'|send me (money|\$)|lend me|loan)\b',
  caseSensitive: false,
);
final _link = RegExp(
  r'(https?://|www\.|\b[a-z0-9-]+\.(com|net|org|io|example)\b)',
  caseSensitive: false,
);
final _digits = RegExp(r'\+?\d(?:[\s().-]?\d){7,}');

/// The most serious risk in [text], or null.
MessageRisk? riskOf(String text) => _money.hasMatch(text)
    ? MessageRisk.money
    : _link.hasMatch(text)
    ? MessageRisk.link
    : _digits.hasMatch(text)
    ? MessageRisk.contact
    : null;
