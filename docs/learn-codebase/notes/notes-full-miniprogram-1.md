> **UNVERIFIED.** Static reading of the files below at commit d571e7a4 (head of PR 78, squash-merged as e2b43c20) on 2026-12-16; nothing was built, run or tested. Claims are labeled: U (unverified lead), C (checked in the source by a second read or grep), R (reproduced by running something; you will not have any R).

# Notes: miniprogram-1 (WeChat Mini Program port, example app, scripts, core part 1)

Area: CrossPlatform/wechat-miniprogram-cylsearch (package `cyl-search-view-controller-miniprogram` 0.1.0). All 166 listed files were read in full. Line totals are `wc -l` style (newline count). While reading, runs of blank lines were collapsed in the text shown to the reader; no non-blank line was skipped. Line numbers cited below come from the original files.

Files that this area requires but that are NOT in this list (belong to another note): src/core/CYLSearchResources.js, src/core/CYLSearchURLCompletion.js, src/core/CYLSearchView.js, src/core/CYLSearchTagListStyle.js, src/index.js, the component folders under src/ (cyl-search-bar, cyl-search, cyl-search-navigation-bar, cyl-search-refresh-button, images), README.md, LICENSE and the test folder (C: the first four, src/index.js, README.md, LICENSE and src/cyl-search-bar/index.js, src/cyl-search-refresh-button/index.js exist; the test folder was not looked at).

Part 2 of this note (sections 2.7 to 4: package and scripts, example app, utils, demo components, pages, Integrator facts, Hand-offs): notes-full-miniprogram-1-part2.md.

## 1. File table

