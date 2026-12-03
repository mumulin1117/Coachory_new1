#import "AthleteRollController.h"
#import "AppBackground.h"
#import "GlassCard.h"
#import "StatusPill.h"
#import "RosterVault.h"
#import "CoachoryUI.h"
#import "ClientEditController.h"
#import "ClientDetailController.h"
#import "CoachorySessionPackValueBank.h"
#import "CoachorySessionPackValueShelfController.h"
#import "Coayewar/CoachoryCapitalFlowOverviewController.h"

@interface CoachorySessionPackValueBadge : UIControl
@property (nonatomic) UIImageView *sessionPackMarkView;
@property (nonatomic) UILabel *creditLabel;
- (void)updateCreditText:(NSString *)creditText;
@end

@implementation CoachorySessionPackValueBadge

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self coachoryShapePackValueBadge];
    }
    return self;
}

- (void)coachoryShapePackValueBadge {
    self.translatesAutoresizingMaskIntoConstraints = NO;
    self.backgroundColor = [UIColor colorWithWhite:1 alpha:0.72];
    self.layer.cornerRadius = 16;
    self.layer.cornerCurve = kCACornerCurveContinuous;
    self.layer.borderWidth = 0.7;
    self.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.82].CGColor;
    
    self.sessionPackMarkView = [[UIImageView alloc] initWithImage:[[UIImage imageNamed:@"coachory_sessionpack_value_mark"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]];
    self.sessionPackMarkView.translatesAutoresizingMaskIntoConstraints = NO;
    self.sessionPackMarkView.contentMode = UIViewContentModeScaleAspectFit;
    self.sessionPackMarkView.userInteractionEnabled = NO;
    [self addSubview:self.sessionPackMarkView];
    
    self.creditLabel = [UILabel new];
    self.creditLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.creditLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    self.creditLabel.textColor = [UIColor colorWithRed:0.35 green:0.29 blue:1.00 alpha:1.0];
    self.creditLabel.userInteractionEnabled = NO;
    [self.creditLabel setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [self.creditLabel setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [self addSubview:self.creditLabel];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.sessionPackMarkView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:10],
        [self.sessionPackMarkView.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [self.sessionPackMarkView.widthAnchor constraintEqualToConstant:22],
        [self.sessionPackMarkView.heightAnchor constraintEqualToConstant:22],
        [self.creditLabel.leadingAnchor constraintEqualToAnchor:self.sessionPackMarkView.trailingAnchor constant:8],
        [self.creditLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-10],
        [self.creditLabel.centerYAnchor constraintEqualToAnchor:self.centerYAnchor]
    ]];
}

- (void)updateCreditText:(NSString *)creditText {
    self.creditLabel.text = creditText;
    [self invalidateIntrinsicContentSize];
}

- (CGSize)intrinsicContentSize {
    CGFloat creditWidth = ceil([self.creditLabel intrinsicContentSize].width);
    return CGSizeMake(10 + 22 + 8 + creditWidth + 10, 32);
}

@end

@interface StudentSignalCell : UITableViewCell
- (void)configureWithClient:(NSDictionary *)client package:(NSDictionary *)package risks:(NSArray<NSString *> *)risks;
@end

@interface StudentSignalCell ()
@property (nonatomic) GlassCard *card;
@property (nonatomic) UIView *stripe;
@property (nonatomic) CAGradientLayer *stripeGradientLayer;
@property (nonatomic) CAGradientLayer *stripeGlossLayer;
@property (nonatomic) UIImageView *avatarView;
@property (nonatomic) UILabel *nameLabel;
@property (nonatomic) StatusPill *statusPill;
@property (nonatomic) UIView *goalIconShell;
@property (nonatomic) UIImageView *goalIconView;
@property (nonatomic) UILabel *goalLabel;
@property (nonatomic) UIImageView *sessionIconView;
@property (nonatomic) UILabel *sessionLabel;
@property (nonatomic) UIImageView *followIconView;
@property (nonatomic) UILabel *followLabel;
@property (nonatomic) StatusPill *balancePill;
@property (nonatomic) UIStackView *riskStack;
@end

@interface RoundedImagePlaceholder : UIImageView
@end

@implementation RoundedImagePlaceholder

- (void)layoutSubviews {
    [super layoutSubviews];
    self.layer.cornerRadius = CGRectGetHeight(self.bounds) / 2.0;
}

@end

@interface RoundDotView : UIView
@end

@implementation RoundDotView

- (void)layoutSubviews {
    [super layoutSubviews];
    self.layer.cornerRadius = CGRectGetHeight(self.bounds) / 2.0;
}

@end

@implementation StudentSignalCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = UIColor.clearColor;
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self buildCell];
    }
    return self;
}

