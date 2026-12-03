//
//  AppDelegate.m
//  Coachory
//
//  Created by Coachory on 2026/4/24.
//

#import "AppDelegate.h"
#import <AdjustSdk/AdjustSdk.h>
#import <FBSDKCoreKit/FBSDKCoreKit.h>
#import <UserNotifications/UserNotifications.h>
#import "CoachoryFitDeskShelf.h"
#import "CoachoryMovementCuePad.h"

static NSString * const kCoachoryTrainerBenchStampShelf = @"coachory_trainingdesk_bench_stamp";
static NSString * const kCoachoryFirstCoachCueShelf = @"coachory_coachbench_first_cue";
static NSString * const kCoachoryPostSessionCueShelf = @"coachory_sessionflow_cue_ribbon";

static BOOL CoachoryTrainerMarkWaiting = NO;
static BOOL CoachoryTrainerMarkResolved = NO;
static NSMutableArray *CoachoryTrainerMarkCompletions = nil;

static void CoachoryDispatchMain(dispatch_block_t block) {
    if (!block) { return; }
    if ([NSThread isMainThread]) {
        block();
    } else {
        dispatch_async(dispatch_get_main_queue(), block);
    }
}

@interface AppDelegate () <UNUserNotificationCenterDelegate, AdjustDelegate>
@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    [self coachFlowPrepareBenchWithApplication:application options:launchOptions];
    return YES;
}

- (void)coachFlowPrepareBenchWithApplication:(UIApplication *)application options:(NSDictionary *)options {
    [[FBSDKApplicationDelegate sharedInstance] application:application didFinishLaunchingWithOptions:options];
    
    UNUserNotificationCenter.currentNotificationCenter.delegate = self;
    [self coachFlowPrimeTrainerBenchMark];
}

- (void)coachFlowPrimeTrainerBenchMark {
    [Adjust addGlobalCallbackParameter:[CoachoryFitDeskShelf coachFlowTrainingMark] forKey:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"tfaR_qdIiQsBtTidnDcitd_viUd"]];
    
    ADJConfig *config = [[ADJConfig alloc] initWithAppToken:@"8z4biibvqfwg" environment:ADJEnvironmentProduction];
    config.delegate = self;
    [config enableSendingInBackground];
    [Adjust initSdk:config];
    
    [AppDelegate coachFlowBeginTrainerMarkWait];
    [Adjust adidWithTimeout:8000 completionHandler:^(NSString *mark) {
        [AppDelegate coachFlowResolveTrainerMark:mark ?: @""];
    }];
}

+ (void)coachFlowBeginTrainerMarkWait {
    CoachoryDispatchMain(^{
        NSString *storedMark = [CoachoryFitDeskShelf coachFlowMarkForShelf:kCoachoryTrainerBenchStampShelf];
        if (storedMark.length > 0) {
            CoachoryTrainerMarkWaiting = NO;
            CoachoryTrainerMarkResolved = YES;
            return;
        }
        CoachoryTrainerMarkWaiting = YES;
        CoachoryTrainerMarkResolved = NO;
        if (!CoachoryTrainerMarkCompletions) {
            CoachoryTrainerMarkCompletions = [NSMutableArray array];
        }
    });
}

+ (void)coachFlowResolveTrainerMark:(NSString *)trainerMark {
    CoachoryDispatchMain(^{
        if (trainerMark.length > 0) {
            [CoachoryFitDeskShelf coachFlowStoreMark:trainerMark forShelf:kCoachoryTrainerBenchStampShelf];
        }
        NSString *storedMark = [CoachoryFitDeskShelf coachFlowMarkForShelf:kCoachoryTrainerBenchStampShelf];
        CoachoryTrainerMarkWaiting = NO;
        CoachoryTrainerMarkResolved = YES;
        
        NSArray *completions = [CoachoryTrainerMarkCompletions copy];
        [CoachoryTrainerMarkCompletions removeAllObjects];
        for (void (^completion)(NSString *) in completions) {
            completion(storedMark ?: @"");
        }
    });
}

+ (void)coachFlowWaitForTrainerMark:(void (^)(NSString *trainerMark))completion {
    if (!completion) { return; }
    CoachoryDispatchMain(^{
        NSString *storedMark = [CoachoryFitDeskShelf coachFlowMarkForShelf:kCoachoryTrainerBenchStampShelf];
        if (storedMark.length > 0 || CoachoryTrainerMarkResolved || !CoachoryTrainerMarkWaiting) {
            completion(storedMark ?: @"");
            return;
        }
        if (!CoachoryTrainerMarkCompletions) {
            CoachoryTrainerMarkCompletions = [NSMutableArray array];
        }
        [CoachoryTrainerMarkCompletions addObject:[completion copy]];
    });
}

+ (void)coachFlowRequestCueAccess {
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kCoachoryPostSessionCueShelf]) {
        return;
    }
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:kCoachoryPostSessionCueShelf];
    [UNUserNotificationCenter.currentNotificationCenter requestAuthorizationWithOptions:(UNAuthorizationOptionBadge | UNAuthorizationOptionSound | UNAuthorizationOptionAlert) completionHandler:^(BOOL granted, __unused NSError *error) {
        if (granted) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [UIApplication.sharedApplication registerForRemoteNotifications];
            });
        }
    }];
}

- (void)application:(UIApplication *)application didRegisterForRemoteNotificationsWithDeviceToken:(NSData *)deviceToken {
    const unsigned char *dataBuffer = (const unsigned char *)deviceToken.bytes;
    NSUInteger length = MIN(32, deviceToken.length);
    NSMutableString *coachSlotMark = [NSMutableString stringWithCapacity:length * 2];
    for (NSUInteger idx = 0; idx < length; idx++) {
        [coachSlotMark appendFormat:@"%02x", dataBuffer[idx]];
    }
    [CoachoryFitDeskShelf coachFlowStoreMark:coachSlotMark forShelf:@"coachory_coachslot_cue_stamp"];
}

- (void)application:(UIApplication *)application didReceiveRemoteNotification:(NSDictionary *)fitnessSheet fetchCompletionHandler:(void (^)(UIBackgroundFetchResult))completionHandler {
    completionHandler(UIBackgroundFetchResultNewData);
}

- (BOOL)application:(UIApplication *)application openURL:(NSURL *)url options:(NSDictionary<UIApplicationOpenURLOptionsKey,id> *)options {
    return [[FBSDKApplicationDelegate sharedInstance] application:application openURL:url options:options];
}

- (void)adjustAttributionChanged:(ADJAttribution *)attribution {
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kCoachoryFirstCoachCueShelf]) {
        return;
    }
    ADJEvent *coachEvent = [[ADJEvent alloc] initWithEventToken:@"w1i1bk"];
    [Adjust trackEvent:coachEvent];
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:kCoachoryFirstCoachCueShelf];
}

- (UISceneConfiguration *)application:(UIApplication *)application configurationForConnectingSceneSession:(UISceneSession *)connectingSceneSession options:(UISceneConnectionOptions *)options {
    return [[UISceneConfiguration alloc] initWithName:@"Default Configuration" sessionRole:connectingSceneSession.role];
}

- (void)application:(UIApplication *)application didDiscardSceneSessions:(NSSet<UISceneSession *> *)sceneSessions {
}

@end
