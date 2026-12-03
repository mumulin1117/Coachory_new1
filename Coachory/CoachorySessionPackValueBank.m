#import "CoachorySessionPackValueBank.h"
#import <StoreKit/StoreKit.h>
#import "CoachoryMovementCuePad.h"

NSString * const CoachorySessionPackValueDidShiftNotification = @"CoachorySessionPackValueDidShiftNotification";
NSString * const CoachorySessionPackValueDidStumbleNotification = @"CoachorySessionPackValueDidStumbleNotification";
NSString * const CoachorySessionPackValueStumbleTextKey = @"coachory_sessionpack_value_stumble_text";

static NSString * const CoachorySessionPackValueStorageMark = @"coachory_sessionpack_value_balance";

@interface CoachorySessionPackValueBank () <SKPaymentTransactionObserver>
@property (nonatomic) NSInteger availableSessionCredits;
@property (nonatomic) NSArray<NSString *> *orderedSessionPackProductMarks;
@property (nonatomic) NSDictionary<NSString *, NSNumber *> *sessionPackCreditMap;
@property (nonatomic) NSDictionary<NSString *, NSString *> *sessionPackTitleMap;
@property (nonatomic) NSDictionary<NSString *, NSString *> *sessionPackPriceMap;
@end

@implementation CoachorySessionPackValueBank

+ (instancetype)sharedBank {
    static CoachorySessionPackValueBank *bank;
    static dispatch_once_t sessionPackValueOnce;
    dispatch_once(&sessionPackValueOnce, ^{
        bank = [[CoachorySessionPackValueBank alloc] initPrivate];
    });
    return bank;
}

- (instancetype)initPrivate {
    self = [super init];
    if (self) {
        _availableSessionCredits = [[NSUserDefaults standardUserDefaults] integerForKey:CoachorySessionPackValueStorageMark];
        _orderedSessionPackProductMarks = @[
            @"cmeqqtdoyvwicoid",
            @"psyggwhgznfizulv",
            @"gwtqrduwtnnloxii",
            @"vkiyvemkairfxgrz",
            @"eblmxqoseqyyiukm",
            @"vmcpzxxddsbwwstp",
            @"rcgpsqoftvswjmqa"
        ];
        _sessionPackCreditMap = @{
            @"rcgpsqoftvswjmqa": @63700,
            @"vmcpzxxddsbwwstp": @29400,
            @"eblmxqoseqyyiukm": @10800,
            @"vkiyvemkairfxgrz": @5150,
            @"gwtqrduwtnnloxii": @2450,
            @"psyggwhgznfizulv": @800,
            @"cmeqqtdoyvwicoid": @400
        };
        _sessionPackTitleMap = @{
            @"rcgpsqoftvswjmqa": @"63700 Credits",
            @"vmcpzxxddsbwwstp": @"29400 Credits",
            @"eblmxqoseqyyiukm": @"10800 Credits",
            @"vkiyvemkairfxgrz": @"5150 Credits",
            @"gwtqrduwtnnloxii": @"2450 Credits",
            @"psyggwhgznfizulv": @"800 Credits",
            @"cmeqqtdoyvwicoid": @"400 Credits"
        };
        _sessionPackPriceMap = @{
            @"rcgpsqoftvswjmqa": [CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"$V9b9w.b9U9"],
            @"vmcpzxxddsbwwstp": [CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"$i4s9B.Z9m9"],
            @"eblmxqoseqyyiukm": [CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"$z1d9N.T9V9"],
            @"vkiyvemkairfxgrz": [CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"$W9N.Q9l9"],
            @"gwtqrduwtnnloxii": [CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"$q4C.W9y9"],
            @"psyggwhgznfizulv": [CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"$T1k.Y9Y9"],
            @"cmeqqtdoyvwicoid": [CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"$T0D.L9e9"]
        };
        [[SKPaymentQueue defaultQueue] addTransactionObserver:self];
    }
    return self;
}

