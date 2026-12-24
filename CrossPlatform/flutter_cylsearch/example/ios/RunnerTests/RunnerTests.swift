import CYLSearchViewController
import Flutter
import UIKit
import XCTest

@testable import cyl_search_view_controller

/// The plugin's BottomSearchBar style (docs/bottom-search-bar.md of the repository).
@MainActor
class RunnerTests: XCTestCase {

  func testBottomBarKeepsItsLookThroughAnUpdate() throws {
    try XCTSkipUnless((CYLSearchBarView.self as AnyObject).responds(to: NSSelectorFromString("bottomSearchBarWithPlaceholder:")),
                      "the CYLSearchViewController release in use has no BottomSearchBar component")
    let engine = FlutterEngine(name: "RunnerTests")
    // An engine that never ran has no messenger to register a handler with.
    XCTAssertTrue(engine.run())
    let arguments: [String: Any] = ["bottomSearchBarStyle": true, "embedsInNavigationBar": false]
    let view = CYLFlutterSearchBarView(frame: CGRect(x: 0, y: 0, width: 390, height: 44), arguments: arguments,
                                       channel: FlutterMethodChannel(name: "RunnerTests", binaryMessenger: engine.binaryMessenger))
    let fill = view.bar.fieldBackgroundColor
    let border = view.bar.fieldBorderColor
    let changed = arguments.merging(["placeholder": "Changed"]) { _, new in new }
    view.apply(changed.merging([
      "showsSearchButton": true,
      "appearance": ["fieldBackgroundColor": 0xFF00FF00],
      "options": ["navigationImage": "assets/tab_list.png"],
    ]) { _, new in new })
    XCTAssertFalse(view.bar.showsSearchButton)
    XCTAssertEqual(view.bar.fieldBackgroundColor, UIColor(red: 0, green: 1, blue: 0, alpha: 1))
    XCTAssertEqual(view.bar.fieldBorderColor, border)
    XCTAssertEqual(view.bar.navigationImage?.renderingMode, .alwaysTemplate)
    // A removed appearance gives the style's look back and keeps the app's newer placeholder.
    view.apply(changed)
    XCTAssertEqual(view.bar.fieldBackgroundColor, fill)
    XCTAssertEqual(view.bar.fieldBorderColor, border)
    XCTAssertEqual(view.bar.placeholder, "Changed")
    XCTAssertNil(view.bar.appearanceStyle)
  }

  // With the component and without it: without, the bar is the default one.
  func testAskedBottomStyleWithoutTheComponentKeepsTheSearchButton() throws {
    try XCTSkipIf((CYLSearchBarView.self as AnyObject).responds(to: NSSelectorFromString("bottomSearchBarWithPlaceholder:")),
                  "the CYLSearchViewController in use has the BottomSearchBar component")
    let engine = FlutterEngine(name: "RunnerTests")
    XCTAssertTrue(engine.run())
    let arguments: [String: Any] = ["bottomSearchBarStyle": true, "embedsInNavigationBar": false]
    let view = CYLFlutterSearchBarView(frame: CGRect(x: 0, y: 0, width: 390, height: 44), arguments: arguments,
                                       channel: FlutterMethodChannel(name: "RunnerTests", binaryMessenger: engine.binaryMessenger))
    view.apply(arguments.merging(["showsSearchButton": false]) { _, new in new })
    XCTAssertTrue(view.bar.showsSearchButton)
  }

