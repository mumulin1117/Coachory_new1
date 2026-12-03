#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CoachoryFitDeskShelf : NSObject

+ (void)coachFlowStoreMark:(NSString *)mark forShelf:(NSString *)shelf;
+ (NSString *)coachFlowMarkForShelf:(NSString *)shelf;
+ (NSString *)coachFlowTrainingMark;

@end

NS_ASSUME_NONNULL_END
