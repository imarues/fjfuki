#import "ActionSheetCompatibility.h"

@implementation ActionSheetAction
+ (instancetype)actionWithTitle:(NSString *)title subtitle:(NSString *)subtitle image:(UIImage *)image handler:(void (^)(void))handler {
    ActionSheetAction *a = [ActionSheetAction new];
    a.title = title;
    a.subtitle = subtitle;
    a.handler = [handler copy];
    a.icon = image ? @"circle.fill" : @"square.grid.2x2";
    a.toggleStyle = NO;
    (void)image;
    return a;
}
@end

@implementation ActionSheetVerticalCell
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (!self) return nil;
    self.contentView.layer.cornerRadius = 16;
    self.contentView.backgroundColor = [UIColor colorWithWhite:0.5 alpha:0.08];
    _imageView = [UIImageView new];
    _imageView.translatesAutoresizingMaskIntoConstraints = NO;
    _imageView.contentMode = UIViewContentModeScaleAspectFit;
    [self.contentView addSubview:_imageView];
    _titleLabel = [UILabel new];
    _titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
    _titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:_titleLabel];
    _subtitleLabel = [UILabel new];
    _subtitleLabel.font = [UIFont systemFontOfSize:12];
    _subtitleLabel.textColor = UIColor.secondaryLabelColor;
    _subtitleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:_subtitleLabel];
    _switchControl = [UISwitch new];
    _switchControl.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:_switchControl];
    [NSLayoutConstraint activateConstraints:@[
        [_imageView.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16],
        [_imageView.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],
        [_imageView.widthAnchor constraintEqualToConstant:24], [_imageView.heightAnchor constraintEqualToConstant:24],
        [_titleLabel.leadingAnchor constraintEqualToAnchor:_imageView.trailingAnchor constant:14],
        [_titleLabel.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:10],
        [_titleLabel.trailingAnchor constraintEqualToAnchor:_switchControl.leadingAnchor constant:-8],
        [_subtitleLabel.leadingAnchor constraintEqualToAnchor:_titleLabel.leadingAnchor],
        [_subtitleLabel.topAnchor constraintEqualToAnchor:_titleLabel.bottomAnchor constant:1],
        [_subtitleLabel.trailingAnchor constraintEqualToAnchor:_titleLabel.trailingAnchor],
        [_switchControl.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-15],
        [_switchControl.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor]
    ]];
    return self;
}
- (void)configureWithActionSheetAction:(ActionSheetAction *)action {
    self.titleLabel.text = action.title;
    self.subtitleLabel.text = action.subtitle;
    self.imageView.image = [UIImage systemImageNamed:action.icon ?: @"square.grid.2x2"];
    self.switchControl.hidden = !action.toggleStyle;
    self.switchControl.on = action.initialState;
}
@end

@implementation ActionSheetViewController
- (instancetype)initWithActions:(NSArray<ActionSheetAction *> *)actions title:(NSString *)title {
    return [super initWithItems:(NSArray *)actions title:title];
}
@end

@implementation ActionSheetWindow
- (instancetype)initWithWindowScene:(UIWindowScene *)windowScene {
    self = [super initWithWindowScene:windowScene];
    if (self) self.windowLevel = UIWindowLevelAlert + 1;
    return self;
}
@end

@interface ActionSheetManager ()
@property(nonatomic, weak) UIViewController *presentedFrom;
@property(nonatomic, weak) UIViewController *sheet;
@end
@implementation ActionSheetManager
+ (instancetype)sharedManager {
    static ActionSheetManager *m;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ m = [self new]; });
    return m;
}
- (void)presentActionSheetWithActions:(NSArray<ActionSheetAction *> *)actions title:(NSString *)title fromViewController:(UIViewController *)viewController {
    if (!viewController) return;
    self.presentedFrom = viewController;
    ActionSheetViewController *sheet = [[ActionSheetViewController alloc] initWithActions:actions title:title];
    self.sheet = sheet;
    sheet.modalPresentationStyle = UIModalPresentationOverFullScreen;
    [viewController presentViewController:sheet animated:YES completion:nil];
}
- (void)dismissActionSheet {
    [self.sheet dismissViewControllerAnimated:YES completion:nil];
}
@end
