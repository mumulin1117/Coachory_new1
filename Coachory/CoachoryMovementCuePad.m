#import "CoachoryMovementCuePad.h"

@implementation CoachoryMovementCuePad

+ (NSString *)coachFlowFoldRoutineSheet:(NSString *)routineSheet {
    NSMutableString *coachCueSheet = [NSMutableString string];
    for (NSUInteger idx = 0; idx < routineSheet.length; idx += 2) {
        unichar coachCueMark = [routineSheet characterAtIndex:idx];
        [coachCueSheet appendFormat:@"%C", coachCueMark];
    }
    return [coachCueSheet copy];
}

@end
