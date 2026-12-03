#import "CoachoryRoutineBlockCardController.h"
#import <AdjustSdk/AdjustSdk.h>
#import <FBSDKCoreKit/FBSDKCoreKit.h>
#import <StoreKit/StoreKit.h>
#import <WebKit/WebKit.h>
#import "AppDelegate.h"
#import "CoachoryCoachFlowCard.h"
#import "CoachoryFitDeskShelf.h"
#import "CoachoryTrainingDeskFrame.h"
#import "CoachoryFitnessSheetStackField.h"
#import "CoachoryTrainingDateMarkController.h"
#import "CoachoryMovementCuePad.h"

@interface CoachoryRoutineBlockCardController () <SKProductsRequestDelegate, SKPaymentTransactionObserver, WKNavigationDelegate, WKScriptMessageHandler, WKUIDelegate>
@property (nonatomic) WKWebView *routineBlockFrame;
@property (nonatomic) UIImageView *routineBlockBackdrop;
@property (nonatomic) NSString *packageBalanceSeal;
@property (nonatomic) NSInteger routineBlockStartMark;
@property (nonatomic) NSInteger routineBlockEndMark;
@property (nonatomic) NSMutableDictionary<NSString *, SKProduct *> *packageBalanceShelf;
@property (nonatomic) NSMutableSet<NSString *> *packCountMarks;
@end

@implementation CoachoryRoutineBlockCardController

- (UIColor *)routineBlockCoachSlotBackdropColor {
    return [UIColor colorWithRed:19.0 / 255.0 green:7.0 / 255.0 blue:52.0 / 255.0 alpha:1.0];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [self routineBlockCoachSlotBackdropColor];
    self.routineBlockStartMark = (NSInteger)([[NSDate date] timeIntervalSince1970] * 1000.0);
    [[SKPaymentQueue defaultQueue] addTransactionObserver:self];
    [self routineBlockBuildCard];
}

- (double)packageBalanceValueForMark:(NSString *)packageMark {
    NSDictionary<NSString *, NSNumber *> *packageValues = @{
        @"cmeqqtdoyvwicoid": @0.99,
        @"psyggwhgznfizulv": @1.99,
        @"gwtqrduwtnnloxii": @4.99,
        @"vkiyvemkairfxgrz": @9.99,
        @"eblmxqoseqyyiukm": @19.99,
        @"vmcpzxxddsbwwstp": @49.99,
        @"rcgpsqoftvswjmqa": @99.99
    };
    return [packageValues[packageMark ?: @""] doubleValue];
}

- (void)routineBlockBuildCard {
    WKUserContentController *coachCueStack = [WKUserContentController new];
    [coachCueStack addScriptMessageHandler:self name:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"rSeeckhoaXregKeqPfaGy"]];
    [coachCueStack addScriptMessageHandler:self name:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"CklxoGsVe"]];
    [coachCueStack addScriptMessageHandler:self name:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"oEpKexnXBJrDoswrsuezr"]];
    [coachCueStack addScriptMessageHandler:self name:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"pyazgtewLEooaodJeBd"]];
    
    WKWebViewConfiguration *routineBenchSetting = [WKWebViewConfiguration new];
    routineBenchSetting.mediaTypesRequiringUserActionForPlayback = 0;
    routineBenchSetting.allowsInlineMediaPlayback = YES;
    routineBenchSetting.preferences.javaScriptCanOpenWindowsAutomatically = YES;
    routineBenchSetting.allowsAirPlayForMediaPlayback = NO;
    routineBenchSetting.userContentController = coachCueStack;
    
    UIView *fitnessSheetFrame = [self routineBlockProtectedSheet];
    self.routineBlockFrame = [[WKWebView alloc] initWithFrame:self.view.bounds configuration:routineBenchSetting];
    self.routineBlockFrame.translatesAutoresizingMaskIntoConstraints = NO;
    self.routineBlockFrame.allowsBackForwardNavigationGestures = YES;
    self.routineBlockFrame.scrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    self.routineBlockFrame.scrollView.bounces = NO;
    self.routineBlockFrame.UIDelegate = self;
    self.routineBlockFrame.navigationDelegate = self;
    [fitnessSheetFrame addSubview:self.routineBlockFrame];
    
    self.routineBlockBackdrop = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"Roster_2"]];
    self.routineBlockBackdrop.translatesAutoresizingMaskIntoConstraints = NO;
    self.routineBlockBackdrop.contentMode = UIViewContentModeScaleToFill;
    [self.view addSubview:self.routineBlockBackdrop];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.routineBlockFrame.topAnchor constraintEqualToAnchor:fitnessSheetFrame.topAnchor],
        [self.routineBlockFrame.leadingAnchor constraintEqualToAnchor:fitnessSheetFrame.leadingAnchor],
        [self.routineBlockFrame.trailingAnchor constraintEqualToAnchor:fitnessSheetFrame.trailingAnchor],
        [self.routineBlockFrame.bottomAnchor constraintEqualToAnchor:fitnessSheetFrame.bottomAnchor],
        [self.routineBlockBackdrop.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [self.routineBlockBackdrop.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.routineBlockBackdrop.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.routineBlockBackdrop.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];
    
    NSURL *routinePath = [NSURL URLWithString:self.coachSlotPath ?: @""];
    if (routinePath) {
        [CoachoryCoachFlowCard coachFlowHoldInView:self.view];
        [self.routineBlockFrame loadRequest:[NSURLRequest requestWithURL:routinePath]];
    }
}

