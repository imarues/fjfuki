#import "ChocoMultiController.h"
#import "ConfigurationManager.hpp"
#import "ExtraSettings.h"
#import "ActionSheetViewController.h"
#import "ChocoHelp.h"
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#include <dlfcn.h>

static NSString * const kPrefsDomain = @"com.chocoMulti";

@interface ChocoMultiController () <UIDocumentPickerDelegate>
@property(nonatomic, strong) NSArray<NSDictionary *> *sections;
@property(nonatomic, strong) NSMutableSet<NSString *> *loadedPaths;
@property(nonatomic, strong) NSMutableDictionary<NSString *, NSValue *> *dylibHandles;
@end

@implementation ChocoMultiController

+ (instancetype)sharedController {
    static ChocoMultiController *controller;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ controller = [self new]; });
    return controller;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _loadedPaths = [NSMutableSet set];
        _dylibHandles = [NSMutableDictionary dictionary];
        [self reloadConfiguration];
    }
    return self;
}

- (void)reloadConfiguration {
    NSDictionary *config = [ConfigurationManager sharedManager].config;
    id sections = config[@"sections"];
    if ([sections isKindOfClass:NSArray.class]) {
        self.sections = sections;
    } else if ([sections isKindOfClass:NSDictionary.class]) {
        NSMutableArray *tmp = [NSMutableArray array];
        [(NSDictionary *)sections enumerateKeysAndObjectsUsingBlock:^(NSString *key, NSDictionary *value, BOOL *stop) {
            if ([value isKindOfClass:NSDictionary.class]) {
                NSMutableDictionary *copy = [value mutableCopy];
                copy[@"title"] = copy[@"title"] ?: key;
                [tmp addObject:copy];
            }
        }];
        self.sections = tmp;
    } else self.sections = @[];

    for (NSDictionary *section in self.sections) {
        id rows = section[@"rows"];
        if (![rows isKindOfClass:NSArray.class]) continue;
        for (NSDictionary *row in rows) {
            if (![row isKindOfClass:NSDictionary.class]) continue;
            NSString *key = row[@"switchKey"];
            if ([key isKindOfClass:NSString.class] && [[NSUserDefaults standardUserDefaults] boolForKey:key]) {
                [self loadConfiguredDylibsForRow:row];
            }
        }
    }
}

- (UIViewController *)topViewController {
    UIWindow *window = nil;
    if (@available(iOS 13.0, *)) {
        for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
            if (scene.activationState != UISceneActivationStateForegroundActive || ![scene isKindOfClass:UIWindowScene.class]) continue;
            for (UIWindow *candidate in ((UIWindowScene *)scene).windows.reverseObjectEnumerator) {
                if (candidate.isKeyWindow) { window = candidate; break; }
            }
            if (window) break;
        }
    }
    if (!window) window = UIApplication.sharedApplication.keyWindow;
    UIViewController *vc = window.rootViewController;
    while (vc.presentedViewController) vc = vc.presentedViewController;
    while (vc) {
        if ([vc isKindOfClass:UINavigationController.class]) { vc = ((UINavigationController *)vc).visibleViewController; continue; }
        if ([vc isKindOfClass:UITabBarController.class]) { vc = ((UITabBarController *)vc).selectedViewController; continue; }
        break;
    }
    return vc;
}

- (NSString *)stringValue:(id)obj fallback:(NSString *)fallback {
    return [obj isKindOfClass:NSString.class] ? obj : fallback;
}

- (NSArray *)preparedSectionsForViewController:(UIViewController *)viewController {
    NSMutableArray *prepared = [NSMutableArray array];
    for (NSDictionary *section in self.sections) {
        if (![section isKindOfClass:NSDictionary.class]) continue;
        NSMutableDictionary *sectionCopy = [section mutableCopy];
        NSMutableArray *rowsOut = [NSMutableArray array];
        for (NSDictionary *row in section[@"rows"]) {
            if (![row isKindOfClass:NSDictionary.class]) continue;
            NSString *title = [self stringValue:row[@"title"] fallback:nil];
            if (!title.length) continue;
            NSMutableDictionary *rowCopy = [row mutableCopy];
            __weak typeof(self) weakSelf = self;
            rowCopy[@"_handler"] = [^{
                __strong typeof(weakSelf) self = weakSelf;
                if (self) [self performRowAction:row fromViewController:viewController];
            } copy];
            [rowsOut addObject:rowCopy];
        }
        sectionCopy[@"rows"] = rowsOut;
        [prepared addObject:sectionCopy];
    }
    return prepared;
}

