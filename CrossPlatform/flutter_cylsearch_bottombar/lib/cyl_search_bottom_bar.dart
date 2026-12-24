/// The room a BottomSearchBar keeps above a CYLTabBar (docs/bottom-search-bar.md, "Room for the tab bar").
library;

import 'dart:math' as math;

import 'package:cyl_tab_bar_controller/cyl_tab_bar_controller.dart';
import 'package:flutter/foundation.dart';

/// The values `installAtBottom` takes: the gap above the tab bar, the side margin and the height the tab bar covers.
typedef CYLBottomSearchBarRoom = ({double restingGap, double sideInset, double coveredHeight});

/// The room above a CYLTabBar of `styleType`, for a page that runs behind the bar (iOS `CYLTabBarController` as
/// `CYLSearchBottomBarGeometry`). Liquid Glass: the 64 high capsule stands `max(bottomInset, 12)` over the bottom, 16
/// inside the sides, and the raised plus button may overlap the search bar. Flat: `tabBarHeight` plus the inset.
/// On iOS the covered height is that of UIKit's tab bar (49 plus the inset) in both styles, and Liquid Glass stands 21
/// inside the sides.
CYLBottomSearchBarRoom cylBottomSearchBarRoom(String? styleType, {required double bottomInset, double? tabBarHeight}) {
  final iOS = defaultTargetPlatform == TargetPlatform.iOS;
  final height = tabBarHeight ?? (iOS ? 49 : 64);
  if (styleType != 'liquidGlass') return (restingGap: 16, sideInset: 12, coveredHeight: height + bottomInset);
  return iOS
      ? (restingGap: 21, sideInset: 21, coveredHeight: 49 + bottomInset)
      : (restingGap: 21, sideInset: 16, coveredHeight: 64 + math.max(bottomInset, 12));
}

/// The same, asked of the tab bar itself.
extension CYLTabBarBottomSearchBarRoom on CYLTabBar {
  /// The room above this tab bar; `bottomInset` is the screen's own bottom safe area.
  CYLBottomSearchBarRoom bottomSearchBarRoom({required double bottomInset, double? tabBarHeight}) =>
      cylBottomSearchBarRoom(styleType, bottomInset: bottomInset, tabBarHeight: tabBarHeight);
}
