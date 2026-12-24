import 'dart:async';

import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';
import 'package:flutter/material.dart';

import 'example_texts.dart';

// The sample addresses. No page is fetched: a timer plays the load, and the address ending in `missing` fails.
const List<String> _addresses = <String>[
  'cyl-demo://example/first',
  'cyl-demo://example/second',
  'cyl-demo://example/missing',
];

/// An address field over a page, driven by [CYLSearchPageLoadCoordinator]; a tap on the field opens the search.
class CYLAddressDemoPage extends StatefulWidget {
  /// Creates the address page.
  const CYLAddressDemoPage({super.key});

  @override
  State<CYLAddressDemoPage> createState() => _CYLAddressDemoPageState();
}

class _CYLAddressDemoPageState extends State<CYLAddressDemoPage> {
  final CYLSearchBarWidgetController _bar = CYLSearchBarWidgetController();
  final ScrollController _scroll = ScrollController();
  final ValueNotifier<String> _shown = ValueNotifier<String>('');
  late final CYLSearchPageLoadCoordinator _coordinator;
  Timer? _load;
  String _address = _addresses.first;

  @override
  void initState() {
    super.initState();
    _coordinator = CYLSearchPageLoadCoordinator(container: _content(), scrollView: _scroll, searchBarView: _bar)
      ..errorMessage = cylExampleText('This sample page cannot be loaded.')
      ..retryHandler = _start
      ..refreshHandler = _start;
    _start();
  }

  @override
  void dispose() {
    _load?.cancel();
    _coordinator.dispose();
    _bar.dispose();
    _scroll.dispose();
    _shown.dispose();
    super.dispose();
  }

  // Loads the address in six steps of half a second.
  void _start() {
    _load?.cancel();
    final address = _address;
    var step = 0;
    _coordinator.pageStarted(address);
    _load = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      step += 1;
      if (address.endsWith('missing') && step == 2) {
        timer.cancel();
        _coordinator.pageFailed(address, null);
      } else if (step == 6) {
        timer.cancel();
        _shown.value = address;
        _coordinator.pageFinished(address);
      } else {
        _coordinator.progressChanged(step / 6);
      }
    });
  }

  void _stop() {
    _load?.cancel();
    _coordinator.pageFinished(_address);
  }

  void _openSearch() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (routeContext) => Scaffold(
        body: CYLSearchView(
          urlFieldInput: true,
          query: _address,
          suggestions: _addresses,
          submitsOnSuggestionSelection: true,
          showsHistoryAndSuggestionsLaunchView: true,
          showsLaunchViewUntilTextChanges: true,
          suggestionCacheName: 'cylAddressDemo',
          onSubmitted: (text) {
            Navigator.of(routeContext).pop();
            _address = text;
            _start();
          },
          onClose: () => Navigator.of(routeContext).pop(),
        ),
      ),
    ));
  }

  Widget _content() => ValueListenableBuilder<String>(
        valueListenable: _shown,
        builder: (context, address, _) => ListView.builder(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: address.isEmpty ? 0 : 60,
          itemBuilder: (context, index) => ListTile(
            title: Text('${address.split('/').last} · '
                '${cylExampleText('Sample result {n}').replaceAll('{n}', '${index + 1}')}'),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(cylExampleText('Address page'))),
        body: SafeArea(
          top: false,
          child: ListenableBuilder(
            listenable: _coordinator,
            builder: (context, _) => Column(
              children: <Widget>[
                SizedBox(
                  height: 56,
                  child: CYLSearchBarView(
                    controller: _bar,
                    embedsInNavigationBar: false,
                    urlFieldInput: true,
                    isEditable: false,
                    isLoading: _coordinator.state.isLoading,
                    onTapWhileNotEditable: _openSearch,
                    onStopButtonClicked: _stop,
                  ),
                ),
                Expanded(child: _coordinator.errorPage),
              ],
            ),
          ),
        ),
      );
}
