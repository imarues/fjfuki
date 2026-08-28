#import "ActionSheetViewController.h"

@implementation CMActionItem
@end

@interface CMActionSheetCell : UICollectionViewCell
@property(nonatomic, strong) UIImageView *iconView;
@property(nonatomic, strong) UILabel *titleLabel;
@property(nonatomic, strong) UILabel *subtitleLabel;
@property(nonatomic, strong) UISwitch *toggle;
@property(nonatomic, strong) UIImageView *chevron;
@end

@implementation CMActionSheetCell
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (!self) return nil;
    self.contentView.backgroundColor = UIColor.clearColor;
    _iconView = [UIImageView new];
    _iconView.contentMode = UIViewContentModeScaleAspectFit;
    _iconView.tintColor = UIColor.labelColor;
    _iconView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:_iconView];

    _titleLabel = [UILabel new];
    _titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
    _titleLabel.textColor = UIColor.labelColor;
    _titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:_titleLabel];

    _subtitleLabel = [UILabel new];
    _subtitleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    _subtitleLabel.textColor = UIColor.secondaryLabelColor;
    _subtitleLabel.numberOfLines = 2;
    _subtitleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:_subtitleLabel];

    _toggle = [UISwitch new];
    _toggle.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:_toggle];

    _chevron = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.right"]];
    _chevron.tintColor = UIColor.tertiaryLabelColor;
    _chevron.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:_chevron];

    [NSLayoutConstraint activateConstraints:@[
        [_iconView.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:18],
        [_iconView.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],
        [_iconView.widthAnchor constraintEqualToConstant:25], [_iconView.heightAnchor constraintEqualToConstant:25],
        [_titleLabel.leadingAnchor constraintEqualToAnchor:_iconView.trailingAnchor constant:14],
        [_titleLabel.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-55],
        [_titleLabel.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:10],
        [_subtitleLabel.leadingAnchor constraintEqualToAnchor:_titleLabel.leadingAnchor],
        [_subtitleLabel.trailingAnchor constraintEqualToAnchor:_titleLabel.trailingAnchor],
        [_subtitleLabel.topAnchor constraintEqualToAnchor:_titleLabel.bottomAnchor constant:2],
        [_subtitleLabel.bottomAnchor constraintLessThanOrEqualToAnchor:self.contentView.bottomAnchor constant:-10],
        [_toggle.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16],
        [_toggle.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],
        [_chevron.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-19],
        [_chevron.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],
        [_chevron.widthAnchor constraintEqualToConstant:10], [_chevron.heightAnchor constraintEqualToConstant:16]
    ]];
    return self;
}
@end

@interface ChocoMultiActionSheetViewController () <UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIGestureRecognizerDelegate>
@property(nonatomic, strong) NSArray *sections;
@property(nonatomic, copy) NSString *sheetTitle;
@property(nonatomic, strong) UICollectionView *collectionView;
@property(nonatomic, strong) UIVisualEffectView *blurView;
@property(nonatomic, strong) UIView *cardView;
@property(nonatomic, strong) UIView *dragHandleView;
@property(nonatomic, strong) UILabel *titleLabel;
@property(nonatomic, strong) NSArray<CMActionItem *> *flatItems;
@property(nonatomic) BOOL usedLegacyItems;
@property(nonatomic, copy) NSString *accentColorHex;
@property(nonatomic) BOOL compactMode;
@property(nonatomic) BOOL forceDarkMode;
@property(nonatomic) CGFloat initialTop;
@end

@implementation ChocoMultiActionSheetViewController

- (instancetype)initWithSections:(NSArray *)sections title:(NSString *)title {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _sections = [sections copy] ?: @[];
        _sheetTitle = [title copy];
        NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
        _accentColorHex = [d stringForKey:@"customColor"];
        _compactMode = [d boolForKey:@"compactMode"];
        _forceDarkMode = [d boolForKey:@"forceDarkMode"];
    }
    return self;
}

