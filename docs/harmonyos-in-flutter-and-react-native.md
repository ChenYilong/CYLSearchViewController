# HarmonyOS in the Flutter and React Native Wrappers: Assessment

## DONE (2026-12-18): how the wrappers treat HarmonyOS today, and whether the ArkTS core can become their HarmonyOS component

- Prompt (verbatim): "新增docs文档 评估目前鸿蒙os系统的适配问题，第一步查看flutter rn平台目前的组件 本仓库是如何处理鸿蒙系统的。 第二步，评估我们已经独立完成了鸿蒙端适配，将鸿蒙端实现作为components集成到flutter rn平台，实现的可行性，以及优缺点。"
- Prompt (English): "Add a docs document that assesses the current HarmonyOS adaptation. Step 1: look at the current Flutter and
  React Native components and how this repository handles HarmonyOS. Step 2: given that the HarmonyOS side is already
  done on its own, assess how feasible it is to integrate the HarmonyOS implementation as a component into the Flutter and
  React Native platforms, and its pros and cons."
- Written from the sources of master `5645d0eb`. Nothing here was built or run: no Flutter or React Native toolchain for
  HarmonyOS is installed on the machine. The statements about the HarmonyOS ports of Flutter and React Native are read
  from public pages (list "Sources" at the end, accessed 2026-12-18) and cite them as [S1] to [S6]. Where the pages were
  blocked or silent, the text says "not found in the sources read" instead of guessing.

## Verdict

| Question | Answer |
| :--- | :--- |
| Do the Flutter and React Native packages support HarmonyOS today? | **No.** Neither declares it and neither has an `ohos` or `harmony` folder. Flutter says so at run time (a "not available" text); React Native does not (below). |
| Is the HarmonyOS core independent of them? | **Yes.** `harmonyos/cylsearch` is a self-contained ArkTS library (HAR) that is packaged for ohpm by itself (publication is manual; `docs/Publishing-Platforms.md` marks the ohpm name unverified). |
| Can it be their HarmonyOS component? | **Technically yes, as a third native shell** beside Android and iOS, because both wrappers are a platform-independent Dart or TypeScript layer over a native view. The shell, not the core, is the work. |
| What decides it? | Not our code: the HarmonyOS ports of Flutter and React Native are separate projects whose recommended or supported versions are older than ours: Flutter 3.35.7 to 3.44 against our 3.50.0 SDK, React Native 0.72, 0.77 and 0.82 (in progress) against our 0.88.0 (see "Versions", [S3] to [S5]). |
| Recommendation | Run a **spike on Flutter first** with one component (`CYLSearchBarView`), and keep the native HAR as the HarmonyOS answer until the spike shows the forks accept our versions. Do React Native second. Details in "Recommendation". |

## Step 1: what the repository does today

### The HarmonyOS library itself

- `harmonyos/cylsearch`, package `cyl-search-view-controller` 0.1.0, entry `Index.ets`, 9 ArkTS files, 9,876 lines (the Android core is 9,319 lines of Kotlin, the iOS core 9,982 lines of Swift). ArkUI state management V2 (`@ComponentV2`), HarmonyOS 6.0.1 (API 21) and up (`harmonyos/build-profile.json5`). It depends on CYLTableViewPlaceHolder, CollectionViewClassifyMenu, cyl-badge and cyl-utils from `harmonyos/vendor`.
- Its API matches iOS name for name (`docs/harmonyos-api-alignment.md`, scored by `scripts/harmonyos-api-alignment.py`), with the internals migrated from the Android Kotlin sources (`docs/instructions/harmonyos.md`).
- It was written with the wrappers in mind. `CYLSearchBarItem.item(dictionary:)` is written for the cross-platform wrappers (`CYLSearchBarView.ets` says "as the cross-platform wrappers send them"): a bar item from plain values. `CYLSearchNavigationBar.backHandler` is there because "a Flutter route pops, a React Native screen closes". `leadingViewMargins` follows the Flutter name. Those are the seams a wrapper needs, so the API surface is not the obstacle.
- Distribution: the HAR goes to the OpenHarmony third-party library center (ohpm) by hand, with no CI step (`docs/Publishing-Platforms.md`). The example app `harmonyos/entry` runs on the Mate 70 Pro emulator.

