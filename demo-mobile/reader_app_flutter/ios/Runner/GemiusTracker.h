#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Gemius priemonių (Prism/Audience) demo Objective-C sąsaja.
@interface GemiusTracker : NSObject

+ (void)setupWithSiteId:(NSString *)siteId;
+ (void)trackScreen:(NSString *)screenName;

@end

NS_ASSUME_NONNULL_END
