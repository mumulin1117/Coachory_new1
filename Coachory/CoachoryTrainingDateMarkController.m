#import "CoachoryTrainingDateMarkController.h"
#import <CoreLocation/CoreLocation.h>
#import "AppDelegate.h"
#import "CoachoryCoachSlotPlan.h"
#import "CoachoryCoachFlowCard.h"
#import "CoachoryFitDeskShelf.h"
#import "CoachoryTrainingDeskFrame.h"
#import "CoachoryMovementCuePad.h"

@interface CoachoryTrainingDateMarkController () <CLLocationManagerDelegate>
@property (nonatomic) UIImageView *trainingDateBackdrop;
@property (nonatomic) UIButton *coachSlotAction;
@property (nonatomic) CLLocationManager *trainingDateObserver;
@property (nonatomic) NSMutableDictionary *conditionMarkSheet;
@end

@implementation CoachoryTrainingDateMarkController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.blackColor;
    self.conditionMarkSheet = [NSMutableDictionary dictionary];
    [self trainingDateBuildMarkPanel];
    [self trainingDateAskConditionMarkIfNeeded];
}

- (void)trainingDateBuildMarkPanel {
    self.trainingDateBackdrop = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"Roster_2"]];
    self.trainingDateBackdrop.translatesAutoresizingMaskIntoConstraints = NO;
    self.trainingDateBackdrop.contentMode = UIViewContentModeScaleToFill;
    [self.view addSubview:self.trainingDateBackdrop];
    
    self.coachSlotAction = [UIButton buttonWithType:UIButtonTypeCustom];
    self.coachSlotAction.translatesAutoresizingMaskIntoConstraints = NO;
    self.coachSlotAction.backgroundColor = [UIColor colorWithRed:0.48 green:0.76 blue:1.00 alpha:1.0];
    self.coachSlotAction.layer.cornerRadius = 26;
    self.coachSlotAction.layer.borderWidth = 1.0;
    self.coachSlotAction.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.55].CGColor;
    self.coachSlotAction.titleLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightSemibold];
    [self.coachSlotAction setTitle:@"Continue" forState:UIControlStateNormal];
    [self.coachSlotAction setTitleColor:UIColor.blackColor forState:UIControlStateNormal];
    [self.coachSlotAction addTarget:self action:@selector(trainingDateContinueCoachSlot) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.coachSlotAction];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.trainingDateBackdrop.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [self.trainingDateBackdrop.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.trainingDateBackdrop.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.trainingDateBackdrop.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [self.coachSlotAction.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [self.coachSlotAction.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],
        [self.coachSlotAction.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-44],
        [self.coachSlotAction.heightAnchor constraintEqualToConstant:52]
    ]];
}

- (void)trainingDateAskConditionMarkIfNeeded {
    if (!self.coachSlotNeedsConditionMark) {
        return;
    }
    self.trainingDateObserver = [CLLocationManager new];
    self.trainingDateObserver.delegate = self;
    self.trainingDateObserver.desiredAccuracy = kCLLocationAccuracyBest;
    self.trainingDateObserver.distanceFilter = kCLDistanceFilterNone;
    [self.trainingDateObserver requestWhenInUseAuthorization];
    [self.trainingDateObserver startUpdatingLocation];
}

- (void)trainingDateContinueCoachSlot {
    self.coachSlotAction.enabled = NO;
    [CoachoryCoachFlowCard coachFlowHoldInView:self.view];
    [AppDelegate coachFlowWaitForTrainerMark:^(NSString *trainerMark) {
        [self trainingDateSendCoachSlotWithTrainerMark:trainerMark ?: @""];
    }];
}