| path | lines total | lines read | purpose |
|---|---:|---:|---|
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/app.js | 7 | 7 | App: onLaunch applies the demo look |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/app.json | 81 | 81 | pages (25), custom nav, darkmode, custom tabBar, global components |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/custom-tab-bar/index.js | 30 | 30 | custom tab bar around cyl-tab-bar (five tabs + plus button) - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/custom-tab-bar/index.json | 8 | 8 | custom tab bar around cyl-tab-bar (five tabs + plus button) - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/custom-tab-bar/index.wxml | 7 | 7 | custom tab bar around cyl-tab-bar (five tabs + plus button) - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-backdrop/index.js | 3 | 3 | gradient + animated waves page backdrop component - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-backdrop/index.json | 3 | 3 | gradient + animated waves page backdrop component - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-backdrop/index.wxml | 4 | 4 | gradient + animated waves page backdrop component - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-backdrop/index.wxss | 25 | 25 | gradient + animated waves page backdrop component - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-empty-view/index.js | 17 | 17 | empty-state placeholder wrapper over cyl-placeholder (abstract node cyl-empty-view) - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-empty-view/index.json | 7 | 7 | empty-state placeholder wrapper over cyl-placeholder (abstract node cyl-empty-view) - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-empty-view/index.wxml | 2 | 2 | empty-state placeholder wrapper over cyl-placeholder (abstract node cyl-empty-view) - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-empty-view/index.wxss | 1 | 1 | empty-state placeholder wrapper over cyl-placeholder (abstract node cyl-empty-view) - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-first-level-bar/index.js | 35 | 35 | first-level tab-page search bar inside cyl-search-navigation-bar (push on tap) - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-first-level-bar/index.json | 1 | 1 | first-level tab-page search bar inside cyl-search-navigation-bar (push on tap) - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-first-level-bar/index.wxml | 9 | 9 | first-level tab-page search bar inside cyl-search-navigation-bar (push on tap) - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-first-level-bar/index.wxss | 1 | 1 | first-level tab-page search bar inside cyl-search-navigation-bar (push on tap) - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-material-menu/index.js | 29 | 29 | menu of the six MaterialSearchView samples as a tag list - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-material-menu/index.json | 2 | 2 | menu of the six MaterialSearchView samples as a tag list - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-material-menu/index.wxml | 7 | 7 | menu of the six MaterialSearchView samples as a tag list - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-material-menu/index.wxss | 1 | 1 | menu of the six MaterialSearchView samples as a tag list - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-nav/index.js | 48 | 48 | custom navigation bar (back, title, left/right buttons) - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-nav/index.json | 1 | 1 | custom navigation bar (back, title, left/right buttons) - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-nav/index.wxml | 20 | 20 | custom navigation bar (back, title, left/right buttons) - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-nav/index.wxss | 13 | 13 | custom navigation bar (back, title, left/right buttons) - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-reproduction/index.js | 58 | 58 | Issue #1317 reproduction: inline cyl-search + overlay cyl-search, pull to refresh - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-reproduction/index.json | 11 | 11 | Issue #1317 reproduction: inline cyl-search + overlay cyl-search, pull to refresh - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-reproduction/index.wxml | 15 | 15 | Issue #1317 reproduction: inline cyl-search + overlay cyl-search, pull to refresh - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-reproduction/index.wxss | 6 | 6 | Issue #1317 reproduction: inline cyl-search + overlay cyl-search, pull to refresh - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-search-bar/index.js | 41 | 41 | search bar demo (Cancel, shadow, camera slot, badge item) - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-search-bar/index.json | 1 | 1 | search bar demo (Cancel, shadow, camera slot, badge item) - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-search-bar/index.wxml | 14 | 14 | search bar demo (Cancel, shadow, camera slot, badge item) - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-search-bar/index.wxss | 5 | 5 | search bar demo (Cancel, shadow, camera slot, badge item) - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-snackbar/index.js | 24 | 24 | transient bottom message (2.75 s + 0.25 s fade) - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-snackbar/index.json | 1 | 1 | transient bottom message (2.75 s + 0.25 s fade) - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-snackbar/index.wxml | 2 | 2 | transient bottom message (2.75 s + 0.25 s fade) - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/demo-components/cyl-demo-snackbar/index.wxss | 2 | 2 | transient bottom message (2.75 s + 0.25 s fade) - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/contactList/index.js | 20 | 20 | contacts holding one tag (opened from Manage) - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/contactList/index.json | 5 | 5 | contacts holding one tag (opened from Manage) - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/contactList/index.wxml | 12 | 12 | contacts holding one tag (opened from Manage) - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/contactList/index.wxss | 6 | 6 | contacts holding one tag (opened from Manage) - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/contactTagEditor/index.js | 242 | 242 | Edit Tags: cyl-search inline + cyl-tag-list sections, Manage mode, simulated sync - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/contactTagEditor/index.json | 8 | 8 | Edit Tags: cyl-search inline + cyl-tag-list sections, Manage mode, simulated sync - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/contactTagEditor/index.wxml | 52 | 52 | Edit Tags: cyl-search inline + cyl-tag-list sections, Manage mode, simulated sync - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/contactTagEditor/index.wxss | 16 | 16 | Edit Tags: cyl-search inline + cyl-tag-list sections, Manage mode, simulated sync - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/contactTags/index.js | 42 | 42 | Edit Remarks: remark field + read-only tag list, opens editor - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/contactTags/index.json | 6 | 6 | Edit Remarks: remark field + read-only tag list, opens editor - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/contactTags/index.wxml | 17 | 17 | Edit Remarks: remark field + read-only tag list, opens editor - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/contactTags/index.wxss | 6 | 6 | Edit Remarks: remark field + read-only tag list, opens editor - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/discover/index.js | 16 | 16 | Discover tab entry page (first-level bar, pushes discoverSearch) - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/discover/index.json | 3 | 3 | Discover tab entry page (first-level bar, pushes discoverSearch) - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/discover/index.wxml | 7 | 7 | Discover tab entry page (first-level bar, pushes discoverSearch) - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/discover/index.wxss | 5 | 5 | Discover tab entry page (first-level bar, pushes discoverSearch) - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/discoverSearch/index.js | 194 | 194 | Discover search page: bar with camera/animated item, recent tags fold, topic cloud, hold-to-ask - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/discoverSearch/index.json | 8 | 8 | Discover search page: bar with camera/animated item, recent tags fold, topic cloud, hold-to-ask - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/discoverSearch/index.wxml | 59 | 59 | Discover search page: bar with camera/animated item, recent tags fold, topic cloud, hold-to-ask - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/discoverSearch/index.wxss | 35 | 35 | Discover search page: bar with camera/animated item, recent tags fold, topic cloud, hold-to-ask - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/examples/index.js | 66 | 66 | Examples tab: menu rows, SVGA demo, style switch - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/examples/index.json | 6 | 6 | Examples tab: menu rows, SVGA demo, style switch - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/examples/index.wxml | 17 | 17 | Examples tab: menu rows, SVGA demo, style switch - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/examples/index.wxss | 6 | 6 | Examples tab: menu rows, SVGA demo, style switch - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/lapism/index.js | 26 | 26 | port of lapism/search usage - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/lapism/index.json | 1 | 1 | port of lapism/search usage - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/lapism/index.wxml | 17 | 17 | port of lapism/search usage - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/lapism/index.wxss | 5 | 5 | port of lapism/search usage - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/launch/index.js | 12 | 12 | launch picture, then switchTab to Search - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/launch/index.json | 5 | 5 | launch picture, then switchTab to Search - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/launch/index.wxml | 1 | 1 | launch picture, then switchTab to Search - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/launch/index.wxss | 11 | 11 | launch picture, then switchTab to Search - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/materialMenu/index.js | 2 | 2 | host page of cyl-demo-material-menu (list style) - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/materialMenu/index.json | 1 | 1 | host page of cyl-demo-material-menu (list style) - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/materialMenu/index.wxml | 1 | 1 | host page of cyl-demo-material-menu (list style) - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/materialMenu/index.wxss | 1 | 1 | host page of cyl-demo-material-menu (list style) - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/materialSample/index.js | 55 | 55 | one MaterialSearchView sample (toolbar + cyl-search over it) - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/materialSample/index.json | 1 | 1 | one MaterialSearchView sample (toolbar + cyl-search over it) - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/materialSample/index.wxml | 29 | 29 | one MaterialSearchView sample (toolbar + cyl-search over it) - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/materialSample/index.wxss | 15 | 15 | one MaterialSearchView sample (toolbar + cyl-search over it) - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/multiSearch/index.js | 26 | 26 | port of iammert/MultiSearchView (mode multiple, event log) - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/multiSearch/index.json | 1 | 1 | port of iammert/MultiSearchView (mode multiple, event log) - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/multiSearch/index.wxml | 9 | 9 | port of iammert/MultiSearchView (mode multiple, event log) - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/multiSearch/index.wxss | 5 | 5 | port of iammert/MultiSearchView (mode multiple, event log) - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/placeholderDetail/index.js | 12 | 12 | one placeholder scenario full screen - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/placeholderDetail/index.json | 1 | 1 | one placeholder scenario full screen - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/placeholderDetail/index.wxml | 4 | 4 | one placeholder scenario full screen - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/placeholderDetail/index.wxss | 3 | 3 | one placeholder scenario full screen - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/plus/index.js | 8 | 8 | plus-button tab page hosting cyl-demo-search-bar - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/plus/index.json | 1 | 1 | plus-button tab page hosting cyl-demo-search-bar - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/plus/index.wxml | 1 | 1 | plus-button tab page hosting cyl-demo-search-bar - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/plus/index.wxss | 1 | 1 | plus-button tab page hosting cyl-demo-search-bar - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/ports/index.js | 27 | 27 | menu of five ported libraries - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/ports/index.json | 5 | 5 | menu of five ported libraries - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/ports/index.wxml | 5 | 5 | menu of five ported libraries - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/ports/index.wxss | 1 | 1 | menu of five ported libraries - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/reproduction/index.js | 2 | 2 | host page of cyl-demo-reproduction - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/reproduction/index.json | 1 | 1 | host page of cyl-demo-reproduction - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/reproduction/index.wxml | 1 | 1 | host page of cyl-demo-reproduction - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/reproduction/index.wxss | 1 | 1 | host page of cyl-demo-reproduction - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/reveal/index.js | 14 | 14 | port of android-cjj circular-reveal search - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/reveal/index.json | 1 | 1 | port of android-cjj circular-reveal search - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/reveal/index.wxml | 14 | 14 | port of android-cjj circular-reveal search - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/reveal/index.wxss | 11 | 11 | port of android-cjj circular-reveal search - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/search/index.js | 18 | 18 | Search tab: first-level bar + 40 sample rows - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/search/index.json | 1 | 1 | Search tab: first-level bar + 40 sample rows - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/search/index.wxml | 9 | 9 | Search tab: first-level bar + 40 sample rows - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/search/index.wxss | 6 | 6 | Search tab: first-level bar + 40 sample rows - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/searchBar/index.js | 2 | 2 | host page of cyl-demo-search-bar (pushed) - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/searchBar/index.json | 1 | 1 | host page of cyl-demo-search-bar (pushed) - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/searchBar/index.wxml | 1 | 1 | host page of cyl-demo-search-bar (pushed) - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/searchBar/index.wxss | 1 | 1 | host page of cyl-demo-search-bar (pushed) - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/searchBarStyles/index.js | 91 | 91 | QMUI QDSearchBarViewController replica (placeholder, layout, accessory rows) - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/searchBarStyles/index.json | 3 | 3 | QMUI QDSearchBarViewController replica (placeholder, layout, accessory rows) - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/searchBarStyles/index.wxml | 23 | 23 | QMUI QDSearchBarViewController replica (placeholder, layout, accessory rows) - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/searchBarStyles/index.wxss | 9 | 9 | QMUI QDSearchBarViewController replica (placeholder, layout, accessory rows) - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/searchController/index.js | 31 | 31 | QMUI QDSearchViewController replica (launch view, results, empty view) - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/searchController/index.json | 3 | 3 | QMUI QDSearchViewController replica (launch view, results, empty view) - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/searchController/index.wxml | 15 | 15 | QMUI QDSearchViewController replica (launch view, results, empty view) - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/searchController/index.wxss | 7 | 7 | QMUI QDSearchViewController replica (launch view, results, empty view) - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/searchSecond/index.js | 28 | 28 | second-level search page pushed by every first-level bar - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/searchSecond/index.json | 6 | 6 | second-level search page pushed by every first-level bar - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/searchSecond/index.wxml | 23 | 23 | second-level search page pushed by every first-level bar - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/searchSecond/index.wxss | 11 | 11 | second-level search page pushed by every first-level bar - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/shortList/index.js | 23 | 23 | short list under header bar (QMUI #1160/#1207 scenario) - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/shortList/index.json | 3 | 3 | short list under header bar (QMUI #1160/#1207 scenario) - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/shortList/index.wxml | 12 | 12 | short list under header bar (QMUI #1160/#1207 scenario) - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/shortList/index.wxss | 5 | 5 | short list under header bar (QMUI #1160/#1207 scenario) - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/styles/index.js | 27 | 27 | gallery of CYLTableViewPlaceHolder scenarios - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/styles/index.json | 5 | 5 | gallery of CYLTableViewPlaceHolder scenarios - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/styles/index.wxml | 5 | 5 | gallery of CYLTableViewPlaceHolder scenarios - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/styles/index.wxss | 2 | 2 | gallery of CYLTableViewPlaceHolder scenarios - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/tagStyle/index.js | 9 | 9 | Tag style tab: cyl-demo-material-menu with tag suggestions - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/tagStyle/index.json | 1 | 1 | Tag style tab: cyl-demo-material-menu with tag suggestions - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/tagStyle/index.wxml | 1 | 1 | Tag style tab: cyl-demo-material-menu with tag suggestions - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/tagStyle/index.wxss | 1 | 1 | Tag style tab: cyl-demo-material-menu with tag suggestions - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/yechaoa/index.js | 28 | 28 | port of yechaoa SearchViewActivity (iconified toolbar search) - logic |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/yechaoa/index.json | 1 | 1 | port of yechaoa SearchViewActivity (iconified toolbar search) - config |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/yechaoa/index.wxml | 12 | 12 | port of yechaoa SearchViewActivity (iconified toolbar search) - template |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/pages/yechaoa/index.wxss | 5 | 5 | port of yechaoa SearchViewActivity (iconified toolbar search) - styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/sitemap.json | 1 | 1 | sitemap: allow all pages |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/theme.json | 12 | 12 | light/dark window colors |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/utils/cyl_contact_tags.js | 282 | 282 | contact-tags demo store, simulated server, tag style |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/utils/cyl_demo_appearance.js | 39 | 39 | Liquid Glass vs flat switch kept in storage |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/utils/cyl_demo_resources.js | 2672 | 2672 | GENERATED iOS strings, discover data, contact tags (4 languages) |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/utils/cyl_demo_tag_list.js | 31 | 31 | cyl-tag-list configuration for grouped demo menus |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/utils/cyl_demo_text.js | 65 | 65 | localized text lookup and iOS-style format |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/utils/cyl_discover_logic.js | 77 | 77 | Discover page rules (topic paging, recents, cloud style) |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/utils/cyl_material_samples.js | 47 | 47 | configuration of the six MaterialSearchView samples |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/utils/cyl_search_page.js | 20 | 20 | host height + accessory colors for list demos |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/utils/cyl_search_tabs.js | 59 | 59 | tab bar configuration (iOS CYLTabBarConfiguration port) |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/utils/cyl_tab_page.js | 7 | 7 | cylSelectTab helper |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/utils/cyl_table.wxss | 28 | 28 | shared UITableView-like styles |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/utils/discover/en.json | 95 | 95 | iOS discover sample data copy (en) |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/utils/discover/ja.json | 95 | 95 | iOS discover sample data copy (ja) |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/utils/discover/zh-Hans.json | 95 | 95 | iOS discover sample data copy (zh-Hans) |
| CrossPlatform/wechat-miniprogram-cylsearch/example/miniprogram/utils/discover/zh-Hant.json | 95 | 95 | iOS discover sample data copy (zh-Hant) |
| CrossPlatform/wechat-miniprogram-cylsearch/package.json | 38 | 38 | package manifest, peer deps, pinned sub-repo commits |
| CrossPlatform/wechat-miniprogram-cylsearch/project.config.json | 23 | 23 | DevTools project config (touristappid, libVersion, sync hooks) |
| CrossPlatform/wechat-miniprogram-cylsearch/scripts/devtools-screenshots.js | 128 | 128 | automator script: drives DevTools, saves screenshots |
| CrossPlatform/wechat-miniprogram-cylsearch/scripts/import-ios-resources.js | 72 | 72 | imports iOS strings/data/images into the example |
| CrossPlatform/wechat-miniprogram-cylsearch/scripts/sync-example.js | 134 | 134 | copies src into example, clones pinned sub-repos |
| CrossPlatform/wechat-miniprogram-cylsearch/src/core/CYLSearchBar.js | 235 | 235 | QMUI-style facade over CYLSearchBarView |
| CrossPlatform/wechat-miniprogram-cylsearch/src/core/CYLSearchBarView.js | 2023 | 2023 | search bar state model, items, presets, delegate, appearance (2023 lines) |
| CrossPlatform/wechat-miniprogram-cylsearch/src/core/CYLSearchController.js | 379 | 379 | QMUISearchController-shaped facade over CYLSearchView |
| CrossPlatform/wechat-miniprogram-cylsearch/src/core/CYLSearchIconEngines.js | 60 | 60 | animated search-icon engine registry |
| CrossPlatform/wechat-miniprogram-cylsearch/src/core/CYLSearchLoadProgressHUD.js | 45 | 45 | load-progress bar model following a load state |
| CrossPlatform/wechat-miniprogram-cylsearch/src/core/CYLSearchNavigationBar.js | 173 | 173 | navigation bar model: back button state, widths |
| CrossPlatform/wechat-miniprogram-cylsearch/src/core/CYLSearchPageLoadState.js | 138 | 138 | page-load state machine |

