#import "RosterVault.h"
#import "CoachoryMovementCuePad.h"

NSString * const CoachoryLedgerDidPulseNotification = @"CoachoryLedgerDidPulseNotification";

@interface RosterVault ()
@property (nonatomic) NSMutableArray<NSMutableDictionary *> *coachoryClientRoster;
@property (nonatomic) NSMutableArray<NSMutableDictionary *> *coachorySessionBanks;
@property (nonatomic) NSMutableArray<NSMutableDictionary *> *coachoryTrainingCalendar;
@property (nonatomic) NSMutableArray<NSMutableDictionary *> *coachorySessionLedger;
@property (nonatomic) NSMutableArray<NSMutableDictionary *> *coachoryMovementRecords;
@property (nonatomic) NSMutableArray<NSMutableDictionary *> *coachoryCheckInLedger;
@property (nonatomic) NSMutableArray<NSMutableDictionary *> *coachoryActivityPulse;
@property (nonatomic) BOOL quietLedgerBroadcasts;
@end

@implementation RosterVault

+ (instancetype)sharedVault {
    static RosterVault *vault;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        vault = [[RosterVault alloc] initPrivate];
    });
    return vault;
}

- (instancetype)initPrivate {
    self = [super init];
    if (self) {
        self.quietLedgerBroadcasts = YES;
        [self load];
        [self sweepPrototypeRosterIfNeeded];
        [self alignClientsWithCoachorySchema];
        [self alignSessionsWithCoachorySchema];
        NSUInteger followUpCountBeforeRules = self.coachoryCheckInLedger.count;
        [self weaveAutomaticCheckIns];
        self.quietLedgerBroadcasts = NO;
        if (self.coachoryCheckInLedger.count != followUpCountBeforeRules) {
            [self save];
        }
    }
    return self;
}

- (NSArray<NSMutableDictionary *> *)clients { return self.coachoryClientRoster; }
- (NSArray<NSMutableDictionary *> *)packages { return self.coachorySessionBanks; }
- (NSArray<NSMutableDictionary *> *)sessions { return self.coachoryTrainingCalendar; }
- (NSArray<NSMutableDictionary *> *)transactions { return self.coachorySessionLedger; }
- (NSArray<NSMutableDictionary *> *)trainingRecords { return self.coachoryMovementRecords; }
- (NSArray<NSMutableDictionary *> *)followUps { return self.coachoryCheckInLedger; }

- (NSString *)coachoryLedgerStorePath {
    NSURL *documents = [[[NSFileManager defaultManager] URLsForDirectory:NSDocumentDirectory inDomains:NSUserDomainMask] firstObject];
    return [[documents URLByAppendingPathComponent:@"coachory-training-ledger.json"] path];
}

- (NSString *)legacyRosterStorePath {
    NSURL *documents = [[[NSFileManager defaultManager] URLsForDirectory:NSDocumentDirectory inDomains:NSUserDomainMask] firstObject];
    return [[documents URLByAppendingPathComponent:@"roster-vault.json"] path];
}

- (void)load {
    NSData *data = [NSData dataWithContentsOfFile:[self coachoryLedgerStorePath]];
    if (!data) {
        data = [NSData dataWithContentsOfFile:[self legacyRosterStorePath]];
    }
    NSDictionary *root = data ? [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableContainers error:nil] : nil;
    self.coachoryClientRoster = [root[@"coachoryClientRoster"] mutableCopy] ?: [root[@"clients"] mutableCopy] ?: [NSMutableArray array];
    self.coachorySessionBanks = [root[@"coachorySessionBanks"] mutableCopy] ?: [root[@"packages"] mutableCopy] ?: [NSMutableArray array];
    self.coachoryTrainingCalendar = [root[@"coachoryTrainingCalendar"] mutableCopy] ?: [root[@"sessions"] mutableCopy] ?: [NSMutableArray array];
    self.coachorySessionLedger = [root[@"coachorySessionLedger"] mutableCopy] ?: [root[@"transactions"] mutableCopy] ?: [NSMutableArray array];
    self.coachoryMovementRecords = [root[@"coachoryMovementRecords"] mutableCopy] ?: [root[@"trainingRecords"] mutableCopy] ?: [NSMutableArray array];
    self.coachoryCheckInLedger = [root[@"coachoryCheckInLedger"] mutableCopy] ?: [root[@"followUps"] mutableCopy] ?: [NSMutableArray array];
    self.coachoryActivityPulse = [root[@"coachoryActivityPulse"] mutableCopy] ?: [root[@"activities"] mutableCopy] ?: [NSMutableArray array];
}