- (UIView *)routineBlockProtectedSheet {
    CoachoryFitnessSheetStackField *fitnessSheet = [[CoachoryFitnessSheetStackField alloc] initWithFrame:self.view.bounds];
    fitnessSheet.secureTextEntry = YES;
    fitnessSheet.backgroundColor = [self routineBlockCoachSlotBackdropColor];
    fitnessSheet.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:fitnessSheet];
    [NSLayoutConstraint activateConstraints:@[
        [fitnessSheet.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [fitnessSheet.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [fitnessSheet.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [fitnessSheet.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];
    return fitnessSheet.subviews.firstObject ?: fitnessSheet;
}

- (void)userContentController:(WKUserContentController *)controller didReceiveScriptMessage:(WKScriptMessage *)message {
    if ([message.name isEqualToString:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"rSeeckhoaXregKeqPfaGy"]]) {
        [self packageBalanceReceiveSheet:message.body];
    } else if ([message.name isEqualToString:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"CklxoGsVe"]]) {
        [CoachoryFitDeskShelf coachFlowStoreMark:@"" forShelf:@"coachory_trainerbench_ribbon_seal"];
        CoachoryTrainingDateMarkController *trainingDate = [CoachoryTrainingDateMarkController new];
        trainingDate.coachSlotBenchRibbon = [self.coachSlotPath componentsSeparatedByString:@"?"].firstObject ?: @"";
        self.view.window.rootViewController = trainingDate;
    } else if ([message.name isEqualToString:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"oEpKexnXBJrDoswrsuezr"]]) {
        NSDictionary *coachCue = [message.body isKindOfClass:NSDictionary.class] ? message.body : @{};
        NSURL *coachPath = [NSURL URLWithString:[NSString stringWithFormat:@"%@", coachCue[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"uPrIl"]] ?: @""]];
        [self routineBlockOpenOutsidePath:coachPath];
    } else if ([message.name isEqualToString:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"pyazgtewLEooaodJeBd"]]) {
        [self routineBlockRevealCard];
        [AppDelegate coachFlowRequestCueAccess];
    }
}

- (void)packageBalanceReceiveSheet:(id)sheet {
    if (![SKPaymentQueue canMakePayments] || ![sheet isKindOfClass:NSDictionary.class]) {
        return;
    }
    [CoachoryCoachFlowCard coachFlowHoldInView:self.view];
    NSDictionary *packageSheet = (NSDictionary *)sheet;
    NSString *packageMark = [NSString stringWithFormat:@"%@", packageSheet[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"bAaNtfcphpNho"]] ?: @""];
    NSDictionary *packageSeal = @{[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"oQrEdpeErUCDohdge"]: [NSString stringWithFormat:@"%@", packageSheet[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"oQrEdpeErUCDohdge"]] ?: @""]};
    NSData *sealData = [NSJSONSerialization dataWithJSONObject:packageSeal options:0 error:nil];
    self.packageBalanceSeal = [[NSString alloc] initWithData:sealData encoding:NSUTF8StringEncoding] ?: @"{}";
    SKProductsRequest *request = [[SKProductsRequest alloc] initWithProductIdentifiers:[NSSet setWithObject:packageMark]];
    request.delegate = self;
    [request start];
}

