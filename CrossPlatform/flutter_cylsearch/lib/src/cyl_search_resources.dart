import 'package:flutter/services.dart';

import 'cyl_search_view.dart' show CYLSearchSuggestionCachePolicy;

/// A store of submitted queries, newest first (iOS `CYLSearchSuggestionCache`). Implement it and pass it as
/// `CYLSearchView.suggestionCache` to keep the history of a page in a store of your own. Android only so far.
///
/// The native page cannot wait for Dart, so it lists a copy: after each call it makes, and when the page gets the store,
/// [cachedQueries] is read again and sent to it.
abstract class CYLSearchSuggestionCache {
  /// The cached queries, newest first (iOS `cachedQueries()`).
  Future<List<String>> cachedQueries();

  /// Adds [query] at the front; an equal query already cached moves to the front instead of being repeated (iOS
  /// `addQuery(_:)`).
  Future<void> addQuery(String query);

  /// Removes [query] (iOS `removeQuery(_:)`).
  Future<void> removeQuery(String query);

  /// Removes every cached query (iOS `removeAllQueries()`).
  Future<void> removeAllQueries();
}

const MethodChannel _resources = MethodChannel('cyl_search/resources');

// Android only so far: without a native half the call answers null.
Future<T?> _call<T>(String method, Map<String, Object?> arguments) async {
  try {
    return await _resources.invokeMethod<T>(method, arguments);
  } on MissingPluginException {
    return null;
  }
}

/// The animation engines that can play the animated search icon, by the type names of CYLAnimatedItem (iOS
/// `CYLSearchIconEngines`). An engine is in the app when the app adds its animation library (Android: the Gradle
/// dependency of the engine). Android only so far.
abstract final class CYLSearchIconEngines {
  /// The Lottie engine (a `.json` or `.lottie` file).
  static const String lottie = 'Lottie';

  /// The GIF engine.
  static const String gif = 'GIF';

  /// The Rive engine (`CYLSearchIcon.riv`: artboard `SEARCH`, state machine `SEARCH_Interactivity`, input `active`).
  static const String rive = 'Rive';

  /// The PAG engine.
  static const String pag = 'PAG';

  /// The SVGA engine.
  static const String svga = 'SVGA';

  /// Every engine type, in the order the bar prefers one when the app names none and only one is in the build.
  static const List<String> all = [lottie, gif, rive, pag, svga];

  /// The engines the app loaded (iOS and Android `available`); GIF is decoded by the platform, so it is always in the
  /// list. Empty where the native half is missing.
  static Future<List<String>> available() async =>
      (await _call<List<Object?>>('availableSearchIconEngines', const <String, Object?>{}))?.whereType<String>().toList() ??
      <String>[];
}

/// The images, strings and built-in history stores of the native search library (iOS `CYLSearchResources`). Android
/// only so far: elsewhere a string answers its key, an image null and a store stays empty.
abstract final class CYLSearchResources {
  /// The built-in store of submitted queries that [CYLSearchSuggestionCachePolicy] names, for other screens: the same
  /// policy and name is the history a search page with them lists. Null for the policy none (iOS
  /// `suggestionCache(policy:name:)`).
  static CYLSearchSuggestionCache? suggestionCache(CYLSearchSuggestionCachePolicy policy, String name) =>
      policy == CYLSearchSuggestionCachePolicy.none ? null : _CYLBuiltInSuggestionCache(policy, name);

  /// An image of the native library by its iOS name ("CYLSearchNoResults") as PNG data, for `Image.memory`; null when it
  /// is missing (iOS `image(named:)`).
  static Future<Uint8List?> image(String name) => _call<Uint8List>('image', <String, Object?>{'name': name});

  /// The library's text of [key] in [language] (for example "zh-Hans"), or in the app's language without one; the key
  /// itself when it is missing (iOS `localizedString(forKey:)` and `localizedString(forKey:language:)`).
  static Future<String> localizedString(String key, {String? language}) async =>
      await _call<String>('localizedString', <String, Object?>{'key': key, 'language': language}) ?? key;
}

class _CYLBuiltInSuggestionCache implements CYLSearchSuggestionCache {
  const _CYLBuiltInSuggestionCache(this.policy, this.name);

  final CYLSearchSuggestionCachePolicy policy;
  final String name;

  Future<List<String>> _run(String call, [String? query]) async {
    final queries = await _call<List<Object?>>(
        'suggestionCache', <String, Object?>{'policy': policy.name, 'name': name, 'call': call, 'query': query});
    return queries?.whereType<String>().toList() ?? const <String>[];
  }

  @override
  Future<List<String>> cachedQueries() => _run('cachedQueries');

  @override
  Future<void> addQuery(String query) => _run('addQuery', query);

  @override
  Future<void> removeQuery(String query) => _run('removeQuery', query);

  @override
  Future<void> removeAllQueries() => _run('removeAllQueries');
}
