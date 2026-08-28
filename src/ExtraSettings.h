#import <UIKit/UIKit.h>

@interface ExtraSettings : UITableViewController <UIDocumentPickerDelegate, UIColorPickerViewControllerDelegate>
- (instancetype)initWithConfig:(NSArray *)config;
@end
