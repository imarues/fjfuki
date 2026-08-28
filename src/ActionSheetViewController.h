#import <UIKit/UIKit.h>

@class ChocoMultiActionSheetViewController;

typedef void (^CMActionHandler)(void);

@interface CMActionItem : NSObject
@property(nonatomic, copy) NSString *title;
@property(nonatomic, copy) NSString *subtitle;
@property(nonatomic, copy) NSString *icon;
@property(nonatomic, copy) NSString *switchKey;
@property(nonatomic, copy) NSString *actionIdentifier;
@property(nonatomic, copy) CMActionHandler handler;
@property(nonatomic) BOOL toggleStyle;
@property(nonatomic) BOOL initialState;
@property(nonatomic) BOOL destructive;
@end

@interface ChocoMultiActionSheetViewController : UIViewController
- (instancetype)initWithSections:(NSArray *)sections title:(NSString *)title;
- (instancetype)initWithItems:(NSArray<CMActionItem *> *)items title:(NSString *)title;
@end
