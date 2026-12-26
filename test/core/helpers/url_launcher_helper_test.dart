import 'package:carzo/core/helpers/url_launcher_helper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UrlLauncherHelper.normalizeWhatsAppNumber', () {
    test('converts a local Egyptian number to international format', () {
      expect(
        UrlLauncherHelper.normalizeWhatsAppNumber('01119884000'),
        '201119884000',
      );
    });

    test('strips the plus sign, spaces and dashes', () {
      expect(
        UrlLauncherHelper.normalizeWhatsAppNumber('+20 111-988-4000'),
        '201119884000',
      );
    });

    test('drops the 00 international prefix', () {
      expect(
        UrlLauncherHelper.normalizeWhatsAppNumber('00201119884000'),
        '201119884000',
      );
    });

    test('keeps a number that is already international', () {
      expect(
        UrlLauncherHelper.normalizeWhatsAppNumber('201119884000'),
        '201119884000',
      );
    });

    test('adds the country code to a mobile sent without its 0', () {
      expect(
        UrlLauncherHelper.normalizeWhatsAppNumber('1119884000'),
        '201119884000',
      );
    });
  });

  group('UrlLauncherHelper.normalizeLocalNumber', () {
    test('restores the 0 the API drops from mobiles', () {
      expect(
        UrlLauncherHelper.normalizeLocalNumber('1119884000'),
        '01119884000',
      );
    });

    test('keeps hotlines and full numbers', () {
      expect(UrlLauncherHelper.normalizeLocalNumber('19792'), '19792');
      expect(
        UrlLauncherHelper.normalizeLocalNumber('01119884000'),
        '01119884000',
      );
      expect(
        UrlLauncherHelper.normalizeLocalNumber('+201119884000'),
        '+201119884000',
      );
    });
  });

  test('openUrl rejects a link without a scheme', () async {
    expect(await UrlLauncherHelper.openUrl('not a url'), isFalse);
  });
}
