#import <UIKit/UIKit.h>
#import "WelcomeImage.h"

static NSString *const kChannelURL = @"https://t.me/AhmedAlawad_811";
static NSString *const kBuyURL     = @"https://t.me/Anmed001";
static const NSTimeInterval kImageOnlyDelay = 0.7;

static UIWindow *gWelcomeWindow = nil;
static UIWindow *gPreviousKey = nil;

#pragma mark - Controller

@interface WLCController : UIViewController
@property (nonatomic, strong) UIView *overlay;
@property (nonatomic, copy) void (^onDone)(void);
@end

@implementation WLCController

- (BOOL)prefersStatusBarHidden { return YES; }

- (UIButton *)buttonWithTitle:(NSString *)title action:(SEL)sel {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    b.translatesAutoresizingMaskIntoConstraints = NO;
    [b setTitle:title forState:UIControlStateNormal];
    [b setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont boldSystemFontOfSize:15];
    b.titleLabel.numberOfLines = 2;
    b.titleLabel.textAlignment = NSTextAlignmentCenter;
    b.titleLabel.adjustsFontSizeToFitWidth = YES;
    b.titleLabel.minimumScaleFactor = 0.7;
    b.titleLabel.layer.shadowColor = UIColor.blackColor.CGColor;
    b.titleLabel.layer.shadowOpacity = 0.9;
    b.titleLabel.layer.shadowRadius = 3;
    b.titleLabel.layer.shadowOffset = CGSizeZero;
    // شفاف تقريباً عشان تبان الصورة
    b.backgroundColor = [UIColor.whiteColor colorWithAlphaComponent:0.06];
    b.layer.cornerRadius = 14;
    b.layer.borderWidth = 1.2;
    b.layer.borderColor = [UIColor.whiteColor colorWithAlphaComponent:0.7].CGColor;
    [b.heightAnchor constraintEqualToConstant:52].active = YES;
    [b addTarget:self action:sel forControlEvents:UIControlEventTouchUpInside];
    return b;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.blackColor;

    // الصورة فل سكرين وثابتة (بدون ScrollView ولا Gesture)
    NSData *data = [NSData dataWithBytes:kWelcomeImg length:kWelcomeImgLen];
    UIImageView *iv = [[UIImageView alloc] initWithImage:[UIImage imageWithData:data]];
    iv.frame = self.view.bounds;
    iv.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    iv.contentMode = UIViewContentModeScaleAspectFill;
    iv.clipsToBounds = YES;
    [self.view addSubview:iv];

    self.overlay = [[UIView alloc] initWithFrame:self.view.bounds];
    self.overlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:self.overlay];

    // كلام الترحيب
    UILabel *title = [UILabel new];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = @"اهلاً وسهلاً بك\nفي متجر ملوك الدليم";
    title.numberOfLines = 2;
    title.textAlignment = NSTextAlignmentCenter;
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont boldSystemFontOfSize:26];
    title.layer.shadowColor = UIColor.blackColor.CGColor;
    title.layer.shadowOpacity = 1;
    title.layer.shadowRadius = 6;
    title.layer.shadowOffset = CGSizeZero;
    [self.overlay addSubview:title];

    // الأزرار
    UIButton *channel = [self buttonWithTitle:@"قناة تلجرام" action:@selector(openChannel)];
    UIButton *buy = [self buttonWithTitle:@"تواصل لشراء شهادة سنوية" action:@selector(openBuy)];
    UIButton *ok = [self buttonWithTitle:@"OK" action:@selector(okTapped)];

    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[channel, buy]];
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 12;
    row.distribution = UIStackViewDistributionFillEqually;

    UIStackView *col = [[UIStackView alloc] initWithArrangedSubviews:@[row, ok]];
    col.translatesAutoresizingMaskIntoConstraints = NO;
    col.axis = UILayoutConstraintAxisVertical;
    col.spacing = 12;
    [self.overlay addSubview:col];

    UILayoutGuide *g = self.overlay.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [title.topAnchor constraintEqualToAnchor:g.topAnchor constant:22],
        [title.leadingAnchor constraintEqualToAnchor:g.leadingAnchor constant:16],
        [title.trailingAnchor constraintEqualToAnchor:g.trailingAnchor constant:-16],
        [col.leadingAnchor constraintEqualToAnchor:g.leadingAnchor constant:20],
        [col.trailingAnchor constraintEqualToAnchor:g.trailingAnchor constant:-20],
        [col.bottomAnchor constraintEqualToAnchor:g.bottomAnchor constant:-18],
    ]];
}

- (void)openURLString:(NSString *)s {
    NSURL *u = [NSURL URLWithString:s];
    if (u) [UIApplication.sharedApplication openURL:u options:@{} completionHandler:nil];
}
- (void)openChannel { [self openURLString:kChannelURL]; }
- (void)openBuy     { [self openURLString:kBuyURL]; }

- (void)okTapped {
    self.view.userInteractionEnabled = NO;
    // يخفي الكلام والأزرار ويبقى الصورة لوحدها 0.7 ثانية ثم يدخل التطبيق
    [UIView animateWithDuration:0.2 animations:^{ self.overlay.alpha = 0; }];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(kImageOnlyDelay * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        [UIView animateWithDuration:0.25 animations:^{ self.view.window.alpha = 0; }
                         completion:^(BOOL f) { if (self.onDone) self.onDone(); }];
    });
}
@end

#pragma mark - Presentation (مرة وحدة لكل تشغيل)

static UIWindowScene *activeScene(void) {
    UIWindowScene *fallback = nil;
    for (UIScene *s in UIApplication.sharedApplication.connectedScenes) {
        if (![s isKindOfClass:UIWindowScene.class]) continue;
        if (s.activationState == UISceneActivationStateForegroundActive) return (UIWindowScene *)s;
        if (!fallback) fallback = (UIWindowScene *)s;
    }
    return fallback;
}

static void showWelcome(void) {
    if (gWelcomeWindow) return;
    UIWindowScene *scene = activeScene();
    for (UIWindow *w in UIApplication.sharedApplication.windows) if (w.isKeyWindow) gPreviousKey = w;

    UIWindow *win = scene ? [[UIWindow alloc] initWithWindowScene:scene]
                          : [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    win.windowLevel = UIWindowLevelAlert + 100;
    WLCController *vc = [WLCController new];
    vc.onDone = ^{
        gWelcomeWindow.hidden = YES;
        gWelcomeWindow = nil;
        [gPreviousKey makeKeyWindow];
        gPreviousKey = nil;
    };
    win.rootViewController = vc;
    gWelcomeWindow = win;
    [win makeKeyAndVisible];
}

__attribute__((constructor)) static void WelcomeInit(void) {
    // لا يتكرر عند الرجوع من الخلفية؛ فقط عند فتح التطبيق من جديد
    __block id token = [NSNotificationCenter.defaultCenter
        addObserverForName:UIApplicationDidBecomeActiveNotification
        object:nil queue:NSOperationQueue.mainQueue
        usingBlock:^(NSNotification *n) {
            [NSNotificationCenter.defaultCenter removeObserver:token];
            token = nil;
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)),
                           dispatch_get_main_queue(), ^{ showWelcome(); });
        }];
}
