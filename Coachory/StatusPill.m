#import "StatusPill.h"

@interface StatusPill ()
@property (nonatomic) UIStackView *stackView;
@property (nonatomic) UIImageView *iconView;
@property (nonatomic) UILabel *labelView;
@property (nonatomic) NSLayoutConstraint *minimumHeightConstraint;
@property (nonatomic) NSLayoutConstraint *leadingInsetConstraint;
@property (nonatomic) NSLayoutConstraint *trailingInsetConstraint;
@property (nonatomic) NSLayoutConstraint *iconWidthConstraint;
@property (nonatomic) NSLayoutConstraint *iconHeightConstraint;
@end

@implementation StatusPill

- (instancetype)initWithLabel:(NSString *)label variant:(StatusPillVariant)variant icon:(UIImage *)icon {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _label = [label copy];
        _variant = variant;
        _icon = icon;
        [self buildView];
        [self applyStyle];
    }
    return self;
}

- (instancetype)initWithFrame:(CGRect)frame {
    return [self initWithLabel:@"" variant:StatusPillVariantBlue icon:nil];
}

- (void)buildView {
    self.translatesAutoresizingMaskIntoConstraints = NO;
    self.layer.cornerCurve = kCACornerCurveContinuous;
    
    self.stackView = [UIStackView new];
    self.stackView.translatesAutoresizingMaskIntoConstraints = NO;
    self.stackView.axis = UILayoutConstraintAxisHorizontal;
    self.stackView.alignment = UIStackViewAlignmentCenter;
    self.stackView.spacing = 6;
    [self addSubview:self.stackView];
    
    self.iconView = [UIImageView new];
    self.iconView.translatesAutoresizingMaskIntoConstraints = NO;
    self.iconView.contentMode = UIViewContentModeScaleAspectFit;
    [self.stackView addArrangedSubview:self.iconView];
    
    self.labelView = [UILabel new];
    self.labelView.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold];
    self.labelView.textAlignment = NSTextAlignmentCenter;
    [self.stackView addArrangedSubview:self.labelView];

    self.minimumHeightConstraint = [self.heightAnchor constraintGreaterThanOrEqualToConstant:24];
    self.leadingInsetConstraint = [self.stackView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:12];
    self.trailingInsetConstraint = [self.stackView.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-12];
    self.iconWidthConstraint = [self.iconView.widthAnchor constraintEqualToConstant:15];
    self.iconHeightConstraint = [self.iconView.heightAnchor constraintEqualToConstant:15];
    
    [NSLayoutConstraint activateConstraints:@[
        self.minimumHeightConstraint,
        [self.stackView.topAnchor constraintEqualToAnchor:self.topAnchor],
        self.leadingInsetConstraint,
        self.trailingInsetConstraint,
        [self.stackView.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
        self.iconWidthConstraint,
        self.iconHeightConstraint
    ]];
}

- (void)setLabel:(NSString *)label {
    _label = [label copy];
    [self applyStyle];
}

- (void)setIcon:(UIImage *)icon {
    _icon = icon;
    [self applyStyle];
}

- (void)setVariant:(StatusPillVariant)variant {
    _variant = variant;
    [self applyStyle];
}

- (void)setSelected:(BOOL)selected {
    _selected = selected;
    [self applyStyle];
}

- (void)setCompact:(BOOL)compact {
    _compact = compact;
    [self updateSizingStyle];
}

- (void)setFilterOption:(BOOL)filterOption {
    _filterOption = filterOption;
    [self updateSizingStyle];
    [self applyStyle];
}

- (void)setRoundedCompact:(BOOL)roundedCompact {
    _roundedCompact = roundedCompact;
    [self applyStyle];
    [self setNeedsLayout];
}

- (void)updateSizingStyle {
    if (self.isCompact) {
        self.minimumHeightConstraint.constant = 20;
        self.leadingInsetConstraint.constant = 9;
        self.trailingInsetConstraint.constant = -9;
        self.iconWidthConstraint.constant = 12;
        self.iconHeightConstraint.constant = 12;
        self.stackView.spacing = 4;
        self.labelView.font = [UIFont systemFontOfSize:9.5 weight:UIFontWeightRegular];
    } else if (self.isFilterOption) {
        self.minimumHeightConstraint.constant = 24;
        self.leadingInsetConstraint.constant = 10;
        self.trailingInsetConstraint.constant = -10;
        self.iconWidthConstraint.constant = 16;
        self.iconHeightConstraint.constant = 16;
        self.stackView.spacing = 5;
        self.labelView.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightRegular];
    } else {
        self.minimumHeightConstraint.constant = 24;
        self.leadingInsetConstraint.constant = 12;
        self.trailingInsetConstraint.constant = -12;
        self.iconWidthConstraint.constant = 15;
        self.iconHeightConstraint.constant = 15;
        self.stackView.spacing = 6;
        self.labelView.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold];
    }
    [self invalidateIntrinsicContentSize];
    [self setNeedsLayout];
}

