// Last updated: 2026-12-10
import 'dart:typed_data';

import 'package:dynamic_cached_fonts/src/utils.dart';
import 'package:flutter_cache_manager/file.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Utils.sanitizeUrl', () {
    test('removes reserved characters and keeps letters digits dot underscore dash', () {
      expect(Utils.sanitizeUrl('https://fonts.example.com/a b/Font_1-x.ttf?v=2#f'), 'httpsfonts.example.comabFont_1-x.ttfv2f');
      expect(Utils.sanitizeUrl(''), '');
      expect(Utils.sanitizeUrl('///:::'), '');
      expect(Utils.sanitizeUrl('plain-name_1.otf'), 'plain-name_1.otf');
    });
  });

  group('Utils.getFileNameOrUrl', () {
    test('returns the last path segment without query or fragment', () {
      expect(Utils.getFileNameOrUrl('https://x.com/fonts/a.ttf'), 'a.ttf');
      expect(Utils.getFileNameOrUrl('https://x.com/fonts/a.ttf?alt=media&token=1'), 'a.ttf');
      expect(Utils.getFileNameOrUrl('https://x.com/fonts/a.otf#frag'), 'a.otf');
    });

    test('returns the url itself when there is no slash or it ends with a slash', () {
      expect(Utils.getFileNameOrUrl('noslash'), 'noslash');
      expect(Utils.getFileNameOrUrl('https://x.com/fonts/'), 'https://x.com/fonts/');
      expect(Utils.getFileNameOrUrl(''), '');
    });
  });

  group('Utils.verifyFileExtension', () {
    File write(String name, List<int> bytes) => _FakeFile(name, Uint8List.fromList(bytes));

    test('accepts ttf and otf extensions (case-insensitive)', () {
      expect(() => Utils.verifyFileExtension(write('a.ttf', <int>[9, 9, 9, 9, 9, 9])), returnsNormally);
      expect(() => Utils.verifyFileExtension(write('b.OTF', <int>[9, 9, 9, 9, 9, 9])), returnsNormally);
    });

    test('accepts an unknown extension when the magic number is a known font header', () {
      expect(() => Utils.verifyFileExtension(write('font.bin', <int>[0, 1, 0, 0, 0, 7])), returnsNormally);
      expect(() => Utils.verifyFileExtension(write('font2.bin', <int>[0x4F, 0x54, 0x54, 0x4F, 0, 7])), returnsNormally);
    });

    test('throws UnsupportedError for a non-font extension with a non-font header', () {
      expect(() => Utils.verifyFileExtension(write('x.png', <int>[1, 2, 3, 4, 5, 6])), throwsA(isA<UnsupportedError>()));
      expect(() => Utils.verifyFileExtension(write('noext', <int>[1, 2, 3, 4, 5, 6])), throwsA(isA<UnsupportedError>()));
    });
  });

  group('Utils cache managers', () {
    tearDown(DynamicCachedFontsCacheManager.clearCacheManagers);

    test('getCustomCacheManager is null without a custom key', () {
      expect(DynamicCachedFontsCacheManager.getCustomCacheManager(), isNull);
    });
  });

  test('cacheKeyFromUrl sanitises the url', () {
    expect(cacheKeyFromUrl('https://x.com/a b.ttf'), 'httpsx.comab.ttf');
  });
}

/// Minimal in-memory stand-in for the `File` used by [Utils.verifyFileExtension].
class _FakeFile implements File {
  _FakeFile(this._name, this._bytes);

  final String _name;
  final Uint8List _bytes;

  @override
  String get basename => _name;

  @override
  Uint8List readAsBytesSync() => _bytes;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