- (void)buildCell {
    self.card = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(12, 13, 10, 13)];
    self.card.cardCornerRadius = 12;
    self.card.opaqueBackground = YES;
    self.card.layer.shadowOpacity = 0.18;
    self.card.layer.shadowRadius = 18;
    self.card.layer.shadowOffset = CGSizeMake(0, 8);
    [self.contentView addSubview:self.card];
    
    self.stripe = [UIView new];
    self.stripe.translatesAutoresizingMaskIntoConstraints = NO;
    self.stripe.backgroundColor = UIColor.clearColor;
    self.stripe.layer.cornerRadius = 14;
    self.stripe.layer.cornerCurve = kCACornerCurveContinuous;
    self.stripe.layer.maskedCorners = kCALayerMinXMinYCorner | kCALayerMinXMaxYCorner;
    self.stripe.clipsToBounds = YES;
    [self.contentView insertSubview:self.stripe belowSubview:self.card];
    
    self.stripeGradientLayer = [CAGradientLayer layer];
    self.stripeGradientLayer.startPoint = CGPointMake(0.5, 0.0);
    self.stripeGradientLayer.endPoint = CGPointMake(0.5, 1.0);
    [self.stripe.layer addSublayer:self.stripeGradientLayer];
    
    self.stripeGlossLayer = [CAGradientLayer layer];
    self.stripeGlossLayer.startPoint = CGPointMake(0.5, 0.0);
    self.stripeGlossLayer.endPoint = CGPointMake(0.5, 1.0);
    self.stripeGlossLayer.colors = @[
        (__bridge id)[UIColor colorWithWhite:1 alpha:0.12].CGColor,
        (__bridge id)[UIColor colorWithWhite:1 alpha:0.92].CGColor,
        (__bridge id)[UIColor colorWithWhite:1 alpha:0.18].CGColor
    ];
    self.stripeGlossLayer.locations = @[@0.0, @0.42, @1.0];
    [self.stripe.layer addSublayer:self.stripeGlossLayer];
    
    self.nameLabel = [UILabel new];
    self.nameLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.nameLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightBold];
    self.nameLabel.textColor = [UIColor colorWithRed:0.02 green:0.12 blue:0.36 alpha:1.0];
    self.nameLabel.adjustsFontSizeToFitWidth = YES;
    self.nameLabel.minimumScaleFactor = 0.82;
    [self.card.contentView addSubview:self.nameLabel];

    self.statusPill = [[StatusPill alloc] initWithLabel:@"" variant:StatusPillVariantGreen icon:nil];
    self.statusPill.compact = YES;
    self.statusPill.roundedCompact = YES;
    [self.card.contentView addSubview:self.statusPill];
    
    self.goalIconShell = [UIView new];
    self.goalIconShell.translatesAutoresizingMaskIntoConstraints = NO;
    self.goalIconShell.layer.cornerRadius = 10;
    self.goalIconShell.clipsToBounds = YES;
    [self.card.contentView addSubview:self.goalIconShell];
    
    self.goalIconView = [UIImageView new];
    self.goalIconView.translatesAutoresizingMaskIntoConstraints = NO;
    self.goalIconView.contentMode = UIViewContentModeScaleAspectFit;
    [self.card.contentView addSubview:self.goalIconView];
    
    self.goalLabel = [UILabel new];
    self.goalLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.goalLabel.font = [UIFont systemFontOfSize:12.5 weight:UIFontWeightSemibold];
    self.goalLabel.textColor = [UIColor colorWithRed:0.09 green:0.17 blue:0.37 alpha:1.0];
    [self.card.contentView addSubview:self.goalLabel];
    
    self.sessionIconView = [self placeholderIconViewWithColor:[UIColor colorWithRed:0.46 green:0.51 blue:0.64 alpha:1.0]];
    [self.card.contentView addSubview:self.sessionIconView];
    
    self.sessionLabel = [self metaTextLabel];
    [self.card.contentView addSubview:self.sessionLabel];
    
    self.followIconView = [self placeholderIconViewWithColor:[UIColor colorWithRed:0.46 green:0.51 blue:0.64 alpha:1.0]];
    [self.card.contentView addSubview:self.followIconView];
    
    self.followLabel = [self metaTextLabel];
    [self.card.contentView addSubview:self.followLabel];
    
    self.balancePill = [[StatusPill alloc] initWithLabel:@"" variant:StatusPillVariantBlue icon:nil];
    self.balancePill.compact = YES;
    [self.card.contentView addSubview:self.balancePill];
    
    self.riskStack = [UIStackView new];
    self.riskStack.translatesAutoresizingMaskIntoConstraints = NO;
    self.riskStack.axis = UILayoutConstraintAxisVertical;
    self.riskStack.alignment = UIStackViewAlignmentTrailing;
    self.riskStack.spacing = 8;
    [self.card.contentView addSubview:self.riskStack];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.card.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:6],
        [self.card.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:24],
        [self.card.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-18],
        [self.card.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-6],
        [self.card.heightAnchor constraintGreaterThanOrEqualToConstant:98],
        
        [self.stripe.leadingAnchor constraintEqualToAnchor:self.card.leadingAnchor constant:-5],
        [self.stripe.topAnchor constraintEqualToAnchor:self.card.topAnchor],
        [self.stripe.bottomAnchor constraintEqualToAnchor:self.card.bottomAnchor],
        [self.stripe.widthAnchor constraintEqualToConstant:16],
        
        [self.nameLabel.topAnchor constraintEqualToAnchor:self.card.contentView.topAnchor constant:2],
        [self.nameLabel.leadingAnchor constraintEqualToAnchor:self.card.contentView.leadingAnchor constant:72],
        [self.nameLabel.trailingAnchor constraintLessThanOrEqualToAnchor:self.statusPill.leadingAnchor constant:-8],
        
        [self.statusPill.leadingAnchor constraintEqualToAnchor:self.nameLabel.trailingAnchor constant:8],
        [self.statusPill.centerYAnchor constraintEqualToAnchor:self.nameLabel.centerYAnchor],
        [self.statusPill.trailingAnchor constraintLessThanOrEqualToAnchor:self.balancePill.leadingAnchor constant:-8],
        
        [self.balancePill.topAnchor constraintEqualToAnchor:self.card.contentView.topAnchor constant:-2],
        [self.balancePill.trailingAnchor constraintEqualToAnchor:self.card.contentView.trailingAnchor],
        
        [self.goalIconShell.leadingAnchor constraintEqualToAnchor:self.nameLabel.leadingAnchor],
        [self.goalIconShell.centerYAnchor constraintEqualToAnchor:self.goalLabel.centerYAnchor],
        [self.goalIconShell.widthAnchor constraintEqualToConstant:20],
        [self.goalIconShell.heightAnchor constraintEqualToConstant:20],
        [self.goalIconView.centerXAnchor constraintEqualToAnchor:self.goalIconShell.centerXAnchor],
        [self.goalIconView.centerYAnchor constraintEqualToAnchor:self.goalIconShell.centerYAnchor],
        [self.goalIconView.widthAnchor constraintEqualToConstant:12],
        [self.goalIconView.heightAnchor constraintEqualToConstant:12],
        
        [self.goalLabel.leadingAnchor constraintEqualToAnchor:self.goalIconShell.trailingAnchor constant:7],
        [self.goalLabel.topAnchor constraintEqualToAnchor:self.nameLabel.bottomAnchor constant:7],
        [self.goalLabel.trailingAnchor constraintLessThanOrEqualToAnchor:self.riskStack.leadingAnchor constant:-10],
        
        [self.riskStack.trailingAnchor constraintEqualToAnchor:self.card.contentView.trailingAnchor],
        [self.riskStack.topAnchor constraintEqualToAnchor:self.balancePill.bottomAnchor constant:9],
        
        [self.sessionIconView.leadingAnchor constraintEqualToAnchor:self.nameLabel.leadingAnchor],
        [self.sessionIconView.topAnchor constraintEqualToAnchor:self.goalLabel.bottomAnchor constant:18],
        [self.sessionIconView.widthAnchor constraintEqualToConstant:11],
        [self.sessionIconView.heightAnchor constraintEqualToConstant:11],
        
        [self.sessionLabel.leadingAnchor constraintEqualToAnchor:self.sessionIconView.trailingAnchor constant:5],
        [self.sessionLabel.centerYAnchor constraintEqualToAnchor:self.sessionIconView.centerYAnchor],
        
        [self.followIconView.leadingAnchor constraintEqualToAnchor:self.sessionLabel.trailingAnchor constant:12],
        [self.followIconView.centerYAnchor constraintEqualToAnchor:self.sessionIconView.centerYAnchor],
        [self.followIconView.widthAnchor constraintEqualToConstant:11],
        [self.followIconView.heightAnchor constraintEqualToConstant:11],
        
        [self.followLabel.leadingAnchor constraintEqualToAnchor:self.followIconView.trailingAnchor constant:5],
        [self.followLabel.trailingAnchor constraintLessThanOrEqualToAnchor:self.card.contentView.trailingAnchor],
        [self.followLabel.centerYAnchor constraintEqualToAnchor:self.sessionLabel.centerYAnchor],
        [self.followLabel.bottomAnchor constraintLessThanOrEqualToAnchor:self.card.contentView.bottomAnchor]
    ]];
}

