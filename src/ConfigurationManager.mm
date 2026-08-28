#import "ConfigurationManager.hpp"

static NSString * const kEmbeddedConfig = @"{\n"
"  \"bundle\": \"com.chocoMulti\",\n"
"  \"title\": \"ChocoMulti\",\n"
"  \"version\": \"2.0.0\",\n"
"  \"donationAddress\": \"\",\n"
"  \"sections\": [\n"
"    {\n"
"      \"title\": \"Instagram\",\n"
"      \"rows\": [\n"
"        {\n"
"          \"title\": \"SCInsta\",\n"
"          \"subtitle\": \"فتح إعدادات SCInsta\",\n"
"          \"icon\": \"camera\",\n"
"          \"switchKey\": \"enableSCInsta\",\n"
"          \"action\": \"presentSCInsta\"\n"
"        },\n"
"        {\n"
"          \"title\": \"BHInsta\",\n"
"          \"subtitle\": \"فتح إعدادات BHInsta\",\n"
"          \"icon\": \"camera.fill\",\n"
"          \"switchKey\": \"enableBHInsta\",\n"
"          \"action\": \"presentBHInsta\"\n"
"        },\n"
"        {\n"
"          \"title\": \"Rocket\",\n"
"          \"subtitle\": \"فتح إعدادات Rocket\",\n"
"          \"icon\": \"bolt.fill\",\n"
"          \"switchKey\": \"enableRocket\",\n"
"          \"action\": \"presentRocket\"\n"
"        },\n"
"        {\n"
"          \"title\": \"Regram\",\n"
"          \"subtitle\": \"اختيار Regram أو النسخة الأصلية\",\n"
"          \"icon\": \"arrow.2.squarepath\",\n"
"          \"switchKey\": \"enableRegramCrack\",\n"
"          \"action\": \"presentRegram\"\n"
"        },\n"
"        {\n"
"          \"title\": \"ACInsta\",\n"
"          \"subtitle\": \"فتح إعدادات ACInsta\",\n"
"          \"icon\": \"gearshape.2\",\n"
"          \"switchKey\": \"enableACInsta\",\n"
"          \"action\": \"openACInsta\"\n"
"        },\n"
"        {\n"
"          \"title\": \"INKiller\",\n"
"          \"subtitle\": \"فتح INKiller\",\n"
"          \"icon\": \"wand.and.stars\",\n"
"          \"switchKey\": \"enableINKiller\",\n"
"          \"action\": \"openINKiller\"\n"
"        }\n"
"      ]\n"
"    },\n"
"    {\n"
"      \"title\": \"TikTok\",\n"
"      \"rows\": [\n"
"        {\n"
"          \"title\": \"BH TikTok++\",\n"
"          \"subtitle\": \"فتح BH TikTok Plus Plus\",\n"
"          \"icon\": \"music.note\",\n"
"          \"switchKey\": \"enableBHTikTok\",\n"
"          \"action\": \"openBHPlusPlus\"\n"
"        },\n"
"        {\n"
"          \"title\": \"AC TikTok\",\n"
"          \"subtitle\": \"فتح AC TikTok\",\n"
"          \"icon\": \"music.mic\",\n"
"          \"switchKey\": \"enableACTikTok\",\n"
"          \"action\": \"openACTikTok\"\n"
"        },\n"
"        {\n"
"          \"title\": \"Dark TikTok\",\n"
"          \"subtitle\": \"فتح Dark TikTok\",\n"
"          \"icon\": \"moon.fill\",\n"
"          \"switchKey\": \"enableDarkTik\",\n"
"          \"action\": \"openDarkTik\"\n"
"        },\n"
"        {\n"
"          \"title\": \"YTKiller\",\n"
"          \"subtitle\": \"فتح YTKiller\",\n"
"          \"icon\": \"xmark.circle\",\n"
"          \"switchKey\": \"enableYTKiller\",\n"
"          \"action\": \"openYTKiller\"\n"
"        }\n"
"      ]\n"
"    },\n"
"    {\n"
"      \"title\": \"Twitter / X\",\n"
"      \"rows\": [\n"
"        {\n"
"          \"title\": \"BHTwitter NF\",\n"
"          \"subtitle\": \"تحميل BHTwitterNF عند التفعيل\",\n"
"          \"icon\": \"bubble.left.and.bubble.right\",\n"
"          \"switchKey\": \"enableBHTwitterNF\",\n"
"          \"dylibs\": [\n"
"            \"/Library/MobileSubstrate/DynamicLibraries/BHTwitterNF.dylib\"\n"
"          ]\n"
"        },\n"
"        {\n"
"          \"title\": \"Nyx Beta\",\n"
"          \"subtitle\": \"تحميل NyxBeta عند التفعيل\",\n"
"          \"icon\": \"star.fill\",\n"
"          \"switchKey\": \"enableNyxBeta\",\n"
"          \"dylibs\": [\n"
"            \"/Library/MobileSubstrate/DynamicLibraries/NyxBeta.dylib\"\n"
"          ]\n"
"        }\n"
"      ]\n"
"    },\n"
"    {\n"
"      \"title\": \"YouTube\",\n"
"      \"rows\": [\n"
"        {\n"
"          \"title\": \"YT Reborn\",\n"
"          \"subtitle\": \"فتح YT Reborn\",\n"
"          \"icon\": \"play.rectangle\",\n"
"          \"switchKey\": \"enableYTReborn\",\n"
"          \"action\": \"openYTReborn\"\n"
"        },\n"
"        {\n"
"          \"title\": \"uYou\",\n"
"          \"subtitle\": \"فتح إعدادات uYou\",\n"
"          \"icon\": \"arrow.down.circle\",\n"
"          \"switchKey\": \"enableUYou\",\n"
"          \"action\": \"openuYou\"\n"
"        },\n"
"        {\n"
"          \"title\": \"YTLite\",\n"
"          \"subtitle\": \"فتح إعدادات YTLite\",\n"
"          \"icon\": \"play.tv\",\n"
"          \"switchKey\": \"enableYTLite\",\n"
"          \"action\": \"openYTLite\"\n"
"        }\n"
"      ]\n"
"    },\n"
"    {\n"
"      \"title\": \"ChocoMulti\",\n"
"      \"rows\": [\n"
"        {\n"
"          \"title\": \"Extra Settings\",\n"
"          \"subtitle\": \"إعدادات العنوان واللون والمزايا المتقدمة\",\n"
"          \"icon\": \"slider.horizontal.3\",\n"
"          \"action\": \"showExtraSettings\"\n"
"        },\n"
"        {\n"
"          \"title\": \"Help\",\n"
"          \"subtitle\": \"شرح سريع للوظائف\",\n"
"          \"icon\": \"questionmark.circle\",\n"
"          \"action\": \"showHelp\"\n"
"        },\n"
"        {\n"
"          \"title\": \"Donation\",\n"
"          \"subtitle\": \"دعم المشروع\",\n"
"          \"icon\": \"heart.fill\",\n"
"          \"action\": \"showDonationView\"\n"
"        }\n"
"      ]\n"
"    },\n"
"    {\n"
"      \"title\": \"Configuration\",\n"
"      \"rows\": [\n"
"        {\n"
"          \"title\": \"Import Config\",\n"
"          \"subtitle\": \"استيراد إعدادات JSON\",\n"
"          \"icon\": \"square.and.arrow.down\",\n"
"          \"action\": \"importConfig\"\n"
"        },\n"
"        {\n"
"          \"title\": \"Export Config\",\n"
"          \"subtitle\": \"تصدير إعدادات ChocoMulti الحالية\",\n"
"          \"icon\": \"square.and.arrow.up\",\n"
"          \"action\": \"exportConfig\"\n"
"        },\n"
"        {\n"
"          \"title\": \"Clear Cache\",\n"
"          \"subtitle\": \"مسح ملفات الكاش الخاصة بالمشروع\",\n"
"          \"icon\": \"trash\",\n"
"          \"action\": \"clearCache\",\n"
"          \"destructive\": true\n"
"        },\n"
"        {\n"
"          \"title\": \"Reset Config\",\n"
"          \"subtitle\": \"إرجاع كل الإعدادات للوضع الافتراضي\",\n"
"          \"icon\": \"arrow.counterclockwise\",\n"
"          \"action\": \"resetConfig\",\n"
"          \"destructive\": true\n"
"        }\n"
"      ]\n"
"    }\n"
"  ],\n"
"  \"ExtraSettings\": [\n"
"    {\n"
"      \"sectionTitle\": \"Appearance\",\n"
"      \"rows\": [\n"
"        {\n"
"          \"title\": \"Custom title\",\n"
"          \"subtitle\": \"تغيير اسم اللوحة الرئيسية\",\n"
"          \"icon\": \"textformat\",\n"
"          \"switchKey\": \"customChocoTitle\",\n"
"          \"action\": \"customTitle\"\n"
"        },\n"
"        {\n"
"          \"title\": \"Custom color\",\n"
"          \"subtitle\": \"اختيار لون الواجهة\",\n"
"          \"icon\": \"paintpalette\",\n"
"          \"action\": \"customColor\"\n"
"        },\n"
"        {\n"
"          \"title\": \"Compact mode\",\n"
"          \"subtitle\": \"تقليل ارتفاع عناصر القائمة\",\n"
"          \"icon\": \"rectangle.compress.vertical\",\n"
"          \"switchKey\": \"compactMode\"\n"
"        },\n"
"        {\n"
"          \"title\": \"Dark mode\",\n"
"          \"subtitle\": \"فرض المظهر الداكن للوحة\",\n"
"          \"icon\": \"moon.fill\",\n"
"          \"switchKey\": \"forceDarkMode\"\n"
"        }\n"
"      ]\n"
"    },\n"
"    {\n"
"      \"sectionTitle\": \"Behavior\",\n"
"      \"rows\": [\n"
"        {\n"
"          \"title\": \"Exclusive mode\",\n"
"          \"subtitle\": \"عند تشغيل خيار، أوقف الخيارات المتعارضة\",\n"
"          \"icon\": \"checkmark.square\",\n"
"          \"switchKey\": \"exclusiveMode\",\n"
"          \"exclusiveKey\": \"exclusiveMode\"\n"
"        },\n"
"        {\n"
"          \"title\": \"Load on startup\",\n"
"          \"subtitle\": \"تحميل dylib المفعلة مباشرة عند بدء العملية\",\n"
"          \"icon\": \"bolt.circle\",\n"
"          \"switchKey\": \"loadOnStartup\"\n"
"        }\n"
"      ]\n"
"    },\n"
"    {\n"
"      \"sectionTitle\": \"About\",\n"
"      \"rows\": [\n"
"        {\n"
"          \"title\": \"Version\",\n"
"          \"subtitle\": \"2.0.0\",\n"
"          \"icon\": \"info.circle\"\n"
"        }\n"
"      ]\n"
"    }\n"
"  ]\n"
"}";

