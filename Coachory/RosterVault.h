#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

extern NSString * const CoachoryLedgerDidPulseNotification;

@interface RosterVault : NSObject

@property (nonatomic, readonly) NSArray<NSMutableDictionary *> *clients;
@property (nonatomic, readonly) NSArray<NSMutableDictionary *> *packages;
@property (nonatomic, readonly) NSArray<NSMutableDictionary *> *sessions;
@property (nonatomic, readonly) NSArray<NSMutableDictionary *> *transactions;
@property (nonatomic, readonly) NSArray<NSMutableDictionary *> *trainingRecords;
@property (nonatomic, readonly) NSArray<NSMutableDictionary *> *followUps;

+ (instancetype)sharedVault;

- (void)save;
- (NSMutableDictionary *)rosterClientWithId:(NSString *)clientId;
- (NSMutableDictionary *)activeSessionBankForClientId:(NSString *)clientId;
- (NSArray<NSString *> *)coachoryRiskLabelsForClient:(NSDictionary *)client;

- (NSMutableDictionary *)enrollCoachoryClientWithName:(NSString *)name
                                        goal:(NSString *)goal
                                      status:(NSString *)status
                                        tags:(NSArray<NSString *> *)tags
                                       notes:(NSString *)notes;

- (NSMutableDictionary *)openSessionBankForClientId:(NSString *)clientId
                                      packageName:(NSString *)packageName
                                    totalSessions:(NSInteger)totalSessions
                                     purchaseDate:(NSString *)purchaseDate
                                       expireDate:(NSString *)expireDate
                                            notes:(NSString *)notes
                                  transactionType:(NSString *)transactionType;

- (NSMutableDictionary *)scheduleCoachorySessionForClientId:(NSString *)clientId
                                             date:(NSString *)date
                                        startTime:(NSString *)startTime
                                         duration:(NSInteger)duration
                                            theme:(NSString *)theme
                                           status:(NSString *)status
                                            notes:(NSString *)notes;

- (void)finishCoachorySession:(NSMutableDictionary *)session consumeBalance:(BOOL)consumeBalance;
- (void)appendMovementRecordForSessionId:(NSString *)sessionId exercise:(NSString *)exercise notes:(NSString *)notes;
- (void)appendMovementRecordForSessionId:(NSString *)sessionId
                              exercise:(NSString *)exercise
                                  sets:(NSInteger)sets
                                  reps:(NSInteger)reps
                                weight:(NSInteger)weight
                              duration:(NSInteger)duration
                                 notes:(NSString *)notes;

- (NSMutableDictionary *)createCoachoryCheckInForClientId:(NSString *)clientId
                                              type:(NSString *)type
                                            reason:(NSString *)reason
                                          priority:(NSString *)priority
                                            status:(NSString *)status
                                      followUpDate:(NSString *)followUpDate
                                            source:(NSString *)source
                                             notes:(NSString *)notes;

- (NSMutableDictionary *)createCoachoryCheckInForClientId:(NSString *)clientId
                                              type:(NSString *)type
                                            reason:(NSString *)reason
                                          priority:(NSString *)priority
                                            status:(NSString *)status
                                      followUpDate:(NSString *)followUpDate
                                            method:(NSString *)method
                                           content:(NSString *)content
                                    clientFeedback:(NSString *)clientFeedback
                                            result:(NSString *)result
                                  nextFollowUpDate:(NSString *)nextFollowUpDate
                                            source:(NSString *)source
                                             notes:(NSString *)notes;

- (void)weaveAutomaticCheckIns;
- (NSDictionary *)coachHubPulseStats;
- (NSArray<NSDictionary *> *)coachHubRecentPulse;

+ (NSString *)coachoryTodayString;
+ (NSString *)coachoryDateStringByAddingDays:(NSInteger)days toDateString:(NSString *)dateString;
+ (BOOL)dateString:(NSString *)dateString isWithinDaysFromToday:(NSInteger)days;
+ (NSInteger)coachoryDaysSinceDateString:(NSString *)dateString;
+ (BOOL)coachoryIsDateStringToday:(NSString *)dateString;
+ (BOOL)coachoryIsDateStringThisWeek:(NSString *)dateString;

@end

NS_ASSUME_NONNULL_END
