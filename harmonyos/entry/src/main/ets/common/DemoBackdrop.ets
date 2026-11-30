import { AnimatorResult } from '@kit.ArkUI';
import { CYL_DEMO_STILL_WAVES_KEY } from './DemoAppearance';

/**
 * One wave (docs/instructions/example-demos.md rule 14): a sine whose length is the page's width, so that moving it by
 * one length repeats without a jump. `baseline` is a share of the height, `amplitude` in vp.
 */
export interface CYLDemoWave {
  baseline: number;
  amplitude: number;
  period: number;
  movesLeft: boolean;
  fill: Resource;
}

/** The two waves of rule 14; the fills are color resources with a light and a dark value. */
export function cylDemoWaves(): CYLDemoWave[] {
  return [
    { baseline: 0.60, amplitude: 22, period: 9000, movesLeft: true, fill: $r('app.color.cyl_demo_wave_1') },
    { baseline: 0.72, amplitude: 28, period: 14000, movesLeft: false, fill: $r('app.color.cyl_demo_wave_2') }
  ];
}

/** The SVG path of a wave two page widths long, in the unit of `width` and `height`, filled down to the bottom. */
export function cylDemoWavePath(width: number, height: number, baseline: number, amplitude: number, step: number): string {
  const y = height * baseline;
  let commands = `M0 ${height}`;
  for (let x = 0; x <= width * 2 + 0.5; x += step) {
    commands += ` L${x.toFixed(1)} ${(y + amplitude * Math.sin(x / width * 2 * Math.PI)).toFixed(1)}`;
  }
  return commands + ` L${(width * 2).toFixed(1)} ${height} Z`;
}

@Component
struct CYLDemoWaveView {
  wave: CYLDemoWave = cylDemoWaves()[0];
  @State private areaWidth: number = 0;
  @State private areaHeight: number = 0;
  @State private shift: number = 0;
  // HarmonyOS has no public API for the system's reduce motion setting in this SDK, so only the launch parameter stops them.
  @StorageProp(CYL_DEMO_STILL_WAVES_KEY) private still: number = 0;

  private animator: AnimatorResult | undefined = undefined;

  // The platform's animator, frame by frame. A page puts the backdrop as a sibling behind its content: the content of
  // a `.background` builder was drawn once and did not move (two captures 3 s apart were identical).
  private move(): void {
    this.stop();
    const width = this.areaWidth;
    const from = this.wave.movesLeft ? 0 : -width;
    this.shift = from;
    if (this.still === 1 || width <= 0) {
      return;
    }
    this.animator = this.getUIContext().createAnimator({
      duration: this.wave.period, easing: 'linear', delay: 0, fill: 'forwards', direction: 'normal', iterations: -1,
      begin: from, end: this.wave.movesLeft ? -width : 0
    });
    this.animator.onFrame = (value: number) => {
      this.shift = value;
    };
    this.animator.play();
  }

  private stop(): void {
    this.animator?.cancel();
    this.animator = undefined;
  }

  aboutToDisappear(): void {
    this.stop();
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      if (this.areaWidth > 0) {
        // Path commands are in px and are not scaled to the component.
        Path()
          .width(this.areaWidth * 2)
          .height(this.areaHeight)
          .commands(cylDemoWavePath(this.getUIContext().vp2px(this.areaWidth), this.getUIContext().vp2px(this.areaHeight),
            this.wave.baseline, this.getUIContext().vp2px(this.wave.amplitude), this.getUIContext().vp2px(4)))
          .fill(this.wave.fill)
          .stroke(Color.Transparent)
          .strokeWidth(0)
          .translate({ x: this.shift })
      }
    }
    .width('100%')
    .height('100%')
    .onAreaChange((_: Area, area: Area) => {
      const width = Number(area.width);
      const height = Number(area.height);
      if (width !== this.areaWidth || height !== this.areaHeight) {
        this.areaWidth = width;
        this.areaHeight = height;
        // A new length restarts the motion.
        this.move();
      }
    })
  }
}

/**
 * The backdrop of the tab pages, a page's first child in a `Stack` (rules 13 and 14): the two color gradient from the top left to the bottom right and two
 * waves moving in opposite directions. The colors are resources, so they follow a light / dark switch live.
 */
@Component
export struct CYLDemoBackdrop {
  build() {
    Stack() {
      CYLDemoWaveView({ wave: cylDemoWaves()[0] })
      CYLDemoWaveView({ wave: cylDemoWaves()[1] })
    }
    .width('100%')
    .height('100%')
    .linearGradient({
      direction: GradientDirection.RightBottom,
      colors: [[$r('app.color.cyl_demo_gradient_start'), 0.0], [$r('app.color.cyl_demo_gradient_end'), 1.0]]
    })
    .clip(true)
    .hitTestBehavior(HitTestMode.None)
    .accessibilityLevel('no-hide-descendants')
  }
}
