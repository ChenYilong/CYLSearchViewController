# HarmonyOS in the Flutter and React Native Wrappers: Assessment

## DONE (2026-12-18): how the wrappers treat HarmonyOS today, and whether the ArkTS core can become their HarmonyOS component

- Prompt (verbatim): "新增docs文档 评估目前鸿蒙os系统的适配问题，第一步查看flutter rn平台目前的组件 本仓库是如何处理鸿蒙系统的。 第二步，评估我们已经独立完成了鸿蒙端适配，将鸿蒙端实现作为components集成到flutter rn平台，实现的可行性，以及优缺点。"
- Prompt (English): "Add a docs document that assesses the current HarmonyOS adaptation. Step 1: look at the current Flutter and
  React Native components and how this repository handles HarmonyOS. Step 2: given that the HarmonyOS side is already
  done on its own, assess how feasible it is to integrate the HarmonyOS implementation as a component into the Flutter and
  React Native platforms, and its pros and cons."
- Written from the sources of master `95a874dc`. Nothing here was built or run: no Flutter or React Native toolchain for
  HarmonyOS is installed on the machine. Statements about the HarmonyOS ports of Flutter and React Native are from general
  knowledge of those projects and are marked **(unverified)**; check them before a decision.

## Verdict

| Question | Answer |
| :--- | :--- |
| Do the Flutter and React Native packages support HarmonyOS today? | **No.** Neither declares it, neither has an `ohos` or `harmony` folder, and each one says so at run time (below). |
| Is the HarmonyOS core independent of them? | **Yes.** `harmonyos/cylsearch` is a self-contained ArkTS library (HAR) that is also published by itself. |
| Can it be their HarmonyOS component? | **Technically yes, as a third native shell** beside Android and iOS, because both wrappers are a platform-independent Dart or TypeScript layer over a native view. The shell, not the core, is the work. |
| What decides it? | Not our code: the HarmonyOS ports of Flutter and React Native are third-party forks that track upstream with a delay **(unverified)**. Our Flutter and React Native versions are recent (see "Versions"). |
| Recommendation | Run a **spike on Flutter first** with one component (`CYLSearchBarView`), and keep the native HAR as the HarmonyOS answer until the spike shows the forks accept our versions. Do React Native second. Details in "Recommendation". |

## Step 1: what the repository does today

### The HarmonyOS library itself

- `harmonyos/cylsearch`, package `cyl-search-view-controller` 0.1.0, entry `Index.ets`, 9 ArkTS files, 9,876 lines (the Android core is 9,319 lines of Kotlin, the iOS core 9,982 lines of Swift). ArkUI state management V2 (`@ComponentV2`), HarmonyOS 6.0.1 (API 21) and up (`harmonyos/build-profile.json5`). It depends on CYLTableViewPlaceHolder, CollectionViewClassifyMenu, cyl-badge and cyl-utils from `harmonyos/vendor`.
- Its API matches iOS name for name (`docs/harmonyos-api-alignment.md`, scored by `scripts/harmonyos-api-alignment.py`), with the internals migrated from the Android Kotlin sources (`docs/instructions/harmonyos.md`).
- It was written with the wrappers in mind. `CYLSearchBarItem.item(dictionary:)` is documented as "for the cross-platform wrappers (Flutter, React Native)": a bar item from plain values. `CYLSearchNavigationBar.backHandler` is there because "a Flutter route pops, a React Native screen closes". `leadingViewMargins` follows the Flutter name. Those are the seams a wrapper needs, so the API surface is not the obstacle.
- Distribution: the HAR goes to the OpenHarmony third-party library center (ohpm) by hand, with no CI step (`docs/Publishing-Platforms.md`). The example app `harmonyos/entry` runs on the Mate 70 Pro emulator.

### Flutter (`CrossPlatform/flutter_cylsearch`)

| Item | Finding |
| :--- | :--- |
| Declared platforms | `pubspec.yaml` lists `android` (`FlutterCylsearchPlugin`) and `ios` (`FlutterCylsearchPlugin`) only. |
| Dart layer | `lib/` is 3,503 lines, written once for both platforms: widgets (`CYLSearchView`, list view, load-progress HUD, resources) that talk to the native view over a `MethodChannel` (`cyl_search/resources`, and one channel per view id). |
| Native layer | Android 1,410 lines of Kotlin (`FlutterCylsearchPlugin.kt`, `CYLFlutterBarOptions.kt`, `CYLFlutterSubmitGate.kt`), which depends on the published `cyl-search-view-controller` AAR. iOS 1,163 lines of Swift (`FlutterCylsearchPlugin.swift`), through Swift Package Manager. |
| The one switch | `_platformView(...)` in `lib/src/cyl_search_view.dart` chooses the embedding by `defaultTargetPlatform`: `UiKitView` on iOS, hybrid composition (`PlatformViewLink` with `AndroidViewSurface`) on Android. Every other platform, HarmonyOS included, reaches `default:` and shows the text "`<viewType> is not available on <platform>`". |
| Test seam | `cylPlatformViewOverride` (`@visibleForTesting`) replaces the native view, so the Dart side already runs without a platform view. |

