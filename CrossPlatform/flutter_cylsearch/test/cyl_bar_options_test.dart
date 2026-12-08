import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> options(CYLSearchBarView bar) => cylSearchBarViewParameters(bar)['options']! as Map<String, Object?>;

void main() {
  test('settings that are not set are not sent, so the native core keeps its own values', () {
    expect(options(const CYLSearchBarView()), isEmpty);
  });

  test('every optional setting is sent under its iOS name', () {
    const color = Color(0xFF336699);
    const bar = CYLSearchBarView(
      isEditable: false,
      cursorColor: color,
      fieldHeight: 2,
      contentInsets: EdgeInsets.fromLTRB(1, 2, 3, 4),
      fieldBorderWidth: 2,
      searchIconTintColor: color,
      itemTintColor: color,
      fieldBackgroundImage: 'assets/fieldBackgroundImage.png',
      cancelButtonEndsEditing: true,
      clearsTextOnCancel: true,
      clearsTextOnEndEditing: true,
      navigationIcon: CYLSearchBarNavigationIcon.arrow,
      navigationImage: 'assets/navigationImage.png',
      navigationAccessibilityLabel: 'assets/navigationAccessibilityLabel.png',
      navigationBackgroundColor: color,
      navigationShadowOpacity: 2,
      showsVoiceButton: true,
      voiceImage: 'assets/voiceImage.png',
      showsSubmitButton: true,
      submitImage: 'assets/submitImage.png',
      clearImage: 'assets/clearImage.png',
      keyboardType: TextInputType.numberWithOptions(decimal: true),
      returnKeyType: TextInputAction.go,
      autocapitalizationType: TextCapitalization.characters,
      autocorrectionType: CYLTextAutocorrectionType.no,
      isSecureTextEntry: true,
      maximumTextLength: 4,
      isIconified: true,
      iconifiedByDefault: true,
      expansionAnimation: CYLSearchBarExpansionAnimation.circularReveal,
      iconPosition: CYLSearchBarIconPosition.center,
      animationDuration: Duration(milliseconds: 250),
      minimumTextLength: 4,
      searchIndicatorColor: color,
      unselectedSearchAlpha: 2,
      searchFieldWidth: 2,
      newSearchImage: 'assets/newSearchImage.png',
      removeSearchImage: 'assets/removeSearchImage.png',
      dismissesKeyboardOnOutsideTouch: true,
    );
    expect(options(bar), <String, Object?>{
      'isEditable': false,
      'cursorColor': color.toARGB32(),
      'fieldHeight': 2.0,
      'contentInsets': <double>[1, 2, 3, 4],
      'fieldBorderWidth': 2.0,
      'searchIconTintColor': color.toARGB32(),
      'itemTintColor': color.toARGB32(),
      'fieldBackgroundImage': 'assets/fieldBackgroundImage.png',
      'cancelButtonEndsEditing': true,
      'clearsTextOnCancel': true,
      'clearsTextOnEndEditing': true,
      'navigationIcon': 'arrow',
      'navigationImage': 'assets/navigationImage.png',
      'navigationAccessibilityLabel': 'assets/navigationAccessibilityLabel.png',
      'navigationBackgroundColor': color.toARGB32(),
      'navigationShadowOpacity': 2.0,
      'showsVoiceButton': true,
      'voiceImage': 'assets/voiceImage.png',
      'showsSubmitButton': true,
      'submitImage': 'assets/submitImage.png',
      'clearImage': 'assets/clearImage.png',
      'keyboardType': 'decimal',
      'returnKeyType': 'go',
      'autocapitalizationType': 'characters',
      'autocorrectionType': 'no',
      'isSecureTextEntry': true,
      'maximumTextLength': 4,
      'isIconified': true,
      'iconifiedByDefault': true,
      'expansionAnimation': 'circularReveal',
      'iconPosition': 'center',
      'animationDuration': 0.25,
      'minimumTextLength': 4,
      'searchIndicatorColor': color.toARGB32(),
      'unselectedSearchAlpha': 2.0,
      'searchFieldWidth': 2.0,
      'newSearchImage': 'assets/newSearchImage.png',
      'removeSearchImage': 'assets/removeSearchImage.png',
      'dismissesKeyboardOnOutsideTouch': true,
    });
  });

  test('the keyboard names the Android bridge knows', () {
    final names = <TextInputType, String>{
      TextInputType.text: 'text',
      TextInputType.multiline: 'text',
      TextInputType.emailAddress: 'emailAddress',
      TextInputType.url: 'url',
      TextInputType.phone: 'phone',
      TextInputType.number: 'number',
      const TextInputType.numberWithOptions(decimal: true): 'decimal',
    };
    names.forEach((type, name) => expect(options(CYLSearchBarView(keyboardType: type))['keyboardType'], name));
  });

  test('an item sends its look under the iOS names, and only what is set', () {
    final plain = const CYLSearchBarItem.icon(image: 'camera', title: 'Camera').toMap();
    for (final key in <String>['selectedImage', 'itemAccessibilityLabel', 'tintColor', 'backgroundColor', 'selectedBackgroundColor', 'borderColor', 'badgeColor', 'cornerRadius', 'borderWidth', 'itemHeight', 'badgeSize', 'imageSize', 'contentInsets', 'badgeContentInsets', 'imagePositionAdjustment', 'titlePositionAdjustment', 'badgePositionAdjustment']) {
      expect(plain.containsKey(key), isFalse, reason: key);
    }
    const item = CYLSearchBarItem.icon(
      image: 'camera',
      title: 'Camera',
      selectedImage: 'a',
      itemAccessibilityLabel: 'a',
      tintColor: Color(0xFF336699),
      backgroundColor: Color(0xFF336699),
      selectedBackgroundColor: Color(0xFF336699),
      borderColor: Color(0xFF336699),
      badgeColor: Color(0xFF336699),
      cornerRadius: 6,
      borderWidth: 6,
      itemHeight: 6,
      badgeSize: 6,
      imageSize: Size(24, 18),
      contentInsets: EdgeInsets.fromLTRB(1, 2, 3, 4),
      badgeContentInsets: EdgeInsets.fromLTRB(1, 2, 3, 4),
      imagePositionAdjustment: Offset(1, -1),
      titlePositionAdjustment: Offset(1, -1),
      badgePositionAdjustment: Offset(1, -1),
    );
    final sent = item.toMap();
    expect(sent['selectedImage'], 'a');
    expect(sent['itemAccessibilityLabel'], 'a');
    expect(sent['tintColor'], 0xFF336699);
    expect(sent['backgroundColor'], 0xFF336699);
    expect(sent['selectedBackgroundColor'], 0xFF336699);
    expect(sent['borderColor'], 0xFF336699);
    expect(sent['badgeColor'], 0xFF336699);
    expect(sent['cornerRadius'], 6.0);
    expect(sent['borderWidth'], 6.0);
    expect(sent['itemHeight'], 6.0);
    expect(sent['badgeSize'], 6.0);
    expect(sent['imageSize'], <double>[24, 18]);
    expect(sent['contentInsets'], <double>[1, 2, 3, 4]);
    expect(sent['badgeContentInsets'], <double>[1, 2, 3, 4]);
    expect(sent['imagePositionAdjustment'], <double>[1, -1]);
    expect(sent['titlePositionAdjustment'], <double>[1, -1]);
    expect(sent['badgePositionAdjustment'], <double>[1, -1]);
  });

  test('the new events reach their callbacks', () {
    final events = <String>[];
    final bar = CYLSearchBarView(
      onBeginEditing: () => events.add('onBeginEditing'),
      onEndEditing: () => events.add('onEndEditing'),
      onTapWhileNotEditable: () => events.add('onTapWhileNotEditable'),
      onVoiceButtonTap: () => events.add('onVoiceButtonTap'),
      onNavigationButtonTap: () => events.add('onNavigationButtonTap'),
      onIconifiedChanged: (iconified) => events.add('iconified $iconified'),
    );
    for (final method in <String>['didBeginEditing', 'didEndEditing', 'didTapWhileNotEditable', 'didTapVoiceButton', 'didTapNavigationButton']) {
      cylSearchBarViewDispatch(bar, MethodCall(method));
    }
    cylSearchBarViewDispatch(bar, const MethodCall('didChangeIconified', <String, Object?>{'iconified': true}));
    expect(events, <String>['onBeginEditing', 'onEndEditing', 'onTapWhileNotEditable', 'onVoiceButtonTap', 'onNavigationButtonTap', 'iconified true']);
  });
}
