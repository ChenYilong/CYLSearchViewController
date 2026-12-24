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
import type { CYLSearchBottomBarRoom } from 'cyl-search-view-controller-react-native/bottom-tab-bar';

/** A list searched by a BottomSearchBar, with a round button that reverses the order (docs/bottom-search-bar.md). */
export function BottomSearchBarDemo({
  text,
  room,
  onBack,
}: Readonly<{
  text: Record<string, string>;
  /** The room above the tab bar, which the page runs behind. */
  room: CYLSearchBottomBarRoom;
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
            Platform.OS === 'android'
              ? 'cyl_demo_slider_horizontal'
              : 'slider.horizontal.3',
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
        { bottomFadeColor: page, ...room }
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
