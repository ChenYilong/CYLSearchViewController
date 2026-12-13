import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('cyl_search_page_test');
  final calls = <MethodCall>[];

  void answer(Future<Object?>? Function(MethodCall)? handler) =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, handler);

  setUp(calls.clear);
  tearDown(() => answer(null));

  test('a page without the optional values sends none', () {
    final sent = cylSearchViewParameters(const CYLSearchView());
    expect(sent.containsKey('pageSettings'), isFalse);
    expect(sent.containsKey('handlesNavigationButton'), isFalse);
    expect(sent.containsKey('reportsContent'), isFalse);
  });

  test('every optional value is sent under its iOS name', () {
    final page = CYLSearchView(
      resultsHeaderTextColor: const Color(0xFF000001),
      dividerColor: const Color(0xFF000002),
      suggestionImage: '',
      suggestionImageTintColor: const Color(0xFF000003),
      suggestionBackgroundColor: const Color(0xFF000004),
      suggestionTextColor: const Color(0xFF000005),
      suggestionLineBreakMode: CYLLineBreakMode.truncatingTail,
      suggestionCacheFooterTitle: 'Clear',
      showsEmptySuggestionsPlaceholder: false,
      emptySuggestionsScenario: CYLPlaceholderScenario.noContent,
      animationDuration: 0.5,
      closesOnSubmit: true,
      backgroundColor: const Color(0xFF000006),
      showsSuggestionsLaunchView: true,
      alwaysShowsSearchResultsController: false,
      showsVoiceButton: true,
      contentView: (context) => const SizedBox(),
      onNavigationButtonTap: () {},
    );
    final sent = cylSearchViewParameters(page);
    expect(sent['pageSettings'], <String, Object?>{
      'resultsHeaderTextColor': 0xFF000001,
      'dividerColor': 0xFF000002,
      'suggestionImage': '',
      'suggestionImageTintColor': 0xFF000003,
      'suggestionBackgroundColor': 0xFF000004,
      'suggestionTextColor': 0xFF000005,
      'suggestionLineBreakMode': 'truncatingTail',
      'suggestionCacheFooterTitle': 'Clear',
      'showsEmptySuggestionsPlaceholder': false,
      'emptySuggestionsScenario': 'noContent',
      'animationDuration': 0.5,
      'closesOnSubmit': true,
      'backgroundColor': 0xFF000006,
      'showsSuggestionsLaunchView': true,
      'alwaysShowsSearchResultsController': false,
      'showsVoiceButton': true,
    });
    expect(sent['handlesNavigationButton'], isTrue);
    expect(sent['reportsContent'], isTrue);
  });

  test('the address page: the launch view and URL field values are off by default', () {
    const page = CYLSearchView();
    expect(page.showsHistoryAndSuggestionsLaunchView, false);
    expect(page.suggestionsSectionTitle, isNull);
    expect(page.showsLaunchViewUntilTextChanges, false);
    expect(page.urlFieldInput, false);
    expect(page.selectsAllOnFocus, isNull);
    expect(page.isURLField, isNull);
    final sent = cylSearchViewParameters(page);
    expect(sent['showsHistoryAndSuggestionsLaunchView'], false);
    expect(sent.containsKey('suggestionsSectionTitle'), isTrue);
    expect(sent['suggestionsSectionTitle'], isNull, reason: 'null is the localized "Popular searches"');
    expect(sent['showsLaunchViewUntilTextChanges'], false);
    expect(sent['urlFieldInput'], false);
    expect(sent.containsKey('selectsAllOnFocus'), isFalse, reason: 'null keeps what the bar has');
    expect(sent.containsKey('isURLField'), isFalse, reason: 'null keeps what the bar has');
    expect(sent.containsKey('pageSettings'), isFalse);
  });

  test('the address page: every launch view and URL field value is sent under its Android name', () {
    final sent = cylSearchViewParameters(const CYLSearchView(
      query: 'https://example.com/',
      suggestions: <String>['example.org'],
      showsHistoryAndSuggestionsLaunchView: true,
      suggestionsSectionTitle: 'Popular',
      showsLaunchViewUntilTextChanges: true,
      urlFieldInput: true,
      selectsAllOnFocus: true,
      isURLField: true,
    ));
    expect(sent['showsHistoryAndSuggestionsLaunchView'], true);
    expect(sent['suggestionsSectionTitle'], 'Popular');
    expect(sent['showsLaunchViewUntilTextChanges'], true);
    expect(sent['urlFieldInput'], true);
    expect(sent['selectsAllOnFocus'], true);
    expect(sent['isURLField'], true);
    expect(sent['query'], 'https://example.com/');
    final overridden = cylSearchViewParameters(const CYLSearchView(urlFieldInput: true, selectsAllOnFocus: false, isURLField: false));
    expect(overridden['urlFieldInput'], true);
    expect(overridden['selectsAllOnFocus'], false, reason: 'an explicit false is sent, and applied after the preset');
    expect(overridden['isURLField'], false, reason: 'an explicit false is sent, and applied after the preset');
  });

  test('the filter and the header answer for the current query', () {
    final page = CYLSearchView(
      suggestions: const <String>['apple', 'banana'],
      suggestionFilter: (item, query) => item.startsWith(query) || item == 'old',
      resultsHeaderTitleProvider: (query) => query.isEmpty ? null : 'About $query',
    );
    final sent = cylSearchViewParameters(page, query: 'b', history: const <String>['old', 'banana'])['pageSettings']!
        as Map<String, Object?>;
    expect(sent['suggestionFilter'], isTrue);
    expect(sent['suggestionMatches'], <String>['old', 'banana']);
    expect(sent['resultsHeaderTitle'], 'About b');
    expect(sent['resultsHeaderQuery'], 'b');
    final empty = cylSearchViewParameters(page)['pageSettings']! as Map<String, Object?>;
    expect(empty.containsKey('resultsHeaderTitle'), isFalse);
  });

  test('the events reach their callbacks', () {
    final seen = <String>[];
    final page = CYLSearchView(
      onWillShowEmptyView: () => seen.add('empty'),
      onFocusChanged: (focused) => seen.add('focus $focused'),
      onVoiceButtonTap: () => seen.add('voice'),
      onNavigationButtonTap: () => seen.add('back'),
    );
    for (final call in const <MethodCall>[
      MethodCall('willShowEmptyView'),
      MethodCall('didChangeFocus', <String, Object?>{'focused': true}),
      MethodCall('voiceButtonClicked'),
      MethodCall('navigationButtonClicked'),
    ]) {
      cylSearchViewDispatch(page, call);
    }
    expect(seen, <String>['empty', 'focus true', 'voice', 'back']);
  });

  test('the controller adds and removes a query of the history', () async {
    answer((call) async {
      calls.add(call);
      return null;
    });
    final controller = CYLSearchViewWidgetController()..attach(channel);
    await controller.addQuery('a');
    await controller.removeQuery('b');
    expect(calls.map((call) => '${call.method} ${call.arguments}'), <String>['addQuery a', 'removeQuery b']);
  });

  test('the controller sends each call and reads the state', () async {
    answer((call) async {
      calls.add(call);
      if (call.method != 'state') return null;
      return <String, Object?>{
        'filteredSuggestions': <Object?>['a'],
        'searchBarMaxY': 56.0,
        'isEmptyViewShowing': true,
      };
    });
    final controller = CYLSearchViewWidgetController()..attach(channel);
    await controller.showSuggestions();
    await controller.dismissSuggestions();
    await controller.showEmptyView(text: 'Nothing', buttonTitle: 'Retry', buttonAction: () {});
    await controller.showEmptyView(scenario: CYLPlaceholderScenario.noContent);
    await controller.hideEmptyView();
    expect(await controller.filteredSuggestions(), <String>['a']);
    expect(await controller.searchBarMaxY(), 56);
    expect(await controller.isEmptyViewShowing(), isTrue);
    expect(calls.take(5).map((call) => '${call.method} ${call.arguments}'), <String>[
      'showSuggestions null',
      'dismissSuggestions null',
      'showEmptyView {text: Nothing, detailText: null, buttonTitle: Retry, scenario: null}',
      'showEmptyView {text: null, detailText: null, buttonTitle: null, scenario: noContent}',
      'hideEmptyView null',
    ]);
  });

  test('a native view without the new calls answers empty values', () async {
    final controller = CYLSearchViewWidgetController()..attach(channel);
    await controller.hideEmptyView();
    expect(await controller.filteredSuggestions(), isEmpty);
    expect(await controller.searchBarMaxY(), 0);
    expect(await controller.isEmptyViewShowing(), isFalse);
  });
}
