import { useCallback, useEffect, useReducer, useRef, useState } from 'react';
import {
  BackHandler,
  Pressable,
  RefreshControl,
  ScrollView,
  StyleSheet,
  Text,
  useColorScheme,
  View,
} from 'react-native';
import {
  CYLSearchBarView,
  CYLSearchLoadErrorPage,
  CYLSearchLoadProgressHUD,
  CYLSearchPageLoadCoordinator,
  CYLSearchView,
} from 'cyl-search-view-controller-react-native';

// The sample addresses. No page is fetched: a timer plays the load, and the address ending in `missing` fails.
const ADDRESSES = [
  'cyl-demo://example/first',
  'cyl-demo://example/second',
  'cyl-demo://example/missing',
];

/** An address field over a page, driven by `CYLSearchPageLoadCoordinator`; a tap on the field opens the search. */
export function AddressDemo({
  text,
  onClose,
}: Readonly<{ text: Record<string, string>; onClose: () => void }>) {
  const dark = useColorScheme() === 'dark';
  const ink = { color: dark ? '#FFFFFF' : '#000000' };
  const [, redraw] = useReducer((version: number) => version + 1, 0);
  const [searching, setSearching] = useState(false);
  const [shown, setShown] = useState('');
  const address = useRef(ADDRESSES[0]!);
  const timer = useRef<ReturnType<typeof setInterval> | undefined>(undefined);
  // The coordinator writes the address and the load into this plain object; the field draws it.
  const [field] = useState(() => ({
    text: '',
    isLoading: false,
    isActive: false,
    canGoBack: false,
    canGoForward: false,
  }));
  const [coordinator] = useState(
    () => new CYLSearchPageLoadCoordinator(field, redraw)
  );

  // Loads the address in six steps of half a second.
  const start = useCallback(() => {
    clearInterval(timer.current);
    const url = address.current;
    let step = 0;
    coordinator.pageStarted(url);
    timer.current = setInterval(() => {
      step += 1;
      if (url.endsWith('missing') && step === 2) {
        clearInterval(timer.current);
        coordinator.pageFailed(url, null);
      } else if (step === 6) {
        clearInterval(timer.current);
        setShown(url);
        coordinator.pageFinished(url);
      } else {
        coordinator.progressChanged(step / 6);
      }
    }, 500);
  }, [coordinator]);

  useEffect(() => {
    coordinator.refreshHandler = start;
    start();
    return () => clearInterval(timer.current);
  }, [coordinator, start]);

  useEffect(() => {
    const back = BackHandler.addEventListener('hardwareBackPress', () => {
      if (searching) setSearching(false);
      else onClose();
      return true;
    });
    return () => back.remove();
  }, [searching, onClose]);

  if (searching) {
    return (
      <CYLSearchView
        style={styles.fill}
        urlFieldInput
        query={address.current}
        suggestions={ADDRESSES}
        submitsOnSuggestionSelection
        showsHistoryAndSuggestionsLaunchView
        showsLaunchViewUntilTextChanges
        suggestionCachePolicy="database"
        suggestionCacheName="cylAddressDemo"
        onSubmit={(event) => {
          address.current = event.nativeEvent.text;
          setSearching(false);
          start();
        }}
        onClose={() => setSearching(false)}
      />
    );
  }
  const row = text['demo.bottomSearchBar.row'] ?? 'Sample result {n}';
  const name = shown.split('/').pop();
  return (
    <View style={styles.fill}>
      <Pressable
        accessibilityRole="button"
        style={styles.title}
        onPress={onClose}
      >
        <Text style={[styles.text, ink]}>
          ‹ {text['demo.addressPage'] ?? 'Address page'}
        </Text>
      </Pressable>
      <CYLSearchBarView
        embedsInNavigationBar={false}
        style={styles.bar}
        urlFieldInput
        isEditable={false}
        text={field.text}
        isLoading={field.isLoading}
        onTapWhileNotEditable={() => setSearching(true)}
        onStopButtonClicked={() => {
          clearInterval(timer.current);
          coordinator.pageFinished(address.current);
        }}
      />
      <CYLSearchLoadErrorPage
        state={coordinator.state}
        onRetry={start}
        message={text['demo.addressPage.failure']}
      >
        <CYLSearchLoadProgressHUD
          state={coordinator.state}
          color={dark ? '#FFFFFF' : '#000000'}
        >
          <ScrollView
            refreshControl={
              <RefreshControl
                refreshing={coordinator.state.isRefreshing}
                onRefresh={() => coordinator.beginRefreshing()}
              />
            }
          >
            {shown
              ? Array.from({ length: 60 }, (_, index) => (
                  <Text key={index} style={[styles.row, ink]}>
                    {`${name} · ${row.replace('{n}', String(index + 1))}`}
                  </Text>
                ))
              : null}
          </ScrollView>
        </CYLSearchLoadProgressHUD>
      </CYLSearchLoadErrorPage>
    </View>
  );
}

const styles = StyleSheet.create({
  fill: { flex: 1 },
  title: { minHeight: 48, justifyContent: 'center', paddingHorizontal: 16 },
  text: { fontSize: 17 },
  bar: { minHeight: 56 },
  row: { fontSize: 17, paddingHorizontal: 16, paddingVertical: 14 },
});