- (void)showSettingsFromViewController:(UIViewController *)viewController {
    if (!viewController) return;
    [self reloadConfiguration];
    NSArray *sections = [self preparedSectionsForViewController:viewController];
    NSString *customTitle = [NSUserDefaults.standardUserDefaults stringForKey:@"customTitle"];
    NSString *defaultTitle = [self stringValue:[ConfigurationManager sharedManager].config[@"title"] fallback:@"ChocoMulti"];
    ChocoMultiActionSheetViewController *sheet = [[ChocoMultiActionSheetViewController alloc] initWithSections:sections title:(customTitle.length ? customTitle : defaultTitle)];
    sheet.modalPresentationStyle = UIModalPresentationOverFullScreen;
    sheet.modalTransitionStyle = UIModalTransitionStyleCrossDissolve;
    [viewController presentViewController:sheet animated:YES completion:nil];
}

- (void)performRowAction:(NSDictionary *)row fromViewController:(UIViewController *)vc {
    NSString *action = [self stringValue:row[@"action"] fallback:nil];
    if ([action isEqualToString:@"clearCache"]) { [self clearCache]; [self showToast:@"Cache Cleared" fromVC:vc]; return; }
    if ([action isEqualToString:@"importConfig"]) { [self importConfigFrom:vc]; return; }
    if ([action isEqualToString:@"exportConfig"]) { [self exportConfigFrom:vc]; return; }
    if ([action isEqualToString:@"resetConfig"]) { [self confirmResetFrom:vc]; return; }
    if ([action isEqualToString:@"showExtraSettings"]) { [self showExtraSettingsFromVC:vc]; return; }
    if ([action isEqualToString:@"showHelp"]) { [self showHelpFromVC:vc]; return; }
    if ([action isEqualToString:@"showDonationView"]) { [self showDonationViewFromVC:vc]; return; }
    if ([action isEqualToString:@"openLink"] || [action hasPrefix:@"open"]) {
        NSString *link = [self stringValue:row[@"link"] fallback:nil];
        if (link.length) [self openURLString:link];
        else [self invokeConfiguredSelectorFromRow:row viewController:vc];
        return;
    }
    if ([action hasPrefix:@"present"] || [action hasPrefix:@"invoke"]) {
        [self invokeConfiguredSelectorFromRow:row viewController:vc];
        return;
    }
    [self loadConfiguredDylibsForRow:row];
}

- (void)invokeIntegrationNamed:(NSString *)name fromVC:(UIViewController *)vc {
    NSDictionary *map = @{
        @"presentSCInsta": @[@"SCISettingsViewController", @"presentSCInstaFromVC:"],
        @"presentBHInsta": @[@"SettingsEthViewController", @"presentBHInstaFromVC:"],
        @"presentRocket": @[@"RASettingsControllerPresenter", @"presentRocketFromVC:"],
        @"presentRegram": @[@"RGSettingsHelper", @"presentRegramFromVC:"],
        @"openINKiller": @[@"ACPreferences", @"openINKillerFromVC:"],
        @"openBHSettings": @[@"BHSettings", @"openBHSettingsFromVC:"],
        @"openBHPlusPlus": @[@"BHSettings", @"openBHPlusPlusFromVC:"],
        @"openACTikTok": @[@"SettingsController", @"openACTikTokFromVC:"],
        @"openDarkTik": @[@"DarkAppTikSettingsViewController", @"openDarkTikFromVC:"],
        @"openYTKiller": @[@"DownloadsPagerVC", @"openYTKillerFromVC:"],
        @"openYTReborn": @[@"SettingsViewController", @"openYTRebornFromVC:"],
        @"openuYou": @[@"SettingsViewController", @"openuYouFromVC:"],
        @"openYTLite": @[@"SettingsViewController", @"openYTLiteFromVC:"],
        @"openACInsta": @[@"ACPreferences", @"openACInstaFromVC:"],
        @"showDonationView": @[@"ChocoMultiController", @"showDonationViewFromVC:"],
        @"showExtraSettings": @[@"ChocoMultiController", @"showExtraSettingsFromVC:"],
    };
    NSArray *entry = map[name];
    if (!entry) { [self showToast:[NSString stringWithFormat:@"%@ غير مرتبط", name] fromVC:vc]; return; }
    NSString *className = entry.firstObject;
    SEL sel = NSSelectorFromString(entry.lastObject);
    Class cls = NSClassFromString(className);
    if (cls == ChocoMultiController.class) {
        if ([self respondsToSelector:sel]) {
            IMP imp = [self methodForSelector:sel];
            void (*func)(id, SEL, UIViewController *) = (void *)imp;
            func(self, sel, vc);
            return;
        }
    } else if (cls && [cls respondsToSelector:sel]) {
        IMP imp = [cls methodForSelector:sel];
        void (*func)(id, SEL, UIViewController *) = (void *)imp;
        func(cls, sel, vc);
        return;
    }
    // Some target tweaks expose an action sheet only after their module has been loaded.
    NSString *fallback = [NSString stringWithFormat:@"%@.dylib", name];
    NSString *candidate = [@"/Library/MobileSubstrate/DynamicLibraries" stringByAppendingPathComponent:fallback];
    if ([[NSFileManager defaultManager] fileExistsAtPath:candidate]) {
        [self loadDylibFromConfiguredPath:candidate];
        [self showToast:[NSString stringWithFormat:@"%@ loaded", name] fromVC:vc];
    } else {
        [self showToast:[NSString stringWithFormat:@"%@ غير متاح في هذا التطبيق", name] fromVC:vc];
    }
}

