import 'package:flutter/services.dart';

/// The app's setting for updates, read from the app.env the app is built
/// with, so a fork announces its own versions by changing that file:
/// REISUB_UPDATE_URL is the address of the latest release, in the shape
/// GitHub's API gives it (Gitea and Forgejo give the same). Empty, the app
/// looks for no updates. `--dart-define=REISUB_UPDATE_URL=…` overrides it.
Future<Uri?> loadUpdateFeed({AssetBundle? bundle}) async {
  var value = const String.fromEnvironment('REISUB_UPDATE_URL');
  if (value.isEmpty) {
    try {
      final env = await (bundle ?? rootBundle).loadString('app.env');
      value = parseEnv(env)['REISUB_UPDATE_URL'] ?? '';
    } catch (_) {
      return null;
    }
  }
  final uri = Uri.tryParse(value.trim());
  // Only over https: what it names is installed.
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
  return uri;
}

/// KEY=value lines, as tool/app_env.py reads them.
Map<String, String> parseEnv(String text) {
  final values = <String, String>{};
  for (final raw in text.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#') || !line.contains('=')) continue;
    final at = line.indexOf('=');
    var value = line.substring(at + 1).trim();
    if (value.length >= 2 &&
        value[0] == value[value.length - 1] &&
        (value[0] == '"' || value[0] == "'")) {
      value = value.substring(1, value.length - 1);
    }
    values[line.substring(0, at).trim()] = value;
  }
  return values;
}

/// 1.2.3 from "v1.2.3", "1.2" or "1.2.3-beta"; null for anything else.
List<int>? parseVersion(String text) {
  var value = text.trim();
  value = value.replaceFirst(RegExp('^[vV]'), '');
  value = value.split(RegExp(r'[-+ ]')).first;
  final parts = value.split('.');
  if (parts.isEmpty || parts.length > 4) return null;
  final numbers = <int>[];
  for (final part in parts) {
    final number = int.tryParse(part);
    if (number == null || number < 0) return null;
    numbers.add(number);
  }
  while (numbers.length < 3) {
    numbers.add(0);
  }
  return numbers;
}

int compareVersions(List<int> a, List<int> b) {
  for (var i = 0; i < a.length || i < b.length; i++) {
    final x = i < a.length ? a[i] : 0;
    final y = i < b.length ? b[i] : 0;
    if (x != y) return x.compareTo(y);
  }
  return 0;
}

/// A file of a release.
class ReleaseAsset {
  const ReleaseAsset({required this.name, required this.url, this.size});

  final String name;
  final Uri url;
  final int? size;
}

/// A published version.
class Release {
  const Release({
    required this.tag,
    required this.version,
    required this.assets,
    this.title,
    this.page,
  });

  final String tag;
  final List<int> version;
  final String? title;

  /// Where people read about it.
  final Uri? page;
  final List<ReleaseAsset> assets;

  /// "3.1.0" for the tag "v3.1.0".
  String get versionName => tag.replaceFirst(RegExp('^[vV]'), '');

  /// What the feed said, or null when it does not name a version.
  static Release? fromJson(Object? json) {
    if (json is! Map) return null;
    final tag = json['tag_name'];
    if (tag is! String) return null;
    final version = parseVersion(tag);
    if (version == null) return null;
    final assets = <ReleaseAsset>[];
    final list = json['assets'];
    if (list is List) {
      for (final item in list) {
        if (item is! Map) continue;
        final name = item['name'];
        final url = Uri.tryParse('${item['browser_download_url']}');
        if (name is! String || url == null || url.scheme != 'https') continue;
        final size = item['size'];
        assets.add(
          ReleaseAsset(name: name, url: url, size: size is int ? size : null),
        );
      }
    }
    final page = json['html_url'];
    final title = json['name'];
    return Release(
      tag: tag,
      version: version,
      assets: assets,
      title: title is String && title.trim().isNotEmpty ? title : null,
      page: page is String ? Uri.tryParse(page) : null,
    );
  }

  bool isNewerThan(String current) {
    final mine = parseVersion(current);
    return mine == null || compareVersions(version, mine) > 0;
  }

  ReleaseAsset? assetEndingWith(String suffix) {
    for (final asset in assets) {
      if (asset.name.toLowerCase().endsWith(suffix)) return asset;
    }
    return null;
  }

  /// The release's checksum list, as tool/package_deb.py writes it.
  ReleaseAsset? get checksums {
    for (final asset in assets) {
      if (asset.name.toUpperCase() == 'SHA256SUMS') return asset;
    }
    return null;
  }
}