static NSString * const kConfigBundleName = @"com.chocoMulti";
static NSString * const kConfigFileName = @"config";
static NSString * const kImportedConfigKey = @"importedConfig";

@interface ConfigurationManager ()
@property(nonatomic, strong) NSDictionary *config;
@property(nonatomic, copy) NSString *bundleName;
@end

@implementation ConfigurationManager
+ (instancetype)sharedManager {
    static ConfigurationManager *manager;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ manager = [self new]; });
    return manager;
}
- (instancetype)init {
    self = [super init];
    if (self) { _bundleName = kConfigBundleName; [self reload]; }
    return self;
}

- (NSString *)configPath {
    NSString *dylibPath = @"/Library/MobileSubstrate/DynamicLibraries/ChocoMulti.dylib";
    NSString *bundlePath = [[dylibPath stringByDeletingPathExtension] stringByAppendingPathExtension:@"bundle"];
    NSString *path = [[NSBundle bundleWithPath:bundlePath] pathForResource:kConfigFileName ofType:@"json"];
    if (path.length) return path;
    path = [[NSBundle mainBundle] pathForResource:kConfigFileName ofType:@"json"];
    if (path.length) return path;
    return @"";
}

- (NSDictionary *)validConfigFromObject:(id)object {
    if (![object isKindOfClass:NSDictionary.class]) return nil;
    NSDictionary *dict = object;
    id sections = dict[@"sections"];
    if (![sections isKindOfClass:NSArray.class] && ![sections isKindOfClass:NSDictionary.class]) return nil;
    return dict;
}

