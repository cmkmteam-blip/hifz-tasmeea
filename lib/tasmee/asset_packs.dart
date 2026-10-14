import 'package:flutter/services.dart';

/// Google Play on-demand asset packs (PLAN 11.3). The recitation model and the
/// reciter audio are not in the base app: Google Play downloads a pack only
/// when the student asks for it. The app itself has no internet permission.
///
/// Builds that do not come from Google Play (a sideloaded APK, a debug run)
/// have no packs: [location] returns null and [fetch] throws.
abstract final class AssetPacks {
  static const modelPack = 'model_pack';
  static const audioPack = 'audio_pack';

  static const _channel = MethodChannel('org.hifztasmeea.app/asset_packs');

  /// The folder of an installed pack, or null when it is not installed.
  static Future<String?> location(String pack) async {
    try {
      return await _channel.invokeMethod<String>('location', pack);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Downloads the pack through Google Play and returns its folder.
  /// Throws [PlatformException] when Play cannot deliver it.
  static Future<String> fetch(String pack) async {
    final path = await _channel.invokeMethod<String>('fetch', pack);
    if (path == null) {
      throw PlatformException(code: 'pack', message: 'No folder for $pack.');
    }
    return path;
  }
}
