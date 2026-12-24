#import <React/RCTMountingTransactionObserving.h>
#import <React/RCTViewComponentView.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/*!
 * The full-page container of the installed BottomSearchBar: it lifts itself with the docked keyboard, inside UIKit's
 * own keyboard animation (React Native's `CylsearchKeyboardRiderView`; docs/bottom-search-bar.md).
 */
@interface CylsearchKeyboardRiderView : RCTViewComponentView <RCTMountingTransactionObserving>
@end

NS_ASSUME_NONNULL_END
