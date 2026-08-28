#import "ChocoHelp.h"
#import "ConfigurationManager.hpp"

@implementation ChocoHelp
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"ChocoMulti Help";
    self.tableView.tableFooterView = [UIView new];
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 1; }
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return 4; }
- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section { return @"Help"; }
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"HelpCell"];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"HelpCell"];
    NSArray *titles = @[@"How it works", @"Modules", @"Configuration", @"Version"];
    NSArray *subs = @[
        @"فعّل الميزة من ChocoMulti ثم أعد فتح إعدادات التطبيق عند الحاجة.",
        @"يمكن تحميل أكثر من dylib لكل خيار حسب ملف config.",
        @"يمكن استيراد وتصدير config بصيغة JSON.",
        [NSString stringWithFormat:@"%@", [ConfigurationManager sharedManager].config[@"version"] ?: @"1.0"]
    ];
    cell.textLabel.text = titles[indexPath.row];
    cell.detailTextLabel.text = subs[indexPath.row];
    cell.imageView.image = [UIImage systemImageNamed:@[@"questionmark.circle", @"puzzlepiece.extension", @"doc.text", @"info.circle"][indexPath.row]];
    return cell;
}
@end