### Flutter (`CrossPlatform/flutter_cylsearch`)

| Item | Finding |
| :--- | :--- |
| Declared platforms | `pubspec.yaml` lists `android` (`FlutterCylsearchPlugin`) and `ios` (`FlutterCylsearchPlugin`) only. |
| Dart layer | `lib/` is 3,503 lines of Dart, written once for both platforms: widgets (`CYLSearchView`, list view, load-progress HUD, resources) that talk to the native view over a `MethodChannel` (`cyl_search/resources`, and one channel per view id). |
| Native layer | Android 1,410 lines of Kotlin (`FlutterCylsearchPlugin.kt`, `CYLFlutterBarOptions.kt`, `CYLFlutterSubmitGate.kt`), which depends on the published `cyl-search-view-controller` AAR. iOS 1,129 lines of Swift in `FlutterCylsearchPlugin.swift` (1,163 with the 34-line `Package.swift`), through Swift Package Manager. |
| The one switch | `_platformView(...)` in `lib/src/cyl_search_view.dart` chooses the embedding by `defaultTargetPlatform`: `UiKitView` on iOS, hybrid composition (`PlatformViewLink` with `AndroidViewSurface`) on Android. Every other platform, HarmonyOS included, reaches `default:` and shows the text "`<viewType> is not available on <platform>`". |
| Test seam | `cylPlatformViewOverride` (`@visibleForTesting`) replaces the native view, so the Dart side already runs without a platform view. |

### React Native (`CrossPlatform/react-native-cylsearch`)

| Item | Finding |
| :--- | :--- |
| Declared platforms | `package.json` keywords `ios` and `android`; `codegenConfig` has an `android` package (`com.cylsearch`) and an `ios` component list. No HarmonyOS target. |
| TypeScript layer | `src/` is 4,006 lines without tests (5,888 with `__tests__` and `testSupport`). Five Fabric components declared with `codegenNativeComponent` (`CylsearchView`, `CylsearchBarView`, `CylsearchListView`, `CylsearchTagListView`, `CylsearchPlaceholderView`) and one native module for the resources (`NativeCylsearchResources`). |
| Native layer | Android 2,723 lines (Kotlin view managers `CylsearchBarViewManager`, `CylsearchListViewManager`, ...), iOS 1,851 lines (Objective-C++, `.mm` and `.h`). |
| Platform checks | `index.tsx` has four `Platform.OS` checks, none of them a HarmonyOS or platform-support guard. `const supported = Platform.OS === 'android'` (lines 697, 828, 1217) only gates the **imperative handle** (`send` and `ask` commands such as `clearHistory`, `showEmptyView`, `requestState` return nothing when it is false, so on iOS too), the launch and content overlays and the suggestion-cache sync. The native component itself, e.g. `<CylsearchViewNative>`, is rendered on every OS. The bar height default is `Platform.OS === 'ios' ? 44 : 56`. So on HarmonyOS React Native would try to render a native component that no HarmonyOS side registers; what it does then (an error or a blank view) is not found in the sources read. |
| Version | React Native 0.88.0 (`devDependencies`), new architecture only (Fabric components). |

### The documents

`docs/android-and-cross-platform.md` and `docs/harmonyos-cross-platform.md` say that "React Native components `CYLSearchBarView` and `CYLSearchView` on the native cores, Flutter as well": the wrappers sit on the **iOS and Android cores**, and the HarmonyOS ArkTS core is a separate product. No document plans a HarmonyOS target for Flutter or React Native. The parity tables (`docs/flutter-api-alignment.md`, `docs/react-native-api-alignment.md`) score the wrappers against iOS and have no HarmonyOS column.

### Summary of step 1

HarmonyOS is **not handled** by either wrapper: Flutter shows a "not available" text; React Native has no HarmonyOS branch at all (it renders the same native components on every OS, which no HarmonyOS native side provides). This is by absence, not by design: nothing in either package names HarmonyOS. What the repository does well is the opposite side: the wrappers are thin native shells over a shared Dart or TypeScript layer, which is the shape that makes a third shell possible.

## Step 2: using the ArkTS core as the wrappers' HarmonyOS component

### What each wrapper needs from a native shell

