import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/app/home_shell.dart';

/// Goldens are rendered on Windows, where the reference images were made;
/// other systems rasterize text slightly differently (about 4 % of pixels).
///
/// - Windows: compared exactly. A golden that does not exist yet is
///   written and the test passes (new screens get their reference on the
///   first Windows run; commit it).
/// - Elsewhere (Linux CI, cloud sessions): every screen is still built and
///   rendered, so layout errors and exceptions fail as usual, but the image
///   is written under `build/golden_preview/` instead of compared.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final base = goldenFileComparator;
  if (base is LocalFileComparator && !autoUpdateGoldenFiles) {
    goldenFileComparator =
        Platform.isWindows ? _CreateMissing(base) : _Preview(base.basedir);
  }
  HomeShell.trackUsage = false;
  await testMain();
}

class _CreateMissing extends GoldenFileComparator {
  _CreateMissing(this._inner);
  final LocalFileComparator _inner;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final file = File.fromUri(_inner.basedir.resolveUri(golden));
    if (!file.existsSync()) {
      await _inner.update(golden, imageBytes);
      return true;
    }
    return _inner.compare(imageBytes, golden);
  }

  @override
  Future<void> update(Uri golden, Uint8List imageBytes) =>
      _inner.update(golden, imageBytes);

  @override
  Uri getTestUri(Uri key, int? version) => _inner.getTestUri(key, version);
}

class _Preview extends GoldenFileComparator {
  _Preview(this._basedir);
  final Uri _basedir;

  File _out(Uri golden) {
    final abs = File.fromUri(_basedir.resolveUri(golden)).absolute.path;
    final root = Directory.current.absolute.path;
    final rel =
        abs.startsWith(root) ? abs.substring(root.length + 1) : golden.path;
    return File('$root/build/golden_preview/${rel.replaceAll('../', '')}');
  }

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final f = _out(golden);
    await f.parent.create(recursive: true);
    await f.writeAsBytes(imageBytes);
    return true;
  }

  @override
  Future<void> update(Uri golden, Uint8List imageBytes) =>
      compare(imageBytes, golden);
}