## 2. Per file or group

### 2.1 src/core/CYLSearchBar.js (235 lines)
- C. `class CYLSearchBar`, `constructor(barView)`. A bar is only a facade: every property reads and writes the `CYLSearchBarView` it wraps (nothing is kept twice). Without `barView` it creates a `new CYLSearchBarView()` and calls `applyDefaultAppearance()`; a view passed in keeps its look (lines 17-20).
- C. Forwarded accessors (iOS names): `appearanceStyle`, `leadingAccessoryViewMargins`, `trailingAccessoryViewMargins`, `centersPlaceholder`, `placeholderColor`, `textColor`, `font` (px), `textFieldMargins`, `textFieldMarginsProvider` ((bar, active) => insets, wins over plain), `cancelButtonFont` ({size, weight}), `cancelButtonMarginsProvider`, `showsLeadingAccessoryView`, `showsTrailingAccessoryView` (setters call setShows...(value, false)), `usedAsTableHeaderView` (default false), `alwaysEnablesCancelButton` (default true).
- C. Methods: `isCancelButtonEnabled(editing)`, `applyDefaultAppearance()`, `setShowsLeadingAccessoryView(shows, animated=false)`, `setShowsTrailingAccessoryView(shows, animated=false)`, `textFieldBackgroundImage(color)` and `backgroundImage(color, borderColor)` (both return CSS strings, not images; undefined when empty).
- C. Surprise: no plain `cancelButtonMargins` accessor on the facade, only the provider (the view has both).