| Need | Flutter | React Native |
| :--- | :--- | :--- |
| A native view embedded in the framework's UI | A platform view (a factory registered under the view type, created with the creation parameters) | A Fabric component (a view manager, props and commands from the codegen spec) |
| Props and state to the view | Creation parameters, then method-channel calls | Props, then commands |
| Events back | Method channel from the view | Event emitters in the spec |
| Resources (strings, cache) | Method channel `cyl_search/resources` | Native module |
| The native library | The core as a dependency | The core as a dependency |

The ArkTS core already has the right inner API for all of that (item dictionaries, `backHandler`, delegates). A HarmonyOS shell would translate the same messages into calls on `CYLSearchBarView` and `CYLSearchView`, as the Kotlin and Swift shells do.

### Paths

| Path | What it is | Feasible? |
| :--- | :--- | :--- |
| **A. Flutter for HarmonyOS plugin** | An `ohos/` ArkTS folder in `flutter_cylsearch` (plugin class plus a platform view that hosts the ArkTS component), declared under `flutter: plugin: platforms: ohos:` with `package` and `pluginClass` [S1]; its `ohos/` module has `oh-package.json5`, `index.ets` and `src/main/ets` and depends on `@ohos/flutter_ohos` [S1]. The shell extends `PlatformViewFactory`, registers it under a view type in `onAttachedToEngine`, and returns the ArkUI view as a `WrappedBuilder` built from a `@Builder` function; the Dart side uses `OhosView(viewType: ...)` [S2]. The Dart `_platformView` gains an `ohos` branch. | Likely for the bar, by the pattern shown in community articles (unconfirmed by a build): a `@ComponentV2` is a struct, and the pattern in [S2] hands the engine a `@Builder` that places a struct (the example places a `Web` component). Keyboard and focus inside such a view: not found in the sources read. |
| **B. React Native for HarmonyOS component** | A custom component on the HarmonyOS React Native port. The guide has two kinds: an ArkTS custom component ("only leaf node components are supported": an `@Builder` wired into `RNSurface` and a `Descriptor`) and a C-API component (`ComponentInstanceFactoryDelegate`, `ComponentDescriptor`, `JSIBinder`) [S6]. Props and event emitters are C++ classes bound to the descriptor, and the guide recommends Codegen for the glue [S6]. | Possible, heavier than A. A search bar is a leaf for React Native, so the ArkTS kind fits; the guide's ArkTS walkthrough includes the C++ Props and Emitter classes, and it does not say whether they are optional for an ArkTS-only component. Text input, focus and keyboard: not found in the sources read. |
| **C. Do nothing in the wrappers** | A HarmonyOS app that uses Flutter or React Native depends on the HAR directly and calls it from its own ArkTS code, next to the framework. | Always possible; gives HarmonyOS users the native bar but not through the Flutter or React Native API. |
| **D. Reimplement in Dart or TypeScript** | Draw the bar in the framework instead of in a native view. | Rejected: it leaves the "native cores" design, doubles the behavior to keep in step and loses iOS and Android parity. |

### Versions

| Item | Ours | HarmonyOS port |
| :--- | :--- | :--- |
| Flutter | `pubspec.yaml`: Dart SDK `^3.13.7`, Flutter `>=3.3.0` | The fork's repository shows the branch `oh-3.35.7-release` and says that engine builds for 3.35.7 and later come from its sources [S3]; its package table lists "recommended" framework versions 3.7, 3.22, 3.27, 3.35, 3.41 and 3.44 [S4] (that page was read in part). Our SDK on the Windows machine is Flutter 3.50.0 (`flutter --version`, 2026-12-18) and the example needs Dart `^3.13.7`: **newer than every version in [S3] and [S4]**. The shell cannot share an unchanged `pubspec` with Android and iOS until the fork reaches our SDK, unless it lives in its own package with its own constraint. |
| React Native | 0.88.0, Fabric | "For now, RNOH supports React Native 0.77 and 0.72, and we're currently working on adding support for 0.82"; it is built on the New Architecture (blog of 2026-01-14, [S5]). Our 0.88.0 is **six minor versions newer than 0.82**. A search result summary mentions a 0.84 line, but its release notes page was blocked, so it is not relied on. |
| HarmonyOS | API 21 (HarmonyOS 6.0.1) | Same device and SDK: no new requirement. |

### Pros

