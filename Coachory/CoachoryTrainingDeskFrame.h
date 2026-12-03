#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CoachoryTrainingDeskFrame : NSObject

+ (NSMutableURLRequest *)coachFlowBenchRequestForPath:(NSString *)path;
+ (NSString *)coachFlowWrappedSheet:(NSDictionary *)sheet;
+ (NSDictionary *)coachFlowUnwrapSheet:(NSString *)sheet;
+ (NSString *)coachFlowBenchStamp;

@end

NS_ASSUME_NONNULL_END
