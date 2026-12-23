import 'package:flutter_test/flutter_test.dart';
import 'package:jazireh_fandoghi/core/store_listing.dart';
import 'package:jazireh_fandoghi/core/store_vendor.dart';

void main() {
  test('Bazaar listing points at Cafe Bazaar, never the publisher site', () {
    expect(StoreListing.hasStorePage(StoreVendor.bazaar), isTrue);
    expect(StoreVendor.bazaar.supportsBilling, isTrue);
    expect(StoreListing.displayName(StoreVendor.bazaar), 'کافه‌بازار');
    expect(
      StoreListing.detailsDeepLink(StoreVendor.bazaar),
      'bazaar://details?id=com.parsaapps.amoozesh_fandoghi',
    );
    expect(
      StoreListing.detailsWebUrl(StoreVendor.bazaar),
      contains('cafebazaar.ir/app/'),
    );
    expect(StoreListing.detailsWebUrl(StoreVendor.bazaar), isNot(contains('github.io')));
  });

  test('unknown vendor has no outbound store or website page', () {
    expect(StoreListing.hasStorePage(StoreVendor.unknown), isFalse);
    expect(StoreListing.detailsDeepLink(StoreVendor.unknown), isEmpty);
    expect(StoreListing.detailsWebUrl(StoreVendor.unknown), isEmpty);
    expect(StoreListing.buttonLabel(StoreVendor.unknown), isEmpty);
  });
}