- **No new product logic.** The behavior (state, filtering, caching, event order) is in the ArkTS core, scored against iOS. A shell only forwards messages; the Dart and TypeScript layers stay as they are.
- **The shape is proven twice.** Android and iOS already work as native shells over the same Dart and TypeScript layers; the Flutter side already runs without a platform view in tests (`cylPlatformViewOverride`), so the Dart half of path A is testable on the Windows machine without a device.
- **One API for apps.** A Flutter or React Native app gets HarmonyOS with no code change in the app, only a dependency.
- **The core API was made for wrappers** (item dictionaries, `backHandler`).
- **Shell size is bounded.** Judged from the existing shells, a HarmonyOS shell is about 1,100 to 2,700 lines (Flutter 1,129 to 1,410, React Native 1,851 to 2,723). This is an estimate by analogy, not a measured number.

### Cons and risks

- **Both HarmonyOS ports are third-party forks.** Their release cadence, the versions they support and their API are outside this repository. The sources show a gap on both sides: Flutter 3.50.0 against 3.35.7 to 3.44 [S3] [S4], React Native 0.88.0 against 0.77 to 0.82 [S5]. We cannot hold Android and iOS back, so the HarmonyOS shell waits for the ports or lives in a package with older constraints. This is the biggest risk.
- **ArkUI is declarative.** A `@ComponentV2` struct cannot be handed over as a view object; it has to be wrapped for the host framework's node tree. Focus, soft keyboard, text selection and the back gesture are the places where the iOS and Android shells needed care, and ArkUI's differ.
- **Two toolchains to keep green.** There is no HarmonyOS CI step today (the HAR is published by hand, `docs/Publishing-Platforms.md`). A third shell would have no automated build, and the local checks cannot cover it without DevEco Studio and a Flutter or React Native for HarmonyOS SDK.
- **The wrappers' parity tables get a third column.** Every new API would need a HarmonyOS member in the same task (`docs/flutter-api-alignment.md`, `docs/react-native-api-alignment.md`, plus the reverse tables, which still have TODO rows).
- **Packaging.** Flutter and React Native packages on HarmonyOS are published through their own channels (a Flutter plugin with an `ohos` platform entry [S1]; for React Native a package that the port's sample installs as a `.tgz` or from npm, not confirmed beyond that) the HAR dependencies (`cyl-table-view-place-holder`, `cyl-collection-view-classify-menu`, `cyl-badge`, `cyl-utils`) are `file:../vendor` paths today and would have to resolve from a registry.
- **Testing.** Without a device test for the shell, the only proof is the emulator (Mate 70 Pro, API 21), by hand, as the HarmonyOS example is checked today.

### Comparison of the two wrappers

| Point | Flutter | React Native |
| :--- | :--- | :--- |
| Native shell today | 1,129 to 1,410 lines per platform | 1,851 to 2,723 lines per platform |
| Embedding | One platform view per widget, parameters through the engine codec | Five Fabric components, codegen spec per component, C++ Props, Emitter and Descriptor classes on HarmonyOS [S6] |
| Where the platform choice lives | One function, `_platformView` | Spread: `Platform.OS` checks in `index.tsx` and the codegen config |
| Dart or TypeScript layer tested without native | Yes, `cylPlatformViewOverride` | Partly: jest tests with `testSupport` |
| Main external dependency | The Flutter fork for HarmonyOS | The React Native port for HarmonyOS |
| Estimated effort for the bar only | Small to medium | Medium to large |

## Recommendation

1. **Do path C now, at no cost.** Say in both wrappers' READMEs that HarmonyOS is not supported through them, and name the HAR (`cyl-search-view-controller`, once its ohpm publication is confirmed) as the way for a HarmonyOS app that also uses the framework. Today a Flutter user finds out only from "not available on ..." at run time, and a React Native user from whatever the HarmonyOS port does with an unregistered native component.
2. **Spike path A (Flutter), the bar only, in its own package.** The sources changed one detail of the first plan: our SDK (3.50.0) is newer than every fork version found, so the spike runs with the fork's SDK in a separate example and a separate package with its own Dart constraint (whether an `implements:` split as in [S1] fits is open: our package has no platform-interface package), and does not touch the Android and iOS `pubspec`. Goal: the bar on the Mate 70 Pro emulator, reporting `onSubmit`. The Dart layer needs a single new `case` in `_platformView`. Flutter stays first because its pattern is shown in community articles ([S1], [S2], not official documentation) and its version gap is comparable to React Native's, so the order rests on that pattern, not on the gap.
3. **Decide on React Native after the spike.** The port is six minor versions behind ours [S5], the shell is the larger piece, and the ArkTS custom-component path is leaf-only with C++ glue [S6]. Revisit when a version at or near 0.88 is announced.
4. **Do not start path D.**

Questions the spike must answer before any commitment:

| # | Question | Why it matters |
| :--- | :--- | :--- |
| 1 | Does the fork reach Flutter 3.50 (our Dart `^3.13.7`) before we need it, or do we publish a separate package with older constraints? [S3] [S4] show 3.35.7 to 3.44 only. | Decides whether the shell can share the package with Android and iOS. |
| 2 | Does a `@ComponentV2` hosted through the `WrappedBuilder` pattern [S2] keep keyboard focus, text selection and the back gesture? (Not found in the sources read.) | The bar is a text field. |
| 3 | Can the HAR's `file:../vendor` dependencies be resolved from a registry for a package that is not in this tree? | Needed for any published package. |
| 4 | Is the C++ part optional for an ArkTS custom component, and does a custom component take keyboard focus? (Not found in the sources read.) Which version near 0.88 will the port support, and when? | Decides path B. |
| 5 | Can CI build a HarmonyOS shell, or is it by hand? | Decides whether the parity rule can be enforced. |

## Open items for the owner

- Whether HarmonyOS support through the wrappers is wanted at all, or the HAR is enough.
- Whether the repository may pin the HarmonyOS forks of Flutter and React Native as development tools (a decision about third-party toolchains).
- Who owns a HarmonyOS shell: this Windows side (it owns every non-iOS platform) would.

## How the line counts were made

At the merge of master `5645d0eb`, in the repository root, with `wc -l` over the concatenated files: `find harmonyos/cylsearch/src/main -name '*.ets'` 9,876; `find android/merged/cylsearch/src/main -name '*.kt'` 9,319; `find Sources/CYLSearchBar -name '*.swift'` 9,982; Flutter `lib` `*.dart` 3,503, `android/src` `*.kt` 1,410, `ios` plugin `.swift` 1,129 (`Package.swift` 34 more); React Native `src` `*.ts` and `*.tsx` 4,006 without `__tests__` and `testSupport`, 5,888 with them, `android/src` `*.kt` 2,723, `ios` `*.mm` and `*.h` 1,851. They are sizes, not effort: the shell estimates above are by analogy.

## Sources

All accessed 2026-12-18. Pages on gitcode.com rate-limit anonymous readers; where one was blocked it is not cited. [S4] was read in part (the end of the page was a summary, not the text).

| Id | Page | Used for |
| :--- | :--- | :--- |
| S1 | https://dev.to/flfljh/adapting-flutter-plugins-for-openharmony-ohos-1ek2 | The `ohos` platform key (`package`, `pluginClass`, `dartPluginClass`, `implements`), the plugin module layout (`oh-package.json5`, `index.ets`, `src/main/ets`), the `@ohos/flutter_ohos` dependency |
| S2 | https://developer.cloud.tencent.com/article/2460962 | `PlatformViewFactory` and `PlatformView` in ArkTS, the registration under a view type, the `@Builder` returned as a `WrappedBuilder`, the Dart `OhosView` |
| S3 | https://gitcode.com/openharmony-sig/flutter_flutter | Default branch `oh-3.35.7-release`; engine builds for 3.35.7 and later come from its sources |
| S4 | https://gitcode.com/openharmony-sig/flutter_packages | Package table with Flutter framework versions 3.7, 3.22, 3.27, 3.35, 3.41, 3.44 |
| S5 | https://swmansion.com/blog/huawei-x-software-mansion-bringing-react-native-support-to-harmonyos-next-82e02bd75549 | React Native 0.77 and 0.72 supported, 0.82 in progress, New Architecture |
| S6 | https://gitee.com/openharmony-sig/ohos_react_native/blob/master/docs/en/custom-components.md | Fabric custom components: ArkTS kind (leaf nodes only) and C-API kind, the C++ Props and Emitter classes, Codegen |
