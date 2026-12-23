import 'package:flutter/services.dart';
import 'package:petpals/core/core.dart';

import '../domain/application.dart';
import '../domain/care.dart';
import '../domain/people.dart';
import '../domain/pet.dart';
import 'pet_scope.dart';

/// User actions shared by several screens.
extension PetActions on BuildContext {
  CollectionCubit<Pet> get _pets => read();
  CollectionCubit<CareTask> get _tasks => read();
  CollectionCubit<CareRecord> get _records => read();
  CollectionCubit<Bond> get _bonds => read();

  void toggleFavourite(Pet pet) =>
      _pets.update(pet.copyWith(favourite: !pet.favourite));

  /// Finishes [task]: files a record and plans the next date.
  void completeTask(CareTask task, {double cost = 0}) {
    final tasks = _tasks;
    final records = _records;
    final now = DateTime.now();
    final record = recordOf(task, newId(), now, cost: cost);
    final due = nextDue(task, now);
    records.add(record);
    due == null ? tasks.remove(task.id) : tasks.update(task.copyWith(due: due));
    showUndo(
      ScaffoldMessenger.of(this),
      due == null
          ? '${task.title} done'
          : 'Done. Next time ${Fmt.dayMonth(due)}.',
      () {
        records.remove(record.id);
        due == null ? tasks.add(task) : tasks.update(task);
      },
    );
  }

  void postponeTask(CareTask task, int days) {
    final tasks = _tasks;
    final base = task.due.isBefore(DateTime.now()) ? DateTime.now() : task.due;
    tasks.update(
      task.copyWith(due: DateTime(base.year, base.month, base.day + days)),
    );
    showUndo(
      ScaffoldMessenger.of(this),
      'Moved by $days ${days == 1 ? 'day' : 'days'}',
      () => tasks.update(task),
    );
  }

  void deleteTask(CareTask task) {
    final tasks = _tasks..remove(task.id);
    showUndo(
      ScaffoldMessenger.of(this),
      'Reminder deleted',
      () => tasks.add(task),
    );
  }

  void deleteRecord(CareRecord record) {
    final records = _records..remove(record.id);
    showUndo(
      ScaffoldMessenger.of(this),
      'Record deleted',
      () => records.add(record),
    );
  }

  void deleteWeight(WeighIn item) {
    final cubit = read<CollectionCubit<WeighIn>>()..remove(item.id);
    showUndo(
      ScaffoldMessenger.of(this),
      'Weigh-in deleted',
      () => cubit.add(item),
    );
  }

  /// Moves an approved pet into the family with a first care plan.
  void bringHome(AdoptionApplication application, Pet pet) {
    final now = DateTime.now();
    read<CollectionCubit<AdoptionApplication>>().update(
      application.copyWith(isAdopted: true, closedAt: () => now),
    );
    _pets.update(pet.copyWith(owned: true, since: now, favourite: false));
    for (final task in welcomePlan(pet, now, newId)) {
      _tasks.add(task);
    }
    HapticFeedback.mediumImpact();
  }

  Future<void> withdraw(AdoptionApplication application, Pet pet) async {
    final cubit = read<CollectionCubit<AdoptionApplication>>();
    final confirmed = await confirm(
      title: 'Withdraw for ${pet.name}?',
      message: 'The shelter gives your place to the next family.',
      action: 'Withdraw',
    );
    if (!confirmed || !mounted) return;
    cubit.update(application.copyWith(closedAt: DateTime.now));
    showUndo(
      ScaffoldMessenger.of(this),
      'Application withdrawn',
      () => cubit.update(application),
    );
  }

  Future<void> copyText(String text, String message) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) toast(message);
  }

  void resolveAlert(PetAlert alert) {
    final cubit = read<CollectionCubit<PetAlert>>()
      ..update(alert.copyWith(resolvedAt: DateTime.now));
    showUndo(
      ScaffoldMessenger.of(this),
      alert.isLost ? 'Home again. So happy for you!' : 'Marked as solved',
      () => cubit.update(alert),
    );
  }

  void deleteSighting(Sighting sighting) {
    final cubit = read<CollectionCubit<Sighting>>()..remove(sighting.id);
    showUndo(
      ScaffoldMessenger.of(this),
      'Message deleted',
      () => cubit.add(sighting),
    );
  }

  void setBond(Member member, BondKind kind, {required bool on}) {
    if (on) {
      if (kind == BondKind.block && readPets().isMuted(member.id)) {
        _bonds.remove('mute_${member.id}');
      }
      _bonds.add(Bond(memberId: member.id, kind: kind, since: DateTime.now()));
    } else {
      _bonds.remove('${kind.name}_${member.id}');
    }
    final name = member.name;
    toast(switch ((kind, on)) {
      (BondKind.mute, true) => '$name is muted',
      (BondKind.mute, false) => '$name is no longer muted',
      (BondKind.block, true) => '$name is blocked',
      (BondKind.block, false) => '$name is unblocked',
    });
  }

  Future<void> confirmBlock(Member member) async {
    final confirmed = await confirm(
      title: 'Block ${member.name}?',
      message: 'You will not see their alerts or messages. They are not told.',
      action: 'Block',
    );
    if (confirmed && mounted) setBond(member, BondKind.block, on: true);
  }

  void fileReport(Report report) {
    read<CollectionCubit<Report>>().add(report);
    toast('Thanks. Our safety team will take a look.');
  }
}
