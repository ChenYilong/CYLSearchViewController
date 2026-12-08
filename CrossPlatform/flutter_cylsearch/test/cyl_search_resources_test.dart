import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class _Store implements CYLSearchSuggestionCache {
  _Store(this.queries);

  List<String> queries;

  @override
  Future<List<String>> cachedQueries() async => List<String>.of(queries);

  @override
  Future<void> addQuery(String query) async => queries = <String>[query, ...queries.where((q) => q != query)];

  @override
  Future<void> removeQuery(String query) async => queries.remove(query);

  @override
  Future<void> removeAllQueries() async => queries.clear();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const resources = MethodChannel('cyl_search/resources');
  final calls = <MethodCall>[];
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(calls.clear);
  tearDown(() => messenger.setMockMethodCallHandler(resources, null));

  test('strings, images and a built-in store go through the package channel', () async {
    messenger.setMockMethodCallHandler(resources, (call) async {
      calls.add(call);
      return switch (call.method) {
        'localizedString' => 'Cancel',
        'image' => Uint8List.fromList(<int>[137, 80]),
        _ => <Object?>['apple'],
      };
    });
    expect(await CYLSearchResources.localizedString('search.cancel', language: 'en'), 'Cancel');
    expect(await CYLSearchResources.image('CYLSearchNoResults'), <int>[137, 80]);
    final cache = CYLSearchResources.suggestionCache(CYLSearchSuggestionCachePolicy.userDefaults, 'screen')!;
    expect(await cache.cachedQueries(), <String>['apple']);
    await cache.addQuery('pear');
    await cache.removeQuery('pear');
    await cache.removeAllQueries();
    expect(calls.first.arguments, <String, Object?>{'key': 'search.cancel', 'language': 'en'});
    expect(calls.skip(2).map((c) => (c.arguments as Map)['call']),
        <String>['cachedQueries', 'addQuery', 'removeQuery', 'removeAllQueries']);
    expect(calls.last.arguments,
        <String, Object?>{'policy': 'userDefaults', 'name': 'screen', 'call': 'removeAllQueries', 'query': null});
    expect(CYLSearchResources.suggestionCache(CYLSearchSuggestionCachePolicy.none, 'screen'), isNull);
  });

  test('without a native half the calls answer their empty values', () async {
    expect(await CYLSearchResources.localizedString('search.cancel'), 'search.cancel');
    expect(await CYLSearchResources.image('CYLSearchNoResults'), isNull);
    final cache = CYLSearchResources.suggestionCache(CYLSearchSuggestionCachePolicy.database, 'screen')!;
    await cache.addQuery('apple');
    expect(await cache.cachedQueries(), isEmpty);
  });

  testWidgets('the native copy follows the store of the app, call by call', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final view = MethodChannel(CYLSearchViewTypes.channel(9));
    final lists = <Object?>[];
    messenger.setMockMethodCallHandler(view, (call) async {
      if (call.method == 'setCachedQueries') lists.add(call.arguments);
      return null;
    });
    final store = _Store(<String>['old']);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: CYLSearchView(suggestionCache: store))));
    tester.widget<UiKitView>(find.byType(UiKitView)).onPlatformViewCreated!(9);
    await tester.pumpAndSettle();
    Future<void> native(String call, [String? query]) => messenger.handlePlatformMessage(
        view.name,
        view.codec.encodeMethodCall(MethodCall('suggestionCacheCall', <String, Object?>{'call': call, 'query': query})),
        (_) {});
    await native('addQuery', 'new');
    await native('removeQuery', 'old');
    await tester.pumpAndSettle();
    expect(store.queries, <String>['new']);
    await native('removeAllQueries');
    await tester.pumpAndSettle();
    expect(lists, <Object?>[
      <String>['old'],
      <String>['new', 'old'],
      <String>['new'],
      <String>[],
    ]);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: CYLSearchView(suggestionCache: _Store(<String>['other'])))));
    await tester.pumpAndSettle();
    expect(lists.last, <String>['other']);
    messenger.setMockMethodCallHandler(view, null);
    debugDefaultTargetPlatformOverride = null;
  });

  test('a page tells the native view that the app owns the store', () {
    expect(cylSearchViewParameters(const CYLSearchView()).containsKey('ownsSuggestionCache'), isFalse);
    expect(cylSearchViewParameters(CYLSearchView(suggestionCache: _Store(<String>[])))['ownsSuggestionCache'], isTrue);
  });
}