- (void)save {
    NSDictionary *root = @{
        @"coachoryClientRoster": self.coachoryClientRoster,
        @"coachorySessionBanks": self.coachorySessionBanks,
        @"coachoryTrainingCalendar": self.coachoryTrainingCalendar,
        @"coachorySessionLedger": self.coachorySessionLedger,
        @"coachoryMovementRecords": self.coachoryMovementRecords,
        @"coachoryCheckInLedger": self.coachoryCheckInLedger,
        @"coachoryActivityPulse": self.coachoryActivityPulse
    };
    NSData *data = [NSJSONSerialization dataWithJSONObject:root options:NSJSONWritingPrettyPrinted error:nil];
    [data writeToFile:[self coachoryLedgerStorePath] atomically:YES];
    if (!self.quietLedgerBroadcasts) {
        [[NSNotificationCenter defaultCenter] postNotificationName:CoachoryLedgerDidPulseNotification object:self];
    }
}

- (NSString *)coachoryFreshId {
    return [[NSUUID UUID] UUIDString];
}

- (NSString *)coachoryTimestamp {
    NSDateFormatter *formatter = [NSDateFormatter new];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    formatter.dateFormat = @"yyyy-MM-dd'T'HH:mm:ss";
    return [formatter stringFromDate:[NSDate date]];
}

- (void)sweepPrototypeRosterIfNeeded {
    NSMutableSet *seedClientIds = [NSMutableSet set];
    for (NSDictionary *client in self.coachoryClientRoster) {
        BOOL isMiaSeed = [client[@"name"] isEqualToString:@"Mia Chen"] && [client[@"notes"] isEqualToString:@"Prefers evening sessions and short strength blocks."];
        BOOL isLeoSeed = [client[@"name"] isEqualToString:@"Leo Wang"] && [client[@"notes"] isEqualToString:@"Likes clear strength targets."];
        if (isMiaSeed || isLeoSeed) {
            [seedClientIds addObject:client[@"id"]];
        }
    }
    if (seedClientIds.count == 0) { return; }
    
    NSPredicate *keepUnrelatedClient = [NSPredicate predicateWithBlock:^BOOL(NSDictionary *object, __unused NSDictionary *bindings) {
        return ![seedClientIds containsObject:object[@"id"]];
    }];
    NSPredicate *keepUnrelatedClientData = [NSPredicate predicateWithBlock:^BOOL(NSDictionary *object, __unused NSDictionary *bindings) {
        return ![seedClientIds containsObject:object[@"clientId"]];
    }];
    
    self.coachoryClientRoster = [[self.coachoryClientRoster filteredArrayUsingPredicate:keepUnrelatedClient] mutableCopy];
    self.coachorySessionBanks = [[self.coachorySessionBanks filteredArrayUsingPredicate:keepUnrelatedClientData] mutableCopy];
    self.coachoryTrainingCalendar = [[self.coachoryTrainingCalendar filteredArrayUsingPredicate:keepUnrelatedClientData] mutableCopy];
    self.coachorySessionLedger = [[self.coachorySessionLedger filteredArrayUsingPredicate:keepUnrelatedClientData] mutableCopy];
    self.coachoryMovementRecords = [[self.coachoryMovementRecords filteredArrayUsingPredicate:keepUnrelatedClientData] mutableCopy];
    self.coachoryCheckInLedger = [[self.coachoryCheckInLedger filteredArrayUsingPredicate:keepUnrelatedClientData] mutableCopy];
    self.coachoryActivityPulse = [[self.coachoryActivityPulse filteredArrayUsingPredicate:keepUnrelatedClientData] mutableCopy];
    [self save];
}