- (instancetype)initWithItems:(NSArray<CMActionItem *> *)items title:(NSString *)title {
    self = [self initWithSections:@[] title:title];
    if (self) { _flatItems = [items copy] ?: @[]; _usedLegacyItems = YES; }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.clearColor;
    if (self.forceDarkMode && @available(iOS 13.0, *)) { self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark; }
    self.modalPresentationStyle = UIModalPresentationOverFullScreen;
    self.modalTransitionStyle = UIModalTransitionStyleCrossDissolve;

    UIBlurEffect *effect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark];
    _blurView = [[UIVisualEffectView alloc] initWithEffect:effect];
    _blurView.frame = self.view.bounds;
    _blurView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:_blurView];

    UIView *tapArea = [[UIView alloc] initWithFrame:self.view.bounds];
    tapArea.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    tapArea.backgroundColor = UIColor.clearColor;
    [self.view insertSubview:tapArea aboveSubview:_blurView];
    UITapGestureRecognizer *dismissTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissActionSheet)];
    [tapArea addGestureRecognizer:dismissTap];

    _cardView = [UIView new];
    _cardView.backgroundColor = [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *trait) {
        return trait.userInterfaceStyle == UIUserInterfaceStyleDark ? [UIColor colorWithWhite:0.10 alpha:0.97] : [UIColor colorWithWhite:0.98 alpha:0.98];
    }];
    _cardView.layer.cornerRadius = 24;
    _cardView.layer.masksToBounds = YES;
    _cardView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:_cardView];

    _dragHandleView = [UIView new];
    _dragHandleView.backgroundColor = UIColor.tertiaryLabelColor;
    _dragHandleView.layer.cornerRadius = 2.5;
    _dragHandleView.translatesAutoresizingMaskIntoConstraints = NO;
    [_cardView addSubview:_dragHandleView];

    _titleLabel = [UILabel new];
    _titleLabel.text = self.sheetTitle.length ? self.sheetTitle : @"ChocoMulti";
    _titleLabel.font = [UIFont systemFontOfSize:19 weight:UIFontWeightBold];
    _titleLabel.textAlignment = NSTextAlignmentCenter;
    _titleLabel.textColor = UIColor.labelColor;
    _titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [_cardView addSubview:_titleLabel];

    UICollectionViewFlowLayout *layout = [UICollectionViewFlowLayout new];
    layout.minimumLineSpacing = 7;
    layout.sectionInset = UIEdgeInsetsMake(3, 10, 8, 10);
    _collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
    [_collectionView registerClass:UICollectionReusableView.class forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"Header"];
    _collectionView.backgroundColor = UIColor.clearColor;
    _collectionView.dataSource = self;
    _collectionView.delegate = self;
    _collectionView.alwaysBounceVertical = YES;
    _collectionView.showsVerticalScrollIndicator = NO;
    [_collectionView registerClass:CMActionSheetCell.class forCellWithReuseIdentifier:@"ActionSheetCell"];
    _collectionView.translatesAutoresizingMaskIntoConstraints = NO;
    [_cardView addSubview:_collectionView];

    [NSLayoutConstraint activateConstraints:@[
        [_cardView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:12],
        [_cardView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-12],
        [_cardView.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-8],
        [_cardView.heightAnchor constraintLessThanOrEqualToConstant:660],
        [_dragHandleView.topAnchor constraintEqualToAnchor:_cardView.topAnchor constant:9],
        [_dragHandleView.centerXAnchor constraintEqualToAnchor:_cardView.centerXAnchor],
        [_dragHandleView.widthAnchor constraintEqualToConstant:42], [_dragHandleView.heightAnchor constraintEqualToConstant:5],
        [_titleLabel.topAnchor constraintEqualToAnchor:_cardView.topAnchor constant:28],
        [_titleLabel.leadingAnchor constraintEqualToAnchor:_cardView.leadingAnchor constant:16],
        [_titleLabel.trailingAnchor constraintEqualToAnchor:_cardView.trailingAnchor constant:-16],
        [_collectionView.topAnchor constraintEqualToAnchor:_titleLabel.bottomAnchor constant:12],
        [_collectionView.leadingAnchor constraintEqualToAnchor:_cardView.leadingAnchor],
        [_collectionView.trailingAnchor constraintEqualToAnchor:_cardView.trailingAnchor],
        [_collectionView.bottomAnchor constraintEqualToAnchor:_cardView.bottomAnchor constant:-8]
    ]];

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
    pan.delegate = self;
    [_cardView addGestureRecognizer:pan];
}

- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView { return self.usedLegacyItems ? 1 : self.sections.count; }
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    if (self.usedLegacyItems) return self.flatItems.count;
    id rows = self.sections[section][@"rows"];
    return [rows isKindOfClass:NSArray.class] ? [rows count] : 0;
}
- (NSString *)collectionView:(UICollectionView *)collectionView titleForHeaderInSection:(NSInteger)section {
    if (self.usedLegacyItems) return nil;
    NSString *title = self.sections[section][@"title"];
    return [title isKindOfClass:NSString.class] ? title : nil;
}

- (CMActionItem *)itemAtIndexPath:(NSIndexPath *)indexPath {
    if (self.usedLegacyItems) return self.flatItems[indexPath.item];
    NSDictionary *row = self.sections[indexPath.section][@"rows"][indexPath.item];
    CMActionItem *item = [CMActionItem new];
    item.title = row[@"title"];
    item.subtitle = row[@"subtitle"];
    item.icon = row[@"icon"];
    item.switchKey = row[@"switchKey"];
    item.toggleStyle = item.switchKey.length > 0;
    item.initialState = item.switchKey.length ? [[NSUserDefaults standardUserDefaults] boolForKey:item.switchKey] : NO;
    item.destructive = [row[@"destructive"] boolValue];
    item.handler = row[@"_handler"];
    return item;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    CMActionSheetCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ActionSheetCell" forIndexPath:indexPath];
    CMActionItem *item = [self itemAtIndexPath:indexPath];
    cell.titleLabel.text = item.title ?: @"";
    cell.subtitleLabel.text = item.subtitle;
    cell.subtitleLabel.hidden = !item.subtitle.length;
    cell.iconView.image = [UIImage systemImageNamed:item.icon ?: @"square.grid.2x2"];
    UIColor *accent = [self accentColor];
    cell.iconView.tintColor = item.destructive ? UIColor.systemRedColor : accent;
    cell.titleLabel.textColor = item.destructive ? UIColor.systemRedColor : UIColor.labelColor;
    cell.toggle.hidden = !item.toggleStyle;
    cell.chevron.hidden = item.toggleStyle;
    [cell.toggle removeTarget:self action:NULL forControlEvents:UIControlEventValueChanged];
    cell.toggle.on = item.initialState;
    cell.toggle.accessibilityIdentifier = [NSString stringWithFormat:@"%ld:%ld", (long)indexPath.section, (long)indexPath.item];
    if (item.toggleStyle) [cell.toggle addTarget:self action:@selector(toggleChanged:) forControlEvents:UIControlEventValueChanged];
    cell.contentView.layer.cornerRadius = 17;
    cell.contentView.backgroundColor = [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *trait) {
        return trait.userInterfaceStyle == UIUserInterfaceStyleDark ? [UIColor colorWithWhite:1 alpha:0.055] : [UIColor colorWithWhite:0 alpha:0.045];
    }];
    return cell;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)layout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    CMActionItem *item = [self itemAtIndexPath:indexPath];
    CGFloat height = item.subtitle.length ? 62.0 : 52.0;
    if (self.compactMode) height -= 8.0;
    return CGSizeMake(collectionView.bounds.size.width - 20, MAX(44.0, height));
}

- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)layout minimumLineSpacingForSectionAtIndex:(NSInteger)section { return 7; }
- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)layout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section { return 0; }
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)layout referenceSizeForHeaderInSection:(NSInteger)section {
    if (self.usedLegacyItems) return CGSizeZero;
    NSString *title = self.sections[section][@"title"];
    return title.length ? CGSizeMake(collectionView.bounds.size.width, 34) : CGSizeZero;
}
- (UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath {
    UICollectionReusableView *v = [collectionView dequeueReusableSupplementaryViewOfKind:kind withReuseIdentifier:@"Header" forIndexPath:indexPath];
    for (UIView *sub in [v.subviews copy]) [sub removeFromSuperview];
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(8, 4, collectionView.bounds.size.width - 16, 25)];
    label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    label.textColor = UIColor.secondaryLabelColor;
    label.text = self.sections[indexPath.section][@"title"];
    [v addSubview:label];
    return v;
}

