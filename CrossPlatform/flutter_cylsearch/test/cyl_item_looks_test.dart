import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('an item sends its text attributes and animated image, and nothing without them', () {
    const item = CYLSearchBarItem(
      style: CYLSearchBarItemStyle.icon,
      animatedImage: CYLSearchBarAnimatedImage(images: <String>['camera', 'mic'], duration: 0.4),
      titleTextAttributes: <CYLSearchBarItemState, CYLSearchBarItemTextAttributes>{
        CYLSearchBarItemState.normal:
            CYLSearchBarItemTextAttributes(color: Color(0xFF010203), fontSize: 15, weight: FontWeight.w700),
      },
      badgeTextAttributes: <CYLSearchBarItemState, CYLSearchBarItemTextAttributes>{
        CYLSearchBarItemState.selected: CYLSearchBarItemTextAttributes(fontSize: 9),
      },
    );
    final sent = item.toMap();
    expect(sent['animatedImage'], <String, Object?>{'images': <String>['camera', 'mic'], 'duration': 0.4});
    expect(sent['titleTextAttributes'], <String, Object?>{
      'normal': <String, Object?>{'color': 0xFF010203, 'fontSize': 15.0, 'weight': 700},
    });
    expect(sent['badgeTextAttributes'], <String, Object?>{'selected': <String, Object?>{'fontSize': 9.0}});
    final plain = const CYLSearchBarItem.divider().toMap();
    for (final key in <String>['animatedImage', 'titleTextAttributes', 'badgeTextAttributes']) {
      expect(plain.containsKey(key), isFalse, reason: key);
    }
  });

  test('a preset is sent only when set', () {
    expect(cylSearchBarViewParameters(const CYLSearchBarView()).containsKey('preset'), isFalse);
    final sent = cylSearchBarViewParameters(const CYLSearchBarView(preset: CYLSearchBarPreset.centeredCapsule));
    expect(sent['preset'], 'centeredCapsule');
  });

  test('a tag list sends its corner radius only when set', () {
    expect(cylTagListViewParameters(const CYLTagListView(tags: <String>['a'])).containsKey('tagCornerRadius'), isFalse);
    final sent = cylTagListViewParameters(const CYLTagListView(tags: <String>['a'], tagCornerRadius: 0));
    expect(sent['tagCornerRadius'], 0);
  });

  test('the navigation bar height is each core own', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(CYLSearchNavigationBar.standardHeight, 44);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(CYLSearchNavigationBar.standardHeight, 56);
    debugDefaultTargetPlatformOverride = null;
  });
}
