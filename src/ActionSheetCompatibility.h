#import <UIKit/UIKit.h>
#import "ActionSheetViewController.h"

@interface ActionSheetAction : CMActionItem
+ (instancetype)actionWithTitle:(NSString *)title subtitle:(NSString *)subtitle image:(UIImage *)image handler:(void (^)(void))handler;
@end

@interface ActionSheetVerticalCell : UICollectionViewCell
@property(nonatomic, strong) UIImageView *imageView;
@property(nonatomic, strong) UILabel *titleLabel;
@property(nonatomic, strong) UILabel *subtitleLabel;
@property(nonatomic, strong) UISwitch *switchControl;
- (void)configureWithActionSheetAction:(ActionSheetAction *)action;
@end

@interface ActionSheetViewController : ChocoMultiActionSheetViewController
- (instancetype)initWithActions:(NSArray<ActionSheetAction *> *)actions title:(NSString *)title;
@end

@interface ActionSheetWindow : UIWindow
@property(nonatomic, strong) UIView *popupView;
@property(nonatomic, strong) UIView *dragHandleView;
@property(nonatomic, strong) NSLayoutConstraint *popupWidthConstraint;
@property(nonatomic) BOOL requiresScroll;
@end

@interface ActionSheetManager : NSObject
+ (instancetype)sharedManager;
- (void)presentActionSheetWithActions:(NSArray<ActionSheetAction *> *)actions title:(NSString *)title fromViewController:(UIViewController *)viewController;
- (void)dismissActionSheet;
@end
