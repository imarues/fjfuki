#import "ImageCache.h"
#import <CommonCrypto/CommonDigest.h>

@interface ImageCache ()
@property(nonatomic, strong) NSCache *imageCache;
@end
@implementation ImageCache
+ (instancetype)sharedCache { static ImageCache *c; static dispatch_once_t once; dispatch_once(&once, ^{ c=[self new]; }); return c; }
- (instancetype)init { self=[super init]; if(self){ _imageCache=[NSCache new]; _imageCache.countLimit=120; } return self; }
- (NSString *)cacheDirectory { NSString *dir=[NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject stringByAppendingPathComponent:@"ChocoMulti/ImageCache"]; [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil]; return dir; }
- (NSString *)md5:(NSString *)s { unsigned char d[CC_MD5_DIGEST_LENGTH]; CC_MD5(s.UTF8String,(CC_LONG)strlen(s.UTF8String),d); NSMutableString *m=[NSMutableString stringWithCapacity:32]; for(int i=0;i<16;i++) [m appendFormat:@"%02x",d[i]]; return m; }
- (NSString *)cacheFilePathForURL:(NSURL *)url { return [[self cacheDirectory] stringByAppendingPathComponent:[self md5:url.absoluteString ?: @""]].stringByAppendingPathExtension:@"png"; }
- (void)loadImageFromURL:(NSURL *)url completion:(void (^)(UIImage *))completion {
    if(!url){ if(completion) dispatch_async(dispatch_get_main_queue(),^{ completion(nil); }); return; }
    UIImage *cached=[self.imageCache objectForKey:url.absoluteString]; if(cached){ if(completion) dispatch_async(dispatch_get_main_queue(),^{ completion(cached); }); return; }
    NSData *disk=[NSData dataWithContentsOfFile:[self cacheFilePathForURL:url]]; UIImage *diskImage=[UIImage imageWithData:disk];
    if(diskImage){ [self.imageCache setObject:diskImage forKey:url.absoluteString]; if(completion) dispatch_async(dispatch_get_main_queue(),^{ completion(diskImage); }); return; }
    [[[NSURLSession sharedSession] dataTaskWithURL:url completionHandler:^(NSData *data, NSURLResponse *response, NSError *error){
        UIImage *image=data.length ? [UIImage imageWithData:data] : nil;
        if(image){ [self.imageCache setObject:image forKey:url.absoluteString]; [data writeToFile:[self cacheFilePathForURL:url] atomically:YES]; }
        if(completion) dispatch_async(dispatch_get_main_queue(),^{ completion(image); });
        (void)response; (void)error;
    }] resume];
}
- (void)loadLocalBundleImage:(NSString *)name completion:(void (^)(UIImage *))completion {
    UIImage *image=[UIImage imageNamed:name];
    if(!image){ NSString *path=[[NSBundle mainBundle] pathForResource:name ofType:nil]; image=[UIImage imageWithContentsOfFile:path]; }
    if(completion) dispatch_async(dispatch_get_main_queue(),^{ completion(image); });
}
- (void)clearCache { [self.imageCache removeAllObjects]; [[NSFileManager defaultManager] removeItemAtPath:[self cacheDirectory] error:nil]; }
@end