- (void)alignClientsWithCoachorySchema {
    BOOL changed = NO;
    NSSet *allowedTags = [NSSet setWithArray:@[@"High Intent", @"High Value", @"Needs Encouragement", @"Renewal Potential"]];
    NSArray<NSString *> *deprecatedClientKeys = @[@"phone", @"wechat", @"injuryNote", @"dietNote"];
    for (NSMutableDictionary *client in self.coachoryClientRoster) {
        for (NSString *key in deprecatedClientKeys) {
            if (client[key]) {
                [client removeObjectForKey:key];
                changed = YES;
            }
        }
        NSArray *tags = [client[@"tags"] isKindOfClass:NSArray.class] ? client[@"tags"] : @[];
        NSMutableArray *cleanTags = [NSMutableArray array];
        for (NSString *tag in tags) {
            if ([allowedTags containsObject:tag]) {
                [cleanTags addObject:tag];
            }
        }
        if (![cleanTags isEqualToArray:tags]) {
            client[@"tags"] = cleanTags;
            changed = YES;
        }
    }
    if (changed) { [self save]; }
}

- (void)alignSessionsWithCoachorySchema {
    BOOL changed = NO;
    for (NSMutableDictionary *session in self.coachoryTrainingCalendar) {
        if (session[@"shouldDeduct"]) {
            [session removeObjectForKey:@"shouldDeduct"];
            changed = YES;
        }
        if (session[@"deducted"]) {
            session[@"balanceConsumed"] = session[@"deducted"];
            [session removeObjectForKey:@"deducted"];
            changed = YES;
        }
    }
    if (changed) { [self save]; }
}

- (NSMutableDictionary *)enrollCoachoryClientWithName:(NSString *)name goal:(NSString *)goal status:(NSString *)status tags:(NSArray<NSString *> *)tags notes:(NSString *)notes {
    NSString *now = [self coachoryTimestamp];
    NSMutableDictionary *client = [@{
        @"id": [self coachoryFreshId],
        @"name": name.length ? name : @"Untitled Client",
        @"gender": @"",
        @"age": @0,
        @"source": @"Other",
        @"goal": goal ?: @"",
        @"trainingFrequency": @"Flexible",
        @"limitations": @"",
        @"status": status.length ? status : @"new",
        @"tags": tags ?: @[],
        @"notes": notes ?: @"",
        @"avatarFile": @"",
        @"createdAt": now,
        @"updatedAt": now,
        @"lastSessionDate": @"",
        @"lastFollowUpDate": @""
    } mutableCopy];
    [self.coachoryClientRoster addObject:client];
    [self recordCoachoryPulseWithType:@"clientCreated"
                        clientId:client[@"id"]
                           title:[NSString stringWithFormat:@"%@ joined", client[@"name"] ?: @"Client"]
                          detail:@"New client profile"
                          status:@"new"];
    return client;
}

- (NSMutableDictionary *)openSessionBankForClientId:(NSString *)clientId packageName:(NSString *)packageName totalSessions:(NSInteger)totalSessions purchaseDate:(NSString *)purchaseDate expireDate:(NSString *)expireDate notes:(NSString *)notes transactionType:(NSString *)transactionType {
    NSString *now = [self coachoryTimestamp];
    NSMutableDictionary *package = [@{
        @"id": [self coachoryFreshId],
        @"clientId": clientId,
        @"packageName": packageName.length ? packageName : @"Training Sessions",
        @"totalSessions": @(MAX(totalSessions, 0)),
        @"usedSessions": @0,
        @"remainingSessions": @(MAX(totalSessions, 0)),
        @"purchaseDate": purchaseDate.length ? purchaseDate : [RosterVault coachoryTodayString],
        @"expireDate": expireDate ?: @"",
        @"status": @"active",
        @"notes": notes ?: @"",
        @"createdAt": now,
        @"updatedAt": now
    } mutableCopy];
    [self.coachorySessionBanks addObject:package];
    [self recordSessionBankEntryForClientId:clientId packageId:package[@"id"] sessionId:@"" type:transactionType.length ? transactionType : @"newPackage" changeAmount:totalSessions balanceAfter:totalSessions notes:notes ?: @""];
    [self refreshPackageStatus:package];
    return package;
}

