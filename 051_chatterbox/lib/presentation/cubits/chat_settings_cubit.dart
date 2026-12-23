import 'package:chatterbox/core/core.dart';

import '../../domain/reaction.dart';

enum BubbleText {
  small('Small', 14),
  medium('Medium', 16),
  large('Large', 19);

  const BubbleText(this.label, this.size);

  final String label;
  final double size;
}

class ChatSettings extends Equatable {
  const ChatSettings({
    this.sendsReadReceipts = true,
    this.allowsRequests = true,
    this.bubbleText = BubbleText.medium,
    this.quickReaction = Reaction.love,
    this.disappearAfter,
    this.about = 'Hey, I am on Chatterbox',
    this.activitySeenAt,
  });

  final bool sendsReadReceipts;
  final bool allowsRequests;
  final BubbleText bubbleText;

  /// Applied by double-tapping a message.
  final Reaction quickReaction;

  /// Default message lifetime of chats created from now on.
  final Duration? disappearAfter;
  final String about;
  final DateTime? activitySeenAt;

  @override
  List<Object?> get props => [
    sendsReadReceipts,
    allowsRequests,
    bubbleText,
    quickReaction,
    disappearAfter,
    about,
    activitySeenAt,
  ];
}

/// Messaging preferences stored on this device.
class ChatSettingsCubit extends Cubit<ChatSettings> {
  ChatSettingsCubit(this._services) : super(_read(_services));

  final AppServices _services;

  static ChatSettings _read(AppServices s) {
    final p = s.preferences;
    final n = s.namespace;
    final minutes = p.getInt('$n.disappearMinutes') ?? 0;
    return ChatSettings(
      sendsReadReceipts: p.getBool('$n.readReceipts') ?? true,
      allowsRequests: p.getBool('$n.allowRequests') ?? true,
      bubbleText:
          BubbleText.values.asNameMap()[p.getString('$n.bubbleText')] ??
          BubbleText.medium,
      quickReaction:
          Reaction.values.asNameMap()[p.getString('$n.quickReaction')] ??
          Reaction.love,
      disappearAfter: minutes == 0 ? null : Duration(minutes: minutes),
      about: p.getString('$n.about') ?? 'Hey, I am on Chatterbox',
      activitySeenAt: DateTime.tryParse(p.getString('$n.activitySeen') ?? ''),
    );
  }

  void setReadReceipts({required bool on}) =>
      _save(() => _services.preferences.setBool(_key('readReceipts'), on));

  void setAllowsRequests({required bool on}) =>
      _save(() => _services.preferences.setBool(_key('allowRequests'), on));

  void setBubbleText(BubbleText size) => _save(
    () => _services.preferences.setString(_key('bubbleText'), size.name),
  );

  void setQuickReaction(Reaction reaction) => _save(
    () => _services.preferences.setString(_key('quickReaction'), reaction.name),
  );

  void setDisappearAfter(Duration? value) => _save(
    () => _services.preferences.setInt(
      _key('disappearMinutes'),
      value?.inMinutes ?? 0,
    ),
  );

  void setAbout(String value) =>
      _save(() => _services.preferences.setString(_key('about'), value.trim()));

  void markActivitySeen() => _save(
    () => _services.preferences.setString(
      _key('activitySeen'),
      DateTime.now().toIso8601String(),
    ),
  );

  String _key(String name) => '${_services.namespace}.$name';

  /// Preferences update their in-memory copy synchronously.
  void _save(Future<bool> Function() write) {
    write();
    emit(_read(_services));
  }
}

/// Lifetimes offered for disappearing messages.
const lifetimes = <(String, Duration?)>[
  ('Off', null),
  ('1 hour', Duration(hours: 1)),
  ('24 hours', Duration(days: 1)),
  ('7 days', Duration(days: 7)),
  ('90 days', Duration(days: 90)),
];

String lifetimeLabel(Duration? value) => lifetimes
    .firstWhere((l) => l.$2 == value, orElse: () => lifetimes.first)
    .$1;
