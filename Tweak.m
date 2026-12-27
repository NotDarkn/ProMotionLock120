#import "Restart.h"
#import <notify.h>
#import <UIKit/UIKit.h>
#import <MetalKit/MetalKit.h>
#import <QuartzCore/QuartzCore.h>

@interface PM120Probe : NSObject <MTKViewDelegate>
@property(nonatomic,strong) UIWindow *overlay;
@property(nonatomic,strong) MTKView *surface;
@property(nonatomic,strong) id<MTLCommandQueue> queue;
@property(nonatomic) BOOL awake;
@property(nonatomic) BOOL enabled;
@end

@implementation PM120Probe
- (void)stop:(NSNotification *)note {
    if ([note.object isKindOfClass:UIScene.class] && note.object != self.overlay.windowScene) return;
    self.surface.paused = YES;
    self.overlay.hidden = YES;
    self.surface = nil;
    self.overlay = nil;
}
- (void)activate:(NSNotification *)note {
    if (!self.enabled || !self.awake || self.overlay) return;
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:UIWindowScene.class] ||
            scene.activationState != UISceneActivationStateForegroundActive ||
            ((UIWindowScene *)scene).screen.maximumFramesPerSecond < 120) continue;
        UIWindowScene *ws = (UIWindowScene *)scene;
        if (!ws.windows.count) continue;
        id<MTLDevice> device = MTLCreateSystemDefaultDevice();
        if (!device) return;
        self.queue = [device newCommandQueue];
        if (!self.queue) return;
        UIWindow *window = [[UIWindow alloc] initWithWindowScene:ws];
        window.frame = CGRectMake(16, 42, 2, 2);
        window.windowLevel = UIWindowLevelAlert + 1;
        window.userInteractionEnabled = NO;
        window.accessibilityElementsHidden = YES;
        window.backgroundColor = UIColor.clearColor;
        UIViewController *root = [UIViewController new];
        root.view.backgroundColor = UIColor.clearColor;
        window.rootViewController = root;
        CGFloat side = 1.0 / ws.screen.scale;
        MTKView *v = [[MTKView alloc] initWithFrame:CGRectMake(0, 0, side, side) device:device];
        v.paused = YES;
        v.contentScaleFactor = ws.screen.scale;
        v.autoResizeDrawable = NO;
        v.drawableSize = CGSizeMake(1, 1);
        v.enableSetNeedsDisplay = NO;
        v.preferredFramesPerSecond = MIN(120, ws.screen.maximumFramesPerSecond);
        // Keep the view active. Only the pixel carries zero alpha.
        v.opaque = NO;
        v.backgroundColor = UIColor.clearColor;
        v.layer.opaque = NO;
        v.clearColor = MTLClearColorMake(0, 0, 0, 0);
        v.delegate = self;
        [root.view addSubview:v];
        self.overlay = window;
        self.surface = v;
        window.hidden = NO;
        v.paused = NO;
        NSLog(@"[PM120] SpringBoard overlay started");
        return;
    }
}
- (void)mtkView:(MTKView *)view drawableSizeWillChange:(CGSize)size {}
- (void)drawInMTKView:(MTKView *)view {
    if (view != self.surface || view.paused) return;
    MTLRenderPassDescriptor *pass = view.currentRenderPassDescriptor;
    id<CAMetalDrawable> drawable = view.currentDrawable;
    if (!pass || !drawable) return;
    pass.colorAttachments[0].loadAction = MTLLoadActionClear;
    pass.colorAttachments[0].storeAction = MTLStoreActionStore;
    id<MTLCommandBuffer> buffer = [self.queue commandBuffer];
    id<MTLRenderCommandEncoder> encoder = [buffer renderCommandEncoderWithDescriptor:pass];
    if (!encoder) return;
    [encoder endEncoding];
    [buffer presentDrawable:drawable];
    [buffer commit];
}
@end

static PM120Probe *probe;

static void PM120Display(int token) {
    uint64_t on = 0;
    if (notify_get_state(token, &on) != NOTIFY_STATUS_OK) on = 0;
    probe.awake = on != 0;
    NSLog(@"[PM120] display state %d", (int)probe.awake);
    if (!probe.enabled || !probe.awake) {
        probe.surface.paused = YES;
        return;
    }
    if (probe.overlay) {
        probe.surface.paused = NO;
    } else {
        [probe activate:nil];
    }
}


static void PM120Reload(void) {
    CFPreferencesAppSynchronize(PM120Domain);
    Boolean valid = false;
    BOOL value = CFPreferencesGetAppBooleanValue(CFSTR("Enabled"), PM120Domain, &valid);
    probe.enabled = !valid || value;
    if (!probe.enabled) {
        [probe stop:nil];
        probe.queue = nil;
    } else {
        [probe activate:nil];
    }
}

static void PM120Start(BOOL intentional) {
        // Skip rapid relaunches after an early crash or manual respring.
        NSString *path = [NSTemporaryDirectory() stringByAppendingPathComponent:@"local.jason.pm120.v020.start"];
        NSTimeInterval now = NSDate.date.timeIntervalSince1970;
        double last = [NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:nil].doubleValue;
        if (!intentional && now >= last && now - last < 90) {
            NSLog(@"[PM120] rapid restart, skipping this session");
            return;
        }
        if (![@(now).stringValue writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:nil]) return;
        probe = [PM120Probe new];
        NSNotificationCenter *nc = NSNotificationCenter.defaultCenter;
        [nc addObserver:probe selector:@selector(activate:) name:UISceneDidActivateNotification object:nil];
        [nc addObserver:probe selector:@selector(stop:) name:UISceneDidDisconnectNotification object:nil];
        // Intentionally keep presenting across application switches.
        int token = 0;
        if (notify_register_dispatch("com.apple.iokit.hid.displayStatus", &token,
            dispatch_get_main_queue(), ^(int t){ PM120Display(t); }) == NOTIFY_STATUS_OK) {
            PM120Display(token);
        } else {
            NSLog(@"[PM120] display notification unavailable, disabled");
        }
        int settingsToken = 0;
        if (notify_register_dispatch("com.darkn.promotionlock120/changed", &settingsToken,
            dispatch_get_main_queue(), ^(int t){ PM120Reload(); }) != NOTIFY_STATUS_OK) {
            NSLog(@"[PM120] live settings unavailable");
        }
        PM120Reload();
}

__attribute__((constructor)) static void PM120Install(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (![NSBundle.mainBundle.bundleIdentifier isEqualToString:@"com.apple.springboard"]) return;
        CFPreferencesAppSynchronize(PM120Domain);
        BOOL intentional = PM120ConsumeRequest();
        CFIndex delay = CFPreferencesGetAppIntegerValue(CFSTR("StartupDelay"), PM120Domain, NULL);
        switch (delay) {
            case 2: case 5: case 8: case 10: case 15: case 30: break;
            default: delay = 8;
        }
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, delay * NSEC_PER_SEC),
                       dispatch_get_main_queue(), ^{ PM120Start(intentional); });
    });
}
