#import "PrimaryButton.h"

@interface PrimaryButton ()
@property (nonatomic) CAGradientLayer *gradientLayer;
@property (nonatomic) NSLayoutConstraint *heightConstraint;
@end

@implementation PrimaryButton

- (instancetype)initWithTitle:(NSString *)title {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        _buttonHeight = 56;
        _buttonCornerRadius = 24;
        self.layer.cornerRadius = self.buttonCornerRadius;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        self.clipsToBounds = YES;
        self.titleLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightSemibold];
        [self setTitle:title forState:UIControlStateNormal];
        [self setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        self.gradientLayer = [CAGradientLayer layer];
        self.gradientLayer.colors = @[
            (__bridge id)[UIColor colorWithRed:0.12 green:0.48 blue:1.00 alpha:1].CGColor,
            (__bridge id)[UIColor colorWithRed:0.04 green:0.39 blue:0.96 alpha:1].CGColor
        ];
        self.gradientLayer.startPoint = CGPointMake(0, 0.5);
        self.gradientLayer.endPoint = CGPointMake(1, 0.5);
        [self.layer insertSublayer:self.gradientLayer atIndex:0];
        self.heightConstraint = [self.heightAnchor constraintEqualToConstant:self.buttonHeight];
        self.heightConstraint.active = YES;
    }
    return self;
}

- (instancetype)initWithFrame:(CGRect)frame {
    return [self initWithTitle:@""];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.layer.cornerRadius = self.buttonCornerRadius;
    self.gradientLayer.frame = self.bounds;
}

- (void)setButtonHeight:(CGFloat)buttonHeight {
    _buttonHeight = buttonHeight;
    self.heightConstraint.constant = buttonHeight;
    [self setNeedsLayout];
}

- (void)setButtonCornerRadius:(CGFloat)buttonCornerRadius {
    _buttonCornerRadius = buttonCornerRadius;
    [self setNeedsLayout];
}

- (void)setEnabled:(BOOL)enabled {
    [super setEnabled:enabled];
    self.alpha = enabled ? 1.0 : 0.45;
}

- (void)setLoading:(BOOL)loading {
    _loading = loading;
    self.enabled = !loading;
}

@end
