import 'package:hirely/core/core.dart';

import '../../domain/application.dart';
import '../../domain/conversation.dart';
import '../../domain/interview.dart';
import '../../domain/job.dart';
import '../../domain/profile.dart';

/// Reads used across pages.
extension CareerContext on BuildContext {
  /// The single profile record, or an empty one before it loads.
  Profile get profile =>
      watch<CollectionCubit<Profile>>().items.firstOrNull ??
      const Profile(id: 'me');

  Job? job(String id) => watch<CollectionCubit<Job>>().byId(id);
}

/// Use cases that touch several collections.
class CareerDesk {
  CareerDesk.of(BuildContext context)
    : _applications = context.read<CollectionCubit<Application>>(),
      _interviews = context.read<CollectionCubit<Interview>>(),
      _conversations = context.read<CollectionCubit<Conversation>>(),
      _profiles = context.read<CollectionCubit<Profile>>(),
      _saved = context.read<CollectionCubit<SavedJob>>();

  final CollectionCubit<Application> _applications;
  final CollectionCubit<Interview> _interviews;
  final CollectionCubit<Conversation> _conversations;
  final CollectionCubit<Profile> _profiles;
  final CollectionCubit<SavedJob> _saved;

  Future<bool> saveProfile(Profile profile) =>
      _profiles.byId(profile.id) == null
      ? _profiles.add(profile)
      : _profiles.update(profile);

  void toggleSaved(Job job) => _saved.byId(job.id) == null
      ? _saved.add(SavedJob(id: job.id, at: DateTime.now()))
      : _saved.remove(job.id);

  Future<bool> apply(Application application) async {
    final sent = await _applications.add(application);
    if (sent && _saved.byId(application.jobId) != null) {
      await _saved.remove(application.jobId);
    }
    return sent;
  }

  Future<void> move(Application application, ApplicationStatus status) =>
      _applications.update(application.moveTo(status, DateTime.now()));

  Future<void> restore(Application application) =>
      _applications.update(application);

  Future<void> addNote(Application application, String text) => _applications
      .update(application.addEvent(text.trim(), DateTime.now(), isNote: true));

  Future<void> saveOffer(Application application, Offer offer) =>
      _applications.update(application.withOffer(offer, DateTime.now()));

  /// Saves the interview and moves the application to the interview stage.
  Future<void> saveInterview(Interview interview) async {
    final isNew = _interviews.byId(interview.id) == null;
    final saved = await (isNew
        ? _interviews.add(interview)
        : _interviews.update(interview));
    final application = _applications.byId(interview.applicationId);
    if (!saved || application == null) return;
    final now = DateTime.now();
    final when =
        '${Fmt.weekday(interview.start)}, ${Fmt.time(interview.start)}';
    final noted = application.addEvent(
      '${isNew ? 'Interview booked for' : 'Interview moved to'} $when',
      now,
    );
    final early =
        application.status == ApplicationStatus.applied ||
        application.status == ApplicationStatus.reviewing;
    await _applications.update(
      early ? noted.moveTo(ApplicationStatus.interview, now) : noted,
    );
  }

  Future<void> removeInterview(Interview interview) async {
    await _interviews.remove(interview.id);
  }

  Future<void> send(Conversation conversation, String text) async {
    final sent = conversation.add(
      ChatMessage(text.trim(), DateTime.now(), mine: true),
    );
    await _conversations.update(sent);
  }

  void markRead(Conversation conversation) {
    if (conversation.unread > 0) _conversations.update(conversation.read());
  }

  Conversation? conversationFor(String jobId) =>
      _conversations.items.where((c) => c.jobId == jobId).firstOrNull;
}