- (void)presentSCInstaFromVC:(UIViewController *)vc { [self invokeIntegrationNamed:@"presentSCInsta" fromVC:vc]; }
- (void)presentBHInstaFromVC:(UIViewController *)vc { [self invokeIntegrationNamed:@"presentBHInsta" fromVC:vc]; }
- (void)presentRocketFromVC:(UIViewController *)vc { [self invokeIntegrationNamed:@"presentRocket" fromVC:vc]; }
- (void)presentRegramFromVC:(UIViewController *)vc { [self invokeIntegrationNamed:@"presentRegram" fromVC:vc]; }
- (void)openINKillerFromVC:(UIViewController *)vc { [self invokeIntegrationNamed:@"openINKiller" fromVC:vc]; }
- (void)openBHSettingsFromVC:(UIViewController *)vc { [self invokeIntegrationNamed:@"openBHSettings" fromVC:vc]; }
- (void)openBHPlusPlusFromVC:(UIViewController *)vc { [self invokeIntegrationNamed:@"openBHPlusPlus" fromVC:vc]; }
- (void)openACTikTokFromVC:(UIViewController *)vc { [self invokeIntegrationNamed:@"openACTikTok" fromVC:vc]; }
- (void)openDarkTikFromVC:(UIViewController *)vc { [self invokeIntegrationNamed:@"openDarkTik" fromVC:vc]; }
- (void)openYTKillerFromVC:(UIViewController *)vc { [self invokeIntegrationNamed:@"openYTKiller" fromVC:vc]; }
- (void)openYTRebornFromVC:(UIViewController *)vc { [self invokeIntegrationNamed:@"openYTReborn" fromVC:vc]; }
- (void)openuYouFromVC:(UIViewController *)vc { [self invokeIntegrationNamed:@"openuYou" fromVC:vc]; }
- (void)openYTLiteFromVC:(UIViewController *)vc { [self invokeIntegrationNamed:@"openYTLite" fromVC:vc]; }

- (void)invokeConfiguredSelectorFromRow:(NSDictionary *)row viewController:(UIViewController *)vc {
    NSString *className = [self stringValue:row[@"targetClass"] fallback:nil];
    NSString *selectorName = [self stringValue:row[@"selector"] fallback:nil];
    if (!selectorName.length) selectorName = [self stringValue:row[@"selectorName"] fallback:nil];
    if (!className.length || !selectorName.length) return;

    Class cls = NSClassFromString(className);
    SEL sel = NSSelectorFromString(selectorName);
    if (!cls || ![cls respondsToSelector:sel]) {
        [self showToast:[NSString stringWithFormat:@"%@ غير متاح", [self stringValue:row[@"title"] fallback:@"Feature"]] fromVC:vc];
        return;
    }

    id result = nil;
    @try {
        if ([cls respondsToSelector:sel]) {
            IMP imp = [cls methodForSelector:sel];
            id (*func)(id, SEL) = (void *)imp;
            result = func(cls, sel);
        }
    } @catch (NSException *exception) {
        NSLog(@"[ChocoMulti] Exception calling %@.%@: %@", className, selectorName, exception);
    }
    if ([result isKindOfClass:UIViewController.class]) {
        UIViewController *target = result;
        [vc presentViewController:target animated:YES completion:nil];
    }
}

