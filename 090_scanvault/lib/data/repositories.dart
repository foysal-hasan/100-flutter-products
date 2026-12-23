import 'package:scanvault/core/core.dart';

import '../domain/document.dart';
import '../domain/folder.dart';
import '../domain/signature.dart';
import 'mappers.dart';

/// Repositories for every collection the app stores.
abstract final class Repositories {
  static RestRepository<Folder> folders(ApiClient api) => RestRepository(
    api: api,
    path: '/folders',
    fromJson: folderFromJson,
    toJson: folderToJson,
  );

  static RestRepository<ScanDocument> documents(ApiClient api) =>
      RestRepository(
        api: api,
        path: '/documents',
        fromJson: documentFromJson,
        toJson: documentToJson,
      );

  static RestRepository<Signature> signatures(ApiClient api) => RestRepository(
    api: api,
    path: '/signatures',
    fromJson: signatureFromJson,
    toJson: signatureToJson,
  );
}
