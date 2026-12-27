#import <UIKit/UIKit.h>
#import <MetalKit/MetalKit.h>
#import <QuartzCore/QuartzCore.h>

@interface PM120Probe : NSObject <MTKViewDelegate>
@property(nonatomic,strong) UIWindow *overlay;
@property(nonatomic,strong) MTKView *surface;
@property(nonatomic,strong) id<MTLCommandQueue> queue;
@property(nonatomic) double start;
@property(nonatomic) NSUInteger count;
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
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:UIWindowScene.class] ||
            scene.activationState != UISceneActivationStateForegroundActive ||
            ![scene.session.role isEqualToString:UIWindowSceneSessionRoleApplication]) continue;
        UIWindowScene *ws = (UIWindowScene *)scene;
        if (self.overlay.windowScene == ws) return;
        [self stop:nil];
        id<MTLDevice> device = MTLCreateSystemDefaultDevice();
        if (!device) return;
        self.queue = [device newCommandQueue];
        if (!self.queue) return;
        UIWindow *window = [[UIWindow alloc] initWithWindowScene:ws];
        window.frame = ws.coordinateSpace.bounds;
        window.windowLevel = UIWindowLevelAlert + 1;
        window.userInteractionEnabled = NO;
        window.accessibilityElementsHidden = YES;
        window.backgroundColor = UIColor.clearColor;
        UIViewController *root = [UIViewController new];
        root.view.backgroundColor = UIColor.clearColor;
        window.rootViewController = root;
        CGFloat side = 1.0 / ws.screen.scale;
        MTKView *v = [[MTKView alloc] initWithFrame:CGRectMake(16, 42, side, side) device:device];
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
        self.start = CACurrentMediaTime();
        self.count = 0;
        window.hidden = NO;
        v.paused = NO;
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
    self.count++;
    double now = CACurrentMediaTime();
    if (now - self.start >= 2) {
        NSLog(@"[PM120] %.1f submissions/s", self.count / (now - self.start));
        self.start = now;
        self.count = 0;
    }
}
@end

__attribute__((constructor)) static void PM120Install(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (![NSBundle.mainBundle.bundleIdentifier isEqualToString:@"com.apple.mobilesafari"]) return;
        static PM120Probe *probe;
        probe = [PM120Probe new];
        NSNotificationCenter *nc = NSNotificationCenter.defaultCenter;
        for (NSString *name in @[UISceneDidActivateNotification, UIApplicationDidBecomeActiveNotification])
            [nc addObserver:probe selector:@selector(activate:) name:name object:nil];
        for (NSString *name in @[UISceneWillDeactivateNotification, UISceneDidDisconnectNotification, UIApplicationWillResignActiveNotification])
            [nc addObserver:probe selector:@selector(stop:) name:name object:nil];
        [probe activate:nil];
    });
}
