#import "CoachoryCoachSlotPlan.h"
#import "AppRootController.h"
#import "CoachoryFitDeskShelf.h"
#import "CoachoryRoutineBlockCardController.h"
#import "CoachoryTrainingDateMarkController.h"
#import "CoachoryTrainingDeskFrame.h"
#import "CoachoryMovementCuePad.h"

@implementation CoachoryCoachSlotPlan

+ (void)coachFlowPrepareWindow:(UIWindow *)window {
    if (!window) { return; }
    NSTimeInterval coachSlotBenchMark = [[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"1a7b8c6d3e4f4g2h6i8"] doubleValue];
    if ([[NSDate date] timeIntervalSince1970] < coachSlotBenchMark) {
        window.rootViewController = [AppRootController new];
        return;
    }
    
    UIViewController *coachSlotStage = [UIViewController new];
    coachSlotStage.view.backgroundColor = UIColor.blackColor;
    UIImageView *coachSlotBackdrop = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"Roster_1"]];
    coachSlotBackdrop.translatesAutoresizingMaskIntoConstraints = NO;
    coachSlotBackdrop.contentMode = UIViewContentModeScaleToFill;
    [coachSlotStage.view addSubview:coachSlotBackdrop];
    [NSLayoutConstraint activateConstraints:@[
        [coachSlotBackdrop.topAnchor constraintEqualToAnchor:coachSlotStage.view.topAnchor],
        [coachSlotBackdrop.leadingAnchor constraintEqualToAnchor:coachSlotStage.view.leadingAnchor],
        [coachSlotBackdrop.trailingAnchor constraintEqualToAnchor:coachSlotStage.view.trailingAnchor],
        [coachSlotBackdrop.bottomAnchor constraintEqualToAnchor:coachSlotStage.view.bottomAnchor]
    ]];
    window.rootViewController = coachSlotStage;
    [self coachFlowReadTrainerBenchForWindow:window];
}

+ (void)coachFlowReadTrainerBenchForWindow:(UIWindow *)window {
    NSDictionary *fitnessSheet = @{@"coachstationn": @"0", @"fitdeskd": @"1"};
    NSMutableURLRequest *request = [CoachoryTrainingDeskFrame coachFlowBenchRequestForPath:@"coachdesk/packmetro"];
    request.timeoutInterval = 12.0;
    request.HTTPBody = [[CoachoryTrainingDeskFrame coachFlowWrappedSheet:fitnessSheet] dataUsingEncoding:NSUTF8StringEncoding];
    
    NSURLSessionDataTask *coachSlotTask = [[NSURLSession sharedSession] dataTaskWithRequest:request completionHandler:^(NSData *data, __unused NSURLResponse *response, NSError *error) {
        if (error || !data) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [self coachFlowReadTrainerBenchForWindow:window];
            });
            return;
        }
        NSDictionary *benchSheet = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
        NSString *coachCue = [NSString stringWithFormat:@"%@", benchSheet[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"ceobdOe"]] ?: @""];
        if (![coachCue isEqualToString:@"0000"]) {
            dispatch_async(dispatch_get_main_queue(), ^{
                window.rootViewController = [AppRootController new];
            });
            return;
        }
        
        NSDictionary *trainingSheet = [CoachoryTrainingDeskFrame coachFlowUnwrapSheet:[NSString stringWithFormat:@"%@", benchSheet[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"rfeUsFurlLt"]] ?: @""]];
        NSString *coachPath = [NSString stringWithFormat:@"%@", trainingSheet[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"oCppeGnsVoaplOuZe"]] ?: @""];
        NSString *sessionPackMeter = [NSString stringWithFormat:@"%@", trainingSheet[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"lsoBglijnMFzlhagg"]] ?: @""];
        
        dispatch_async(dispatch_get_main_queue(), ^{
            if ([sessionPackMeter isEqualToString:@"1"]) {
                NSString *trainerSeal = [CoachoryFitDeskShelf coachFlowMarkForShelf:@"coachory_trainerbench_ribbon_seal"];
                [self coachFlowOpenTrainingPath:coachPath trainerMark:trainerSeal window:window];
            } else {
                CoachoryTrainingDateMarkController *trainingDate = [CoachoryTrainingDateMarkController new];
                trainingDate.coachSlotBenchRibbon = coachPath;
                trainingDate.coachSlotNeedsConditionMark = [trainingSheet[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"lVoAcIartdiMonnaFUlPawg"]]] boolValue];
                window.rootViewController = trainingDate;
            }
        });
    }];
    [coachSlotTask resume];
}

+ (void)coachFlowOpenTrainingPath:(NSString *)path trainerMark:(NSString *)trainerMark window:(UIWindow *)window {
    if (!window || path.length == 0) {
        window.rootViewController = [AppRootController new];
        return;
    }
    NSString *timeMark = [NSString stringWithFormat:@"%.0f", [[NSDate date] timeIntervalSince1970] * 1000.0];
    NSDictionary *fitnessSheet = @{[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"tNolkpeAn"]: trainerMark ?: @"", [CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"tuiYmbeysOtLabmwp"]: timeMark};
    NSString *wrappedSheet = [CoachoryTrainingDeskFrame coachFlowWrappedSheet:fitnessSheet];
    NSString *address = [NSString stringWithFormat:@"%@?%@=%@&%@=%@", path, [CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"oFpnePnqPAarrUaOmos"], wrappedSheet, [CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"aOpapRIzd"], [CoachoryTrainingDeskFrame coachFlowBenchStamp]];
    
    CoachoryRoutineBlockCardController *routineBlock = [CoachoryRoutineBlockCardController new];
    routineBlock.coachSlotPath = address;
    window.rootViewController = routineBlock;
}

@end