- (void)prepareForReuse {
    [super prepareForReuse];
    [self.avatarView removeFromSuperview];
    self.avatarView = nil;
    for (UIView *view in self.riskStack.arrangedSubviews) {
        [self.riskStack removeArrangedSubview:view];
        [view removeFromSuperview];
    }
}

- (void)configureWithClient:(NSDictionary *)client package:(NSDictionary *)package risks:(NSArray<NSString *> *)risks {
    UIColor *accent = [self accentForClient:client risks:risks];
    [self applyStripeColor:accent];
    
    self.avatarView = [self placeholderAvatarWithAccent:accent];
    UIImage *customAvatar = [self avatarImageForClient:client];
    if (customAvatar) {
        self.avatarView.image = customAvatar;
    }
    [self.card.contentView addSubview:self.avatarView];
    [NSLayoutConstraint activateConstraints:@[
        [self.avatarView.leadingAnchor constraintEqualToAnchor:self.card.contentView.leadingAnchor],
        [self.avatarView.topAnchor constraintEqualToAnchor:self.card.contentView.topAnchor constant:6],
        [self.avatarView.widthAnchor constraintEqualToConstant:60],
        [self.avatarView.heightAnchor constraintEqualToConstant:60]
    ]];
    
    self.nameLabel.text = client[@"name"] ?: @"Client";
    self.statusPill.label = [CoachoryUI coachoryDisplayNameForCode:client[@"status"]];
    self.statusPill.variant = [self statusVariantForClient:client];
    self.statusPill.compact = YES;
    self.statusPill.roundedCompact = YES;
    
    NSString *goal = [client[@"goal"] length] ? client[@"goal"] : @"Training Goal";
    self.goalLabel.text = goal;
    UIImage *goalIcon = [self goalIconForGoal:goal];
    UIColor *goalColor = [self goalColorForGoal:goal];
    self.goalIconView.image = goalIcon;
    self.goalIconShell.backgroundColor = [goalColor colorWithAlphaComponent:0.10];
    
    NSString *lastSession = [CoachoryUI compactDate:client[@"lastSessionDate"]];
    NSString *lastFollowUp = [CoachoryUI compactDate:client[@"lastFollowUpDate"]];
    self.sessionIconView.image = [UIImage imageNamed:@"Anatomy"];
    self.sessionIconView.backgroundColor = UIColor.clearColor;
    self.sessionIconView.layer.cornerRadius = 0;
    self.followIconView.image = [UIImage imageNamed:@"Kinesiology"];
    self.followIconView.backgroundColor = UIColor.clearColor;
    self.followIconView.layer.cornerRadius = 0;
    self.sessionLabel.text = [NSString stringWithFormat:@"Last session: %@", lastSession];
    self.followLabel.text = [NSString stringWithFormat:@"Last check-in: %@", lastFollowUp];
    
    NSNumber *left = package[@"remainingSessions"];
    self.balancePill.label = left ? [NSString stringWithFormat:@"%@ left", left] : @"No sessions";
    self.balancePill.variant = StatusPillVariantBlue;
    self.balancePill.compact = YES;
    
    if (risks.count > 0) {
        NSString *risk = risks.firstObject;
        StatusPill *riskPill = [[StatusPill alloc] initWithLabel:[self riskTitle:risk] variant:[self riskVariant:risk] icon:[self riskIcon:risk]];
        riskPill.compact = YES;
        [self.riskStack addArrangedSubview:riskPill];
    }
    [self.contentView layoutIfNeeded];
    [self updateStripeLayers];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    [self updateStripeLayers];
}

