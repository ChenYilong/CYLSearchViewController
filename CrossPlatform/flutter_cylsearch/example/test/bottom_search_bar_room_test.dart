import 'package:cyl_search_bottom_bar/cyl_search_bottom_bar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('iOS: the room of UIKit tab bar', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    expect(cylBottomSearchBarRoom('liquidGlass', bottomInset: 34), (restingGap: 21.0, sideInset: 21.0, coveredHeight: 83.0));
    expect(cylBottomSearchBarRoom('flatDesign', bottomInset: 34), (restingGap: 16.0, sideInset: 12.0, coveredHeight: 83.0));
  });

  test('liquid glass: 21 above the capsule, 16 from the sides', () {
    expect(cylBottomSearchBarRoom('liquidGlass', bottomInset: 0), (restingGap: 21.0, sideInset: 16.0, coveredHeight: 76.0));
    expect(cylBottomSearchBarRoom('liquidGlass', bottomInset: 34).coveredHeight, 98.0);
  });

  test('flat: 16 and 12 above a 64 high bar', () {
    expect(cylBottomSearchBarRoom('flatDesign', bottomInset: 0), (restingGap: 16.0, sideInset: 12.0, coveredHeight: 64.0));
    expect(cylBottomSearchBarRoom('flatDesign', bottomInset: 34).coveredHeight, 98.0);
  });
}