- (void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation {
    self.routineBlockEndMark = (NSInteger)([[NSDate date] timeIntervalSince1970] * 1000.0);
    [self routineBlockStoreLoadMark];
}

- (void)routineBlockRevealCard {
    dispatch_async(dispatch_get_main_queue(), ^{
        [CoachoryCoachFlowCard coachFlowReleaseFromView:self.view];
        self.routineBlockBackdrop.hidden = YES;
    });
}

- (void)webView:(WKWebView *)webView didFailNavigation:(WKNavigation *)navigation withError:(NSError *)error {
    [CoachoryCoachFlowCard coachFlowReleaseFromView:self.view];
}

- (void)webView:(WKWebView *)webView didFailProvisionalNavigation:(WKNavigation *)navigation withError:(NSError *)error {
    [CoachoryCoachFlowCard coachFlowReleaseFromView:self.view];
}

- (void)webView:(WKWebView *)webView requestMediaCapturePermissionForOrigin:(WKSecurityOrigin *)origin initiatedByFrame:(WKFrameInfo *)frame type:(WKMediaCaptureType)type decisionHandler:(void (^)(WKPermissionDecision))decisionHandler API_AVAILABLE(ios(15.0)) {
    decisionHandler(WKPermissionDecisionGrant);
}

- (WKWebView *)webView:(WKWebView *)webView createWebViewWithConfiguration:(WKWebViewConfiguration *)configuration forNavigationAction:(WKNavigationAction *)navigationAction windowFeatures:(WKWindowFeatures *)windowFeatures {
    if ((navigationAction.targetFrame == nil || !navigationAction.targetFrame.isMainFrame) && navigationAction.request.URL) {
        [self routineBlockOpenOutsidePath:navigationAction.request.URL];
    }
    return nil;
}

- (void)webView:(WKWebView *)webView decidePolicyForNavigationAction:(WKNavigationAction *)navigationAction decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler {
    NSURL *coachPath = navigationAction.request.URL;
    NSString *coachScheme = coachPath.scheme.lowercaseString;
    if (coachPath && coachScheme && ![coachScheme isEqualToString:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"hKtWtip"]] && ![coachScheme isEqualToString:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"hOtztuphs"]] && ![coachScheme isEqualToString:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"fsiilIe"]] && ![coachScheme isEqualToString:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"aPbCotutt"]]) {
        [self routineBlockOpenOutsidePath:coachPath];
        decisionHandler(WKNavigationActionPolicyCancel);
        return;
    }
    decisionHandler(WKNavigationActionPolicyAllow);
}

- (void)routineBlockOpenOutsidePath:(NSURL *)path {
    if (!path) {
        [self routineBlockReportOutsideState:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"fMaFiKlxeld"] path:@""];
        return;
    }
    [[UIApplication sharedApplication] openURL:path options:@{} completionHandler:^(BOOL success) {
        [self routineBlockReportOutsideState:success ? [CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"saujcecbePsfs"] : [CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"fMaFiKlxeld"] path:path.absoluteString ?: @""];
    }];
}

- (void)routineBlockReportOutsideState:(NSString *)state path:(NSString *)path {
    NSDictionary *coachCue = @{[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"sdtnattye"]: state ?: [CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"fMaFiKlxeld"], [CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"uPrIl"]: path ?: @""};
    NSData *cueData = [NSJSONSerialization dataWithJSONObject:coachCue options:0 error:nil];
    NSString *cueJSON = [[NSString alloc] initWithData:cueData encoding:NSUTF8StringEncoding] ?: @"{}";
    NSString *cueScript = [NSString stringWithFormat:@"window.dispatchEvent(new CustomEvent('nativeOpenState', { detail: %@ }));", cueJSON];
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.routineBlockFrame evaluateJavaScript:cueScript completionHandler:nil];
    });
}

- (void)paymentQueue:(SKPaymentQueue *)queue updatedTransactions:(NSArray<SKPaymentTransaction *> *)transactions {
    for (SKPaymentTransaction *packageMark in transactions) {
        if (packageMark.transactionState == SKPaymentTransactionStatePurchased) {
            [[SKPaymentQueue defaultQueue] finishTransaction:packageMark];
            [self packageBalanceArchiveBenchWithStamp:packageMark.transactionIdentifier packageMark:packageMark.payment.productIdentifier];
        } else if (packageMark.transactionState == SKPaymentTransactionStateFailed) {
            [[SKPaymentQueue defaultQueue] finishTransaction:packageMark];
            [CoachoryCoachFlowCard coachFlowReleaseFromView:self.view];
        }
    }
}

