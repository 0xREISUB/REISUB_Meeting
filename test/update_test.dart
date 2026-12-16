import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:v_meeting/app/http.dart';
import 'package:v_meeting/app/version.dart';
import 'package:v_meeting/update/release.dart';
import 'package:v_meeting/update/update_controller.dart';
import 'package:v_meeting/update/update_dialog.dart';
import 'package:v_meeting/update/update_installer.dart';

import 'support/meeting_fakes.dart';

/// Answers each address with what [files] has for its path.
class FilesAdapter implements HttpClientAdapter {
  FilesAdapter(this.files);

  final Map<String, Object> files;
  final asked = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    asked.add(options.uri.path);
    final file = files[options.uri.path];
    if (file == null) return ResponseBody.fromString('not found', 404);
    if (file is List<int>) {
      return ResponseBody.fromBytes(file, 200);
    }
    return ResponseBody.fromString(
      file is String ? file : jsonEncode(file),
      200,
      headers: {
        Headers.contentTypeHeader: [
          file is String ? 'text/plain' : Headers.jsonContentType,
        ],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, Object?> releaseJson(String tag, {List<String> files = const []}) =>
    {
      'tag_name': tag,
      'name': 'REISUB Meeting $tag',
      'html_url': 'https://example.org/releases/$tag',
      'assets': [
        for (final name in files)
          {
            'name': name,
            'browser_download_url': 'https://example.org/download/$name',
            'size': 3,
          },
      ],
    };

class RecordingInstaller extends UpdateInstaller {
  RecordingInstaller() : super(dio: Dio(), quitApp: () async {});

  final downloads = <String>[];
  final installs = <UpdateKind>[];

  @override
  Future<File> download(
    Uri url,
    String name, {
    Uri? checksums,
    void Function(double progress)? onProgress,
    CancelToken? cancel,
  }) async {
    downloads.add(name);
    onProgress?.call(1);
    return File(name);
  }

  @override
  Future<void> install(UpdateKind kind, File file) async => installs.add(kind);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('settings', () {
    test('reads app.env as tool/app_env.py does', () {
      expect(parseEnv('# note\nA=1\n B = "two words" \nC=\nnot a setting\n'), {
        'A': '1',
        'B': 'two words',
        'C': '',
      });
    });

    test('the app is built with app.env, which names the releases', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final feed = await loadUpdateFeed();
      final env = parseEnv(File('app.env').readAsStringSync());
      expect(feed.toString(), env['REISUB_UPDATE_URL']);
    });
  });

  group('versions', () {
    test('compare by number, a "v" and a suffix aside', () {
      expect(parseVersion('v3.1.0'), [3, 1, 0]);
      expect(parseVersion('3.2'), [3, 2, 0]);
      expect(parseVersion('3.10.0-beta'), [3, 10, 0]);
      expect(parseVersion('latest'), isNull);
      expect(compareVersions([3, 10, 0], [3, 9, 9]), greaterThan(0));
      expect(compareVersions([3, 0, 0], [3, 0, 0, 0]), 0);
    });

    test('a release is newer only past this version', () {
      final older = Release.fromJson(releaseJson('v1.0.0'))!;
      final same = Release.fromJson(releaseJson('v$appVersion'))!;
      final newer = Release.fromJson(releaseJson('v99.0.0'))!;
      expect(older.isNewerThan(appVersion), isFalse);
      expect(same.isNewerThan(appVersion), isFalse);
      expect(newer.isNewerThan(appVersion), isTrue);
      expect(newer.versionName, '99.0.0');
    });

    test('files are found by the end of their names, only over https', () {
      final json = releaseJson(
        'v9.0.0',
        files: [
          'reisub-meeting-9.0.0_amd64.deb',
          'reisub-meeting-9.0.0_android-arm.apk',
          'SHA256SUMS',
        ],
      );
      (json['assets']! as List).add({
        'name': 'plain_windows-setup.exe',
        'browser_download_url': 'http://example.org/plain_windows-setup.exe',
      });
      final release = Release.fromJson(json)!;
      expect(
        release.assetEndingWith('_amd64.deb')?.name,
        'reisub-meeting-9.0.0_amd64.deb',
      );
      expect(release.assetEndingWith('_android-x86_64.apk'), isNull);
      expect(release.assetEndingWith('_windows-setup.exe'), isNull);
      expect(release.checksums?.name, 'SHA256SUMS');
      expect(release.page.toString(), 'https://example.org/releases/v9.0.0');
      expect(Release.fromJson({'message': 'Not Found'}), isNull);
    });
  });

  group('looking for updates', () {
    ProviderContainer container(FilesAdapter adapter) {
      final c = ProviderContainer(
        overrides: [
          updateFeedProvider.overrideWith(
            (ref) async => Uri.parse('https://example.org/latest'),
          ),
          dioProvider.overrideWithValue(Dio()..httpClientAdapter = adapter),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('finds a newer version', () async {
      final c = container(FilesAdapter({'/latest': releaseJson('v99.1.0')}));
      final release = await c.read(updateProvider.notifier).check();
      expect(release?.versionName, '99.1.0');
      expect(c.read(updateProvider).available, same(release));
      // Found when asked: nothing offered by itself.
      expect(c.read(updateProvider).announced, isNull);
    });

    test('says when this is the latest', () async {
      final c = container(
        FilesAdapter({'/latest': releaseJson('v$appVersion')}),
      );
      expect(await c.read(updateProvider.notifier).check(), isNull);
      expect(c.read(updateProvider).upToDate, isTrue);
    });

    test('a feed that fails or makes no sense is a failed look', () async {
      final c = container(FilesAdapter({}));
      expect(await c.read(updateProvider.notifier).check(), isNull);
      expect(c.read(updateProvider).failed, isTrue);
    });

    test('a skipped version and the automatic setting are kept', () async {
      final c = container(FilesAdapter({}));
      final release = Release.fromJson(releaseJson('v99.0.0'))!;
      await c.read(updateProvider.notifier).skip(release);
      await c.read(updateProvider.notifier).setAutomatic(false);
      final prefs = await c.read(updatePreferencesProvider.future);
      expect(prefs.skipped, '99.0.0');
      expect(prefs.automatic, isFalse);
    });
  });

  group('downloading', () {
    final bytes = utf8.encode('new app');
    final sum = sha256.convert(bytes).toString();

    test('keeps a file that matches its checksum', () async {
      final installer = UpdateInstaller(
        dio: Dio()
          ..httpClientAdapter = FilesAdapter({
            '/app.deb': bytes,
            '/SHA256SUMS': '$sum  app.deb\n${'0' * 64}  other.apk\n',
          }),
        quitApp: () async {},
      );
      final file = await installer.download(
        Uri.parse('https://example.org/app.deb'),
        'app.deb',
        checksums: Uri.parse('https://example.org/SHA256SUMS'),
      );
      addTearDown(() => file.parent.delete(recursive: true));
      expect(await file.readAsBytes(), bytes);
    });

    test('throws away one that does not', () async {
      final installer = UpdateInstaller(
        dio: Dio()
          ..httpClientAdapter = FilesAdapter({
            '/app.deb': utf8.encode('tampered'),
            '/SHA256SUMS': '$sum  app.deb\n',
          }),
        quitApp: () async {},
      );
      await expectLater(
        installer.download(
          Uri.parse('https://example.org/app.deb'),
          'app.deb',
          checksums: Uri.parse('https://example.org/SHA256SUMS'),
        ),
        throwsA(
          isA<UpdateException>().having(
            (e) => e.failure,
            'failure',
            UpdateFailure.checksum,
          ),
        ),
      );
    });

    test('a file that cannot be had is a failed download', () async {
      final installer = UpdateInstaller(
        dio: Dio()..httpClientAdapter = FilesAdapter({}),
        quitApp: () async {},
      );
      await expectLater(
        installer.download(Uri.parse('https://example.org/x.deb'), 'x.deb'),
        throwsA(isA<UpdateException>()),
      );
    });
  });

  group('the offer', () {
    Future<RecordingInstaller> show(
      WidgetTester tester,
      Release release,
      UpdateTarget target,
    ) async {
      final installer = RecordingInstaller();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [updateInstallerProvider.overrideWithValue(installer)],
          child: localized(
            Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () =>
                      showUpdateDialog(context, release, target: target),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return installer;
    }

    testWidgets('downloads and installs this device\'s file', (tester) async {
      final release = Release.fromJson(
        releaseJson(
          'v99.0.0',
          files: ['r-99.0.0_amd64.deb', 'r-99.0.0_android-arm.apk'],
        ),
      )!;
      final installer = await show(
        tester,
        release,
        const UpdateTarget(UpdateKind.linuxPackage, '_amd64.deb'),
      );
      expect(find.text('99.0.0 sürümü çıktı'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('update-now')));
      await tester.pumpAndSettle();
      expect(installer.downloads, ['r-99.0.0_amd64.deb']);
      expect(installer.installs, [UpdateKind.linuxPackage]);
      expect(find.byKey(const ValueKey('update-dialog')), findsNothing);
    });

    testWidgets('without a file for the device, offers the page', (
      tester,
    ) async {
      final release = Release.fromJson(releaseJson('v99.0.0'))!;
      await show(tester, release, const UpdateTarget(UpdateKind.page));
      expect(find.text('İndirme sayfasını aç'), findsOneWidget);
    });

    testWidgets('a skipped version is remembered', (tester) async {
      final release = Release.fromJson(releaseJson('v99.0.0'))!;
      await show(tester, release, const UpdateTarget(UpdateKind.page));
      await tester.tap(find.byKey(const ValueKey('update-skip')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('update-dialog')), findsNothing);
      expect((await UpdatePreferences.load()).skipped, '99.0.0');
    });
  });
}