- (void)toggleChanged:(UISwitch *)sender {
    NSArray *parts = [sender.accessibilityIdentifier componentsSeparatedByString:@":"];
    if (parts.count != 2) return;
    NSInteger section = [parts[0] integerValue], row = [parts[1] integerValue];
    NSIndexPath *path = [NSIndexPath indexPathForItem:row inSection:section];
    CMActionItem *item = [self itemAtIndexPath:path];
    if (item.switchKey.length) {
        NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
        [defaults setBool:sender.isOn forKey:item.switchKey];
        if (sender.isOn) {
            NSDictionary *raw = nil;
            if (!self.usedLegacyItems && section < (NSInteger)self.sections.count) {
                NSArray *rows = self.sections[section][@"rows"];
                if (row < (NSInteger)rows.count && [rows[row] isKindOfClass:NSDictionary.class]) raw = rows[row];
            }
            NSString *group = [raw[@"exclusiveGroup"] isKindOfClass:NSString.class] ? raw[@"exclusiveGroup"] : nil;
            if (group.length && !self.usedLegacyItems) {
                for (NSDictionary *sec in self.sections) {
                    for (NSDictionary *other in sec[@"rows"]) {
                        NSString *otherGroup = [other[@"exclusiveGroup"] isKindOfClass:NSString.class] ? other[@"exclusiveGroup"] : nil;
                        NSString *otherKey = [other[@"switchKey"] isKindOfClass:NSString.class] ? other[@"switchKey"] : nil;
                        if (otherKey.length && [otherGroup isEqualToString:group] && ![otherKey isEqualToString:item.switchKey]) {
                            [defaults setBool:NO forKey:otherKey];
                        }
                    }
                }
            }
        }
        [defaults synchronize];
    }
    if (self.usedLegacyItems) {
        item = self.flatItems[row];
        item.initialState = sender.isOn;
        if (sender.isOn && item.handler) item.handler();
    } else {
        if (sender.isOn && item.handler) item.handler();
    }
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    CMActionItem *item = [self itemAtIndexPath:indexPath];
    [collectionView deselectItemAtIndexPath:indexPath animated:YES];
    if (item.toggleStyle) {
        return;
    }
    if (self.usedLegacyItems) { if (item.handler) item.handler(); return; }
    NSDictionary *raw = self.sections[indexPath.section][@"rows"][indexPath.item];
    if ([raw isKindOfClass:NSDictionary.class]) {
        CMActionHandler handler = raw[@"_handler"];
        if (handler) handler();
    }
}

- (void)dismissActionSheet { [self dismissViewControllerAnimated:YES completion:nil]; }

- (void)handlePan:(UIPanGestureRecognizer *)gesture {
    CGPoint t = [gesture translationInView:self.view];
    if (gesture.state == UIGestureRecognizerStateEnded) {
        if (t.y > 120) [self dismissActionSheet];
        else [UIView animateWithDuration:0.25 animations:^{ self.cardView.transform = CGAffineTransformIdentity; }];
    } else if (gesture.state == UIGestureRecognizerStateChanged && t.y > 0) {
        self.cardView.transform = CGAffineTransformMakeTranslation(0, t.y);
    }
}

- (UIColor *)accentColor {
    NSString *hex = self.accentColorHex;
    if (hex.length >= 6) {
        NSString *clean = [[hex stringByReplacingOccurrencesOfString:@"#" withString:@""] uppercaseString];
        unsigned value = 0;
        if ([[NSScanner scannerWithString:clean] scanHexInt:&value]) {
            return [UIColor colorWithRed:((value >> 16) & 0xFF)/255.0 green:((value >> 8) & 0xFF)/255.0 blue:(value & 0xFF)/255.0 alpha:1.0];
        }
    }
    return UIColor.systemBlueColor;
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch { return YES; }
@end
