#import "CoachoryFitDeskShelf.h"
#import <Security/Security.h>

@implementation CoachoryFitDeskShelf

+ (void)coachFlowStoreMark:(NSString *)mark forShelf:(NSString *)shelf {
    [[NSUserDefaults standardUserDefaults] setObject:mark ?: @"" forKey:shelf];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

+ (NSString *)coachFlowMarkForShelf:(NSString *)shelf {
    NSString *mark = [[NSUserDefaults standardUserDefaults] objectForKey:shelf];
    return [mark isKindOfClass:NSString.class] ? mark : @"";
}

+ (NSString *)coachFlowTrainingMark {
    NSString *storedMark = [self coachFlowKeychainMarkForAccount:@"coachory_trainer_mark"];
    if (storedMark.length > 0) {
        return storedMark;
    }
    NSString *freshMark = NSUUID.UUID.UUIDString.lowercaseString;
    [self coachFlowStoreKeychainMark:freshMark account:@"coachory_trainer_mark"];
    return freshMark;
}

+ (NSString *)coachFlowKeychainMarkForAccount:(NSString *)account {
    NSDictionary *query = @{(__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
                            (__bridge id)kSecAttrService: @"coachory_fitdesk_shelf",
                            (__bridge id)kSecAttrAccount: account,
                            (__bridge id)kSecReturnData: @YES};
    CFTypeRef resultRef = NULL;
    if (SecItemCopyMatching((__bridge CFDictionaryRef)query, &resultRef) == errSecSuccess) {
        NSData *markData = (__bridge_transfer NSData *)resultRef;
        return [[NSString alloc] initWithData:markData encoding:NSUTF8StringEncoding] ?: @"";
    }
    return @"";
}

+ (void)coachFlowStoreKeychainMark:(NSString *)mark account:(NSString *)account {
    NSData *markData = [mark dataUsingEncoding:NSUTF8StringEncoding];
    NSDictionary *query = @{(__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
                            (__bridge id)kSecAttrService: @"coachory_fitdesk_shelf",
                            (__bridge id)kSecAttrAccount: account};
    SecItemDelete((__bridge CFDictionaryRef)query);
    
    NSDictionary *add = @{(__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
                          (__bridge id)kSecAttrService: @"coachory_fitdesk_shelf",
                          (__bridge id)kSecAttrAccount: account,
                          (__bridge id)kSecValueData: markData ?: [NSData data],
                          (__bridge id)kSecAttrAccessible: (__bridge id)kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly};
    SecItemAdd((__bridge CFDictionaryRef)add, NULL);
}

@end