### React Native (`CrossPlatform/react-native-cylsearch`)

| Item | Finding |
| :--- | :--- |
| Declared platforms | `package.json` keywords `ios` and `android`; `codegenConfig` has an `android` package (`com.cylsearch`) and an `ios` component list. No HarmonyOS target. |
| TypeScript layer | `src/` is 5,888 lines. Five Fabric components declared with `codegenNativeComponent` (`CylsearchView`, `CylsearchBarView`, `CylsearchListView`, `CylsearchTagListView`, `CylsearchPlaceholderView`) and one native module for the resources (`NativeCylsearchResources`). |
| Native layer | Android 2,723 lines (Kotlin view managers `CylsearchBarViewManager`, `CylsearchListViewManager`, ...), iOS 1,851 lines (Objective-C++, `.mm` and `.h`). |
| Run-time guard | `Platform.OS === 'android'` sets a `supported` flag in `index.tsx`, and the bar's height default is `Platform.OS === 'ios' ? 44 : 56`; any other OS falls to the Android values. |
| Version | React Native 0.88.0 (`devDependencies`), new architecture only (Fabric components). |

### The documents

`docs/android-and-cross-platform.md` and `docs/harmonyos-cross-platform.md` say that "React Native components `CYLSearchBarView` and `CYLSearchView` on the native cores, Flutter as well": the wrappers sit on the **iOS and Android cores**, and the HarmonyOS ArkTS core is a separate product. No document plans a HarmonyOS target for Flutter or React Native. The parity tables (`docs/flutter-api-alignment.md`, `docs/react-native-api-alignment.md`) score the wrappers against iOS and have no HarmonyOS column.

### Summary of step 1

HarmonyOS is **not handled** by either wrapper: Flutter shows a "not available" text, React Native falls back to Android values and a `supported` flag that is false. This is by absence, not by design: nothing in either package names HarmonyOS. What the repository does well is the opposite side: the wrappers are thin native shells over a shared Dart or TypeScript layer, which is the shape that makes a third shell possible.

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
| **A. Flutter for HarmonyOS plugin** | An `ohos/` ArkTS folder in `flutter_cylsearch` (plugin class plus a platform view that hosts the ArkTS component), declared under `platforms: ohos` **(unverified: the key and the embedding API come from the OpenHarmony Flutter fork)**. The Dart `_platformView` gains a HarmonyOS branch. | Probably, for the bar. ArkUI components are declarative `struct`s, so the shell has to host one through a builder node (`BuilderNode` or `NodeContainer`) **(unverified)**. |
| **B. React Native for HarmonyOS component** | A custom component on the HarmonyOS React Native port (a view factory in ArkTS and, for Fabric, a C++ part generated from the same codegen spec) **(unverified)**. | Probably, but heavier than A: it touches C++ and the codegen, and the port has to support the Fabric architecture and our React Native version. |
| **C. Do nothing in the wrappers** | A HarmonyOS app that uses Flutter or React Native depends on the ohpm HAR directly and calls it from its own ArkTS code, next to the framework. | Always possible; gives HarmonyOS users the native bar but not through the Flutter or React Native API. |
| **D. Reimplement in Dart or TypeScript** | Draw the bar in the framework instead of in a native view. | Rejected: it leaves the "native cores" design, doubles the behavior to keep in step and loses iOS and Android parity. |

### Versions

| Item | Ours | HarmonyOS port |
| :--- | :--- | :--- |
| Flutter | `pubspec.yaml`: Dart SDK `^3.13.7`, Flutter `>=3.3.0` | The OpenHarmony Flutter fork follows Flutter's stable releases with a delay **(unverified)**; which Flutter version it supports decides everything for path A. |
| React Native | 0.88.0, Fabric | The HarmonyOS React Native port supports a list of React Native versions that lags behind upstream **(unverified)**; our 0.88.0 is likely newer than it. |
| HarmonyOS | API 21 (HarmonyOS 6.0.1) | Same device and SDK: no new requirement. |

### Pros