- (void)applyExclusiveGroupForRow:(NSDictionary *)row enabled:(BOOL)enabled {
    if (!enabled || ![row isKindOfClass:NSDictionary.class]) return;
    NSString *group = [self stringValue:row[@"exclusiveGroup"] fallback:nil];
    NSString *key = [self stringValue:row[@"switchKey"] fallback:nil];
    if (!group.length || !key.length) return;
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    for (NSDictionary *section in self.sections) {
        for (NSDictionary *other in section[@"rows"]) {
            NSString *otherGroup = [self stringValue:other[@"exclusiveGroup"] fallback:nil];
            NSString *otherKey = [self stringValue:other[@"switchKey"] fallback:nil];
            if (otherKey.length && [otherGroup isEqualToString:group] && ![otherKey isEqualToString:key]) {
                [defaults setBool:NO forKey:otherKey];
            }
        }
    }
    [defaults synchronize];
}

- (void)loadConfiguredDylibsForRow:(NSDictionary *)row {
    id values = row[@"dylibs"];
    if ([values isKindOfClass:NSArray.class]) {
        for (NSString *path in values) if ([path isKindOfClass:NSString.class]) [self loadDylibFromConfiguredPath:path];
        return;
    }
    NSString *single = row[@"dylib"];
    if ([single isKindOfClass:NSString.class]) [self loadDylibFromConfiguredPath:single];
}

- (void)loadDylibFromConfiguredPath:(NSString *)configured {
    if (!configured.length) return;
    NSString *path = configured;
    if (![path hasPrefix:@"/"]) path = [NSHomeDirectory() stringByAppendingPathComponent:path];
    if ([self.loadedPaths containsObject:path]) return;

    void *handle = dlopen(path.UTF8String, RTLD_NOW | RTLD_GLOBAL);
    if (!handle) {
        const char *error = dlerror();
        NSLog(@"[ChocoMulti] An Error Occurred While Loading Dylib At Path: %@. Error: %@", path, error ? [NSString stringWithUTF8String:error] : @"unknown");
        return;
    }
    [self.loadedPaths addObject:path];
    self.dylibHandles[path] = [NSValue valueWithPointer:handle];
}

- (void)clearCache {
    NSString *cache = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject;
    NSFileManager *fm = NSFileManager.defaultManager;
    for (NSString *entry in [fm subpathsAtPath:cache]) [fm removeItemAtPath:[cache stringByAppendingPathComponent:entry] error:NULL];
}

- (void)confirmResetFrom:(UIViewController *)vc {
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Reset Config" message:@"إرجاع كل إعدادات ChocoMulti إلى الوضع الافتراضي؟" preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [a addAction:[UIAlertAction actionWithTitle:@"Reset" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action) {
        [self resetConfig];
        [self showToast:@"Reset Success" fromVC:vc];
    }]];
    [vc presentViewController:a animated:YES completion:nil];
}

- (void)resetConfig {
    [[NSUserDefaults standardUserDefaults] removePersistentDomainForName:kPrefsDomain];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [[ConfigurationManager sharedManager] reload];
    [self.loadedPaths removeAllObjects];
    [self reloadConfiguration];
}

- (NSString *)temporaryConfigPath { return [NSTemporaryDirectory() stringByAppendingPathComponent:@"ChocoMulti.json"]; }

- (void)exportConfigFrom:(UIViewController *)vc {
    NSString *path = [self temporaryConfigPath];
    NSData *data = [NSJSONSerialization dataWithJSONObject:[ConfigurationManager sharedManager].config options:NSJSONWritingPrettyPrinted error:NULL];
    if (![data writeToFile:path atomically:YES]) return;
    UIDocumentPickerViewController *picker = [[UIDocumentPickerViewController alloc] initForExportingURLs:@[[NSURL fileURLWithPath:path]] asCopy:YES];
    picker.delegate = self;
    [vc presentViewController:picker animated:YES completion:nil];
}

