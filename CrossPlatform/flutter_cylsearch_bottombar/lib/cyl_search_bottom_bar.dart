/// The room a BottomSearchBar keeps above a CYLTabBar (docs/bottom-search-bar.md, "Room for the tab bar").
library;

import 'dart:math' as math;

import 'package:cyl_tab_bar_controller/cyl_tab_bar_controller.dart';

/// The values `installAtBottom` takes: the gap above the tab bar, the side margin and the height the tab bar covers.
typedef CYLBottomSearchBarRoom = ({double restingGap, double sideInset, double coveredHeight});

/// The room above a CYLTabBar of `styleType`, for a page that runs behind the bar (iOS `CYLTabBarController` as
/// `CYLSearchBottomBarGeometry`). Liquid Glass: the 64 high capsule stands `max(bottomInset, 12)` over the bottom, 16
/// inside the sides, and the raised plus button may overlap the search bar. Flat: `tabBarHeight` plus the inset.
CYLBottomSearchBarRoom cylBottomSearchBarRoom(String? styleType, {required double bottomInset, double tabBarHeight = 64}) =>
    styleType == 'liquidGlass'
        ? (restingGap: 21, sideInset: 16, coveredHeight: 64 + math.max(bottomInset, 12))
        : (restingGap: 16, sideInset: 12, coveredHeight: tabBarHeight + bottomInset);

/// The same, asked of the tab bar itself.
extension CYLTabBarBottomSearchBarRoom on CYLTabBar {
  /// The room above this tab bar; `bottomInset` is the screen's own bottom safe area.
  CYLBottomSearchBarRoom bottomSearchBarRoom({required double bottomInset}) =>
      cylBottomSearchBarRoom(styleType, bottomInset: bottomInset);
}
