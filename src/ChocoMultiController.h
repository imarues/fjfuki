#import <UIKit/UIKit.h>
#import "ActionSheetCompatibility.h"

@interface ChocoMultiController : NSObject
+ (instancetype)sharedController;
- (UIViewController *)topViewController;
- (void)showSettingsFromViewController:(UIViewController *)viewController;
@end

FOUNDATION_EXPORT void openChocoMulti(UIViewController * _Nullable viewController);
