#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Provides common finance app feature and interface patterns for future designs or prototypes.
@interface CoachoryCapitalFlowPatternShelf : NSObject

/// Returns common primary screen structures for finance apps.
+ (NSArray<NSDictionary<NSString *, NSString *> *> *)coachoryCapitalFlowSceneCatalog;

/// Returns common core actions for finance apps.
+ (NSArray<NSDictionary<NSString *, NSString *> *> *)coachoryCapitalFlowActionCatalog;

/// Returns common chart and information presentation patterns for finance apps.
+ (NSArray<NSDictionary<NSString *, NSString *> *> *)coachoryCapitalFlowVisualCatalog;

@end

NS_ASSUME_NONNULL_END
