#import "GemiusTracker.h"

@implementation GemiusTracker

static NSString *_siteId = nil;

+ (void)setupWithSiteId:(NSString *)siteId {
  _siteId = siteId;
  NSLog(@"[GemiusTracker] inicializuota su siteId: %@", siteId);
}

+ (void)trackScreen:(NSString *)screenName {
  if (_siteId == nil) {
    return;
  }
  // Realioje gamyboje čia būtų oficialaus Gemius SDK kvietimas.
  NSLog(@"[GemiusTracker] pageview: %@ (siteId: %@)", screenName, _siteId);
}

@end