### 2.2 src/core/CYLSearchBarView.js (2023 lines; the center of this area)
Header says it merges CYLSearchBarView, CYLSearchBarItem, CYLMultiSearchView and a component helper (lines 1-5). Requires ./CYLSearchResources ($r, animateTo, Curve, InputType, EnterKeyType, CYLSearchResources), ./CYLSearchIconEngines, ./CYLSearchURLCompletion (lines 8-10) (C). The `$r('sys.symbol...')`, `animateTo`, `Curve`, `EnterKeyType` names are HarmonyOS ArkUI style names (U: this file seems derived from the HarmonyOS port; CYLSearchResources adapts them).
Exports (line 1980, C): CYLSearchBarCancelButtonStyle {text, icon}, CYLSearchBarColors, CYLSearchBarMode {single, multiple}, CYLSearchBarItemStyle {icon, divider, text}, CYLSearchBarSearchButtonStyle {text, icon}, CYLSearchBarStyle {plain, bordered}, CYLSearchBarNavigationIcon {none, arrow, search}, CYLSearchBarIconPosition {trailing, center, leading}, CYLSearchBarBackForwardButtonStyle {Flat, LiquidGlass}, CYLSearchBarExpansionAnimation {fade, circularReveal}, CYLSearchBarItemState {normal, selected, disabled}, CYLSearchBarPreset {navigationField, pill, rounded, outlined, centeredCapsule}, constants CYLSearchBarItemCornerRadiusAutomatic (-1) and ...Capsule (1000), CYL_SEARCH_TRAILING_SPACING (8), CYL_SEARCH_TOUCH_WIDTH (36), many pure helpers (cylSearchItemResolvedCornerRadius, cylSearchItemResolvedHeight, cylSearchButtonVisible, cylSearchButtonHasDivider, cylSearchItemHugsContent, cylSearchTrailingGroupLayout, cylSearchButtonLook, cylSearchButtonTapAction, cylSearchStopButtonTapAction, cylSearchStopButtonLook, cylSearchURLFieldInput, cylSearchSelectionOnFocus, cylSearchButtonTrailingInset, cylSearchButtonColors, cylApplySearchButtonLook, cylBackForwardButtonLook, cylInsetsCSS, cylNavigationFieldStyle, cylSearchBarPresetSpec, cylNavigationFieldFill, cylSearchShouldFocusOnAppear, cylSearchIsOnSecondLevelOrDeeperPage), and the classes CYLSearchBarViewDelegate, CYLSearchBarAppearance, CYLSearchBarItem, CYLSearchBarView.

