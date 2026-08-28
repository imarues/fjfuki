#import "ExtraSettings.h"
#import "ConfigurationManager.hpp"

static NSString * const kPrefs = @"com.chocoMulti";

@interface ExtraSettings ()
@property(nonatomic, strong) NSArray *config;
@end

@implementation ExtraSettings

- (instancetype)initWithConfig:(NSArray *)config {
    self = [super initWithStyle:UITableViewStyleInsetGrouped];
    if (self) _config = [config copy] ?: @[];
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Extra Settings";
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(done)];
    self.tableView.tableFooterView = [UIView new];
}
- (void)done { [self dismissViewControllerAnimated:YES completion:nil]; }
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return self.config.count; }
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    id value = self.config[section][@"rows"];
    return [value isKindOfClass:NSArray.class] ? [value count] : 0;
}
- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    NSString *title = self.config[section][@"sectionTitle"];
    return [title isKindOfClass:NSString.class] ? title : nil;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *row = self.config[indexPath.section][@"rows"][indexPath.row];
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ActionSheetCell"];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"ActionSheetCell"];
    cell.textLabel.text = [row[@"title"] isKindOfClass:NSString.class] ? row[@"title"] : @"";
    cell.detailTextLabel.text = [row[@"subtitle"] isKindOfClass:NSString.class] ? row[@"subtitle"] : nil;
    cell.imageView.image = [UIImage systemImageNamed:[row[@"icon"] isKindOfClass:NSString.class] ? row[@"icon"] : @"gearshape"];
    NSString *key = [row[@"switchKey"] isKindOfClass:NSString.class] ? row[@"switchKey"] : nil;
    NSString *action = [row[@"action"] isKindOfClass:NSString.class] ? row[@"action"] : nil;
    if (key.length) {
        UISwitch *toggle = [UISwitch new];
        toggle.on = [[NSUserDefaults standardUserDefaults] boolForKey:key];
        toggle.accessibilityIdentifier = [NSString stringWithFormat:@"%ld:%ld:%@", (long)indexPath.section, (long)indexPath.row, key];
        [toggle addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = toggle;
    } else {
        cell.accessoryView = action.length ? [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.right"]] : nil;
    }
    return cell;
}

- (void)switchChanged:(UISwitch *)sender {
    NSString *key = [[sender.accessibilityIdentifier componentsSeparatedByString:@":"] lastObject];
    if (!key.length) return;
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    [defaults setBool:sender.isOn forKey:key];

    if (sender.isOn) {
        NSIndexPath *path = [self pathForSwitch:sender];
        NSDictionary *row = path ? self.config[path.section][@"rows"][path.row] : nil;
        NSString *exclusive = [row[@"exclusiveKey"] isKindOfClass:NSString.class] ? row[@"exclusiveKey"] : nil;
        if (exclusive.length) {
            id allSections = [ConfigurationManager sharedManager].config[@"sections"];
            if ([allSections isKindOfClass:NSArray.class]) {
                for (NSDictionary *section in allSections) {
                    for (NSDictionary *other in section[@"rows"]) {
                        NSString *otherKey = other[@"switchKey"];
                        if ([otherKey isKindOfClass:NSString.class] && ![otherKey isEqualToString:key] && [other[@"exclusiveGroup"] isEqual:exclusive]) {
                            [defaults setBool:NO forKey:otherKey];
                        }
                    }
                }
            }
        }
    }
    [defaults synchronize];
    [self.tableView reloadData];
}

- (NSIndexPath *)pathForSwitch:(UISwitch *)sender {
    CGPoint point = [sender convertPoint:CGPointZero toView:self.tableView];
    return [self.tableView indexPathForRowAtPoint:point];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *row = self.config[indexPath.section][@"rows"][indexPath.row];
    NSString *action = row[@"action"];
    if ([action isEqualToString:@"customTitle"]) { [self changeTitle]; }
    else if ([action isEqualToString:@"customColor"]) { [self changeColor]; }
    else [self showRowInfo:row];
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

- (void)changeTitle {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Change Title Text" message:@"Enter a new title" preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *field) {
        field.placeholder = @"Enter title here";
        field.text = [NSUserDefaults.standardUserDefaults stringForKey:@"customTitle"];
    }];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Save" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        NSString *text = alert.textFields.firstObject.text;
        if (text.length) [NSUserDefaults.standardUserDefaults setObject:text forKey:@"customTitle"];
        else [NSUserDefaults.standardUserDefaults removeObjectForKey:@"customTitle"];
        [NSUserDefaults.standardUserDefaults synchronize];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)changeColor {
    if (@available(iOS 14.0, *)) {
        UIColorPickerViewController *picker = [UIColorPickerViewController new];
        picker.delegate = self;
        NSString *hex = [NSUserDefaults.standardUserDefaults stringForKey:@"customColor"];
        picker.selectedColor = [self colorFromHexString:hex] ?: UIColor.systemBlueColor;
        [self presentViewController:picker animated:YES completion:nil];
        return;
    }
    UIAlertController *fallback = [UIAlertController alertControllerWithTitle:@"Custom color" message:@"ميزة اختيار اللون تحتاج iOS 14 أو أحدث." preferredStyle:UIAlertControllerStyleAlert];
    [fallback addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:fallback animated:YES completion:nil];
}

- (void)colorPickerViewControllerDidFinish:(UIColorPickerViewController *)viewController { [viewController dismissViewControllerAnimated:YES completion:nil]; }
- (void)colorPickerViewController:(UIColorPickerViewController *)viewController didSelectColor:(UIColor *)color continuously:(BOOL)continuously {
    if (continuously) return;
    [NSUserDefaults.standardUserDefaults setObject:[self hexFromColor:color] forKey:@"customColor"];
    [NSUserDefaults.standardUserDefaults synchronize];
}

- (void)showRowInfo:(NSDictionary *)row {
    NSString *title = row[@"title"] ?: @"Settings";
    NSString *message = row[@"subtitle"] ?: @"No additional information.";
    UIAlertController *a = [UIAlertController alertControllerWithTitle:title message:message preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:a animated:YES completion:nil];
}

- (UIColor *)colorFromHexString:(NSString *)hex {
    if (hex.length < 6) return nil;
    NSString *clean = [[hex stringByReplacingOccurrencesOfString:@"#" withString:@""] uppercaseString];
    unsigned value = 0;
    [[NSScanner scannerWithString:clean] scanHexInt:&value];
    CGFloat r = ((value >> 16) & 0xFF) / 255.0;
    CGFloat g = ((value >> 8) & 0xFF) / 255.0;
    CGFloat b = (value & 0xFF) / 255.0;
    return [UIColor colorWithRed:r green:g blue:b alpha:1];
}
- (NSString *)hexFromColor:(UIColor *)color {
    CGFloat r=0,g=0,b=0,a=0;
    if (![color getRed:&r green:&g blue:&b alpha:&a]) return @"#007AFF";
    return [NSString stringWithFormat:@"#%02lX%02lX%02lX", lroundf(r*255), lroundf(g*255), lroundf(b*255)];
}
@end