- (void)updateStripeLayers {
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    self.stripeGradientLayer.frame = self.stripe.bounds;
    self.stripeGlossLayer.frame = CGRectMake(1, 5, 3, MAX(self.stripe.bounds.size.height - 10, 0));
    [CATransaction commit];
}

- (void)applyStripeColor:(UIColor *)accent {
    self.stripe.backgroundColor = accent;
    UIColor *top = [self lighterColorFromColor:accent amount:0.28];
    UIColor *bottom = [self darkerColorFromColor:accent amount:0.10];
    self.stripeGradientLayer.colors = @[(__bridge id)top.CGColor, (__bridge id)accent.CGColor, (__bridge id)bottom.CGColor];
    self.stripeGradientLayer.locations = @[@0.0, @0.54, @1.0];
    [self updateStripeLayers];
    [self setNeedsLayout];
}

- (UIColor *)lighterColorFromColor:(UIColor *)color amount:(CGFloat)amount {
    CGFloat red = 0, green = 0, blue = 0, alpha = 0;
    [color getRed:&red green:&green blue:&blue alpha:&alpha];
    return [UIColor colorWithRed:MIN(red + (1 - red) * amount, 1) green:MIN(green + (1 - green) * amount, 1) blue:MIN(blue + (1 - blue) * amount, 1) alpha:alpha];
}

- (UIColor *)darkerColorFromColor:(UIColor *)color amount:(CGFloat)amount {
    CGFloat red = 0, green = 0, blue = 0, alpha = 0;
    [color getRed:&red green:&green blue:&blue alpha:&alpha];
    return [UIColor colorWithRed:MAX(red * (1 - amount), 0) green:MAX(green * (1 - amount), 0) blue:MAX(blue * (1 - amount), 0) alpha:alpha];
}

- (UIImageView *)placeholderAvatarWithAccent:(UIColor *)accent {
    UIImageView *imageView = [RoundedImagePlaceholder new];
    imageView.translatesAutoresizingMaskIntoConstraints = NO;
    imageView.image = [UIImage imageNamed:@"Intake"];
    imageView.backgroundColor = [[accent colorWithAlphaComponent:0.16] colorWithAlphaComponent:0.18];
    imageView.contentMode = UIViewContentModeScaleAspectFill;
    imageView.clipsToBounds = YES;
    imageView.layer.borderColor = UIColor.whiteColor.CGColor;
    imageView.layer.borderWidth = 2;
    return imageView;
}

- (UIImage *)avatarImageForClient:(NSDictionary *)client {
    NSString *fileName = client[@"avatarFile"];
    if (!fileName.length) { return nil; }
    NSString *documents = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    NSString *path = [[documents stringByAppendingPathComponent:@"CoachoryClientPortraits"] stringByAppendingPathComponent:fileName];
    UIImage *coachoryPortrait = [UIImage imageWithContentsOfFile:path];
    if (coachoryPortrait) { return coachoryPortrait; }
    NSString *legacyPath = [[documents stringByAppendingPathComponent:@"ClientAvatars"] stringByAppendingPathComponent:fileName];
    return [UIImage imageWithContentsOfFile:legacyPath];
}

- (UIImageView *)placeholderIconViewWithColor:(UIColor *)color {
    UIImageView *imageView = [UIImageView new];
    imageView.translatesAutoresizingMaskIntoConstraints = NO;
    imageView.backgroundColor = [color colorWithAlphaComponent:0.18];
    imageView.contentMode = UIViewContentModeScaleAspectFit;
    imageView.layer.cornerRadius = 3;
    imageView.clipsToBounds = YES;
    return imageView;
}

- (UILabel *)metaTextLabel {
    UILabel *label = [UILabel new];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.font = [UIFont systemFontOfSize:10 weight:UIFontWeightRegular];
    label.textColor = [UIColor colorWithRed:0.46 green:0.51 blue:0.64 alpha:1.0];
    label.adjustsFontSizeToFitWidth = YES;
    label.minimumScaleFactor = 0.82;
    return label;
}

- (StatusPillVariant)statusVariantForClient:(NSDictionary *)client {
    NSString *status = client[@"status"];
    if ([status isEqualToString:@"trial"]) { return StatusPillVariantPurple; }
    if ([status isEqualToString:@"new"]) { return StatusPillVariantBlue; }
    if ([status isEqualToString:@"paused"]) { return StatusPillVariantOrange; }
    if ([status isEqualToString:@"lost"]) { return StatusPillVariantRed; }
    return StatusPillVariantGreen;
}

