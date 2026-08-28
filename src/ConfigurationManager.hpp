#import <Foundation/Foundation.h>
NS_ASSUME_NONNULL_BEGIN
@interface ConfigurationManager : NSObject
+ (instancetype)sharedManager;
@property(nonatomic, readonly) NSDictionary *config;
@property(nonatomic, readonly) NSString *bundleName;
- (void)reload;
- (void)loadConfiguration;
- (void)loadConfigurationFromPath:(NSString *)path;
- (NSDictionary *)getConfig;
- (NSString *)getBundleName;
- (nullable NSDictionary *)configForSection:(NSString *)section;
@end
NS_ASSUME_NONNULL_END
