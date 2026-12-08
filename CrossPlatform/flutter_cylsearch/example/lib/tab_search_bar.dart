import 'package:flutter/material.dart';
import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';

import 'discover_page.dart';
import 'example_texts.dart';

/// Whether the bar of `tab` has the camera inside its capsule: the Discover tab, the last one (the reference recording).
/// Every tab's bar has the core's default look; the example sets no look values.
bool cylTabHasCamera(int tab) => tab >= 3;

/// Pushes the second-level search page of `tab` (recent and popular tag lists). A short cross fade: the second page's bar is the
/// same bar, so it looks like the first-level bar stays and only its back button and width change.
void cylPushSearchPage(BuildContext context, int tab) {
  Navigator.of(context).push(PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 180),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (_, _, _) => CYLSearchDiscoverPage(tab: tab),
    transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
  ));
}

/// The app bar of a first-level page: the WHOLE search bar of the tab in the navigation bar slot, full width inside the safe area.
/// A tap on the field makes the native core bring the back button in and shrink the bar, and pushes [cylPushSearchPage].
/// The page sets no width.
PreferredSizeWidget cylFirstLevelAppBar(BuildContext context, {required int tab}) {
  void push() => cylPushSearchPage(context, tab);
  return PreferredSize(
    preferredSize: const Size.fromHeight(44),
    child: SafeArea(
      child: CYLSearchBarView(
        placeholder: cylExampleText('Search'),
        embedsInNavigationBar: true,
        pushesOnTap: true,
        onFirstLevelTap: push,
        // The core's default search button (no item of ours), the default icon style.
        searchButtonHandler: (_) => push(),
        items: <CYLSearchBarItem>[
          if (cylTabHasCamera(tab)) ...<CYLSearchBarItem>[
            CYLSearchBarItem.icon(image: 'camera', title: 'Camera', animationURL: 'search_camera.json', onTap: (_) => push()),
          ],
        ],
      ),
    ),
  );
}