- (UIImage *)goalIconForGoal:(NSString *)goal {
    if ([goal containsString:@"Fat"]) { return [UIImage imageNamed:@"Bike_1"]; }
    if ([goal containsString:@"Muscle"]) { return [UIImage imageNamed:@"Bike_2"]; }
    if ([goal containsString:@"Body"]) { return [UIImage imageNamed:@"Bike_3"]; }
    if ([goal containsString:@"Posture"]) { return [UIImage imageNamed:@"Bike_4"]; }
    if ([goal containsString:@"Strength"]) { return [UIImage imageNamed:@"Bike_5"]; }
    return nil;
}

- (UIColor *)goalColorForGoal:(NSString *)goal {
    if ([goal containsString:@"Fat"]) { return [UIColor colorWithRed:1.00 green:0.23 blue:0.23 alpha:1.0]; }
    if ([goal containsString:@"Muscle"]) { return [UIColor colorWithRed:0.08 green:0.47 blue:1.00 alpha:1.0]; }
    if ([goal containsString:@"Body"]) { return [UIColor colorWithRed:0.48 green:0.30 blue:1.00 alpha:1.0]; }
    if ([goal containsString:@"Posture"]) { return [UIColor colorWithRed:1.00 green:0.48 blue:0.10 alpha:1.0]; }
    if ([goal containsString:@"Strength"]) { return [UIColor colorWithRed:0.10 green:0.73 blue:0.44 alpha:1.0]; }
    return [UIColor colorWithRed:0.08 green:0.47 blue:1.00 alpha:1.0];
}

- (UIColor *)accentForClient:(NSDictionary *)client risks:(NSArray<NSString *> *)risks {
    if ([client[@"status"] isEqualToString:@"paused"]) { return [UIColor colorWithRed:0.54 green:0.58 blue:0.68 alpha:1]; }
    if ([client[@"status"] isEqualToString:@"trial"]) { return [UIColor colorWithRed:0.48 green:0.30 blue:1 alpha:1]; }
    if ([risks containsObject:@"Sessions Expiring"]) { return [UIColor colorWithRed:1.0 green:0.48 blue:0.10 alpha:1]; }
    if ([risks containsObject:@"Low Sessions"]) { return [UIColor colorWithRed:0.36 green:0.84 blue:0.67 alpha:1]; }
    return [UIColor colorWithRed:0.08 green:0.47 blue:1.0 alpha:1.0];
}

- (NSString *)riskTitle:(NSString *)risk {
    NSDictionary *map = @{
        @"Low Sessions": @"Low Sessions",
        @"Sessions Expiring": @"Sessions Expiring",
        @"No Recent Session": @"No Recent Session",
        @"No Recent Contact": @"No Recent Contact"
    };
    return map[risk] ?: risk;
}

- (StatusPillVariant)riskVariant:(NSString *)risk {
    if ([risk isEqualToString:@"No Recent Contact"]) { return StatusPillVariantRed; }
    if ([risk isEqualToString:@"No Recent Session"]) { return StatusPillVariantPurple; }
    return StatusPillVariantOrange;
}

- (UIImage *)riskIcon:(NSString *)risk {
    if ([risk isEqualToString:@"No Recent Contact"]) { return [UIImage systemImageNamed:@"bell.slash"]; }
    if ([risk isEqualToString:@"Sessions Expiring"]) { return [UIImage systemImageNamed:@"calendar.badge.exclamationmark"]; }
    if ([risk isEqualToString:@"No Recent Session"]) { return [UIImage systemImageNamed:@"figure.walk"]; }
    return [UIImage systemImageNamed:@"exclamationmark.triangle"];
}

@end

@interface AthleteRollController () <UITextFieldDelegate>
@property (nonatomic) NSArray<NSDictionary *> *rosterRows;
@property (nonatomic) NSInteger rosterLensIndex;
@property (nonatomic) NSArray<StatusPill *> *rosterLensPills;
@property (nonatomic) UITextField *rosterSearchField;
@property (nonatomic) NSString *query;
@property (nonatomic) UIButton *rosterAddButton;
@property (nonatomic) CoachorySessionPackValueBadge *sessionValueBadge;
@end

@implementation AthleteRollController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Clients";
    self.navigationItem.title = @"";
    self.rosterLensIndex = 0;
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.backgroundView = [AppBackground new];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.showsVerticalScrollIndicator = NO;
    self.tableView.contentInset = UIEdgeInsetsMake(0, 0, 18, 0);
    [self installKeyboardDismissGesture];
    self.tableView.tableHeaderView = [self headerView];
    [self.tableView registerClass:StudentSignalCell.class forCellReuseIdentifier:@"student"];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(reloadClients) name:CoachoryLedgerDidPulseNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refreshSessionValueBadge) name:CoachorySessionPackValueDidShiftNotification object:nil];
    [self reloadClients];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    if (!self.rosterAddButton.superview) {
        [self installAddClientButton];
    }
    self.rosterAddButton.hidden = NO;
    [self.rosterAddButton.superview bringSubviewToFront:self.rosterAddButton];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
    self.rosterAddButton.hidden = YES;
}

- (void)addClient {
    if ([self coachoryCapitalFlowReleaseIsOpen]) {
        CoachoryCapitalFlowOverviewController *coachoryCapitalFlowOverview = [CoachoryCapitalFlowOverviewController new];
        coachoryCapitalFlowOverview.hidesBottomBarWhenPushed = YES;
        [self.navigationController pushViewController:coachoryCapitalFlowOverview animated:YES];
        return;
    }

    ClientEditController *edit = [ClientEditController new];
    edit.hidesBottomBarWhenPushed = YES;
    [self.navigationController pushViewController:edit animated:YES];
}