  func testWebAddressSettingsReachTheBar() {
    let engine = FlutterEngine(name: "RunnerTests")
    XCTAssertTrue(engine.run())
    let channel = FlutterMethodChannel(name: "RunnerTests", binaryMessenger: engine.binaryMessenger)
    let arguments: [String: Any] = ["embedsInNavigationBar": false, "urlFieldInput": true, "isLoading": true,
                                    "options": ["selectsAllOnFocus": false]]
    let view = CYLFlutterSearchBarView(frame: CGRect(x: 0, y: 0, width: 390, height: 44), arguments: arguments, channel: channel)
    XCTAssertEqual(view.bar.keyboardType, .URL)
    XCTAssertEqual(view.bar.returnKeyType, .go)
    XCTAssertTrue(view.bar.isURLField)
    XCTAssertTrue(view.bar.isLoading)
    // An option beside the preset wins over it.
    XCTAssertFalse(view.bar.selectsAllOnFocus)
    view.apply(arguments.merging(["isLoading": false, "options": ["isURLField": false]]) { _, new in new })
    XCTAssertFalse(view.bar.isLoading)
    XCTAssertFalse(view.bar.isURLField)

    // The input settings of the widget win over the preset too, each one.
    let options: [String: Any] = ["keyboardType": "emailAddress", "returnKeyType": "search",
                                  "autocapitalizationType": "words", "autocorrectionType": "yes",
                                  "showsCancelButtonWhenEditing": false]
    let custom = CYLFlutterSearchBarView(frame: CGRect(x: 0, y: 0, width: 390, height: 44),
                                         arguments: ["embedsInNavigationBar": false, "urlFieldInput": true,
                                                     "options": options],
                                         channel: channel)
    XCTAssertEqual(custom.bar.keyboardType, .emailAddress)
    XCTAssertEqual(custom.bar.returnKeyType, .search)
    XCTAssertEqual(custom.bar.autocapitalizationType, .words)
    XCTAssertEqual(custom.bar.autocorrectionType, .yes)
    XCTAssertFalse(custom.bar.showsCancelButtonWhenEditing)

    // A bar that is not editable is a button: the core asks before editing starts.
    XCTAssertTrue(custom.searchBarViewShouldBeginEditing(custom.bar))
    custom.apply(["embedsInNavigationBar": false, "options": ["isEditable": false]])
    XCTAssertFalse(custom.searchBarViewShouldBeginEditing(custom.bar))
  }

  func testRemovedAppearanceGivesTheNormalFontBack() {
    let engine = FlutterEngine(name: "RunnerTests")
    XCTAssertTrue(engine.run())
    let channel = FlutterMethodChannel(name: "RunnerTests", binaryMessenger: engine.binaryMessenger)
    let arguments: [String: Any] = ["embedsInNavigationBar": false]
    let view = CYLFlutterSearchBarView(frame: CGRect(x: 0, y: 0, width: 390, height: 44), arguments: arguments, channel: channel)
    let normal = view.bar.font
    let fill = view.bar.fieldBackgroundColor
    let border = view.bar.fieldBorderColor
    let borderWidth = view.bar.fieldBorderWidth
    let radius = view.bar.fieldCornerRadius
    let tint = view.bar.tintColor
    let large = arguments.merging(["appearance": [String: Any](), "fontSize": 30.0]) { _, new in new }
    view.apply(large)
    XCTAssertEqual(view.bar.font?.pointSize, 30)
    view.apply(arguments)
    XCTAssertEqual(view.bar.font?.pointSize, normal?.pointSize)
    // The appearance's fill, border, corners and tint go with it.
    XCTAssertEqual(view.bar.fieldBackgroundColor, fill)
    XCTAssertEqual(view.bar.fieldBorderColor, border)
    XCTAssertEqual(view.bar.fieldBorderWidth, borderWidth)
    XCTAssertEqual(view.bar.fieldCornerRadius, radius)
    XCTAssertEqual(view.bar.tintColor, tint)
    // A view created with the large font gets the normal one too.
    let created = CYLFlutterSearchBarView(frame: CGRect(x: 0, y: 0, width: 390, height: 44), arguments: large, channel: channel)
    XCTAssertEqual(created.bar.font?.pointSize, 30)
    created.apply(arguments)
    XCTAssertEqual(created.bar.font?.pointSize, normal?.pointSize)
    // The same without an appearance: the widget's own font size is set and taken back.
    view.apply(arguments.merging(["fontSize": 30.0]) { _, new in new })
    XCTAssertEqual(view.bar.font?.pointSize, 30)
    view.apply(arguments)
    XCTAssertEqual(view.bar.font?.pointSize, normal?.pointSize)
  }
}
