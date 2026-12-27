#import <UIKit/UIKit.h>
#import <Preferences/PSListController.h>

@interface PM120SettingsController : PSListController
@end

@implementation PM120SettingsController
- (NSArray *)specifiers {
    if (!_specifiers) _specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    return _specifiers;
}

@end
