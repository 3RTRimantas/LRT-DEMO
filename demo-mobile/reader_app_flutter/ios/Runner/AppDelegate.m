#import "AppDelegate.h"
#import "GemiusTracker.h"
#import "GeneratedPluginRegistrant.h"

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application
    didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
  [GeneratedPluginRegistrant registerWithRegistry:self];

  // Gemius priemonių inicijavimas natyvioje (Objective-C) iOS dalyje
  [GemiusTracker setupWithSiteId:@"DEMO_GEMIUS_SITE_ID"];
  [GemiusTracker trackScreen:@"app_launch"];

  return [super application:application didFinishLaunchingWithOptions:launchOptions];
}

@end
