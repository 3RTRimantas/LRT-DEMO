#import "GemiusModule.h"

@implementation GemiusModule

RCT_EXPORT_MODULE();

- (NSDictionary *)constantsToExport
{
  return @{ @"platform": @"ios" };
}

RCT_EXPORT_METHOD(setup:(NSString *)siteId
                  resolver:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)
{
  @try {
    // Cia butu oficialaus Gemius SDK (Prism/Audience) inicijavimas.
    NSLog(@"[GemiusModule] setup siteId=%@", siteId);
    resolve([NSString stringWithFormat:@"setup:%@", siteId]);
  }
  @catch (NSException *exception) {
    reject(@"GEMIUS_SETUP_ERROR", exception.reason, nil);
  }
}

RCT_EXPORT_METHOD(trackEvent:(NSString *)eventName
                  payload:(NSDictionary *)payload
                  resolver:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)
{
  @try {
    NSLog(@"[GemiusModule] ivykis: %@ | %@", eventName, payload);
    resolve([NSString stringWithFormat:@"tracked:%@", eventName]);
  }
  @catch (NSException *exception) {
    reject(@"GEMIUS_TRACK_ERROR", exception.reason, nil);
  }
}

@end
