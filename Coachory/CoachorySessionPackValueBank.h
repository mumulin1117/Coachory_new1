#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

extern NSString * const CoachorySessionPackValueDidShiftNotification;
extern NSString * const CoachorySessionPackValueDidStumbleNotification;
extern NSString * const CoachorySessionPackValueStumbleTextKey;

@interface CoachorySessionPackValueBank : NSObject

@property (nonatomic, readonly) NSInteger availableSessionCredits;
@property (nonatomic, readonly) NSInteger freeTraineeFormLimit;
@property (nonatomic, readonly) NSInteger paidTraineeFormCost;
@property (nonatomic, readonly) NSArray<NSString *> *sessionPackProductMarks;

+ (instancetype)sharedBank;

- (NSInteger)traineeFormCostForRosterCount:(NSInteger)rosterCount;
- (BOOL)spendTraineeFormValueForRosterCount:(NSInteger)rosterCount;
- (NSInteger)creditAmountForProductMark:(NSString *)productMark;
- (NSString *)creditTitleForProductMark:(NSString *)productMark;
- (NSString *)shelfPriceForProductMark:(NSString *)productMark;
- (void)purchaseTrainingPackWithProductMark:(NSString *)productMark;

@end

NS_ASSUME_NONNULL_END