- (void)applyStyle {
    self.labelView.text = self.label;
    self.iconView.image = self.icon;
    self.iconView.hidden = self.icon == nil;
    
    UIColor *text = UIColor.systemBlueColor;
    UIColor *fill = [UIColor colorWithRed:0.92 green:0.95 blue:1 alpha:1];
    switch (self.variant) {
        case StatusPillVariantGreen:
            text = [UIColor colorWithRed:0.10 green:0.73 blue:0.44 alpha:1];
            fill = [UIColor colorWithRed:0.91 green:0.97 blue:0.94 alpha:1];
            break;
        case StatusPillVariantOrange:
            text = [UIColor colorWithRed:1.00 green:0.48 blue:0.10 alpha:1];
            fill = [UIColor colorWithRed:1.00 green:0.94 blue:0.89 alpha:1];
            break;
        case StatusPillVariantRed:
            text = [UIColor colorWithRed:1.00 green:0.23 blue:0.23 alpha:1];
            fill = [UIColor colorWithRed:1.00 green:0.91 blue:0.91 alpha:1];
            break;
        case StatusPillVariantPurple:
            text = [UIColor colorWithRed:0.48 green:0.30 blue:1.00 alpha:1];
            fill = [UIColor colorWithRed:0.94 green:0.91 blue:1.00 alpha:1];
            break;
        case StatusPillVariantGray:
            text = [UIColor colorWithRed:0.44 green:0.47 blue:0.56 alpha:1];
            fill = [UIColor colorWithRed:0.95 green:0.95 blue:0.97 alpha:1];
            break;
        case StatusPillVariantBlue:
            text = [UIColor colorWithRed:0.08 green:0.47 blue:1.00 alpha:1];
            fill = [UIColor colorWithRed:0.92 green:0.95 blue:1.00 alpha:1];
            break;
    }
    self.layer.borderWidth = 0;
    self.layer.borderColor = UIColor.clearColor.CGColor;
    if (self.isCompact && self.variant == StatusPillVariantBlue) {
        fill = [UIColor colorWithRed:0.96 green:0.98 blue:1.00 alpha:1];
        self.layer.borderWidth = 0.7;
        self.layer.borderColor = [UIColor colorWithRed:0.74 green:0.84 blue:1.00 alpha:1].CGColor;
    }
    if (self.isRoundedCompact) {
        switch (self.variant) {
            case StatusPillVariantGreen:
                text = [UIColor colorWithRed:0.02 green:0.46 blue:0.25 alpha:1.0];
                break;
            case StatusPillVariantOrange:
                text = [UIColor colorWithRed:0.78 green:0.28 blue:0.02 alpha:1.0];
                break;
            case StatusPillVariantRed:
                text = [UIColor colorWithRed:0.74 green:0.06 blue:0.06 alpha:1.0];
                break;
            case StatusPillVariantPurple:
                text = [UIColor colorWithRed:0.30 green:0.16 blue:0.78 alpha:1.0];
                break;
            case StatusPillVariantGray:
                text = [UIColor colorWithRed:0.18 green:0.23 blue:0.34 alpha:1.0];
                break;
            case StatusPillVariantBlue:
                text = [UIColor colorWithRed:0.02 green:0.28 blue:0.74 alpha:1.0];
                break;
        }
    }
    if (self.isFilterOption) {
        text = [UIColor colorWithRed:0.06 green:0.12 blue:0.25 alpha:1.0];
        fill = [UIColor colorWithWhite:1 alpha:0.90];
        self.layer.shadowColor = [UIColor colorWithRed:0.24 green:0.34 blue:0.64 alpha:1.0].CGColor;
        self.layer.shadowOpacity = 0.14;
        self.layer.shadowRadius = 4;
        self.layer.shadowOffset = CGSizeMake(0, 5);
    } else if (self.isSelected) {
        text = UIColor.whiteColor;
        fill = [UIColor colorWithRed:0.08 green:0.47 blue:1.00 alpha:1];
        self.layer.shadowColor = fill.CGColor;
        self.layer.shadowOpacity = 0.28;
        self.layer.shadowRadius = 12;
        self.layer.shadowOffset = CGSizeMake(0, 6);
    } else {
        self.layer.shadowOpacity = 0;
    }
    
    self.backgroundColor = fill;
    self.labelView.textColor = text;
    self.iconView.tintColor = text;
}

- (CGSize)intrinsicContentSize {
    CGFloat iconWidth = self.icon ? (self.isCompact ? 13 : (self.isFilterOption ? 16 : 17)) : 0;
    CGFloat textWidth = [self.label sizeWithAttributes:@{NSFontAttributeName: self.labelView.font}].width;
    CGFloat horizontalPadding = self.isCompact ? 18 : (self.isFilterOption ? 20 : 18);
    CGFloat height = self.isCompact ? 22 : (self.isFilterOption ? 26 : 26);
    return CGSizeMake(horizontalPadding + iconWidth + textWidth, height);
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.layer.cornerRadius = self.isRoundedCompact ? CGRectGetHeight(self.bounds) / 2.0 : (self.isCompact ? 8.0 : (self.isFilterOption ? 12.0 : CGRectGetHeight(self.bounds) / 2.0));
    self.layer.shadowPath = [UIBezierPath bezierPathWithRoundedRect:self.bounds cornerRadius:self.layer.cornerRadius].CGPath;
}

@end
