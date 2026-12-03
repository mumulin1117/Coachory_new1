#import "GlassCard.h"

@interface GlassCard ()
@property (nonatomic) UIView *contentView;
@property (nonatomic) UIVisualEffectView *blurView;
@property (nonatomic) CAShapeLayer *patternLayer;
@property (nonatomic) NSArray<NSLayoutConstraint *> *insetConstraints;
@end

@implementation GlassCard

- (instancetype)initWithFrame:(CGRect)frame {
    return [self initWithContentInsets:UIEdgeInsetsMake(18, 18, 18, 18)];
}

- (instancetype)initWithContentInsets:(UIEdgeInsets)contentInsets {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _contentInsets = contentInsets;
        _cardCornerRadius = 24;
        [self buildView];
    }
    return self;
}

- (void)buildView {
    self.translatesAutoresizingMaskIntoConstraints = NO;
    self.backgroundColor = [UIColor colorWithWhite:1 alpha:0.72];
    self.layer.cornerRadius = self.cardCornerRadius;
    self.layer.cornerCurve = kCACornerCurveContinuous;
    self.layer.borderWidth = 1;
    self.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.65].CGColor;
    self.layer.shadowColor = [UIColor colorWithRed:0.24 green:0.34 blue:0.64 alpha:1.0].CGColor;
    self.layer.shadowOpacity = 0.10;
    self.layer.shadowRadius = 20;
    self.layer.shadowOffset = CGSizeMake(0, 10);
    self.clipsToBounds = NO;
    
    self.blurView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThinMaterialLight]];
    self.blurView.translatesAutoresizingMaskIntoConstraints = NO;
    self.blurView.alpha = 0.48;
    self.blurView.layer.cornerRadius = self.cardCornerRadius;
    self.blurView.layer.cornerCurve = kCACornerCurveContinuous;
    self.blurView.clipsToBounds = YES;
    [self addSubview:self.blurView];
    
    self.contentView = [UIView new];
    self.contentView.translatesAutoresizingMaskIntoConstraints = NO;
    self.contentView.backgroundColor = UIColor.clearColor;
    [self addSubview:self.contentView];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.blurView.topAnchor constraintEqualToAnchor:self.topAnchor],
        [self.blurView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
        [self.blurView.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
        [self.blurView.bottomAnchor constraintEqualToAnchor:self.bottomAnchor]
    ]];
    [self updateInsetConstraints];
}

- (void)setContentInsets:(UIEdgeInsets)contentInsets {
    _contentInsets = contentInsets;
    [self updateInsetConstraints];
}

- (void)setCardCornerRadius:(CGFloat)cardCornerRadius {
    _cardCornerRadius = cardCornerRadius;
    self.layer.cornerRadius = cardCornerRadius;
    self.blurView.layer.cornerRadius = cardCornerRadius;
}

- (void)setShowsAccentPattern:(BOOL)showsAccentPattern {
    _showsAccentPattern = showsAccentPattern;
    [self setNeedsLayout];
}

- (void)setOpaqueBackground:(BOOL)opaqueBackground {
    _opaqueBackground = opaqueBackground;
    self.backgroundColor = opaqueBackground ? [UIColor colorWithWhite:1 alpha:1.0] : [UIColor colorWithWhite:1 alpha:0.72];
    self.blurView.hidden = opaqueBackground;
}

- (void)updateInsetConstraints {
    if (self.insetConstraints) {
        [NSLayoutConstraint deactivateConstraints:self.insetConstraints];
    }
    self.insetConstraints = @[
        [self.contentView.topAnchor constraintEqualToAnchor:self.topAnchor constant:self.contentInsets.top],
        [self.contentView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:self.contentInsets.left],
        [self.contentView.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-self.contentInsets.right],
        [self.contentView.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-self.contentInsets.bottom]
    ];
    [NSLayoutConstraint activateConstraints:self.insetConstraints];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.layer.shadowPath = [UIBezierPath bezierPathWithRoundedRect:self.bounds cornerRadius:self.cardCornerRadius].CGPath;
    [self rebuildPatternIfNeeded];
}

- (void)rebuildPatternIfNeeded {
    [self.patternLayer removeFromSuperlayer];
    self.patternLayer = nil;
    if (!self.showsAccentPattern) { return; }
    
    UIBezierPath *path = [UIBezierPath bezierPath];
    CGFloat startX = self.bounds.size.width - 100;
    for (NSInteger index = 0; index < 5; index++) {
        CGRect rect = CGRectMake(startX + index * 12, self.bounds.size.height - 72 - index * 8, 108 + index * 26, 108 + index * 26);
        [path appendPath:[UIBezierPath bezierPathWithOvalInRect:rect]];
    }
    
    self.patternLayer = [CAShapeLayer layer];
    self.patternLayer.path = path.CGPath;
    self.patternLayer.fillColor = UIColor.clearColor.CGColor;
    self.patternLayer.strokeColor = [UIColor colorWithRed:0.45 green:0.56 blue:1 alpha:0.13].CGColor;
    self.patternLayer.lineWidth = 1;
    [self.layer insertSublayer:self.patternLayer above:self.blurView.layer];
}

@end
