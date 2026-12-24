import {
  codegenNativeComponent,
  type CodegenTypes,
  type HostComponent,
  type ViewProps,
} from 'react-native';

export interface NativeProps extends ViewProps {
  /** From this view's bottom up to the line that meets the keyboard's top, in points. */
  keyboardInset?: CodegenTypes.Double;
  /** How far the page itself already moved up for the keyboard, in points. */
  raised?: CodegenTypes.Double;
}

/** iOS: a full-page container that lifts its children inside UIKit's own keyboard animation. */
export default codegenNativeComponent<NativeProps>(
  'CylsearchKeyboardRiderView',
  { excludedPlatforms: ['android'] }
) as HostComponent<NativeProps>;
