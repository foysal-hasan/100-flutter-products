import 'package:hirely/core/core.dart';

import '../domain/application.dart';
import '../domain/profile.dart';

RestRepository<Profile> profileRepository(ApiClient api) =>
    RestRepository<Profile>(
      api: api,
      path: '/profile',
      fromJson: (j) => Profile(
        id: j['id'] as String,
        headline: j['headline'] as String,
        location: j['location'] as String,
        about: j['about'] as String,
        skills: (j['skills'] as List<dynamic>).cast<String>(),
        education: j['education'] as String,
        desiredSalary: j['desiredSalary'] as int,
        openToRemote: j['openToRemote'] as bool,
        experience: [
          for (final e in (j['experience'] as List<dynamic>).cast<Json>())
            Experience(
              id: e['id'] as String,
              title: e['title'] as String,
              company: e['company'] as String,
              start: DateTime.parse(e['start'] as String),
              end: e['end'] == null ? null : DateTime.parse(e['end'] as String),
              summary: e['summary'] as String? ?? '',
            ),
        ],
      ),
      toJson: (p) => {
        'id': p.id,
        'headline': p.headline,
        'location': p.location,
        'about': p.about,
        'skills': p.skills,
        'education': p.education,
        'desiredSalary': p.desiredSalary,
        'openToRemote': p.openToRemote,
        'experience': [
          for (final e in p.experience)
            {
              'id': e.id,
              'title': e.title,
              'company': e.company,
              'start': e.start.toIso8601String(),
              'end': e.end?.toIso8601String(),
              'summary': e.summary,
            },
        ],
      },
    );

RestRepository<Application> applicationRepository(ApiClient api) =>
    RestRepository<Application>(
      api: api,
      path: '/applications',
      fromJson: (j) {
        final offer = j['offer'] as Json?;
        return Application(
          id: j['id'] as String,
          jobId: j['jobId'] as String,
          date: DateTime.parse(j['date'] as String),
          status: ApplicationStatus.values.byName(j['status'] as String),
          documentId: j['documentId'] as String?,
          letter: j['letter'] as String? ?? '',
          answers: (j['answers'] as Json? ?? const {}).cast<String, String>(),
          events: [
            for (final e in (j['events'] as List<dynamic>).cast<Json>())
              ApplicationEvent(
                DateTime.parse(e['at'] as String),
                e['text'] as String,
                isNote: e['isNote'] as bool? ?? false,
              ),
          ],
          offer: offer == null
              ? null
              : Offer(
                  base: offer['base'] as int,
                  bonusPercent: offer['bonusPercent'] as int,
                  holidays: offer['holidays'] as int,
                  officeDays: offer['officeDays'] as int,
                  replyBy: DateTime.parse(offer['replyBy'] as String),
                ),
        );
      },
      toJson: (a) => {
        'id': a.id,
        'jobId': a.jobId,
        'date': a.date.toIso8601String(),
        'status': a.status.name,
        'documentId': a.documentId,
        'letter': a.letter,
        'answers': a.answers,
        'events': [
          for (final e in a.events)
            {'at': e.at.toIso8601String(), 'text': e.text, 'isNote': e.isNote},
        ],
        'offer': a.offer == null
            ? null
            : {
                'base': a.offer!.base,
                'bonusPercent': a.offer!.bonusPercent,
                'holidays': a.offer!.holidays,
                'officeDays': a.offer!.officeDays,
                'replyBy': a.offer!.replyBy.toIso8601String(),
              },
      },
    );