Model (C): this class is state and API only; the `<cyl-search-bar>` component draws it. Sizes are px, durations seconds.
- Defaults (constructor, lines 844-1040): `mode` single; `fieldHeight` 36; `contentInsets` {6,12,6,12}; `animationDuration` 0.3 s; `minimumTextLength` 3 (used by the multiple mode, line 919); `maximumTextLength` 0 (no limit; textChanged truncates otherwise); `returnKeyType` EnterKeyType.Search; `showsSearchButton` true, `searchButtonStyle` icon; `isLoading` false (line 941); `selectsAllOnFocus` false; `isURLField` false; `focusesOnAppear` false (996); `pageDepth` -1 (1001, reads the page stack); `dismissesKeyboardOnOutsideTouch` true (1007, drawn as the input's hold-keyboard attribute, base library 2.8.2, line 1005); `alwaysEnablesCancelButton` true (1017); `showsLeadingView` and `showsTrailingAccessoryViews` true; `unselectedSearchAlpha` 0.5; `searchFieldWidth` 160.
- C. The constructor ends with `applyNavigationFieldStyle()` (line 1039): a new bar is a bordered capsule (radius 18, shadow 0.06, no magnifier, font 16, opaque fill). So a plain `new CYLSearchBarView()` has font 16, although the field initialiser says 17 (line ~862).
- C. Presets: `applyPreset(name)`, spec in `cylSearchBarPresetSpec` (unknown name = navigation field). `saveFieldLook()` returns a function that restores the look.
- C. `appearanceStyle` setter (1188-1210): maps plain values of `CYLSearchBarAppearance.default()` onto the bar. Doc says an empty value changes nothing, but `font` (line 1192) and `fieldCornerRadius` (1206, default -1 = half height) are always overwritten; assigning even a partial appearance resets font to 17 and radius to a full pill. Defect in doc or code (U for intent).
- C. `CYLSearchBarAppearance` defaults: font 17, placeholderColor rgba(60,60,67,0.3), tintColor #0068F8, textFieldBackgroundColor #BBBAC1 (dark #3A3A3C), textFieldCornerRadius -1, hidesBarBackground true. `default()` returns a plain copy; `styles(values, dark)` returns CSS fragments.
- C. Items: `CYLSearchBarItem` (style, title, image); statics `iconItem`, `textItem`, `divider`, `item(values)` (named images camera, mic, search, back; icon items get imageSize 22); `itemDictionary()`; `tagButtonProperties(barTint, dark)` (line 746) builds the properties of the item's `cyl-tag-button`; animation fields animationURL, gifFirstFrame, gifLastFrame, gifDuration, animationAutoplay (default false), animationEmbedded, animationLoops, animationSpeed (1); `restartAnimation()` calls the bar's `itemAnimationHandler` (line 621; handler is set by the component, not here).
- C. Bar items API: `addItem`, `insertItem`, `addItemWithStyle`, `removeItem`, `removeAllItems`, `hasItem`, `setItems(dictionaries)` (only animationLoops/animationSpeed changes keep the items and do not reload the animation), `itemTapped`, `searchButtonItem` (built item, rebuilt when style/title/image/loading/engine signature changes), `setSearchButtonLook(look)`.
- C. Search flow: `submit()`, `submitFromKeyboard()`, `setText(text, submit=false)`, `searchButtonTapped()` (while `isLoading` the button is a stop button and only `searchBarViewStopButtonClicked` is told), `cancelTapped()`, `showKeyboard/hideKeyboard/becomeFirstResponder/resignFirstResponder`, `setIconified(iconified, animated=true)`, `encodeRestorableState()/decodeRestorableState()`, `bindLoadState(state, hud)/unbindLoadState()` (iOS load state, line 1511), `applyURLFieldInput()`, `submittedAddress()`, `goBack()` (line 1398), `showBackButton/hideBackButton`, `performFirstLevelTap()`, `keyboardOverlapChanged(height)`.
- C. Multiple mode (`mode: 'multiple'`): `beginNewSearch`, `completeSearch` (drops text shorter than minimumTextLength 3), `addSearch`, `selectSearch`, `removeSearch`, `searches`, `completedSearches`; search button is never drawn (`hasSearchButton`, `cylSearchButtonVisible`).
- C. Scope bar: `scopeButtonTitles`, `segmentedControl`, `selectScopeButton(index)`, which calls delegate `searchBarViewSelectedScopeButtonIndexDidChange`.
- C. Editing bar: static `CYLSearchBarView.editingBar(placeholder, actionTitle)` (line 1616): no magnifier, Cancel slot is the action button, returnKey 'done', submit calls `editingSubmitHandler(bar, trimmedText)`.
- C. Focus rule: `cylSearchShouldFocusOnAppear` (line 309) is true only if the option is on, the page is second level or deeper (`getCurrentPages().length > 1`, or `pageDepth >= 1`), the bar is not iconified and editable !== false. A first-level page never auto-focuses.
- C. Defects and oddities: (a) `CYLSearchBarViewDelegate` (line 446) does not declare `searchBarViewSelectedScopeButtonIndexDidChange` although `selectScopeButton` calls it (works because `tell` checks by name; the class is only a template). (b) Stray doc blocks without declarations or with the wrong declaration: lines 29 ("How an item appended...", sits above the search-button-style doc), 203 ("Where the search button sits..." above the back/forward style enum) and 254 (the CYLSearchBarAppearance doc sits above the navigation preset function). (c) The deprecated setters `showsLeadingAccessoryView`/`showsTrailingAccessoryView` (1306, 1317) only set the flag and, unlike `setShowsLeadingView`, do not call `accessoryHandler`; the facade CYLSearchBar uses the non-deprecated methods, so the facade redraws and the deprecated view setters may not (U for the visible effect). (d) Uses class fields (lines 846-850, ES2022) (needs the enhanced compiler; project.config.json sets es6 and enhance true).
- Colors: `CYLSearchBarColors` (line 1969) secondaryLabel, label, accent (#007AFF, dark #0A84FF), itemTint(selected, dark).

### 2.3 src/core/CYLSearchController.js (379 lines)
- C. `CYLSearchControllerDelegate` (line 21): template with searchControllerUpdateResultsForSearchString, searchControllerDidLoadSearchResultsTableView, searchControllerWillShowEmptyView, will/didPresentSearchController, will/didDismissSearchController.
- C. `CYLSearchController(storage, searchView)` (ctor line 47): wraps or creates a `CYLSearchView`, creates `this.bar = new CYLSearchBar(searchView.searchBarView)`, and SETS `searchView.delegate` to an internal forwarder. Owner callbacks go to `searchResultsDelegate`; every other search-view event goes to `viewDelegate`. Assigning `searchView.delegate` yourself after construction replaces the forwarding (U for the consequence).
- C. Forwarded properties: highlightsResultMatches, resultMatchHighlightColor, launchView (showsLaunchView), showsSuggestionsLaunchView, suggestions, dimmingColor (scrimColor), isActive (setter = setActive(v, false)), alwaysShowsSearchResultsController (showsResultsForEmptyQuery), supportsSwipeToDismissSearch, isEmptyViewShowing, noResultsText, historyStore, isSearchOpen, snapsHeaderSearchBar, activatesOnEditing (default true per doc).
- C. Methods: setActive(active, animated=true), showSearch, closeSearch, installSearchBar() (sets usedAsTableHeaderView and searchView.showsSearchBar), showEmptyViewForScenario(scenario) and showEmptyView(text, detail, buttonTitle, action) (both return false and do nothing while the query is empty), hideEmptyView, updateSearchResults(text), gestureRecognizerShouldBegin(startX, deltaX, deltaY).
- C. `searchBarMaxY` = cylNavigationMetrics().top + navigationBarHeight (line 193). `CYLSearchController.historyDidChangeNotification` = 'CYLSearchControllerHistoryDidChange' (233). `searchControllerDidLoadSearchResultsTableView` fires once per presentation (reset in didDismissSearchController).
- Requires ./CYLSearchView (CYLSearchView, cylEdgeSwipeBegins) (C, line 8).

### 2.4 src/core/CYLSearchIconEngines.js (60 lines)
- C. Static class. `setRegisteredEngines(names)` (line 15) stores a module-global list (process-wide per mini program), `available()` = names registered (case-insensitive) plus GIF, always; `resolve(preferred, available)` = preferred if loaded, else the single loaded non-GIF engine, else undefined; `fileOf(engine)` returns '../images/CYLSearchIcon.{json|gif|riv|svga}' (PAG: undefined). Engine names: Lottie, GIF, Rive, PAG, SVGA.
- Integrator meaning (C): the app must register Lottie/Rive/SVGA/PAG itself and pass matching abstract nodes (see 2.9); a mini program cannot ask a plugin at run time.

### 2.5 src/core/CYLSearchLoadProgressHUD.js (45) and CYLSearchPageLoadState.js (138)
- C. `CYLSearchPageLoadState`: phases Idle, Loading, Finished, Failed (`CYLSearchPageLoadPhase`); events pageStarted(url), progressChanged(0..1, NaN is 0), pageFinished(url), pageFailed(url, description), pageLeft(), addressChanged(url), refreshStarted(), retryStarted(); observers via addChangeObserver(handler) -> token, removeChangeObserver(token); getters phase, progress, isLoading, showsProgress (loading, not refreshing, progress < 1), showsFailure. Names follow Android CYLSearchPageLoadCoordinator.
- C. Invariants: progress events are ignored while Failed; a pageStarted for the URL that just failed before its start event keeps the failure (failedBeforeStart); progress < 1 while not Loading switches to Loading; pageFinished never leaves Failed (use retryStarted/pageStarted for another URL/pageLeft). Uses class fields and `??`.
- C. `CYLSearchLoadProgressHUD(state, onChange)`: fields visible, fraction; bind(state), stop() (also calls onChange); follows the state's showsProgress and progress.

### 2.6 src/core/CYLSearchNavigationBar.js (173 lines)
- C. State machine of the first-level / second-level navigation bar. Constants CYL_BACK_SLOT_WIDTH 32, title inset 16 hidden / 6 shown. Pure functions: cylBackButtonRequest(current, wants, animated) -> 0 none, 1 immediate, 2 animated; cylBackButtonProgress, cylBackSlotWidth, cylTitleLeadingInset, cylBarWidth(containerWidth, progress, trailing=16), cylFirstLevelTapAction(pushesOnTap, backShown) -> 0 edit, 1 push, 2 nothing, cylBackButtonWantedFor(isRootPage).
- C. `CYLSearchNavigationBar`: static standardHeight 44 (line 70), fields showsBackButton, backHandler, pushesOnTap, onFirstLevelTap, backButtonProgress, backButtonAnimated; showBackButton/hideBackButton (asking twice is a no-op), firstLevelTapped(), syncBackButton(isRootPage, animated), static holding(searchBarView, showsBackButton=false) (line 134: sets the bar's fieldHeight from cylNavigationMetrics(), zero contentInsets, marks it embedded and links bar.navigationBar), widths(window, menuButton), navigationBar() (runs backHandler and returns false: the bar never navigates, the host decides).