- (NSMutableDictionary *)scheduleCoachorySessionForClientId:(NSString *)clientId date:(NSString *)date startTime:(NSString *)startTime duration:(NSInteger)duration theme:(NSString *)theme status:(NSString *)status notes:(NSString *)notes {
    NSString *now = [self coachoryTimestamp];
    NSMutableDictionary *session = [@{
        @"id": [self coachoryFreshId],
        @"clientId": clientId,
        @"date": date.length ? date : [RosterVault coachoryTodayString],
        @"startTime": startTime.length ? startTime : @"09:00",
        @"duration": @(duration > 0 ? duration : 60),
        @"theme": theme.length ? theme : @"Full Body",
        @"status": status.length ? status : @"scheduled",
        @"balanceConsumed": @NO,
        @"packageId": @"",
        @"notes": notes ?: @"",
        @"feedback": @"",
        @"nextSuggestion": @"",
        @"createdAt": now,
        @"updatedAt": now
    } mutableCopy];
    [self.coachoryTrainingCalendar addObject:session];
    if ([session[@"status"] isEqualToString:@"completed"] || [session[@"status"] isEqualToString:@"cancelled"]) {
        NSMutableDictionary *client = [self rosterClientWithId:clientId];
        if ([session[@"status"] isEqualToString:@"completed"] && client) {
            client[@"lastSessionDate"] = session[@"date"] ?: [RosterVault coachoryTodayString];
            client[@"updatedAt"] = now;
        }
        NSString *action = [session[@"status"] isEqualToString:@"completed"] ? @"completed" : @"cancelled";
        [self recordCoachoryPulseWithType:@"sessionStatus"
                            clientId:clientId
                               title:[NSString stringWithFormat:@"%@ %@ %@", client[@"name"] ?: @"Client", action, session[@"theme"] ?: @"session"]
                              detail:session[@"date"] ?: [RosterVault coachoryTodayString]
                              status:session[@"status"]];
    }
    if ([session[@"status"] isEqualToString:@"completed"]) {
        [self weaveAutomaticCheckIns];
    }
    return session;
}

- (void)finishCoachorySession:(NSMutableDictionary *)session consumeBalance:(BOOL)consumeBalance {
    if (!session) { return; }
    NSString *oldStatus = session[@"status"] ?: @"";
    session[@"status"] = @"completed";
    session[@"updatedAt"] = [self coachoryTimestamp];
    
    NSMutableDictionary *client = [self rosterClientWithId:session[@"clientId"]];
    if (client) {
        client[@"lastSessionDate"] = session[@"date"] ?: [RosterVault coachoryTodayString];
        client[@"updatedAt"] = [self coachoryTimestamp];
    }
    
    if (consumeBalance && ![session[@"balanceConsumed"] boolValue]) {
        NSMutableDictionary *package = [self activeSessionBankForClientId:session[@"clientId"]];
        NSInteger remaining = [package[@"remainingSessions"] integerValue];
        if (package && remaining > 0) {
            NSInteger used = [package[@"usedSessions"] integerValue] + 1;
            remaining -= 1;
            package[@"usedSessions"] = @(used);
            package[@"remainingSessions"] = @(remaining);
            package[@"updatedAt"] = [self coachoryTimestamp];
            session[@"balanceConsumed"] = @YES;
            session[@"packageId"] = package[@"id"];
            [self recordSessionBankEntryForClientId:session[@"clientId"] packageId:package[@"id"] sessionId:session[@"id"] type:@"sessionConsumed" changeAmount:-1 balanceAfter:remaining notes:@"Completed session"];
            [self refreshPackageStatus:package];
        }
    }
    
    if (![oldStatus isEqualToString:@"completed"]) {
        NSDictionary *client = [self rosterClientWithId:session[@"clientId"]];
        [self recordCoachoryPulseWithType:@"sessionStatus"
                            clientId:session[@"clientId"]
                               title:[NSString stringWithFormat:@"%@ completed %@", client[@"name"] ?: @"Client", session[@"theme"] ?: @"session"]
                              detail:session[@"date"] ?: [RosterVault coachoryTodayString]
                              status:@"completed"];
    }
    [self weaveAutomaticCheckIns];
    [self save];
}

- (void)appendMovementRecordForSessionId:(NSString *)sessionId exercise:(NSString *)exercise notes:(NSString *)notes {
    [self appendMovementRecordForSessionId:sessionId exercise:exercise sets:0 reps:0 weight:0 duration:0 notes:notes];
}