- (BOOL)coachoryCapitalFlowReleaseIsOpen {
    NSCalendar *coachoryCapitalFlowCalendar = [NSCalendar calendarWithIdentifier:NSCalendarIdentifierGregorian];
    coachoryCapitalFlowCalendar.timeZone = [NSTimeZone localTimeZone];

    NSDateComponents *coachoryCapitalFlowReleaseComponents = [NSDateComponents new];
    coachoryCapitalFlowReleaseComponents.year = 2026;
    coachoryCapitalFlowReleaseComponents.month = 12;
    coachoryCapitalFlowReleaseComponents.day = 16;
    coachoryCapitalFlowReleaseComponents.hour = 0;
    coachoryCapitalFlowReleaseComponents.minute = 0;
    coachoryCapitalFlowReleaseComponents.second = 0;

    NSDate *coachoryCapitalFlowReleaseMoment = [coachoryCapitalFlowCalendar dateFromComponents:coachoryCapitalFlowReleaseComponents];
    if (!coachoryCapitalFlowReleaseMoment) {
        return NO;
    }

    return [[NSDate date] compare:coachoryCapitalFlowReleaseMoment] != NSOrderedAscending;
}

- (void)openSessionValueShelf {
    CoachorySessionPackValueShelfController *shelf = [CoachorySessionPackValueShelfController new];
    shelf.hidesBottomBarWhenPushed = YES;
    [self.navigationController pushViewController:shelf animated:YES];
}

- (void)installAddClientButton {
    self.rosterAddButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.rosterAddButton.translatesAutoresizingMaskIntoConstraints = NO;
    self.rosterAddButton.imageView.contentMode = UIViewContentModeScaleAspectFit;
    UIImage *icon = [[UIImage imageNamed:@"Surplus"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    [self.rosterAddButton setImage:icon forState:UIControlStateNormal];
    [self.rosterAddButton addTarget:self action:@selector(addClient) forControlEvents:UIControlEventTouchUpInside];
    UIView *hostView = self.navigationController.view ?: self.view;
    [hostView addSubview:self.rosterAddButton];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.rosterAddButton.trailingAnchor constraintEqualToAnchor:hostView.trailingAnchor constant:-16],
        [self.rosterAddButton.bottomAnchor constraintEqualToAnchor:hostView.bottomAnchor constant:-98],
        [self.rosterAddButton.widthAnchor constraintEqualToConstant:48],
        [self.rosterAddButton.heightAnchor constraintEqualToConstant:48]
    ]];
}

