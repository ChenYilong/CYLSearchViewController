#import "CylsearchKeyboardRiderView.h"

#import <react/renderer/components/CylsearchViewSpec/ComponentDescriptors.h>
#import <react/renderer/components/CylsearchViewSpec/EventEmitters.h>
#import <react/renderer/components/CylsearchViewSpec/Props.h>
#import <react/renderer/components/CylsearchViewSpec/RCTComponentViewHelpers.h>

using namespace facebook::react;

// The first scroll view under `view`, the host's list, leaving out the rider's own subtree.
static UIScrollView *CYLScrollViewIn(UIView *view, UIView *rider)
{
  for (UIView *child in view.subviews) {
    if (child == rider) {
      continue;
    }
    UIScrollView *found = [child isKindOfClass:UIScrollView.class] ? (UIScrollView *)child : CYLScrollViewIn(child, rider);
    if (found) {
      return found;
    }
  }
  return nil;
}

@implementation CylsearchKeyboardRiderView {
  // The last keyboard frame UIKit reported, in screen coordinates; CGRectNull while there is none.
  CGRect _keyboardFrame;
}

+ (ComponentDescriptorProvider)componentDescriptorProvider
{
  return concreteComponentDescriptorProvider<CylsearchKeyboardRiderViewComponentDescriptor>();
}

// A reused view would keep its transform and an old keyboard frame.
+ (BOOL)shouldBeRecycled
{
  return NO;
}

- (instancetype)initWithFrame:(CGRect)frame
{
  if (self = [super initWithFrame:frame]) {
    static const auto defaultProps = std::make_shared<const CylsearchKeyboardRiderViewProps>();
    _props = defaultProps;
    _keyboardFrame = CGRectNull;
    NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
    [center addObserver:self
               selector:@selector(keyboardWillChangeFrame:)
                   name:UIKeyboardWillChangeFrameNotification
                 object:nil];
    [center addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
  }
  return self;
}

- (void)keyboardWillChangeFrame:(NSNotification *)notification
{
  CGRect frame = [notification.userInfo[UIKeyboardFrameEndUserInfoKey] CGRectValue];
  // All zeros while a keyboard is dragged: it names no place.
  if (CGRectEqualToRect(frame, CGRectZero)) {
    return;
  }
  // Kept as reported and judged in `ride:`, so a rotation or a new layout judges it again.
  _keyboardFrame = frame;
  [self ride:notification];
}

- (void)keyboardWillHide:(NSNotification *)notification
{
  _keyboardFrame = CGRectNull;
  [self ride:notification];
}

- (void)didMoveToWindow
{
  [super didMoveToWindow];
  [self ride:nil];
}

// A layout, a rotation or new props: every frame of the transaction is set by now.
- (void)mountingTransactionDidMount:(const MountingTransaction &)transaction
               withSurfaceTelemetry:(const SurfaceTelemetry &)surfaceTelemetry
{
  [self ride:nil];
}

- (void)ride:(nullable NSNotification *)notification
{
  UIWindow *window = self.window;
  if (!window) {
    return;
  }
  CGFloat lift = 0;
  BOOL isUp = NO;
  if (!CGRectIsNull(_keyboardFrame)) {
    CGRect keyboard = [window convertRect:_keyboardFrame fromCoordinateSpace:window.screen.coordinateSpace];
    CGFloat windowBottom = CGRectGetMaxY(window.bounds);
    // Docked and on screen: a floating keyboard stops short of the window's bottom, a hidden one begins there.
    isUp = CGRectGetMinY(keyboard) < windowBottom && CGRectGetMaxY(keyboard) >= windowBottom - 1;
    if (isUp) {
      const auto &p = *std::static_pointer_cast<CylsearchKeyboardRiderViewProps const>(_props);
      // The place at rest: `center` and `bounds` leave the transform out.
      CGPoint restingBottom = CGPointMake(0, self.center.y + CGRectGetHeight(self.bounds) / 2);
      CGFloat bottom = [self.superview convertPoint:restingBottom toView:nil].y;
      // As the host's `cylBottomSearchBarGap`, minus the resting gap.
      lift = MAX(-(CGFloat)p.raised, MAX(0, bottom - CGRectGetMinY(keyboard)) - (CGFloat)p.keyboardInset);
    }
  }
  if (fabs(self.transform.ty + lift) < 0.1) {
    return;
  }
  // The host's list padding shrinks by as much as the bar comes down, in a commit outside this animation, and a list
  // scrolled to its end would be put back in one frame: it is moved to its new end here instead.
  CGFloat drop = -self.transform.ty - lift;
  UIScrollView *list = notification && drop > 0 ? CYLScrollViewIn(self.superview, self) : nil;
  void (^move)(void) = ^{
    if (list) {
      UIEdgeInsets inset = list.adjustedContentInset;
      CGFloat end = MAX(-inset.top, list.contentSize.height - drop + inset.bottom - CGRectGetHeight(list.bounds));
      if (list.contentOffset.y > end) {
        list.contentOffset = CGPointMake(list.contentOffset.x, end);
      }
    }
    self.transform = CGAffineTransformMakeTranslation(0, -lift);
  };
  if (!notification) {
    [UIView performWithoutAnimation:move];
    return;
  }
  NSTimeInterval duration = [notification.userInfo[UIKeyboardAnimationDurationUserInfoKey] doubleValue];
  // Dragged away: the keyboard is already gone, the bar still eases down.
  if (duration <= 0 && !isUp) {
    duration = 0.25;
  }
  NSUInteger curve = [notification.userInfo[UIKeyboardAnimationCurveUserInfoKey] unsignedIntegerValue];
  [UIView animateWithDuration:duration
                        delay:0
                      options:(curve << 16) | UIViewAnimationOptionBeginFromCurrentState |
                              UIViewAnimationOptionAllowUserInteraction
                   animations:move
                   completion:nil];
}

@end