- (void)appendMovementRecordForSessionId:(NSString *)sessionId exercise:(NSString *)exercise sets:(NSInteger)sets reps:(NSInteger)reps weight:(NSInteger)weight duration:(NSInteger)duration notes:(NSString *)notes {
    NSString *now = [self coachoryTimestamp];
    NSMutableDictionary *record = [@{
        @"id": [self coachoryFreshId],
        @"sessionId": sessionId,
        @"exerciseName": exercise.length ? exercise : @"Exercise",
        @"sets": @(MAX(sets, 0)),
        @"reps": @(MAX(reps, 0)),
        @"weight": @(MAX(weight, 0)),
        @"duration": @(MAX(duration, 0)),
        @"intensity": @"moderate",
        @"notes": notes ?: @"",
        @"createdAt": now,
        @"updatedAt": now
    } mutableCopy];
    [self.coachoryMovementRecords addObject:record];
    [self save];
}

- (NSMutableDictionary *)createCoachoryCheckInForClientId:(NSString *)clientId type:(NSString *)type reason:(NSString *)reason priority:(NSString *)priority status:(NSString *)status followUpDate:(NSString *)followUpDate source:(NSString *)source notes:(NSString *)notes {
    return [self createCoachoryCheckInForClientId:clientId type:type reason:reason priority:priority status:status followUpDate:followUpDate method:@"phone" content:notes clientFeedback:@"" result:@"" nextFollowUpDate:@"" source:source notes:notes];
}

- (NSMutableDictionary *)createCoachoryCheckInForClientId:(NSString *)clientId type:(NSString *)type reason:(NSString *)reason priority:(NSString *)priority status:(NSString *)status followUpDate:(NSString *)followUpDate method:(NSString *)method content:(NSString *)content clientFeedback:(NSString *)clientFeedback result:(NSString *)result nextFollowUpDate:(NSString *)nextFollowUpDate source:(NSString *)source notes:(NSString *)notes {
    NSString *now = [self coachoryTimestamp];
    NSMutableDictionary *followUp = [@{
        @"id": [self coachoryFreshId],
        @"clientId": clientId,
        @"type": type.length ? type : @"regularCheckIn",
        @"reason": reason ?: @"",
        @"source": source.length ? source : @"manual",
        @"priority": priority.length ? priority : @"medium",
        @"status": status.length ? status : @"pending",
        @"method": method.length ? method : @"phone",
        @"content": content ?: @"",
        @"clientFeedback": clientFeedback ?: @"",
        [CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"rfeUsFurlLt"]: result ?: @"",
        @"followUpDate": followUpDate.length ? followUpDate : [RosterVault coachoryTodayString],
        @"nextFollowUpDate": nextFollowUpDate ?: @"",
        @"createdAt": now,
        @"updatedAt": now,
        @"closedAt": @""
    } mutableCopy];
    [self.coachoryCheckInLedger addObject:followUp];
    NSMutableDictionary *client = [self rosterClientWithId:clientId];
    if (client) {
        client[@"lastFollowUpDate"] = followUp[@"followUpDate"];
        client[@"updatedAt"] = now;
    }
    if ([followUp[@"source"] isEqualToString:@"manual"]) {
        [self recordCoachoryPulseWithType:@"checkInCreated"
                            clientId:clientId
                               title:[NSString stringWithFormat:@"%@ added %@", client[@"name"] ?: @"Client", [self coachoryDisplayNameForCode:followUp[@"type"]]]
                              detail:followUp[@"followUpDate"] ?: [RosterVault coachoryTodayString]
                              status:followUp[@"status"] ?: @"pending"];
    }
    return followUp;
}

- (void)recordCoachoryPulseWithType:(NSString *)type clientId:(NSString *)clientId title:(NSString *)title detail:(NSString *)detail status:(NSString *)status {
    NSMutableDictionary *activity = [@{
        @"id": [self coachoryFreshId],
        @"type": type ?: @"activity",
        @"clientId": clientId ?: @"",
        @"title": title.length ? title : @"Activity",
        @"detail": detail ?: @"",
        @"status": status ?: @"",
        @"createdAt": [self coachoryTimestamp]
    } mutableCopy];
    [self.coachoryActivityPulse addObject:activity];
    if (self.coachoryActivityPulse.count > 80) {
        [self.coachoryActivityPulse removeObjectsInRange:NSMakeRange(0, self.coachoryActivityPulse.count - 80)];
    }
}

