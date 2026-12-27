#import <Foundation/Foundation.h>
#define PM120Domain CFSTR("com.darkn.promotionlock120")
#define PM120Request CFSTR("RequestedRespringAt")
static inline BOOL PM120SetRequest(NSNumber *value) {
    CFPreferencesSetAppValue(PM120Request, (__bridge CFPropertyListRef)value, PM120Domain);
    return CFPreferencesAppSynchronize(PM120Domain);
}
static inline BOOL PM120ConsumeRequest(void) {
    id stamp = CFBridgingRelease(CFPreferencesCopyAppValue(PM120Request, PM120Domain));
    if (!stamp || !PM120SetRequest(nil) || ![stamp isKindOfClass:NSNumber.class]) return NO;
    NSTimeInterval age = NSDate.date.timeIntervalSince1970 - [stamp doubleValue];
    return age >= 0 && age <= 15;
}