- **No new product logic.** The behavior (state, filtering, caching, event order) is in the ArkTS core, scored against iOS. A shell only forwards messages; the Dart and TypeScript layers stay as they are.
- **The shape is proven twice.** Android and iOS already work as native shells over the same Dart and TypeScript layers; the Flutter side already runs without a platform view in tests (`cylPlatformViewOverride`), so the Dart half of path A is testable on the Windows machine without a device.
- **One API for apps.** A Flutter or React Native app gets HarmonyOS with no code change in the app, only a dependency.
- **The core API was made for wrappers** (item dictionaries, `backHandler`).
- **Shell size is bounded.** Judged from the existing shells, a HarmonyOS shell is about 1,200 to 2,800 lines (Flutter 1,163 to 1,410, React Native 1,851 to 2,723). This is an estimate by analogy, not a measured number.

### Cons and risks

- **Both HarmonyOS ports are third-party forks.** Their release cadence, the versions they support and their API are outside this repository. If the Flutter or React Native version we ship is newer than what the fork supports, either we hold the wrappers back or HarmonyOS stays behind **(unverified, the biggest risk)**.
- **ArkUI is declarative.** A `@ComponentV2` struct cannot be handed over as a view object; it has to be wrapped for the host framework's node tree. Focus, soft keyboard, text selection and the back gesture are the places where the iOS and Android shells needed care, and ArkUI's differ.
- **Two toolchains to keep green.** There is no HarmonyOS CI step today (the HAR is published by hand, `docs/Publishing-Platforms.md`). A third shell would have no automated build, and the local checks cannot cover it without DevEco Studio and a Flutter or React Native for HarmonyOS SDK.
- **The wrappers' parity tables get a third column.** Every new API would need a HarmonyOS member in the same task (`docs/flutter-api-alignment.md`, `docs/react-native-api-alignment.md`, plus the reverse tables, which still have TODO rows).
- **Packaging.** Flutter and React Native packages on HarmonyOS are published through their own channels (pub.dev with an `ohos` entry, a package that the HarmonyOS React Native port can resolve) **(unverified)**; the HAR dependencies (`cyl-table-view-place-holder`, `cyl-collection-view-classify-menu`, `cyl-badge`, `cyl-utils`) are `file:../vendor` paths today and would have to resolve from a registry.
- **Testing.** Without a device test for the shell, the only proof is the emulator (Mate 70 Pro, API 21), by hand, as the HarmonyOS example is checked today.

### Comparison of the two wrappers

| Point | Flutter | React Native |
| :--- | :--- | :--- |
| Native shell today | 1,163 to 1,410 lines per platform | 1,851 to 2,723 lines per platform |
| Embedding | One platform view per widget, parameters through the engine codec | Five Fabric components, codegen spec per component, C++ glue on HarmonyOS **(unverified)** |
| Where the platform choice lives | One function, `_platformView` | Spread: `Platform.OS` checks in `index.tsx` and the codegen config |
| Dart or TypeScript layer tested without native | Yes, `cylPlatformViewOverride` | Partly: jest tests with `testSupport` |
| Main external dependency | The Flutter fork for HarmonyOS | The React Native port for HarmonyOS |
| Estimated effort for the bar only | Small to medium | Medium to large |

## Recommendation

1. **Do path C now, at no cost.** Say in both wrappers' READMEs that HarmonyOS is not supported through them, and name the HAR (`cyl-search-view-controller` on ohpm) as the way for a HarmonyOS app that also uses the framework. Today the user finds out only from "not available on ..." at run time.
2. **Spike path A (Flutter), the bar only.** Goal: a Flutter example on the Mate 70 Pro emulator that shows `CYLSearchBarView` and reports `onSubmit`. It answers the unknowns below at the lowest cost, and the Dart layer needs a single new `case` in `_platformView`.
3. **Decide on React Native after the spike.** The React Native shell is the larger piece and rests on the less certain port; the spike's answers about versions and builder nodes carry over.
4. **Do not start path D.**

Questions the spike must answer before any commitment:

| # | Question | Why it matters |
| :--- | :--- | :--- |
| 1 | Which Flutter version does the HarmonyOS fork support, and does our `pubspec` constraint allow it? | Decides whether the shell can share the package with Android and iOS. |
| 2 | Can a platform view host a `@ComponentV2` through a builder node, and do keyboard focus and the back gesture work? | The bar is a text field. |
| 3 | Can the HAR's `file:../vendor` dependencies be resolved from a registry for a package that is not in this tree? | Needed for any published package. |
| 4 | Which React Native versions does the HarmonyOS port support, and does it support Fabric custom components? | Decides path B outright. |
| 5 | Can CI build a HarmonyOS shell, or is it by hand? | Decides whether the parity rule can be enforced. |

## Open items for the owner

- Whether HarmonyOS support through the wrappers is wanted at all, or the HAR is enough.
- Whether the repository may pin the HarmonyOS forks of Flutter and React Native as development tools (a decision about third-party toolchains).
- Who owns a HarmonyOS shell: this Windows side (it owns every non-iOS platform) would.