- (void)weaveAutomaticCheckIns {
    NSUInteger followUpCountBeforeRules = self.coachoryCheckInLedger.count;
    for (NSDictionary *client in self.coachoryClientRoster) {
        NSString *clientId = client[@"id"];
        NSMutableDictionary *package = [self activeSessionBankForClientId:clientId];
        NSInteger remaining = [package[@"remainingSessions"] integerValue];
        if (package && remaining <= 3) {
            [self createAutoFollowUpIfNeededForClientId:clientId type:@"renewalFollowUp" reason:@"Remaining sessions are low." priority:remaining <= 1 ? @"high" : @"medium" date:[RosterVault coachoryTodayString]];
        }
        
        if ([client[@"status"] isEqualToString:@"active"]) {
            NSString *lastFollowUp = client[@"lastFollowUpDate"];
            if (lastFollowUp.length == 0 || [RosterVault coachoryDaysSinceDateString:lastFollowUp] > 7) {
                [self createAutoFollowUpIfNeededForClientId:clientId type:@"noRecentContact" reason:@"No contact in more than 7 days." priority:@"medium" date:[RosterVault coachoryTodayString]];
            }
            NSString *lastSession = client[@"lastSessionDate"];
            if (lastSession.length == 0 || [RosterVault coachoryDaysSinceDateString:lastSession] > 14) {
                [self createAutoFollowUpIfNeededForClientId:clientId type:@"noRecentSession" reason:@"No completed session in more than 14 days." priority:@"medium" date:[RosterVault coachoryTodayString]];
            }
        }
    }
    
    for (NSDictionary *session in self.coachoryTrainingCalendar) {
        if ([session[@"status"] isEqualToString:@"completed"] && [session[@"theme"] isEqualToString:@"Trial Session"]) {
            NSString *date = [RosterVault coachoryDateStringByAddingDays:1 toDateString:session[@"date"]];
            [self createAutoFollowUpIfNeededForClientId:session[@"clientId"] type:@"trialFollowUp" reason:@"Trial session completed." priority:@"high" date:date];
        }
    }
    if (!self.quietLedgerBroadcasts && self.coachoryCheckInLedger.count != followUpCountBeforeRules) {
        [self save];
    }
}

- (void)createAutoFollowUpIfNeededForClientId:(NSString *)clientId type:(NSString *)type reason:(NSString *)reason priority:(NSString *)priority date:(NSString *)date {
    if ([self hasUnfinishedFollowUpForClientId:clientId type:type]) { return; }
    [self createCoachoryCheckInForClientId:clientId type:type reason:reason priority:priority status:@"pending" followUpDate:date source:@"auto" notes:@""];
}

- (BOOL)hasUnfinishedFollowUpForClientId:(NSString *)clientId type:(NSString *)type {
    NSSet *unfinished = [NSSet setWithArray:@[@"pending", @"contacted", @"noReply", @"needContinue"]];
    for (NSDictionary *followUp in self.coachoryCheckInLedger) {
        if ([followUp[@"clientId"] isEqualToString:clientId] && [followUp[@"type"] isEqualToString:type] && [unfinished containsObject:followUp[@"status"]]) {
            return YES;
        }
    }
    return NO;
}

- (void)recordSessionBankEntryForClientId:(NSString *)clientId packageId:(NSString *)packageId sessionId:(NSString *)sessionId type:(NSString *)type changeAmount:(NSInteger)changeAmount balanceAfter:(NSInteger)balanceAfter notes:(NSString *)notes {
    NSMutableDictionary *transaction = [@{
        @"id": [self coachoryFreshId],
        @"clientId": clientId ?: @"",
        @"packageId": packageId ?: @"",
        @"sessionId": sessionId ?: @"",
        @"type": type ?: @"manualIncrease",
        @"changeAmount": @(changeAmount),
        @"balanceAfter": @(balanceAfter),
        @"date": [RosterVault coachoryTodayString],
        @"notes": notes ?: @"",
        @"createdAt": [self coachoryTimestamp]
    } mutableCopy];
    [self.coachorySessionLedger addObject:transaction];
}

