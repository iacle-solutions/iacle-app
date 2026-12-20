import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pistisai/brand/brand_config.dart';
import 'package:pistisai/brand/brand_yaml.dart';

import '../../tool/brand_emit.dart';

/// #84: after an upstream sync, a white-label bake must not leave upstream
/// identity in the native metadata that `tool/brand.sh` patches (AppStream,
/// macOS bundle id and product, Windows scheme helper) or in the legal pages'
/// chrome (title, description, heading, date line).
BrandConfig _load(String id) =>
    parseBrandYaml(File('brand/$id/brand.yaml').readAsStringSync());

/// The tracked source, as the bake reads it, so the test does not depend on
/// which brand was baked into the working tree.
String _read(String path) {
  final result = Process.runSync('git', ['show', 'HEAD:$path']);
  return result.exitCode == 0
      ? result.stdout as String
      : File(path).readAsStringSync();
}

void main() {
  final iacle = _load('iacle');
  final pistisai = _load('pistisai');

  group('AppStream metainfo URLs', () {
    final source = _read('linux/com.Pistisai.Pistisai.metainfo.xml');

    test('follow the brand repository, not upstream', () {
      final out = applyMetainfo(source, iacle);
      expect(out.toLowerCase(), isNot(contains('pistisai')));
      expect(
        out,
        contains(
          '<url type="homepage">https://github.com/iacle-solutions/iacle-app</url>',
        ),
      );
      expect(
        out,
        contains(
          '<url type="bugtracker">https://github.com/iacle-solutions/iacle-app/issues</url>',
        ),
      );
      expect(
        out,
        contains(
          '<url type="help">https://github.com/iacle-solutions/iacle-app/blob/main/README.md</url>',
        ),
      );
    });

    test('are unchanged for the upstream brand', () {
      final out = applyMetainfo(source, pistisai);
      expect(out, contains('https://github.com/pistisAI/pistisai-app/issues'));
    });
  });

  group('macOS identity', () {
    test('AppInfo.xcconfig carries the brand bundle id', () {
      final out = applyMacAppInfo(
        _read('macos/Runner/Configs/AppInfo.xcconfig'),
        iacle,
      );
      expect(out, contains('PRODUCT_BUNDLE_IDENTIFIER = app.iacle.iacle\n'));
      expect(out, isNot(contains('pistisai')));
    });

    test('project.pbxproj uses brand bundle id, app and executable', () {
      final out = applyMacProject(
        _read('macos/Runner.xcodeproj/project.pbxproj'),
        iacle,
      );
      expect(out.toLowerCase(), isNot(contains('pistisai')));
      expect(out, contains('app.iacle.iacle.RunnerTests'));
      expect(out, contains('IAClé.app'));
    });

    test('Runner.xcscheme names the brand app', () {
      final out = applyMacScheme(
        _read('macos/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme'),
        iacle,
      );
      expect(out.toLowerCase(), isNot(contains('pistisai')));
      expect(out, contains('BuildableName = "iacle.app"'));
    });

    test('upstream brand output is byte-identical to the tracked files', () {
      for (final entry in {
        'macos/Runner/Configs/AppInfo.xcconfig': applyMacAppInfo,
        'macos/Runner.xcodeproj/project.pbxproj': applyMacProject,
        'macos/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme':
            applyMacScheme,
      }.entries) {
        final source = _read(entry.key);
        expect(entry.value(source, pistisai), source, reason: entry.key);
      }
    });
  });

  group('Windows scheme helper', () {
    test('registers the brand url scheme and binary', () {
      final out = applyWindowsSchemeReg(
        _read('windows/register_scheme.reg'),
        iacle,
      );
      expect(out.toLowerCase(), isNot(contains('pistisai')));
      expect(out, contains(r'[HKEY_CURRENT_USER\Software\Classes\iacle]'));
      expect(out, contains('@="URL:IAClé Protocol"'));
      expect(out, contains('iacle.exe,0'));
    });
  });

  group('legal page chrome', () {
    test('French brand gets French title, description, heading, date', () {
      for (final kind in LegalPageKind.values) {
        final html = renderLegalPage('.', kind: kind, brand: iacle);
        final bodyAt = html.indexOf('<body>');
        final head = html.substring(0, bodyAt);
        // Heading and date line sit right after <body>, before the body text.
        final header = html.substring(bodyAt, html.indexOf('<h2', bodyAt));
        expect(head, isNot(contains('Privacy Policy')));
        expect(head, isNot(contains('Terms of Service')));
        expect(header, isNot(contains('Last updated')));
        expect(header, isNot(contains('Privacy Policy')));
        expect(header, isNot(contains('Terms of Service')));
        expect(header, contains('Dernière mise à jour'));
      }
      final privacy = renderLegalPage(
        '.',
        kind: LegalPageKind.privacy,
        brand: iacle,
      );
      expect(
        privacy,
        contains('<title>Politique de confidentialité — IAClé</title>'),
      );
    });

    test('each French legal page has exactly one <h1>', () {
      for (final kind in LegalPageKind.values) {
        final html = renderLegalPage('.', kind: kind, brand: iacle);
        expect(RegExp(r'<h1[ >]').allMatches(html).length, 1, reason: '$kind');
      }
    });

    test('English brand keeps the English chrome', () {
      final html = renderLegalPage(
        '.',
        kind: LegalPageKind.privacy,
        brand: pistisai,
      );
      expect(html, contains('<title>Privacy Policy — Pistisai</title>'));
      expect(html, contains('Last updated'));
    });
  });
}
