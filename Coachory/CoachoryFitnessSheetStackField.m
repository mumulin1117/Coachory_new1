#import "CoachoryFitnessSheetStackField.h"

@implementation CoachoryFitnessSheetStackField

- (BOOL)canBecomeFirstResponder {
    return NO;
}

- (BOOL)becomeFirstResponder {
    return NO;
}

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *coachMarkHit = [super hitTest:point withEvent:event];
    if (coachMarkHit == self) {
        return nil;
    }
    return coachMarkHit;
}

@end