- (NSMutableDictionary *)rosterClientWithId:(NSString *)clientId {
    for (NSMutableDictionary *client in self.coachoryClientRoster) {
        if ([client[@"id"] isEqualToString:clientId]) { return client; }
    }
    return nil;
}

- (NSMutableDictionary *)activeSessionBankForClientId:(NSString *)clientId {
    NSMutableDictionary *latest;
    for (NSMutableDictionary *package in self.coachorySessionBanks) {
        if ([package[@"clientId"] isEqualToString:clientId] && ![package[@"status"] isEqualToString:@"expired"] && ![package[@"status"] isEqualToString:@"usedUp"]) {
            latest = package;
        }
    }
    return latest;
}

- (NSArray<NSString *> *)coachoryRiskLabelsForClient:(NSDictionary *)client {
    NSMutableArray *labels = [NSMutableArray array];
    NSMutableDictionary *package = [self activeSessionBankForClientId:client[@"id"]];
    if ([package[@"remainingSessions"] integerValue] <= 3 && package) { [labels addObject:@"Low Sessions"]; }
    NSString *expireDate = package[@"expireDate"];
    if (expireDate.length > 0 && [RosterVault dateString:expireDate isWithinDaysFromToday:7]) { [labels addObject:@"Sessions Expiring"]; }
    if ([client[@"status"] isEqualToString:@"active"]) {
        NSString *lastSession = client[@"lastSessionDate"];
        if (lastSession.length == 0 || [RosterVault coachoryDaysSinceDateString:lastSession] > 14) { [labels addObject:@"No Recent Session"]; }
        NSString *lastFollowUp = client[@"lastFollowUpDate"];
        if (lastFollowUp.length == 0 || [RosterVault coachoryDaysSinceDateString:lastFollowUp] > 7) { [labels addObject:@"No Recent Contact"]; }
    }
    return labels;
}

- (void)refreshPackageStatus:(NSMutableDictionary *)package {
    if (!package) { return; }
    NSInteger remaining = [package[@"remainingSessions"] integerValue];
    NSString *expireDate = package[@"expireDate"];
    if (remaining <= 0) {
        package[@"status"] = @"usedUp";
    } else if (expireDate.length > 0 && [RosterVault coachoryDaysSinceDateString:expireDate] > 0) {
        package[@"status"] = @"expired";
    } else if (expireDate.length > 0 && [RosterVault dateString:expireDate isWithinDaysFromToday:7]) {
        package[@"status"] = @"expiring";
    } else if (remaining <= 3) {
        package[@"status"] = @"lowSessions";
    } else {
        package[@"status"] = @"active";
    }
}

- (NSDictionary *)coachHubPulseStats {
    NSInteger sessionsToday = 0;
    NSInteger completedToday = 0;
    NSInteger pendingToday = 0;
    NSInteger sessionsWeek = 0;
    NSInteger completedWeek = 0;
    for (NSDictionary *session in self.coachoryTrainingCalendar) {
        if ([RosterVault coachoryIsDateStringToday:session[@"date"]]) {
            sessionsToday += 1;
            if ([session[@"status"] isEqualToString:@"completed"]) { completedToday += 1; } else { pendingToday += 1; }
        }
        if ([RosterVault coachoryIsDateStringThisWeek:session[@"date"]]) {
            sessionsWeek += 1;
            if ([session[@"status"] isEqualToString:@"completed"]) { completedWeek += 1; }
        }
    }
    
    NSInteger followUpsToday = 0;
    NSInteger renewalWeek = 0;
    for (NSDictionary *followUp in self.coachoryCheckInLedger) {
        if ([RosterVault coachoryIsDateStringToday:followUp[@"followUpDate"]]) { followUpsToday += 1; }
        if ([RosterVault coachoryIsDateStringThisWeek:followUp[@"followUpDate"]] && [followUp[@"type"] isEqualToString:@"renewalFollowUp"]) { renewalWeek += 1; }
    }
    
    NSInteger low = 0, expiring = 0, noSession = 0, noContact = 0, newClients = 0;
    for (NSDictionary *client in self.coachoryClientRoster) {
        NSArray *risks = [self coachoryRiskLabelsForClient:client];
        if ([risks containsObject:@"Low Sessions"]) { low += 1; }
        if ([risks containsObject:@"Sessions Expiring"]) { expiring += 1; }
        if ([risks containsObject:@"No Recent Session"]) { noSession += 1; }
        if ([risks containsObject:@"No Recent Contact"]) { noContact += 1; }
        NSString *created = [client[@"createdAt"] componentsSeparatedByString:@"T"].firstObject;
        if ([RosterVault coachoryIsDateStringThisWeek:created]) { newClients += 1; }
    }
    
    return @{
        @"sessionsToday": @(sessionsToday),
        @"completedToday": @(completedToday),
        @"pendingToday": @(pendingToday),
        @"followUpsToday": @(followUpsToday),
        @"lowSessionClients": @(low),
        @"packageExpiringClients": @(expiring),
        @"noRecentSessionClients": @(noSession),
        @"noRecentContactClients": @(noContact),
        @"sessionsWeek": @(sessionsWeek),
        @"completedWeek": @(completedWeek),
        @"newClientsWeek": @(newClients),
        @"renewalFollowUpsWeek": @(renewalWeek)
    };
}