- (void)reload {
    NSDictionary *loaded = nil;
    NSData *saved = [[NSUserDefaults standardUserDefaults] objectForKey:kImportedConfigKey];
    if ([saved isKindOfClass:NSData.class]) {
        id object = [NSJSONSerialization JSONObjectWithData:saved options:NSJSONReadingMutableContainers error:NULL];
        loaded = [self validConfigFromObject:object];
    }
    if (!loaded) {
        NSString *path = [self configPath];
        NSData *data = [NSData dataWithContentsOfFile:path options:0 error:NULL];
        if (data.length) {
            NSError *error = nil;
            id object = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableContainers error:&error];
            loaded = [self validConfigFromObject:object];
            if (!loaded && error) NSLog(@"[ChocoMulti] Error parsing JSON: %@", error);
        }
    }
    if (!loaded) {
        NSData *data = [kEmbeddedConfig dataUsingEncoding:NSUTF8StringEncoding];
        NSError *error = nil;
        id object = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableContainers error:&error];
        loaded = [self validConfigFromObject:object];
        if (!loaded) NSLog(@"[ChocoMulti] Error parsing embedded JSON: %@", error);
    }
    _config = loaded ?: @{};
    NSString *name = _config[@"bundle"];
    if ([name isKindOfClass:NSString.class] && name.length) _bundleName = name;
}

- (NSDictionary *)configForSection:(NSString *)section {
    if (!section.length) return nil;
    id sections = self.config[@"sections"];
    if ([sections isKindOfClass:NSDictionary.class]) {
        id value = sections[section];
        return [value isKindOfClass:NSDictionary.class] ? value : nil;
    }
    if ([sections isKindOfClass:NSArray.class]) {
        for (NSDictionary *item in sections) if ([item[@"title"] isEqualToString:section]) return item;
    }
    return nil;
}

- (void)loadConfiguration { [self reload]; }
- (void)loadConfigurationFromPath:(NSString *)path {
    if (!path.length) return;
    NSData *data = [NSData dataWithContentsOfFile:path options:0 error:NULL];
    NSError *error = nil;
    id object = data ? [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableContainers error:&error] : nil;
    NSDictionary *candidate = [self validConfigFromObject:object];
    if (candidate) { _config = candidate; NSString *name = candidate[@"bundle"]; if ([name isKindOfClass:NSString.class] && name.length) _bundleName = name; }
    else if (error) NSLog(@"[ChocoMulti] Error parsing JSON: %@", error);
}
- (NSDictionary *)getConfig { return self.config ?: @{}; }
- (NSString *)getBundleName { return self.bundleName ?: kConfigBundleName; }
@end
