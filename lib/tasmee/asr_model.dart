import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart' show rootBundle;

/// The recitation model (PLAN 11.1): Muno459/fastconformer-quran, q8 ONNX
/// (the file carries NeMo CTC metadata; onnxruntime ignores it).
/// Licence NPL-1.1 (Quran-Lab No-Profit License): the model file, tokens and
/// LICENSE travel together and the app is never monetized.
const asrModelFileName = 'model.q8.sherpa.onnx';
const asrTokensFileName = 'tokens.txt';
const asrLicenseFileName = 'LICENSE-NPL-1.1.txt';

/// SHA-256 of the model file the app accepts (`tools/asr_candidates/
/// muno459/sherpa/model.q8.sherpa.onnx`, 131,801,910 bytes).
const asrModelSha256 =
    '87d25ba57f35192c55aaf5e7c15362afefc5f72dd74f0bf5088810e4190f3288';

/// The model inside the on-demand model pack (PLAN 11.3). Copied into the app
/// by tools/prepare_asr_asset.sh; git ignores the file itself.
const asrModelPackPath = 'asr/model.q8.onnx';
const asrTokensAsset = 'assets/asr/tokens.txt';
const asrLicenseAsset = 'assets/asr/LICENSE-NPL-1.1.txt';

enum AsrModelError { wrongFile, hashMismatch, notDownloaded }

class AsrModelException implements Exception {
  const AsrModelException(this.error);
  final AsrModelError error;

  @override
  String toString() => 'AsrModelException(${error.name})';
}

/// The installed model folder (PLAN 11.3, sideload path: Settings → import
/// the model file, verified by SHA-256). The app never downloads it.
class AsrModelStore {
  AsrModelStore(this.root);

  final Directory root;

  File get model => File('${root.path}/$asrModelFileName');
  File get tokens => File('${root.path}/$asrTokensFileName');
  File get license => File('${root.path}/$asrLicenseFileName');

  Future<bool> isInstalled() async =>
      await model.exists() && await tokens.exists() && await license.exists();

  /// The default path: copies the model from the downloaded pack folder
  /// [packFolder] into [root], checks its SHA-256 on the phone before it is
  /// used, then writes the tokens and licence. A file that fails the check is
  /// deleted and never used.
  Future<void> installBundled(String packFolder) async {
    final source = File('$packFolder/$asrModelPackPath');
    if (!await source.exists()) {
      throw const AsrModelException(AsrModelError.notDownloaded);
    }
    await root.create(recursive: true);
    final part = File('${model.path}.part');
    await source.copy(part.path);
    final digest = await sha256.bind(part.openRead()).first;
    if (digest.toString() != asrModelSha256) {
      await part.delete();
      throw const AsrModelException(AsrModelError.hashMismatch);
    }
    await part.rename(model.path);
    await tokens.writeAsString(await rootBundle.loadString(asrTokensAsset));
    await license.writeAsString(await rootBundle.loadString(asrLicenseAsset));
  }

  /// Sideload option (kept in code; hidden in this build): checks [source]
  /// against [asrModelSha256], then copies it in with the bundled tokens and
  /// licence. Throws [AsrModelException] on a wrong file.
  Future<void> installFrom(File source) async {
    if (!source.path.toLowerCase().endsWith('.onnx')) {
      throw const AsrModelException(AsrModelError.wrongFile);
    }
    final digest = await sha256.bind(source.openRead()).first;
    if (digest.toString() != asrModelSha256) {
      throw const AsrModelException(AsrModelError.hashMismatch);
    }
    await root.create(recursive: true);
    await source.copy(model.path);
    await tokens.writeAsString(await rootBundle.loadString(asrTokensAsset));
    await license.writeAsString(await rootBundle.loadString(asrLicenseAsset));
  }

  Future<void> remove() async {
    if (await root.exists()) await root.delete(recursive: true);
  }
}