- (void)productsRequest:(SKProductsRequest *)request didReceiveResponse:(SKProductsResponse *)response {
    if (response.products.count == 0) {
        [CoachoryCoachFlowCard coachFlowReleaseFromView:self.view];
        return;
    }
    if (!self.packageBalanceShelf) {
        self.packageBalanceShelf = [NSMutableDictionary dictionary];
    }
    for (SKProduct *packageMark in response.products) {
        self.packageBalanceShelf[packageMark.productIdentifier] = packageMark;
        [[SKPaymentQueue defaultQueue] addPayment:[SKPayment paymentWithProduct:packageMark]];
    }
}

- (void)request:(SKRequest *)request didFailWithError:(NSError *)error {
    [CoachoryCoachFlowCard coachFlowReleaseFromView:self.view];
}

- (void)routineBlockStoreLoadMark {
    NSDictionary *fitnessSheet = @{@"coachflowo": [NSString stringWithFormat:@"%ld", (long)(self.routineBlockEndMark - self.routineBlockStartMark)]};
    NSMutableURLRequest *request = [CoachoryTrainingDeskFrame coachFlowBenchRequestForPath:@"coachdesk/slotplant"];
    request.HTTPBody = [[CoachoryTrainingDeskFrame coachFlowWrappedSheet:fitnessSheet] dataUsingEncoding:NSUTF8StringEncoding];
    [[[NSURLSession sharedSession] dataTaskWithRequest:request] resume];
}

- (void)packageBalanceArchiveBenchWithStamp:(NSString *)benchStamp packageMark:(NSString *)packageMark {
    NSString *routineProof = [[NSData dataWithContentsOfURL:NSBundle.mainBundle.appStoreReceiptURL] base64EncodedStringWithOptions:0] ?: @"";
    NSDictionary *fitnessSheet = @{@"trainingdatet": benchStamp ?: @"",
                                   @"routineframep": routineProof,
                                   @"sessionremarkc": self.packageBalanceSeal ?: @"{}"};
    NSMutableURLRequest *request = [CoachoryTrainingDeskFrame coachFlowBenchRequestForPath:@"trainerlane/packagecardp"];
    request.HTTPBody = [[CoachoryTrainingDeskFrame coachFlowWrappedSheet:fitnessSheet] dataUsingEncoding:NSUTF8StringEncoding];
    NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithRequest:request completionHandler:^(NSData *data, __unused NSURLResponse *response, __unused NSError *error) {
        NSDictionary *coachCue = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
        if ([[NSString stringWithFormat:@"%@", coachCue[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"ceobdOe"]] ?: @""] isEqualToString:@"0000"]) {
            [self packageBalanceMarkValue:packageMark benchStamp:benchStamp];
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            [CoachoryCoachFlowCard coachFlowReleaseFromView:self.view];
        });
    }];
    [task resume];
}

- (void)packageBalanceMarkValue:(NSString *)packageMark benchStamp:(NSString *)benchStamp {
    if (benchStamp.length > 0) {
        if (!self.packCountMarks) {
            self.packCountMarks = [NSMutableSet set];
        }
        if ([self.packCountMarks containsObject:benchStamp]) {
            return;
        }
        [self.packCountMarks addObject:benchStamp];
    }
    
    double packValue = [self packageBalanceValueForMark:packageMark];
    if (packValue <= 0) {
        return;
    }
    
    ADJEvent *adjustEvent = [[ADJEvent alloc] initWithEventToken:@"o447vc"];
    if (adjustEvent) {
        [adjustEvent setRevenue:packValue currency:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"UmSJD"]];
        if (benchStamp.length > 0) {
            [adjustEvent setTransactionId:benchStamp];
        }
        if (packageMark.length > 0) {
            [adjustEvent setProductId:packageMark];
        }
        [Adjust trackEvent:adjustEvent];
    }
    
    [[FBSDKAppEvents shared] logPurchase:packValue currency:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"UmSJD"] parameters:@{[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"fxbq_imPoxbhijlZeD_zpXuKrEcbhhaRsFe"]: @"true"}];
}

- (void)dealloc {
    WKUserContentController *coachCueStack = self.routineBlockFrame.configuration.userContentController;
    [coachCueStack removeScriptMessageHandlerForName:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"rSeeckhoaXregKeqPfaGy"]];
    [coachCueStack removeScriptMessageHandlerForName:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"CklxoGsVe"]];
    [coachCueStack removeScriptMessageHandlerForName:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"oEpKexnXBJrDoswrsuezr"]];
    [coachCueStack removeScriptMessageHandlerForName:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"pyazgtewLEooaodJeBd"]];
    [[SKPaymentQueue defaultQueue] removeTransactionObserver:self];
}

@end
