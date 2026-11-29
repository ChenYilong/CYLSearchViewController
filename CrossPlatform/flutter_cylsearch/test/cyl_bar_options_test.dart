import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cylsearch/flutter_cylsearch.dart';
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
