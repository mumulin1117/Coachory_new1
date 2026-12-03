#import "CoachoryCoachFlowCard.h"

@implementation CoachoryCoachFlowCard

+ (void)coachFlowHoldInView:(UIView *)view {
    if (!view) { return; }
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self coachFlowHoldInView:view];
        });
        return;
    }
    [self coachFlowClearFromBench:view];
    
    CoachoryCoachFlowCard *coachFlowCard = [[CoachoryCoachFlowCard alloc] initWithFrame:view.bounds];
    coachFlowCard.translatesAutoresizingMaskIntoConstraints = NO;
    coachFlowCard.backgroundColor = UIColor.clearColor;
    coachFlowCard.userInteractionEnabled = YES;
    [view addSubview:coachFlowCard];
    
    UIView *coachCuePanel = [UIView new];
    coachCuePanel.translatesAutoresizingMaskIntoConstraints = NO;
    coachCuePanel.backgroundColor = [UIColor colorWithWhite:0.05 alpha:0.82];
    coachCuePanel.layer.cornerRadius = 18;
    coachCuePanel.layer.cornerCurve = kCACornerCurveContinuous;
    [coachFlowCard addSubview:coachCuePanel];
    
    UIActivityIndicatorView *coachCueSpinner = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleLarge];
    coachCueSpinner.translatesAutoresizingMaskIntoConstraints = NO;
    coachCueSpinner.color = UIColor.whiteColor;
    [coachCueSpinner startAnimating];
    [coachCuePanel addSubview:coachCueSpinner];
    
    [NSLayoutConstraint activateConstraints:@[
        [coachFlowCard.topAnchor constraintEqualToAnchor:view.topAnchor],
        [coachFlowCard.leadingAnchor constraintEqualToAnchor:view.leadingAnchor],
        [coachFlowCard.trailingAnchor constraintEqualToAnchor:view.trailingAnchor],
        [coachFlowCard.bottomAnchor constraintEqualToAnchor:view.bottomAnchor],
        [coachCuePanel.centerXAnchor constraintEqualToAnchor:coachFlowCard.centerXAnchor],
        [coachCuePanel.centerYAnchor constraintEqualToAnchor:coachFlowCard.centerYAnchor],
        [coachCuePanel.widthAnchor constraintEqualToConstant:86],
        [coachCuePanel.heightAnchor constraintEqualToConstant:86],
        [coachCueSpinner.centerXAnchor constraintEqualToAnchor:coachCuePanel.centerXAnchor],
        [coachCueSpinner.centerYAnchor constraintEqualToAnchor:coachCuePanel.centerYAnchor]
    ]];
}

+ (void)coachFlowReleaseFromView:(UIView *)view {
    if (!view) { return; }
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self coachFlowReleaseFromView:view];
        });
        return;
    }
    [self coachFlowClearFromBench:view];
}

+ (void)coachFlowClearFromBench:(UIView *)view {
    for (UIView *coachCueView in [view.subviews copy]) {
        if ([coachCueView isKindOfClass:CoachoryCoachFlowCard.class]) {
            [coachCueView removeFromSuperview];
        }
    }
}

@end
