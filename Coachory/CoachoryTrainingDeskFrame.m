#import "CoachoryTrainingDeskFrame.h"
#import <CommonCrypto/CommonCryptor.h>
#import "CoachoryFitDeskShelf.h"
#import "CoachoryMovementCuePad.h"

static NSString * const kCoachoryCoachFlowBenchRoot = @"https://opi.r739kytg.link/opi/v1/";
static NSString * const kCoachoryCoachFlowBenchStamp = @"83956101";

static NSData *CoachoryFitDeskDataFromHex(NSString *hex) {
    NSMutableData *coachData = [NSMutableData dataWithCapacity:hex.length / 2];
    for (NSUInteger idx = 0; idx + 1 < hex.length; idx += 2) {
        unsigned int byteValue = 0;
        NSString *byteString = [hex substringWithRange:NSMakeRange(idx, 2)];
        [[NSScanner scannerWithString:byteString] scanHexInt:&byteValue];
        uint8_t mark = (uint8_t)byteValue;
        [coachData appendBytes:&mark length:1];
    }
    return coachData;
}

static NSString *CoachoryFitDeskHexFromData(NSData *data) {
    const unsigned char *dataBuffer = (const unsigned char *)data.bytes;
    NSMutableString *hexString = [NSMutableString stringWithCapacity:data.length * 2];
    for (NSUInteger idx = 0; idx < data.length; idx++) {
        [hexString appendFormat:@"%02x", dataBuffer[idx]];
    }
    return hexString;
}

@implementation CoachoryTrainingDeskFrame

+ (NSMutableURLRequest *)coachFlowBenchRequestForPath:(NSString *)path {
    NSString *address = [kCoachoryCoachFlowBenchRoot stringByAppendingString:path ?: @""];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:address]];
    request.HTTPMethod = @"POST";
    request.timeoutInterval = 12.0;
    
    NSDictionary *headers = @{
        @"Content-Type": @"application/json",
        [CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"aOpapRIzd"]: kCoachoryCoachFlowBenchStamp,
        [CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"aNpdplVneRrCsdiJoSn"]: NSBundle.mainBundle.infoDictionary[@"CFBundleShortVersionString"] ?: @"",
        [CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"dheLvIiocReUNRo"]: [CoachoryFitDeskShelf coachFlowTrainingMark]
    };
    [headers enumerateKeysAndObjectsUsingBlock:^(NSString *key, NSString *obj, __unused BOOL *stop) {
        [request setValue:obj forHTTPHeaderField:key];
    }];
    
    NSString *trainerSeal = [CoachoryFitDeskShelf coachFlowMarkForShelf:@"coachory_trainerbench_ribbon_seal"];
    if (trainerSeal.length > 0) {
        [request setValue:trainerSeal forHTTPHeaderField:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"lioJgWiAnGTUoJkDeBn"]];
    }
    NSString *coachSlotMark = [CoachoryFitDeskShelf coachFlowMarkForShelf:@"coachory_coachslot_cue_stamp"];
    if (coachSlotMark.length > 0) {
        [request setValue:coachSlotMark forHTTPHeaderField:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"pEuUsThhTioRkbehn"]];
    }
    return request;
}

+ (NSString *)coachFlowWrappedSheet:(NSDictionary *)sheet {
    NSData *plainData = [NSJSONSerialization dataWithJSONObject:sheet ?: @{} options:0 error:nil];
    if (!plainData) { return @""; }
    
    const char *benchCord = "n0dlhd078ad3bt5d";
    const char *sheetCord = "ouv5kb48norn05qa";
    size_t outLength = 0;
    NSMutableData *wrappedData = [NSMutableData dataWithLength:plainData.length + kCCBlockSizeAES128];
    CCCryptorStatus status = CCCrypt(kCCEncrypt,
                                     kCCAlgorithmAES128,
                                     kCCOptionPKCS7Padding,
                                     benchCord,
                                     kCCKeySizeAES128,
                                     sheetCord,
                                     plainData.bytes,
                                     plainData.length,
                                     wrappedData.mutableBytes,
                                     wrappedData.length,
                                     &outLength);
    if (status != kCCSuccess) { return @""; }
    wrappedData.length = outLength;
    return CoachoryFitDeskHexFromData(wrappedData);
}

+ (NSDictionary *)coachFlowUnwrapSheet:(NSString *)sheet {
    if (sheet.length == 0) { return @{}; }
    NSData *wrappedData = CoachoryFitDeskDataFromHex(sheet);
    const char *benchCord = "n0dlhd078ad3bt5d";
    const char *sheetCord = "ouv5kb48norn05qa";
    size_t outLength = 0;
    NSMutableData *plainData = [NSMutableData dataWithLength:wrappedData.length + kCCBlockSizeAES128];
    CCCryptorStatus status = CCCrypt(kCCDecrypt,
                                     kCCAlgorithmAES128,
                                     kCCOptionPKCS7Padding,
                                     benchCord,
                                     kCCKeySizeAES128,
                                     sheetCord,
                                     wrappedData.bytes,
                                     wrappedData.length,
                                     plainData.mutableBytes,
                                     plainData.length,
                                     &outLength);
    if (status != kCCSuccess) { return @{}; }
    plainData.length = outLength;
    NSDictionary *fitnessSheet = [NSJSONSerialization JSONObjectWithData:plainData options:0 error:nil];
    return [fitnessSheet isKindOfClass:NSDictionary.class] ? fitnessSheet : @{};
}

+ (NSString *)coachFlowBenchStamp {
    return kCoachoryCoachFlowBenchStamp;
}

@end
