import { useEffect, useState } from 'react';
import {
  BackHandler,
  FlatList,
  Platform,
  Pressable,
  StyleSheet,
  Text,
  useColorScheme,
  View,
} from 'react-native';
import { CYLSearchBarView } from 'cyl-search-view-controller-react-native';

/** A list searched by a BottomSearchBar, with a round button that reverses the order (docs/bottom-search-bar.md). */
export function BottomSearchBarDemo({
  text,
  glass,
  onBack,
}: Readonly<{
  text: Record<string, string>;
  /** Whether the tab bar is the Liquid Glass capsule. */
  glass: boolean;
  onBack: () => void;
}>) {
  useEffect(() => {
    const back = BackHandler.addEventListener('hardwareBackPress', () => {
      onBack();
      return true;
    });
    return () => back.remove();
  }, [onBack]);
  const [query, setQuery] = useState('');
  const [reversed, setReversed] = useState(false);
  const dark = useColorScheme() === 'dark';
  const row = text['demo.bottomSearchBar.row'] ?? 'Sample result {n}';
  const items = Array.from({ length: 30 }, (_, index) =>
    row.replace('{n}', String(index + 1))
  ).filter((item) => item.toLowerCase().includes(query.toLowerCase()));
  // An opaque page, so the fade into the page color shows.
  const page = dark ? '#000000' : '#FFFFFF';
  return (
    <View style={[styles.fill, { backgroundColor: page }]}>
      <Pressable
        accessibilityRole="button"
        accessibilityLabel={text['demo.back']}
        style={styles.header}
        onPress={onBack}
      >
        <Text style={[styles.title, { color: dark ? '#FFFFFF' : '#000000' }]}>
          {`‹ ${text['demo.bottomSearchBar'] ?? 'Bottom search bar'}`}
        </Text>
      </Pressable>
      {CYLSearchBarView.installAtBottom(
        CYLSearchBarView.bottomSearchBar({
          placeholder: text['demo.bottomSearchBar.placeholder'],
          navigationImage:
            Platform.OS === 'android' ? 'cyl_search_ic_refresh' : undefined,
          navigationAccessibilityLabel: text['demo.bottomSearchBar.reverse'],
          onNavigationButtonTap: () => setReversed((value) => !value),
          onTextChange: (event) => setQuery(event.nativeEvent.text),
        }),
        <FlatList
          data={reversed ? [...items].reverse() : items}
          keyExtractor={(item) => item}
          renderItem={({ item }) => (
            <Text style={[styles.row, { color: dark ? '#FFFFFF' : '#000000' }]}>
              {item}
            </Text>
          )}
        />,
        // The Liquid Glass capsule of CYLTabBarController's Android core floats 16 from the edges; the page ends above it.
        {
          bottomFadeColor: page,
          sideInset: glass ? 16 : undefined,
          restingGap: glass ? 21 : undefined,
        }
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  fill: { flex: 1 },
  header: { minHeight: 48, justifyContent: 'center', paddingHorizontal: 16 },
  title: { fontSize: 17, fontWeight: '600' },
  row: { fontSize: 17, paddingHorizontal: 16, paddingVertical: 17 },
});
