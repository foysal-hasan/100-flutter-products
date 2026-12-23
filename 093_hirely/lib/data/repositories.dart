import 'package:hirely/core/core.dart';

import '../domain/company.dart';
import '../domain/conversation.dart';
import '../domain/document.dart';
import '../domain/interview.dart';
import '../domain/job.dart';
import '../domain/job_filter.dart';

List<String> _strings(Object? value) => (value as List<dynamic>).cast<String>();

RestRepository<Job> jobRepository(ApiClient api) => RestRepository<Job>(
  api: api,
  path: '/jobs',
  fromJson: (j) => Job(
    id: j['id'] as String,
    title: j['title'] as String,
    companyId: j['companyId'] as String,
    company: j['company'] as String,
    location: j['location'] as String,
    remote: j['remote'] as bool,
    type: JobType.values.byName(j['type'] as String),
    field: JobField.values.byName(j['field'] as String),
    level: Level.values.byName(j['level'] as String),
    salaryMin: j['salaryMin'] as int,
    salaryMax: j['salaryMax'] as int,
    posted: DateTime.parse(j['posted'] as String),
    closes: DateTime.parse(j['closes'] as String),
    about: j['about'] as String,
    requirements: _strings(j['requirements']),
    skills: _strings(j['skills']),
    benefits: _strings(j['benefits']),
    questions: _strings(j['questions']),
  ),
  toJson: (j) => {
    'id': j.id,
    'title': j.title,
    'companyId': j.companyId,
    'company': j.company,
    'location': j.location,
    'remote': j.remote,
    'type': j.type.name,
    'field': j.field.name,
    'level': j.level.name,
    'salaryMin': j.salaryMin,
    'salaryMax': j.salaryMax,
    'posted': j.posted.toIso8601String(),
    'closes': j.closes.toIso8601String(),
    'about': j.about,
    'requirements': j.requirements,
    'skills': j.skills,
    'benefits': j.benefits,
    'questions': j.questions,
  },
);

RestRepository<SavedJob> savedJobRepository(ApiClient api) =>
    RestRepository<SavedJob>(
      api: api,
      path: '/saved_jobs',
      fromJson: (j) => SavedJob(
        id: j['id'] as String,
        at: DateTime.parse(j['at'] as String),
      ),
      toJson: (s) => {'id': s.id, 'at': s.at.toIso8601String()},
    );

RestRepository<SavedSearch> savedSearchRepository(ApiClient api) =>
    RestRepository<SavedSearch>(
      api: api,
      path: '/saved_searches',
      fromJson: (j) => SavedSearch(
        id: j['id'] as String,
        name: j['name'] as String,
        lastSeen: DateTime.parse(j['lastSeen'] as String),
        alerts: j['alerts'] as bool,
        filter: JobFilter(
          query: j['query'] as String? ?? '',
          type: JobType.values.asNameMap()[j['type']],
          field: JobField.values.asNameMap()[j['field']],
          level: Level.values.asNameMap()[j['level']],
          remoteOnly: j['remoteOnly'] as bool? ?? false,
          minSalary: j['minSalary'] as int? ?? 0,
        ),
      ),
      toJson: (s) => {
        'id': s.id,
        'name': s.name,
        'lastSeen': s.lastSeen.toIso8601String(),
        'alerts': s.alerts,
        'query': s.filter.query,
        'type': s.filter.type?.name,
        'field': s.filter.field?.name,
        'level': s.filter.level?.name,
        'remoteOnly': s.filter.remoteOnly,
        'minSalary': s.filter.minSalary,
      },
    );

RestRepository<Company> companyRepository(ApiClient api) =>
    RestRepository<Company>(
      api: api,
      path: '/companies',
      fromJson: (j) => Company(
        id: j['id'] as String,
        name: j['name'] as String,
        industry: j['industry'] as String,
        city: j['city'] as String,
        employees: j['employees'] as String,
        founded: j['founded'] as int,
        about: j['about'] as String,
      ),
      toJson: (c) => {
        'id': c.id,
        'name': c.name,
        'industry': c.industry,
        'city': c.city,
        'employees': c.employees,
        'founded': c.founded,
        'about': c.about,
      },
    );

RestRepository<Review> reviewRepository(ApiClient api) =>
    RestRepository<Review>(
      api: api,
      path: '/reviews',
      fromJson: (j) => Review(
        id: j['id'] as String,
        companyId: j['companyId'] as String,
        role: j['role'] as String,
        rating: j['rating'] as int,
        pros: j['pros'] as String,
        cons: j['cons'] as String,
        at: DateTime.parse(j['at'] as String),
        isMine: j['isMine'] as bool? ?? false,
      ),
      toJson: (r) => {
        'id': r.id,
        'companyId': r.companyId,
        'role': r.role,
        'rating': r.rating,
        'pros': r.pros,
        'cons': r.cons,
        'at': r.at.toIso8601String(),
        'isMine': r.isMine,
      },
    );

RestRepository<Follow> followRepository(ApiClient api) =>
    RestRepository<Follow>(
      api: api,
      path: '/follows',
      fromJson: (j) => Follow(id: j['id'] as String),
      toJson: (f) => {'id': f.id},
    );

RestRepository<Interview> interviewRepository(ApiClient api) =>
    RestRepository<Interview>(
      api: api,
      path: '/interviews',
      fromJson: (j) => Interview(
        id: j['id'] as String,
        applicationId: j['applicationId'] as String,
        kind: InterviewKind.values.byName(j['kind'] as String),
        start: DateTime.parse(j['start'] as String),
        minutes: j['minutes'] as int,
        place: j['place'] as String,
        done: (j['done'] as List<dynamic>).cast<int>().toSet(),
      ),
      toJson: (i) => {
        'id': i.id,
        'applicationId': i.applicationId,
        'kind': i.kind.name,
        'start': i.start.toIso8601String(),
        'minutes': i.minutes,
        'place': i.place,
        'done': i.done.toList(),
      },
    );

RestRepository<Document> documentRepository(ApiClient api) =>
    RestRepository<Document>(
      api: api,
      path: '/documents',
      fromJson: (j) => Document(
        id: j['id'] as String,
        kind: DocumentKind.values.byName(j['kind'] as String),
        name: j['name'] as String,
        body: j['body'] as String,
        updated: DateTime.parse(j['updated'] as String),
      ),
      toJson: (d) => {
        'id': d.id,
        'kind': d.kind.name,
        'name': d.name,
        'body': d.body,
        'updated': d.updated.toIso8601String(),
      },
    );

RestRepository<Conversation> conversationRepository(ApiClient api) =>
    RestRepository<Conversation>(
      api: api,
      path: '/conversations',
      fromJson: (j) => Conversation(
        id: j['id'] as String,
        jobId: j['jobId'] as String,
        person: j['person'] as String,
        title: j['title'] as String,
        unread: j['unread'] as int? ?? 0,
        messages: [
          for (final m in (j['messages'] as List<dynamic>).cast<Json>())
            ChatMessage(
              m['text'] as String,
              DateTime.parse(m['at'] as String),
              mine: m['mine'] as bool,
            ),
        ],
      ),
      toJson: (c) => {
        'id': c.id,
        'jobId': c.jobId,
        'person': c.person,
        'title': c.title,
        'unread': c.unread,
        'messages': [
          for (final m in c.messages)
            {'text': m.text, 'at': m.at.toIso8601String(), 'mine': m.mine},
        ],
      },
    );
