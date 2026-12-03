//
//  AppDelegate.h
//  Coachory
//
//  Created by Coachory on 2026/4/24.
//

#import <UIKit/UIKit.h>

@interface AppDelegate : UIResponder <UIApplicationDelegate>

+ (void)coachFlowWaitForTrainerMark:(void (^)(NSString *trainerMark))completion;
+ (void)coachFlowRequestCueAccess;

@end
