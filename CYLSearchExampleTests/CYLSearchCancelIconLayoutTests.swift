//
//  CYLSearchCancelIconLayoutTests.swift
//  CYLSearchExampleTests
//
//  The icon cancel button keeps its cross in the middle of the circle.
//

@testable import CYLSearchViewController
import UIKit
import XCTest

@MainActor
final class CYLSearchCancelIconLayoutTests: XCTestCase {

    private func assertCentered(_ bar: CYLSearchBarView, file: StaticString = #filePath, line: UInt = #line) {
        let button = bar.cancelButton
        XCTAssertEqual(button.bounds.width, button.bounds.height, accuracy: 0.5, "a circle", file: file, line: line)
        guard let imageView = button.imageView else { return XCTFail("no image view", file: file, line: line) }
        button.layoutIfNeeded()
        let center = imageView.convert(CGPoint(x: imageView.bounds.midX, y: imageView.bounds.midY), to: button)
        XCTAssertEqual(center.x, button.bounds.midX, accuracy: 1, "x", file: file, line: line)
        XCTAssertEqual(center.y, button.bounds.midY, accuracy: 1, "y", file: file, line: line)
    }

    func testTheCrossIsCenteredAfterTheButtonAppears() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 375, height: 200))
        let bar = CYLSearchBarView(frame: CGRect(x: 0, y: 0, width: 375, height: 56))
        window.addSubview(bar)
        window.isHidden = false
        bar.cancelButtonStyle = .icon
        bar.layoutIfNeeded()
        bar.showsCancelButton = true
        bar.layoutIfNeeded()
        assertCentered(bar)
        bar.setShowsCancelButton(false, animated: false)
        bar.setShowsCancelButton(true, animated: false)
        bar.layoutIfNeeded()
        assertCentered(bar)
    }

    func testTheCrossIsCenteredWhenEditingShowsTheButton() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 375, height: 200))
        let bar = CYLSearchBarView(frame: CGRect(x: 0, y: 0, width: 375, height: 56))
        window.addSubview(bar)
        window.isHidden = false
        bar.cancelButtonStyle = .icon
        bar.showsCancelButtonWhenEditing = true
        bar.layoutIfNeeded()
        _ = bar.textField.becomeFirstResponder()
        bar.layoutIfNeeded()
        assertCentered(bar)
    }
}
