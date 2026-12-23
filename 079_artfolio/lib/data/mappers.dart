import 'package:artfolio/core/core.dart';

import '../domain/gallery.dart';

DateTime _date(Object? value) => DateTime.parse(value! as String);
int _int(Object? value) => (value! as num).toInt();
double _double(Object? value) => (value! as num).toDouble();
List<String> _strings(Object? value) =>
    (value! as List<dynamic>).cast<String>();

abstract final class ArtworkMapper {
  static Artwork fromJson(Json j) => Artwork(
    id: j['id'] as String,
    title: j['title'] as String,
    artistId: j['artistId'] as String,
    recipe: ArtRecipe(
      style: ArtStyle.values.byName(j['style'] as String),
      seed: _int(j['seed']),
      hue: _double(j['hue']),
      density: _double(j['density']),
      contrast: _double(j['contrast']),
      inks: (j['inks'] as List<dynamic>? ?? const []).cast<int>(),
    ),
    createdAt: _date(j['createdAt']),
    statement: j['statement'] as String? ?? '',
    likes: _int(j['likes'] ?? 0),
    isDraft: j['isDraft'] as bool? ?? false,
    parentId: j['parentId'] as String?,
    challengeId: j['challengeId'] as String?,
  );

  static Json toJson(Artwork a) => {
    'id': a.id,
    'title': a.title,
    'artistId': a.artistId,
    'style': a.recipe.style.name,
    'seed': a.recipe.seed,
    'hue': a.recipe.hue,
    'density': a.recipe.density,
    'contrast': a.recipe.contrast,
    'inks': a.recipe.inks,
    'createdAt': a.createdAt.toIso8601String(),
    'statement': a.statement,
    'likes': a.likes,
    'isDraft': a.isDraft,
    'parentId': a.parentId,
    'challengeId': a.challengeId,
  };
}

abstract final class ArtistMapper {
  static Artist fromJson(Json j) => Artist(
    id: j['id'] as String,
    name: j['name'] as String,
    city: j['city'] as String,
    bio: j['bio'] as String,
    followers: _int(j['followers']),
  );

  static Json toJson(Artist a) => {
    'id': a.id,
    'name': a.name,
    'city': a.city,
    'bio': a.bio,
    'followers': a.followers,
  };
}

abstract final class LikeMapper {
  static Like fromJson(Json j) => Like(id: j['id'] as String);
  static Json toJson(Like l) => {'id': l.id};
}

abstract final class FollowMapper {
  static Follow fromJson(Json j) => Follow(id: j['id'] as String);
  static Json toJson(Follow f) => {'id': f.id};
}

abstract final class CommentMapper {
  static Comment fromJson(Json j) => Comment(
    id: j['id'] as String,
    artworkId: j['artworkId'] as String,
    authorId: j['authorId'] as String,
    text: j['text'] as String,
    createdAt: _date(j['createdAt']),
  );

  static Json toJson(Comment c) => {
    'id': c.id,
    'artworkId': c.artworkId,
    'authorId': c.authorId,
    'text': c.text,
    'createdAt': c.createdAt.toIso8601String(),
  };
}

abstract final class FolioMapper {
  static Folio fromJson(Json j) => Folio(
    id: j['id'] as String,
    name: j['name'] as String,
    note: j['note'] as String? ?? '',
    artworkIds: _strings(j['artworkIds']),
  );

  static Json toJson(Folio f) => {
    'id': f.id,
    'name': f.name,
    'note': f.note,
    'artworkIds': f.artworkIds,
  };
}

abstract final class PaletteMapper {
  static ArtPalette fromJson(Json j) => ArtPalette(
    id: j['id'] as String,
    name: j['name'] as String,
    inks: (j['inks'] as List<dynamic>).cast<int>(),
    isMine: j['isMine'] as bool? ?? false,
  );

  static Json toJson(ArtPalette p) => {
    'id': p.id,
    'name': p.name,
    'inks': p.inks,
    'isMine': p.isMine,
  };
}

abstract final class ExhibitionMapper {
  static Exhibition fromJson(Json j) => Exhibition(
    id: j['id'] as String,
    title: j['title'] as String,
    statement: j['statement'] as String,
    curatorId: j['curatorId'] as String,
    wall: _int(j['wall']),
    artworkIds: _strings(j['artworkIds']),
    opensAt: _date(j['opensAt']),
    closesAt: _date(j['closesAt']),
  );

  static Json toJson(Exhibition e) => {
    'id': e.id,
    'title': e.title,
    'statement': e.statement,
    'curatorId': e.curatorId,
    'wall': e.wall,
    'artworkIds': e.artworkIds,
    'opensAt': e.opensAt.toIso8601String(),
    'closesAt': e.closesAt.toIso8601String(),
  };
}

abstract final class ChallengeMapper {
  static Challenge fromJson(Json j) => Challenge(
    id: j['id'] as String,
    title: j['title'] as String,
    brief: j['brief'] as String,
    endsAt: _date(j['endsAt']),
    styles: {for (final s in _strings(j['styles'])) ArtStyle.values.byName(s)},
    hueFrom: (j['hueFrom'] as num?)?.toDouble(),
    hueTo: (j['hueTo'] as num?)?.toDouble(),
    minimumContrast: _double(j['minimumContrast'] ?? 0),
    maximumDensity: _double(j['maximumDensity'] ?? 1),
  );

  static Json toJson(Challenge c) => {
    'id': c.id,
    'title': c.title,
    'brief': c.brief,
    'endsAt': c.endsAt.toIso8601String(),
    'styles': [for (final s in c.styles) s.name],
    'hueFrom': c.hueFrom,
    'hueTo': c.hueTo,
    'minimumContrast': c.minimumContrast,
    'maximumDensity': c.maximumDensity,
  };
}

abstract final class OrderMapper {
  static PrintOrder fromJson(Json j) => PrintOrder(
    id: j['id'] as String,
    artworkId: j['artworkId'] as String,
    size: PrintSize.values.byName(j['size'] as String),
    paper: PrintPaper.values.byName(j['paper'] as String),
    frame: PrintFrame.values.byName(j['frame'] as String),
    quantity: _int(j['quantity']),
    totalCents: _int(j['totalCents']),
    placedAt: _date(j['placedAt']),
    recipient: j['recipient'] as String,
    address: j['address'] as String,
    cancelledAt: j['cancelledAt'] == null ? null : _date(j['cancelledAt']),
  );

  static Json toJson(PrintOrder o) => {
    'id': o.id,
    'artworkId': o.artworkId,
    'size': o.size.name,
    'paper': o.paper.name,
    'frame': o.frame.name,
    'quantity': o.quantity,
    'totalCents': o.totalCents,
    'placedAt': o.placedAt.toIso8601String(),
    'recipient': o.recipient,
    'address': o.address,
    'cancelledAt': o.cancelledAt?.toIso8601String(),
  };
}
