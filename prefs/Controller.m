#import <dlfcn.h>
#import <UIKit/UIKit.h>
#import <Preferences/PSListController.h>
#import <objc/message.h>
#import "../Restart.h"

@interface PM120SettingsController : PSListController
@end

@implementation PM120SettingsController
- (NSArray *)specifiers {
    if (!_specifiers) _specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    return _specifiers;
}

- (void)showFailure {
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Respring unavailable"
        message:@"Use your jailbreak’s respring control instead." preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:a animated:YES completion:nil];
}

- (void)restart {
    dlopen("/System/Library/PrivateFrameworks/SpringBoardServices.framework/SpringBoardServices", RTLD_LAZY);
    dlopen("/System/Library/PrivateFrameworks/FrontBoardServices.framework/FrontBoardServices", RTLD_LAZY);
    Class cls = NSClassFromString(@"SBSRelaunchAction");
    Class svc = NSClassFromString(@"FBSSystemService");
    SEL make = NSSelectorFromString(@"actionWithReason:options:targetURL:");
    SEL shared = NSSelectorFromString(@"sharedService");
    SEL send = NSSelectorFromString(@"sendActions:withResult:");
    if (![cls respondsToSelector:make] || ![svc respondsToSelector:shared]) {
        [self showFailure]; return;
    }
    id service = ((id (*)(id, SEL))objc_msgSend)(svc, shared);
    id action = ((id (*)(id, SEL, NSString *, NSUInteger, NSURL *))objc_msgSend)(
        cls, make, @"RestartRenderServer", 1, nil);
    if (!action || ![service respondsToSelector:send]) { [self showFailure]; return; }
    if (!PM120SetRequest(@(NSDate.date.timeIntervalSince1970))) { [self showFailure]; return; }
    @try {
        ((void (*)(id, SEL, NSSet *, id))objc_msgSend)(service, send, [NSSet setWithObject:action], nil);
    } @catch (NSException *exception) {
        PM120SetRequest(nil);
        [self showFailure];
    }
}

- (void)confirmRespring {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Respring now?"
        message:@"SpringBoard will restart and use the selected startup delay. Save any unfinished work first."
        preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Respring" style:UIAlertActionStyleDestructive
        handler:^(UIAlertAction *action) {
            dispatch_async(dispatch_get_main_queue(), ^{ [self restart]; });
        }]];
    [self presentViewController:alert animated:YES completion:nil];
}
@end