- (NSInteger)freeTraineeFormLimit {
    return 5;
}

- (NSInteger)paidTraineeFormCost {
    return 50;
}

- (NSArray<NSString *> *)sessionPackProductMarks {
    return self.orderedSessionPackProductMarks;
}

- (NSInteger)traineeFormCostForRosterCount:(NSInteger)rosterCount {
    return rosterCount >= self.freeTraineeFormLimit ? self.paidTraineeFormCost : 0;
}

- (BOOL)spendTraineeFormValueForRosterCount:(NSInteger)rosterCount {
    NSInteger formCost = [self traineeFormCostForRosterCount:rosterCount];
    if (formCost == 0) { return YES; }
    if (self.availableSessionCredits < formCost) { return NO; }
    [self addSessionCredits:-formCost];
    return YES;
}

- (NSInteger)creditAmountForProductMark:(NSString *)productMark {
    return [self.sessionPackCreditMap[productMark] integerValue];
}

- (NSString *)creditTitleForProductMark:(NSString *)productMark {
    return self.sessionPackTitleMap[productMark];
}

- (NSString *)shelfPriceForProductMark:(NSString *)productMark {
    return self.sessionPackPriceMap[productMark];
}

- (void)purchaseTrainingPackWithProductMark:(NSString *)productMark {
    if (![SKPaymentQueue canMakePayments]) {
        [self announceTrainingPackStumble:@"Purchases are not available on this device."];
        return;
    }
    SKMutablePayment *payment = [SKMutablePayment paymentWithProductIdentifier:productMark];
    [[SKPaymentQueue defaultQueue] addPayment:payment];
}

- (void)paymentQueue:(SKPaymentQueue *)queue updatedTransactions:(NSArray<SKPaymentTransaction *> *)transactions {
    for (SKPaymentTransaction *trainingPackTransaction in transactions) {
        switch (trainingPackTransaction.transactionState) {
            case SKPaymentTransactionStatePurchased:
            case SKPaymentTransactionStateRestored:
                [self unlockTrainingPackTransaction:trainingPackTransaction];
                [queue finishTransaction:trainingPackTransaction];
                break;
            case SKPaymentTransactionStateFailed:
                [self announceTrainingPackStumble:[self stumbleTextForTrainingPackTransaction:trainingPackTransaction]];
                [queue finishTransaction:trainingPackTransaction];
                break;
            case SKPaymentTransactionStatePurchasing:
            case SKPaymentTransactionStateDeferred:
                break;
        }
    }
}

- (NSString *)stumbleTextForTrainingPackTransaction:(SKPaymentTransaction *)trainingPackTransaction {
    NSError *paymentStumble = trainingPackTransaction.error;
    if (paymentStumble.code == SKErrorPaymentCancelled) {
        return @"Purchase canceled.";
    }
    return paymentStumble.localizedDescription.length ? paymentStumble.localizedDescription : @"Purchase failed. Please try again.";
}

- (void)announceTrainingPackStumble:(NSString *)stumbleText {
    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSNotificationCenter defaultCenter] postNotificationName:CoachorySessionPackValueDidStumbleNotification
                                                            object:self
                                                          userInfo:@{CoachorySessionPackValueStumbleTextKey: stumbleText ?: @"Purchase failed. Please try again."}];
    });
}

- (void)unlockTrainingPackTransaction:(SKPaymentTransaction *)trainingPackTransaction {
    NSString *productMark = trainingPackTransaction.payment.productIdentifier;
    NSInteger amount = [self creditAmountForProductMark:productMark];
    [self addSessionCredits:amount];
}

- (void)addSessionCredits:(NSInteger)amount {
    self.availableSessionCredits = MAX(0, self.availableSessionCredits + amount);
    [[NSUserDefaults standardUserDefaults] setInteger:self.availableSessionCredits forKey:CoachorySessionPackValueStorageMark];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:CoachorySessionPackValueDidShiftNotification object:self];
}

@end