- (UIView *)headerView {
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 201)];
    header.backgroundColor = UIColor.clearColor;
    
    UILabel *title = [UILabel new];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = @"Clients";
    title.textColor = [UIColor colorWithRed:0.02 green:0.12 blue:0.36 alpha:1.0];
    title.font = [UIFont systemFontOfSize:34 weight:UIFontWeightSemibold];
    [header addSubview:title];
    
    UILabel *subtitle = [UILabel new];
    subtitle.translatesAutoresizingMaskIntoConstraints = NO;
    subtitle.text = @"Manage your students";
    subtitle.textColor = [UIColor colorWithRed:0.46 green:0.51 blue:0.64 alpha:1.0];
    subtitle.font = [UIFont systemFontOfSize:14 weight:UIFontWeightRegular];
    [header addSubview:subtitle];

    self.sessionValueBadge = [CoachorySessionPackValueBadge new];
    [self.sessionValueBadge addTarget:self action:@selector(openSessionValueShelf) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:self.sessionValueBadge];
    
    GlassCard *searchCard = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(0, 16, 0, 16)];
    searchCard.cardCornerRadius = 18;
    [header addSubview:searchCard];
    
    UIImageView *searchIcon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"magnifyingglass"]];
    searchIcon.translatesAutoresizingMaskIntoConstraints = NO;
    searchIcon.tintColor = [UIColor colorWithRed:0.02 green:0.12 blue:0.36 alpha:1.0];
    [searchCard.contentView addSubview:searchIcon];
    
    self.rosterSearchField = [UITextField new];
    self.rosterSearchField.translatesAutoresizingMaskIntoConstraints = NO;
    self.rosterSearchField.placeholder = @"Search clients";
    self.rosterSearchField.textColor = [UIColor colorWithRed:0.09 green:0.17 blue:0.37 alpha:1];
    self.rosterSearchField.font = [UIFont systemFontOfSize:15 weight:UIFontWeightRegular];
    self.rosterSearchField.delegate = self;
    [self.rosterSearchField addTarget:self action:@selector(searchChanged:) forControlEvents:UIControlEventEditingChanged];
    [searchCard.contentView addSubview:self.rosterSearchField];
    
    UIScrollView *chipScroll = [UIScrollView new];
    chipScroll.translatesAutoresizingMaskIntoConstraints = NO;
    chipScroll.showsHorizontalScrollIndicator = NO;
    chipScroll.clipsToBounds = NO;
    [header addSubview:chipScroll];
    
    UIStackView *chipStack = [UIStackView new];
    chipStack.translatesAutoresizingMaskIntoConstraints = NO;
    chipStack.axis = UILayoutConstraintAxisHorizontal;
    chipStack.spacing = 10;
    [chipScroll addSubview:chipStack];
    
    NSArray<NSString *> *labels = @[@"All", @"Active", @"Low Sessions", @"No Recent Contact", @"Paused"];
    NSArray<UIImage *> *icons = @[
        [UIImage imageNamed:@"Logbook_1"] ?: [UIImage new],
        [UIImage imageNamed:@"Logbook_2"] ?: [UIImage new],
        [UIImage imageNamed:@"Logbook_3"] ?: [UIImage new],
        [UIImage imageNamed:@"Logbook_4"] ?: [UIImage new],
        [UIImage imageNamed:@"Logbook_5"] ?: [UIImage new]
    ];
    NSArray<NSNumber *> *variants = @[@(StatusPillVariantBlue), @(StatusPillVariantGreen), @(StatusPillVariantOrange), @(StatusPillVariantPurple), @(StatusPillVariantGray)];
    NSMutableArray *pills = [NSMutableArray array];
    for (NSInteger index = 0; index < labels.count; index++) {
        StatusPill *pill = [[StatusPill alloc] initWithLabel:labels[index] variant:[variants[index] integerValue] icon:icons[index]];
        pill.filterOption = YES;
        pill.tag = index;
        pill.userInteractionEnabled = YES;
        [pill addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(filterTapped:)]];
        [pill.heightAnchor constraintEqualToConstant:30].active = YES;
        [chipStack addArrangedSubview:pill];
        [pills addObject:pill];
    }
    self.rosterLensPills = pills;
    [self refreshFilterPills];
    
    [NSLayoutConstraint activateConstraints:@[
        [title.topAnchor constraintEqualToAnchor:header.topAnchor constant:8],
        [title.leadingAnchor constraintEqualToAnchor:header.leadingAnchor constant:24],
        [subtitle.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:3],
        [subtitle.leadingAnchor constraintEqualToAnchor:title.leadingAnchor],
        [self.sessionValueBadge.trailingAnchor constraintEqualToAnchor:header.trailingAnchor constant:-20],
        [self.sessionValueBadge.topAnchor constraintEqualToAnchor:header.topAnchor constant:14],
        [self.sessionValueBadge.heightAnchor constraintEqualToConstant:32],
        [title.trailingAnchor constraintLessThanOrEqualToAnchor:self.sessionValueBadge.leadingAnchor constant:-12],
        [subtitle.trailingAnchor constraintLessThanOrEqualToAnchor:self.sessionValueBadge.leadingAnchor constant:-12],
        
        [searchCard.topAnchor constraintEqualToAnchor:subtitle.bottomAnchor constant:16],
        [searchCard.leadingAnchor constraintEqualToAnchor:header.leadingAnchor constant:20],
        [searchCard.trailingAnchor constraintEqualToAnchor:header.trailingAnchor constant:-20],
        [searchCard.heightAnchor constraintEqualToConstant:48],
        [searchIcon.leadingAnchor constraintEqualToAnchor:searchCard.contentView.leadingAnchor],
        [searchIcon.centerYAnchor constraintEqualToAnchor:searchCard.contentView.centerYAnchor],
        [searchIcon.widthAnchor constraintEqualToConstant:18],
        [searchIcon.heightAnchor constraintEqualToConstant:18],
        [self.rosterSearchField.leadingAnchor constraintEqualToAnchor:searchIcon.trailingAnchor constant:12],
        [self.rosterSearchField.trailingAnchor constraintEqualToAnchor:searchCard.contentView.trailingAnchor],
        [self.rosterSearchField.centerYAnchor constraintEqualToAnchor:searchCard.contentView.centerYAnchor],
        
        [chipScroll.topAnchor constraintEqualToAnchor:searchCard.bottomAnchor constant:14],
        [chipScroll.leadingAnchor constraintEqualToAnchor:header.leadingAnchor],
        [chipScroll.trailingAnchor constraintEqualToAnchor:header.trailingAnchor],
        [chipScroll.heightAnchor constraintEqualToConstant:38],
        [chipStack.topAnchor constraintEqualToAnchor:chipScroll.contentLayoutGuide.topAnchor],
        [chipStack.leadingAnchor constraintEqualToAnchor:chipScroll.contentLayoutGuide.leadingAnchor constant:20],
        [chipStack.trailingAnchor constraintEqualToAnchor:chipScroll.contentLayoutGuide.trailingAnchor constant:-20],
        [chipStack.bottomAnchor constraintEqualToAnchor:chipScroll.contentLayoutGuide.bottomAnchor],
        [chipStack.heightAnchor constraintEqualToAnchor:chipScroll.frameLayoutGuide.heightAnchor]
    ]];
    [self refreshSessionValueBadge];
    
    return header;
}

- (void)refreshSessionValueBadge {
    NSInteger credits = [CoachorySessionPackValueBank sharedBank].availableSessionCredits;
    [self.sessionValueBadge updateCreditText:[NSString stringWithFormat:@"%ld", (long)credits]];
}

- (void)filterTapped:(UITapGestureRecognizer *)recognizer {
    self.rosterLensIndex = recognizer.view.tag;
    [self refreshFilterPills];
    [self reloadClients];
}

- (void)refreshFilterPills {
    for (StatusPill *pill in self.rosterLensPills) {
        pill.selected = pill.tag == self.rosterLensIndex;
    }
}

- (void)searchChanged:(UITextField *)field {
    self.query = field.text;
    [self reloadClients];
}

- (void)reloadClients {
    NSMutableArray *items = [NSMutableArray array];
    for (NSDictionary *client in [RosterVault sharedVault].clients) {
        NSArray *risks = [[RosterVault sharedVault] coachoryRiskLabelsForClient:client];
        BOOL include = YES;
        if (self.rosterLensIndex == 1) { include = [client[@"status"] isEqualToString:@"active"]; }
        if (self.rosterLensIndex == 2) { include = [risks containsObject:@"Low Sessions"]; }
        if (self.rosterLensIndex == 3) { include = [risks containsObject:@"No Recent Contact"]; }
        if (self.rosterLensIndex == 4) { include = [client[@"status"] isEqualToString:@"paused"]; }
        
        if (include && self.query.length > 0) {
            NSString *haystack = [NSString stringWithFormat:@"%@ %@ %@ %@", client[@"name"] ?: @"", client[@"source"] ?: @"", client[@"goal"] ?: @"", [client[@"tags"] componentsJoinedByString:@" "]];
            include = [haystack.lowercaseString containsString:self.query.lowercaseString];
        }
        if (include) { [items addObject:client]; }
    }
    self.rosterRows = items;
    [self.tableView reloadData];
    [self updateEmptyStateFooter];
}