- (void)importConfigFrom:(UIViewController *)vc {
    UIDocumentPickerViewController *picker = nil;
    if (@available(iOS 14.0, *)) {
        picker = [[UIDocumentPickerViewController alloc] initForOpeningContentTypes:@[UTTypeJSON] asCopy:NO];
    } else {
        picker = [[UIDocumentPickerViewController alloc] initWithDocumentTypes:@[@"public.json"] inMode:UIDocumentPickerModeOpen];
    }
    picker.allowsMultipleSelection = NO;
    picker.delegate = self;
    [vc presentViewController:picker animated:YES completion:nil];
}

- (void)documentPicker:(UIDocumentPickerViewController *)controller didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls {
    NSURL *url = urls.firstObject;
    if (!url) return;
    BOOL accessed = [url startAccessingSecurityScopedResource];
    NSData *data = [NSData dataWithContentsOfURL:url];
    if (accessed) [url stopAccessingSecurityScopedResource];
    if (!data) return;

    NSError *error = nil;
    id obj = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableContainers error:&error];
    if (!error && [obj isKindOfClass:NSDictionary.class]) {
        NSData *copy = [NSJSONSerialization dataWithJSONObject:obj options:0 error:NULL];
        if (copy) [[NSUserDefaults standardUserDefaults] setObject:copy forKey:@"importedConfig"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        [[ConfigurationManager sharedManager] reload];
        [self reloadConfiguration];
        [self showToast:@"Import Success" fromVC:[self topViewController]];
    } else {
        [self showToast:@"Not a valid ChocoMulti config" fromVC:[self topViewController]];
    }
    (void)controller;
}

- (void)showExtraSettingsFromVC:(UIViewController *)vc {
    NSArray *cfg = [ConfigurationManager sharedManager].config[@"ExtraSettings"];
    ExtraSettings *target = [[ExtraSettings alloc] initWithConfig:[cfg isKindOfClass:NSArray.class] ? cfg : @[]];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:target];
    nav.modalPresentationStyle = UIModalPresentationFormSheet;
    [vc presentViewController:nav animated:YES completion:nil];
}

- (void)showHelpFromVC:(UIViewController *)vc {
    ChocoHelp *help = [ChocoHelp new];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:help];
    nav.modalPresentationStyle = UIModalPresentationFormSheet;
    [vc presentViewController:nav animated:YES completion:nil];
}

- (void)showDonationViewFromVC:(UIViewController *)vc {
    NSString *address = [ConfigurationManager sharedManager].config[@"donationAddress"];
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Donation" message:address.length ? address : @"Support ChocoMulti" preferredStyle:UIAlertControllerStyleAlert];
    if (address.length) {
        [alert addAction:[UIAlertAction actionWithTitle:@"Copy" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            UIPasteboard.generalPasteboard.string = address;
        }]];
    }
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleCancel handler:nil]];
    [vc presentViewController:alert animated:YES completion:nil];
}

- (void)openURLString:(NSString *)string {
    NSURL *url = [NSURL URLWithString:string];
    if (!url) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        [UIApplication.sharedApplication openURL:url options:@{} completionHandler:nil];
    });
}

- (void)showToast:(NSString *)text fromVC:(UIViewController *)vc {
    if (!vc || !text.length) return;
    UIAlertController *a = [UIAlertController alertControllerWithTitle:text message:nil preferredStyle:UIAlertControllerStyleAlert];
    [vc presentViewController:a animated:YES completion:^{
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.7 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            if (a.presentingViewController) [a dismissViewControllerAnimated:YES completion:nil];
        });
    }];
}

@end

void openChocoMulti(UIViewController *viewController) {
    UIViewController *target = viewController ?: [ChocoMultiController sharedController].topViewController;
    if (target) [[ChocoMultiController sharedController] showSettingsFromViewController:target];
}

__attribute__((constructor)) static void ChocoMultiInit(void) {
    @autoreleasepool {
        (void)[ChocoMultiController sharedController];
        NSLog(@"[ChocoMulti] initialized");
    }
}
