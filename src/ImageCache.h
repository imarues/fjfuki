#import <UIKit/UIKit.h>
@interface ImageCache : NSObject
+ (instancetype)sharedCache;
- (void)loadImageFromURL:(NSURL *)url completion:(void (^)(UIImage *image))completion;
- (void)loadLocalBundleImage:(NSString *)name completion:(void (^)(UIImage *image))completion;
- (NSString *)cacheFilePathForURL:(NSURL *)url;
- (void)clearCache;
@end