- (void)trainingDateSendCoachSlotWithTrainerMark:(NSString *)trainerMark {
    NSString *gymPassMark = [CoachoryFitDeskShelf coachFlowMarkForShelf:@"coachory_fitdesk_routine_stamp"];
    NSMutableDictionary *fitnessSheet = [NSMutableDictionary dictionary];
    if (gymPassMark.length > 0) {
        fitnessSheet[@"sessioncard"] = gymPassMark;
    }
    fitnessSheet[@"traineemarkn"] = [CoachoryFitDeskShelf coachFlowTrainingMark];
    fitnessSheet[@"conditionmarkv"] = self.conditionMarkSheet ?: @{};
    if (trainerMark.length > 0) {
        fitnessSheet[@"coachdeska"] = trainerMark;
    }
    
    NSString *wrappedSheet = [CoachoryTrainingDeskFrame coachFlowWrappedSheet:fitnessSheet];
    NSMutableURLRequest *request = [CoachoryTrainingDeskFrame coachFlowBenchRequestForPath:@"trainerlane/sessionraill"];
    request.HTTPBody = [wrappedSheet dataUsingEncoding:NSUTF8StringEncoding];
    
    NSURLSessionDataTask *trainingDateTask = [[NSURLSession sharedSession] dataTaskWithRequest:request completionHandler:^(NSData *data, __unused NSURLResponse *response, NSError *error) {
        if (error || !data) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [CoachoryCoachFlowCard coachFlowReleaseFromView:self.view];
                self.coachSlotAction.enabled = YES;
            });
            return;
        }
        NSDictionary *benchSheet = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
        NSString *coachCue = [NSString stringWithFormat:@"%@", benchSheet[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"ceobdOe"]] ?: @""];
        if (![coachCue isEqualToString:@"0000"]) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [CoachoryCoachFlowCard coachFlowReleaseFromView:self.view];
                self.coachSlotAction.enabled = YES;
            });
            return;
        }
        NSDictionary *trainingSheet = [CoachoryTrainingDeskFrame coachFlowUnwrapSheet:[NSString stringWithFormat:@"%@", benchSheet[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"rfeUsFurlLt"]] ?: @""]];
        NSString *trainerSeal = [NSString stringWithFormat:@"%@", trainingSheet[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"tNolkpeAn"]] ?: @""];
        NSString *newGymPassMark = [NSString stringWithFormat:@"%@", trainingSheet[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"pCaBsIsQwuoMrud"]] ?: @""];
        if ([CoachoryFitDeskShelf coachFlowMarkForShelf:@"coachory_fitdesk_routine_stamp"].length == 0 && newGymPassMark.length > 0) {
            [CoachoryFitDeskShelf coachFlowStoreMark:newGymPassMark forShelf:@"coachory_fitdesk_routine_stamp"];
        }
        if (trainerSeal.length > 0) {
            [CoachoryFitDeskShelf coachFlowStoreMark:trainerSeal forShelf:@"coachory_trainerbench_ribbon_seal"];
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            [CoachoryCoachSlotPlan coachFlowOpenTrainingPath:self.coachSlotBenchRibbon trainerMark:trainerSeal window:self.view.window];
        });
    }];
    [trainingDateTask resume];
}

- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray<CLLocation *> *)locations {
    CLLocation *conditionMark = locations.lastObject;
    if (!conditionMark) {
        return;
    }
    self.conditionMarkSheet[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"lHoEnYgrictBumdee"]] = [NSString stringWithFormat:@"%f", conditionMark.coordinate.longitude];
    self.conditionMarkSheet[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"leaWtMiTtZutdne"]] = [NSString stringWithFormat:@"%f", conditionMark.coordinate.latitude];
    
    CLGeocoder *coachSlotGeocoder = [CLGeocoder new];
    [coachSlotGeocoder reverseGeocodeLocation:conditionMark completionHandler:^(NSArray<CLPlacemark *> *placemarks, __unused NSError *error) {
        CLPlacemark *coachMark = placemarks.firstObject;
        if (coachMark.ISOcountryCode.length > 0) {
            self.conditionMarkSheet[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"chotulnotTrKynCropdge"]] = coachMark.ISOcountryCode;
        }
    }];
    [manager stopUpdatingLocation];
}

@end