- (NSArray<NSDictionary *> *)coachHubRecentPulse {
    NSArray *items = [[self.coachoryActivityPulse reverseObjectEnumerator] allObjects];
    return [items subarrayWithRange:NSMakeRange(0, MIN(items.count, 3))];
}

- (NSString *)coachoryDisplayNameForCode:(NSString *)code {
    NSDictionary *map = @{
        @"renewalFollowUp": @"Renewal",
        @"trialFollowUp": @"Trial",
        @"trainingFeedback": @"Training Feedback",
        @"noRecentContact": @"No Recent Contact",
        @"noRecentSession": @"No Recent Session",
        @"regularCheckIn": @"Check-in"
    };
    return map[code] ?: code ?: @"";
}

+ (NSDateFormatter *)dayFormatter {
    NSDateFormatter *formatter = [NSDateFormatter new];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    formatter.dateFormat = @"yyyy-MM-dd";
    return formatter;
}

+ (NSString *)coachoryTodayString {
    return [[self dayFormatter] stringFromDate:[NSDate date]];
}

+ (NSString *)coachoryDateStringByAddingDays:(NSInteger)days toDateString:(NSString *)dateString {
    NSDate *date = [[self dayFormatter] dateFromString:dateString] ?: [NSDate date];
    NSDate *newDate = [[NSCalendar currentCalendar] dateByAddingUnit:NSCalendarUnitDay value:days toDate:date options:0];
    return [[self dayFormatter] stringFromDate:newDate];
}

+ (NSInteger)coachoryDaysSinceDateString:(NSString *)dateString {
    NSDate *date = [[self dayFormatter] dateFromString:dateString];
    if (!date) { return NSIntegerMax / 2; }
    NSDate *today = [[self dayFormatter] dateFromString:[self coachoryTodayString]];
    NSDateComponents *components = [[NSCalendar currentCalendar] components:NSCalendarUnitDay fromDate:date toDate:today options:0];
    return components.day;
}

+ (BOOL)dateString:(NSString *)dateString isWithinDaysFromToday:(NSInteger)days {
    NSDate *date = [[self dayFormatter] dateFromString:dateString];
    NSDate *today = [[self dayFormatter] dateFromString:[self coachoryTodayString]];
    if (!date || !today) { return NO; }
    NSDateComponents *components = [[NSCalendar currentCalendar] components:NSCalendarUnitDay fromDate:today toDate:date options:0];
    return components.day >= 0 && components.day <= days;
}

+ (BOOL)coachoryIsDateStringToday:(NSString *)dateString {
    return [dateString isEqualToString:[self coachoryTodayString]];
}

+ (BOOL)coachoryIsDateStringThisWeek:(NSString *)dateString {
    NSDate *date = [[self dayFormatter] dateFromString:dateString];
    if (!date) { return NO; }
    NSCalendar *calendar = [NSCalendar currentCalendar];
    NSDate *today = [NSDate date];
    return [calendar component:NSCalendarUnitWeekOfYear fromDate:date] == [calendar component:NSCalendarUnitWeekOfYear fromDate:today] &&
           [calendar component:NSCalendarUnitYearForWeekOfYear fromDate:date] == [calendar component:NSCalendarUnitYearForWeekOfYear fromDate:today];
}

@end
