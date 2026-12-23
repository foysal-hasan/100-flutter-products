import 'package:pipeline_crm/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/audit.dart';
import '../../domain/contact.dart';
import '../../domain/deal.dart';
import '../../domain/quote.dart';
import '../../domain/team.dart';

/// Use cases that touch several collections. Every change is written to the
/// audit trail under the signed-in user's name.
class SalesDesk {
  SalesDesk.of(BuildContext context)
    : _deals = context.read<CollectionCubit<Deal>>(),
      _activities = context.read<CollectionCubit<Activity>>(),
      _quotes = context.read<CollectionCubit<Quote>>(),
      _contacts = context.read<CollectionCubit<Contact>>(),
      _members = context.read<CollectionCubit<Member>>(),
      _notes = context.read<CollectionCubit<Note>>(),
      _audit = context.read<CollectionCubit<AuditEntry>>(),
      actor = context.read<AccountCubit>().state.user?.name ?? 'You';

  final CollectionCubit<Deal> _deals;
  final CollectionCubit<Activity> _activities;
  final CollectionCubit<Quote> _quotes;
  final CollectionCubit<Contact> _contacts;
  final CollectionCubit<Member> _members;
  final CollectionCubit<Note> _notes;
  final CollectionCubit<AuditEntry> _audit;
  final String actor;

  void log(AuditKind kind, String summary, {String? dealId}) => _audit.add(
    AuditEntry(
      id: newId(),
      kind: kind,
      actor: actor,
      summary: summary,
      at: DateTime.now(),
      dealId: dealId,
    ),
  );

  Future<void> saveDeal(Deal deal) async {
    final before = _deals.byId(deal.id);
    final saved = await (before == null
        ? _deals.add(deal)
        : _deals.update(deal));
    if (!saved) return;
    log(
      AuditKind.deal,
      before == null ? 'Created ${deal.title}' : 'Edited ${deal.title}',
      dealId: deal.id,
    );
  }

  Future<void> moveDeal(
    Deal deal,
    DealStage stage, {
    LossReason? reason,
  }) async {
    if (deal.stage == stage) return;
    final moved = deal.moveTo(stage, DateTime.now(), reason: reason);
    if (!await _deals.update(moved)) return;
    log(AuditKind.deal, switch (stage) {
      DealStage.won => 'Won ${deal.title}',
      DealStage.lost => 'Lost ${deal.title}: ${reason!.label.toLowerCase()}',
      _ when !deal.stage.isOpen => 'Reopened ${deal.title}',
      _ => 'Moved ${deal.title} to ${stage.label}',
    }, dealId: deal.id);
  }

  Future<void> assignDeal(Deal deal, Member member) async {
    if (deal.ownerId == member.id) return;
    if (!await _deals.update(deal.withOwner(member.id))) return;
    log(
      AuditKind.deal,
      'Assigned ${deal.title} to ${nameOf(member)}',
      dealId: deal.id,
    );
  }

  Future<void> deleteDeal(Deal deal) async {
    if (await _deals.remove(deal.id)) {
      log(AuditKind.deal, 'Deleted ${deal.title}');
    }
  }

  Future<void> restoreDeal(Deal deal) async {
    if (await _deals.add(deal)) {
      log(AuditKind.deal, 'Restored ${deal.title}', dealId: deal.id);
    }
  }

  Future<void> addNote(Deal deal, String text) async {
    final now = DateTime.now();
    await _notes.add(
      Note(
        id: newId(),
        dealId: deal.id,
        author: actor,
        text: text.trim(),
        at: now,
      ),
    );
    await _deals.update(deal.touched(now));
  }

  Future<void> saveActivity(Activity activity) async {
    final isNew = _activities.byId(activity.id) == null;
    final saved = await (isNew
        ? _activities.add(activity)
        : _activities.update(activity));
    if (!saved) return;
    log(
      AuditKind.activity,
      '${isNew ? 'Scheduled' : 'Rescheduled'} "${activity.subject}"',
      dealId: activity.dealId,
    );
  }

  /// Completing an activity counts as customer contact for its deal.
  Future<void> completeActivity(Activity activity, String outcome) async {
    final now = DateTime.now();
    if (!await _activities.update(activity.complete(now, outcome: outcome))) {
      return;
    }
    final deal = _deals.byId(activity.dealId);
    if (deal != null) await _deals.update(deal.touched(now));
    log(
      AuditKind.activity,
      'Completed "${activity.subject}"',
      dealId: activity.dealId,
    );
  }

  Future<void> saveQuote(Quote quote) async {
    final isNew = _quotes.byId(quote.id) == null;
    final saved = await (isNew ? _quotes.add(quote) : _quotes.update(quote));
    if (!saved) return;
    log(
      AuditKind.quote,
      '${isNew ? 'Created' : 'Edited'} ${quote.number}',
      dealId: quote.dealId,
    );
  }

  /// Advances a quote. Acceptance sets the deal value to the net total and
  /// marks the deal as won.
  Future<void> setQuoteStatus(Quote quote, QuoteStatus status) async {
    if (!await _quotes.update(quote.copyWith(status: status))) return;
    log(AuditKind.quote, switch (status) {
      QuoteStatus.pending => 'Requested approval of ${quote.number}',
      QuoteStatus.draft => 'Returned ${quote.number} to draft',
      _ => '${quote.number} ${status.label.toLowerCase()}',
    }, dealId: quote.dealId);
    final deal = _deals.byId(quote.dealId);
    if (deal == null || status != QuoteStatus.accepted) return;
    final agreed = deal.withValue(quote.netCents / 100);
    if (deal.stage == DealStage.won) {
      await _deals.update(agreed);
    } else {
      await moveDeal(agreed, DealStage.won);
    }
  }

  Future<void> saveContact(Contact contact) async {
    final isNew = _contacts.byId(contact.id) == null;
    final saved = await (isNew
        ? _contacts.add(contact)
        : _contacts.update(contact));
    if (saved) {
      log(AuditKind.contact, '${isNew ? 'Added' : 'Edited'} ${contact.name}');
    }
  }

  Future<void> setTarget(Member member, double target) async {
    final saved = await _members.update(
      Member(id: member.id, name: member.name, target: target),
    );
    if (saved) {
      log(
        AuditKind.team,
        'Set the target of ${nameOf(member)} to ${Fmt.number(target)}',
      );
    }
  }

  String nameOf(Member member) =>
      member.id == currentMemberId ? actor : member.name;
}

extension UndoMessenger on BuildContext {
  void undoToast(String message, VoidCallback onUndo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            persist: false,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(label: 'Undo', onPressed: onUndo),
          ),
        );
}
