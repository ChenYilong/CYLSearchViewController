// The backdrop behind every page of the example (docs/instructions/example-demos.md rules 13 and 14).

import { useEffect, useState, type ReactNode } from 'react';
import {
  AccessibilityInfo,
  Animated,
  Easing,
  Image,
  StyleSheet,
  useColorScheme,
  View,
} from 'react-native';
import {
  CYL_DEMO_WAVES,
  cylDemoGradientColors,
  type CYLDemoWave,
} from './demoAppearance';

const CREST = require('./assets/cyl_demo_wave_crest.png') as number;

// Endless motion would never let a test end.
const runsInTest = () =>
  typeof process !== 'undefined' && Boolean(process.env?.JEST_WORKER_ID);

function useReduceMotion() {
  const [reduced, setReduced] = useState(runsInTest);
  useEffect(() => {
    if (runsInTest()) return undefined;
    AccessibilityInfo.isReduceMotionEnabled().then(setReduced);
    const subscription = AccessibilityInfo.addEventListener(
      'reduceMotionChanged',
      setReduced
    );
    return () => subscription.remove();
  }, []);
  return reduced;
}

function Wave({
  wave,
  width,
  height,
  dark,
  still,
}: {
  wave: CYLDemoWave;
  width: number;
  height: number;
  dark: boolean;
  still: boolean;
}) {
  const [progress] = useState(() => new Animated.Value(0));
  useEffect(() => {
    progress.setValue(0);
    if (still) return undefined;
    // The native driver moves the layer: one length per period, then it repeats without a jump.
    const loop = Animated.loop(
      Animated.timing(progress, {
        toValue: 1,
        duration: wave.period,
        easing: Easing.linear,
        useNativeDriver: true,
      })
    );
    loop.start();
    return () => loop.stop();
  }, [progress, still, wave.period, width]);
  const { color, opacity } = dark ? wave.dark : wave.light;
  const translateX = progress.interpolate({
    inputRange: [0, 1],
    outputRange: wave.movesLeft ? [0, -width] : [-width, 0],
  });
  const crestHeight = wave.amplitude * 2;
  return (
    <Animated.View
      style={[
        styles.wave,
        {
          top: height * wave.baseline - wave.amplitude,
          width: width * 2,
          opacity,
          transform: [{ translateX }],
        },
      ]}
    >
      <View style={styles.crests}>
        {[0, 1].map((index) => (
          <Image
            key={index}
            source={CREST}
            fadeDuration={0}
            resizeMode="stretch"
            style={{ width, height: crestHeight, tintColor: color }}
          />
        ))}
      </View>
      <View style={[styles.body, { backgroundColor: color }]} />
    </Animated.View>
  );
}

/** The gradient and the waves behind `children`. The waves stand still with reduce motion and in tests. */
export function CYLDemoBackdrop({ children }: { children?: ReactNode }) {
  const dark = useColorScheme() === 'dark';
  const still = useReduceMotion();
  const [size, setSize] = useState({ width: 0, height: 0 });
  const [start, end] = cylDemoGradientColors(dark);
  return (
    <View
      style={[
        styles.fill,
        {
          backgroundColor: start,
          experimental_backgroundImage: `linear-gradient(to bottom right, ${start}, ${end})`,
        },
      ]}
      onLayout={(event) => setSize(event.nativeEvent.layout)}
    >
      <View
        style={styles.waves}
        pointerEvents="none"
        accessibilityElementsHidden
        importantForAccessibility="no-hide-descendants"
      >
        {size.width > 0
          ? CYL_DEMO_WAVES.map((wave) => (
              <Wave
                key={wave.period}
                wave={wave}
                width={size.width}
                height={size.height}
                dark={dark}
                still={still}
              />
            ))
          : null}
      </View>
      {children}
    </View>
  );
}

const styles = StyleSheet.create({
  fill: { flex: 1 },
  waves: {
    position: 'absolute',
    top: 0,
    right: 0,
    bottom: 0,
    left: 0,
    overflow: 'hidden',
  },
  wave: { position: 'absolute', left: 0, bottom: 0 },
  crests: { flexDirection: 'row' },
  body: { flex: 1 },
});
