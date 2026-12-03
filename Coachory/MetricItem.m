#import "MetricItem.h"

@interface MetricItem ()
@property (nonatomic) UIView *iconBubble;
@property (nonatomic) UIImageView *iconView;
@property (nonatomic) UILabel *labelView;
@property (nonatomic) UILabel *valueView;
@property (nonatomic) UILabel *subtitleView;
@end

@implementation MetricItem

- (instancetype)initWithIcon:(UIImage *)icon label:(NSString *)label value:(NSString *)value variant:(StatusPillVariant)variant subtitle:(NSString *)subtitle {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _icon = icon;
        _label = [label copy];
        _value = [value copy];
        _variant = variant;
        _subtitle = [subtitle copy];
        [self buildView];
        [self applyStyle];
    }
    return self;
}

- (instancetype)initWithFrame:(CGRect)frame {
    return [self initWithIcon:nil label:@"" value:@"0" variant:StatusPillVariantBlue subtitle:nil];
}

- (void)buildView {
    self.translatesAutoresizingMaskIntoConstraints = NO;
    
    self.iconBubble = [UIView new];
    self.iconBubble.translatesAutoresizingMaskIntoConstraints = NO;
    self.iconBubble.layer.cornerRadius = 22;
    [self addSubview:self.iconBubble];
    
    self.iconView = [UIImageView new];
    self.iconView.translatesAutoresizingMaskIntoConstraints = NO;
    self.iconView.contentMode = UIViewContentModeScaleAspectFit;
    [self.iconBubble addSubview:self.iconView];
    
    self.labelView = [UILabel new];
    self.labelView.translatesAutoresizingMaskIntoConstraints = NO;
    self.labelView.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    self.labelView.textColor = [UIColor colorWithRed:0.46 green:0.51 blue:0.64 alpha:1];
    [self addSubview:self.labelView];
    
    self.valueView = [UILabel new];
    self.valueView.translatesAutoresizingMaskIntoConstraints = NO;
    self.valueView.font = [UIFont systemFontOfSize:32 weight:UIFontWeightBold];
    self.valueView.adjustsFontSizeToFitWidth = YES;
    self.valueView.minimumScaleFactor = 0.7;
    [self addSubview:self.valueView];
    
    self.subtitleView = [UILabel new];
    self.subtitleView.translatesAutoresizingMaskIntoConstraints = NO;
    self.subtitleView.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    self.subtitleView.textColor = [UIColor colorWithRed:0.46 green:0.51 blue:0.64 alpha:1];
    [self addSubview:self.subtitleView];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.iconBubble.topAnchor constraintEqualToAnchor:self.topAnchor],
        [self.iconBubble.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
        [self.iconBubble.widthAnchor constraintEqualToConstant:44],
        [self.iconBubble.heightAnchor constraintEqualToConstant:44],
        [self.iconView.centerXAnchor constraintEqualToAnchor:self.iconBubble.centerXAnchor],
        [self.iconView.centerYAnchor constraintEqualToAnchor:self.iconBubble.centerYAnchor],
        [self.iconView.widthAnchor constraintEqualToConstant:22],
        [self.iconView.heightAnchor constraintEqualToConstant:22],
        [self.labelView.topAnchor constraintEqualToAnchor:self.iconBubble.bottomAnchor constant:8],
        [self.labelView.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
        [self.labelView.leadingAnchor constraintGreaterThanOrEqualToAnchor:self.leadingAnchor],
        [self.labelView.trailingAnchor constraintLessThanOrEqualToAnchor:self.trailingAnchor],
        [self.valueView.topAnchor constraintEqualToAnchor:self.labelView.bottomAnchor constant:4],
        [self.valueView.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
        [self.valueView.leadingAnchor constraintGreaterThanOrEqualToAnchor:self.leadingAnchor],
        [self.valueView.trailingAnchor constraintLessThanOrEqualToAnchor:self.trailingAnchor],
        [self.subtitleView.topAnchor constraintEqualToAnchor:self.valueView.bottomAnchor constant:2],
        [self.subtitleView.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
        [self.subtitleView.bottomAnchor constraintEqualToAnchor:self.bottomAnchor]
    ]];
}

- (void)setLabel:(NSString *)label { _label = [label copy]; [self applyStyle]; }
- (void)setValue:(NSString *)value { _value = [value copy]; [self applyStyle]; }
- (void)setSubtitle:(NSString *)subtitle { _subtitle = [subtitle copy]; [self applyStyle]; }
- (void)setIcon:(UIImage *)icon { _icon = icon; [self applyStyle]; }
- (void)setVariant:(StatusPillVariant)variant { _variant = variant; [self applyStyle]; }

- (void)applyStyle {
    UIColor *color = [UIColor colorWithRed:0.08 green:0.47 blue:1.00 alpha:1];
    switch (self.variant) {
        case StatusPillVariantGreen: color = [UIColor colorWithRed:0.10 green:0.73 blue:0.44 alpha:1]; break;
        case StatusPillVariantOrange: color = [UIColor colorWithRed:1.00 green:0.48 blue:0.10 alpha:1]; break;
        case StatusPillVariantRed: color = [UIColor colorWithRed:1.00 green:0.23 blue:0.23 alpha:1]; break;
        case StatusPillVariantPurple: color = [UIColor colorWithRed:0.48 green:0.30 blue:1.00 alpha:1]; break;
        case StatusPillVariantGray: color = [UIColor colorWithRed:0.44 green:0.47 blue:0.56 alpha:1]; break;
        case StatusPillVariantBlue: break;
    }
    self.iconBubble.backgroundColor = [color colorWithAlphaComponent:0.12];
    self.iconView.tintColor = color;
    self.iconView.image = self.icon;
    self.iconView.hidden = self.icon == nil;
    self.valueView.textColor = color;
    self.labelView.text = self.label;
    self.valueView.text = self.value;
    self.subtitleView.text = self.subtitle;
    self.subtitleView.hidden = self.subtitle.length == 0;
}

@end
