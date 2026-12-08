import 'package:flutter/services.dart';
import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('cyl_bar_methods_test');
  final calls = <MethodCall>[];

  void answer(Future<Object?>? Function(MethodCall)? handler) =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, handler);

  setUp(calls.clear);
  tearDown(() {
    answer(null);
    CYLSearchBarAppearance.defaultAppearance = const CYLSearchBarAppearance();
  });

  test('the controller sends each call with its values and reads the state', () async {
    answer((call) async {
      calls.add(call);
      if (call.method == 'submit') return true;
      if (call.method == 'state') {
        return <String, Object?>{'selectedIndex': 1, 'isBackButtonShown': true, 'backButtonProgress': 1.0};
      }
      return null;
    });
    final controller = CYLSearchBarWidgetController()..attach(channel);
    await controller.setText('a', submit: true);
    expect(await controller.submit(), isTrue);
    await controller.performFirstLevelTap();
    await controller.hideBackButton(animated: false);
    await controller.hideKeyboard();
    await controller.setIconified(true);
    final state = (await controller.state())!;
    expect(<Object>[state.selectedIndex, state.selectedSearchIndex, state.isBackButtonShown, state.backButtonProgress],
        <Object>[1, -1, true, 1.0]);
    expect(calls.map((call) => '${call.method} ${call.arguments}'), <String>[
      'setText {text: a, submit: true}',
      'submit null',
      'performFirstLevelTap null',
      'hideBackButton {animated: false}',
      'hideKeyboard null',
      'setIconified {iconified: true, animated: true}',
      'state null',
    ]);
  });

  test('a native view without the new calls answers nothing instead of throwing', () async {
    final controller = CYLSearchBarWidgetController()..attach(channel);
    await controller.hideKeyboard();
    expect(await controller.submit(), isFalse);
    expect(await controller.state(), isNull);
  });

  test('shouldSubmitText answers the native view; without it every text is allowed', () async {
    const call = MethodCall('shouldSubmitText', <String, Object?>{'text': 'ada'});
    expect(await cylSearchBarViewShouldSubmit(const CYLSearchBarView(), call), isTrue);
    final refusing = CYLSearchBarView(shouldSubmitText: (text) async => text != 'ada');
    expect(await cylSearchBarViewShouldSubmit(refusing, call), isFalse);
    expect(cylSearchBarViewParameters(refusing)['asksBeforeSubmit'], isTrue);
    expect(cylSearchBarViewParameters(const CYLSearchBarView()).containsKey('asksBeforeSubmit'), isFalse);
  });

  test('a bar that uses the default appearance sends it under its own appearance', () {
    CYLSearchBarAppearance.defaultAppearance = const CYLSearchBarAppearance(cancelTitle: 'Close', tintColor: Color(0xFF112233));
    const own = CYLSearchBarView(usesDefaultAppearance: true, appearance: CYLSearchBarAppearance(tintColor: Color(0xFF445566)));
    final sent = cylSearchBarViewParameters(own);
    expect(sent['usesDefaultAppearance'], isTrue);
    final look = sent['appearance']! as Map<String, Object?>;
    expect(look['cancelTitle'], 'Close');
    expect(look['tintColor'], 0xFF445566);
    // The bar keeps the default it was created with.
    final taken = CYLSearchBarAppearance.defaultAppearance;
    CYLSearchBarAppearance.defaultAppearance = const CYLSearchBarAppearance(cancelTitle: 'Later');
    final kept = cylSearchBarViewParameters(own, defaultAppearance: taken)['appearance']! as Map<String, Object?>;
    expect(kept['cancelTitle'], 'Close');
    expect(cylSearchBarViewParameters(const CYLSearchBarView())['appearance'], isNull);
  });

  test('the new appearance values are sent only when set, and copyWith keeps the rest', () {
    const plain = CYLSearchBarAppearance(cancelTitle: 'a');
    for (final key in <String>[
      'font', 'searchIconImage', 'clearIconImage', 'textFieldBackgroundImage', 'barBackgroundImage', 'barBorderColor',
      'hidesBarBackground',
    ]) {
      expect(plain.toMap().containsKey(key), isFalse, reason: key);
    }
    final sent = plain.copyWith(
      font: const CYLSearchBarFont(size: 15, weight: FontWeight.w600),
      searchIconImage: 's.png',
      clearIconImage: 'c.png',
      textFieldBackgroundImage: 't.png',
      barBackgroundImage: 'b.png',
      barBorderColor: const Color(0xFF010203),
      hidesBarBackground: false,
    ).toMap();
    expect(sent['cancelTitle'], 'a');
    expect(sent['font'], <String, Object?>{'size': 15.0, 'weight': 600});
    expect(sent['searchIconImage'], 's.png');
    expect(sent['clearIconImage'], 'c.png');
    expect(sent['textFieldBackgroundImage'], 't.png');
    expect(sent['barBackgroundImage'], 'b.png');
    expect(sent['barBorderColor'], 0xFF010203);
    expect(sent['hidesBarBackground'], isFalse);
  });

  test('the search button look and hasItem', () {
    const bar = CYLSearchBarView(
      items: <CYLSearchBarItem>[CYLSearchBarItem.divider()],
      searchButtonItem: CYLSearchBarItem(style: CYLSearchBarItemStyle.icon, badgeValue: '2', itemHeight: 40),
    );
    final look = cylSearchBarViewParameters(bar)['searchButtonLook']! as Map<String, Object?>;
    expect(look['badgeValue'], '2');
    expect(look['itemHeight'], 40);
    expect(bar.hasItem(CYLSearchBarItemStyle.divider), isTrue);
    expect(bar.hasItem(CYLSearchBarItemStyle.text), isFalse);
  });
}