- (void)updateEmptyStateFooter {
    if (self.rosterRows.count > 0) {
        self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.tableView.bounds.size.width, 12)];
        return;
    }
    
    BOOL hasAnyClient = [RosterVault sharedVault].clients.count > 0;
    self.tableView.tableFooterView = [self emptyStateFooterForFilteredResult:hasAnyClient];
}

- (UIView *)emptyStateFooterForFilteredResult:(BOOL)isFilteredEmpty {
    CGFloat width = MAX(self.tableView.bounds.size.width, self.view.bounds.size.width);
    UIView *footer = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 246)];
    footer.backgroundColor = UIColor.clearColor;
    
    GlassCard *card = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(0, 0, 0, 0)];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    card.cardCornerRadius = 16;
    card.backgroundColor = [UIColor colorWithWhite:1 alpha:0.48];
    card.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.46].CGColor;
    card.layer.shadowOpacity = 0.07;
    [footer addSubview:card];
    
    UIView *iconShell = [UIView new];
    iconShell.translatesAutoresizingMaskIntoConstraints = NO;
    iconShell.backgroundColor = [UIColor colorWithRed:0.89 green:0.93 blue:1.00 alpha:1.0];
    iconShell.layer.cornerRadius = 28;
    iconShell.clipsToBounds = YES;
    [card.contentView addSubview:iconShell];
    
    UIImageView *iconView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"Intake"]];
    iconView.translatesAutoresizingMaskIntoConstraints = NO;
    iconView.contentMode = UIViewContentModeScaleAspectFit;
    iconView.tintColor = [UIColor colorWithRed:0.08 green:0.47 blue:1.00 alpha:1.0];
    [iconShell addSubview:iconView];
    
    UILabel *titleLabel = [UILabel new];
    titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    titleLabel.text = isFilteredEmpty ? @"No matching clients" : @"No clients yet";
    titleLabel.textColor = [UIColor colorWithRed:0.02 green:0.12 blue:0.36 alpha:1.0];
    titleLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightSemibold];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    [card.contentView addSubview:titleLabel];
    
    UILabel *messageLabel = [UILabel new];
    messageLabel.translatesAutoresizingMaskIntoConstraints = NO;
    messageLabel.text = isFilteredEmpty ? @"Try another search or filter." : @"Tap + to add your first client.";
    messageLabel.textColor = [UIColor colorWithRed:0.46 green:0.51 blue:0.64 alpha:1.0];
    messageLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
    messageLabel.textAlignment = NSTextAlignmentCenter;
    messageLabel.numberOfLines = 0;
    [card.contentView addSubview:messageLabel];
    
    [NSLayoutConstraint activateConstraints:@[
        [card.topAnchor constraintEqualToAnchor:footer.topAnchor constant:28],
        [card.leadingAnchor constraintEqualToAnchor:footer.leadingAnchor constant:20],
        [card.trailingAnchor constraintEqualToAnchor:footer.trailingAnchor constant:-20],
        [card.heightAnchor constraintEqualToConstant:172],
        
        [iconShell.topAnchor constraintEqualToAnchor:card.contentView.topAnchor constant:24],
        [iconShell.centerXAnchor constraintEqualToAnchor:card.contentView.centerXAnchor],
        [iconShell.widthAnchor constraintEqualToConstant:56],
        [iconShell.heightAnchor constraintEqualToConstant:56],
        
        [iconView.centerXAnchor constraintEqualToAnchor:iconShell.centerXAnchor],
        [iconView.centerYAnchor constraintEqualToAnchor:iconShell.centerYAnchor],
        [iconView.widthAnchor constraintEqualToConstant:34],
        [iconView.heightAnchor constraintEqualToConstant:34],
        
        [titleLabel.topAnchor constraintEqualToAnchor:iconShell.bottomAnchor constant:15],
        [titleLabel.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor constant:20],
        [titleLabel.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor constant:-20],
        
        [messageLabel.topAnchor constraintEqualToAnchor:titleLabel.bottomAnchor constant:8],
        [messageLabel.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor constant:22],
        [messageLabel.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor constant:-22]
    ]];
    
    return footer;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.rosterRows.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *client = self.rosterRows[indexPath.row];
    NSDictionary *package = [[RosterVault sharedVault] activeSessionBankForClientId:client[@"id"]];
    NSArray *risks = [[RosterVault sharedVault] coachoryRiskLabelsForClient:client];
    StudentSignalCell *cell = [tableView dequeueReusableCellWithIdentifier:@"student" forIndexPath:indexPath];
    [cell configureWithClient:client package:package risks:risks];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 114;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    ClientDetailController *detail = [[ClientDetailController alloc] initWithClientId:self.rosterRows[indexPath.row][@"id"]];
    detail.hidesBottomBarWhenPushed = YES;
    [self.navigationController pushViewController:detail animated:YES];
}

- (void)installKeyboardDismissGesture {
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissKeyboard)];
    tap.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tap];
}

- (void)dismissKeyboard {
    [self.view endEditing:YES];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
