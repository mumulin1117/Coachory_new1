#import "PulseBoardController.h"
#import "AppBackground.h"
#import "GlassCard.h"
#import "RosterVault.h"
#import "CoachoryUI.h"
#import "CoachoryMovementCuePad.h"

@interface DashboardMetricView : UIView
@property (nonatomic) UILabel *valueLabel;
- (instancetype)initWithTitle:(NSString *)title color:(UIColor *)color;
- (instancetype)initWithTitle:(NSString *)title color:(UIColor *)color imageName:(NSString *)imageName;
@end

@implementation DashboardMetricView

- (instancetype)initWithTitle:(NSString *)title color:(UIColor *)color {
    return [self initWithTitle:title color:color imageName:nil];
}

- (instancetype)initWithTitle:(NSString *)title color:(UIColor *)color imageName:(NSString *)imageName {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        UIView *iconShell = [UIView new];
        iconShell.translatesAutoresizingMaskIntoConstraints = NO;
        iconShell.backgroundColor = imageName.length ? UIColor.clearColor : [color colorWithAlphaComponent:0.16];
        iconShell.layer.cornerRadius = imageName.length ? 0 : 23;
        iconShell.clipsToBounds = YES;
        [self addSubview:iconShell];
        
        UIImageView *iconImage = imageName.length ? [[UIImageView alloc] initWithImage:[UIImage imageNamed:imageName]] : nil;
        if (iconImage) {
            iconImage.translatesAutoresizingMaskIntoConstraints = NO;
            iconImage.contentMode = UIViewContentModeScaleAspectFit;
            [iconShell addSubview:iconImage];
        }
        
        UILabel *titleLabel = [UILabel new];
        titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
        titleLabel.text = title;
        titleLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightRegular];
        titleLabel.textColor = [CoachoryUI mutedInkColor];
        titleLabel.textAlignment = NSTextAlignmentCenter;
        titleLabel.numberOfLines = 2;
        titleLabel.lineBreakMode = NSLineBreakByWordWrapping;
        titleLabel.adjustsFontSizeToFitWidth = YES;
        titleLabel.minimumScaleFactor = 0.78;
        [self addSubview:titleLabel];
        
        self.valueLabel = [UILabel new];
        self.valueLabel.translatesAutoresizingMaskIntoConstraints = NO;
        self.valueLabel.text = @"0";
        self.valueLabel.font = [UIFont systemFontOfSize:23 weight:UIFontWeightMedium];
        self.valueLabel.textColor = color;
        self.valueLabel.textAlignment = NSTextAlignmentCenter;
        [self addSubview:self.valueLabel];
        
        [NSLayoutConstraint activateConstraints:@[
            [iconShell.topAnchor constraintEqualToAnchor:self.topAnchor],
            [iconShell.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
            [iconShell.widthAnchor constraintEqualToConstant:46],
            [iconShell.heightAnchor constraintEqualToConstant:46],
            [titleLabel.topAnchor constraintEqualToAnchor:iconShell.bottomAnchor constant:2],
            [titleLabel.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
            [titleLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
            [titleLabel.heightAnchor constraintGreaterThanOrEqualToConstant:28],
            [self.valueLabel.topAnchor constraintEqualToAnchor:iconShell.bottomAnchor constant:28],
            [self.valueLabel.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
            [self.valueLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor]
        ]];
        if (iconImage) {
            [NSLayoutConstraint activateConstraints:@[
                [iconImage.centerXAnchor constraintEqualToAnchor:iconShell.centerXAnchor],
                [iconImage.centerYAnchor constraintEqualToAnchor:iconShell.centerYAnchor],
                [iconImage.widthAnchor constraintEqualToConstant:36],
                [iconImage.heightAnchor constraintEqualToConstant:36]
            ]];
        }
    }
    return self;
}

@end

@interface PulseBoardController ()
@property (nonatomic) UIScrollView *scrollView;
@property (nonatomic) UIView *contentView;
@property (nonatomic) UIView *lastContentItem;
@property (nonatomic) NSDictionary *stats;
@property (nonatomic) NSArray<NSDictionary *> *activities;
@property (nonatomic) NSArray<DashboardMetricView *> *todayMetrics;
@property (nonatomic) NSArray<DashboardMetricView *> *weekMetrics;
@property (nonatomic) UIView *attentionGrid;
@property (nonatomic) GlassCard *activityCard;
@end

@implementation PulseBoardController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.navigationItem.title = @"";
    
    AppBackground *background = [AppBackground new];
    background.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:background];
    
    self.scrollView = [UIScrollView new];
    self.scrollView.translatesAutoresizingMaskIntoConstraints = NO;
    self.scrollView.showsVerticalScrollIndicator = NO;
    self.scrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    [self.view addSubview:self.scrollView];
    
    self.contentView = [UIView new];
    self.contentView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.scrollView addSubview:self.contentView];
    
    [NSLayoutConstraint activateConstraints:@[
        [background.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [background.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [background.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [background.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [self.scrollView.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [self.scrollView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.scrollView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.scrollView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [self.contentView.topAnchor constraintEqualToAnchor:self.scrollView.contentLayoutGuide.topAnchor constant:52],
        [self.contentView.leadingAnchor constraintEqualToAnchor:self.scrollView.frameLayoutGuide.leadingAnchor constant:12],
        [self.contentView.trailingAnchor constraintEqualToAnchor:self.scrollView.frameLayoutGuide.trailingAnchor constant:-12],
        [self.contentView.bottomAnchor constraintEqualToAnchor:self.scrollView.contentLayoutGuide.bottomAnchor constant:-96]
    ]];
    
    [self buildHeader];
    [self buildTodayCard];
    [self buildAttentionSection];
    [self buildWeekCard];
    [self buildActivitySection];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(reloadBoard) name:CoachoryLedgerDidPulseNotification object:nil];
    [self reloadBoard];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    [self reloadBoard];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

- (void)buildHeader {
    UIView *header = [UIView new];
    [self addContentItem:header spacing:0];
    
    UILabel *title = [self label:@"Coach Hub" size:34 weight:UIFontWeightSemibold color:[self navy]];
    [header addSubview:title];
    UILabel *subtitle = [self label:@"Track your coaching day" size:14 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    [header addSubview:subtitle];
    [NSLayoutConstraint activateConstraints:@[
        [header.heightAnchor constraintEqualToConstant:88],
        [title.leadingAnchor constraintEqualToAnchor:header.leadingAnchor constant:12],
        [title.topAnchor constraintEqualToAnchor:header.topAnchor constant:8],
        [title.trailingAnchor constraintLessThanOrEqualToAnchor:header.trailingAnchor constant:-12],
        [subtitle.leadingAnchor constraintEqualToAnchor:title.leadingAnchor],
        [subtitle.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:3],
        [subtitle.trailingAnchor constraintLessThanOrEqualToAnchor:header.trailingAnchor constant:-12]
    ]];
}

- (void)buildTodayCard {
    GlassCard *card = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(16, 16, 18, 16)];
    card.cardCornerRadius = 16;
    UIImageView *icon = [self regimenIconNamed:@"Regimen_1"];
    [card.contentView addSubview:icon];
    UILabel *title = [self label:@"Today Overview" size:17 weight:UIFontWeightSemibold color:[self navy]];
    [card.contentView addSubview:title];
    UIView *date = [self pill:[CoachoryUI compactDate:[RosterVault coachoryTodayString]] color:[self blue]];
    [card.contentView addSubview:date];
    
    UIView *row = [UIView new];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    [card.contentView addSubview:row];
    self.todayMetrics = [self addMetrics:@[
        @[@"Sessions\nToday", [self blue], @"Biome_1"],
        @[@"Completed", [self green], @"Biome_2"],
        @[@"Pending", [self orange], @"Biome_3"],
        @[@"Check-ins", [self purple], @"Habit_7"]
    ] toRow:row];
    
    [NSLayoutConstraint activateConstraints:@[
        [icon.topAnchor constraintEqualToAnchor:card.contentView.topAnchor],
        [icon.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [icon.widthAnchor constraintEqualToConstant:28],
        [icon.heightAnchor constraintEqualToConstant:28],
        [title.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:10],
        [title.centerYAnchor constraintEqualToAnchor:icon.centerYAnchor],
        [date.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [date.centerYAnchor constraintEqualToAnchor:icon.centerYAnchor],
        [row.topAnchor constraintEqualToAnchor:icon.bottomAnchor constant:12],
        [row.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor constant:-10],
        [row.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor constant:10],
        [row.heightAnchor constraintEqualToConstant:99],
        [row.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor]
    ]];
    [self addContentItem:card spacing:14];
}

- (void)buildAttentionSection {
    UIView *header = [self sectionHeader:@"Needs Attention" imageName:@"Regimen_2"];
    [self addContentItem:header spacing:20];
    
    self.attentionGrid = [UIView new];
    self.attentionGrid.translatesAutoresizingMaskIntoConstraints = NO;
    self.attentionGrid.backgroundColor = UIColor.clearColor;
    [self addContentItem:self.attentionGrid spacing:6];
    [self.attentionGrid.heightAnchor constraintEqualToConstant:132].active = YES;
}

- (void)buildWeekCard {
    GlassCard *card = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(16, 16, 18, 16)];
    card.cardCornerRadius = 16;
    UIImageView *icon = [self regimenIconNamed:@"Regimen_3"];
    [card.contentView addSubview:icon];
    UILabel *title = [self label:@"This Week" size:17 weight:UIFontWeightSemibold color:[self navy]];
    [card.contentView addSubview:title];
    UIView *range = [self pill:@"This week" color:[self blue]];
    [card.contentView addSubview:range];
    UIView *row = [UIView new];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    [card.contentView addSubview:row];
    self.weekMetrics = [self addMetrics:@[
        @[@"Sessions", [self blue], @"Coaching_1"],
        @[@"Completed", [self green], @"Coaching_2"],
        @[@"New Clients", [self purple], @"Coaching_3"],
        @[@"Session Renewals", [self orange], @"Coaching_4"]
    ] toRow:row];
    
    [NSLayoutConstraint activateConstraints:@[
        [icon.topAnchor constraintEqualToAnchor:card.contentView.topAnchor],
        [icon.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [icon.widthAnchor constraintEqualToConstant:28],
        [icon.heightAnchor constraintEqualToConstant:28],
        [title.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:10],
        [title.centerYAnchor constraintEqualToAnchor:icon.centerYAnchor],
        [range.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [range.centerYAnchor constraintEqualToAnchor:icon.centerYAnchor],
        [row.topAnchor constraintEqualToAnchor:icon.bottomAnchor constant:12],
        [row.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor constant:-10],
        [row.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor constant:10],
        [row.heightAnchor constraintEqualToConstant:99],
        [row.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor]
    ]];
    [self addContentItem:card spacing:20];
}

- (void)buildActivitySection {
    UIView *header = [self sectionHeader:@"Recent Activity" imageName:@"Regimen_4"];
    [self addContentItem:header spacing:20];
    self.activityCard = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(0, 16, 0, 16)];
    self.activityCard.cardCornerRadius = 16;
    [self addContentItem:self.activityCard spacing:8];
    [self.activityCard.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor].active = YES;
}

- (NSArray<DashboardMetricView *> *)addMetrics:(NSArray<NSArray *> *)items toRow:(UIView *)row {
    NSMutableArray *metrics = [NSMutableArray array];
    UIView *previous = nil;
    for (NSArray *item in items) {
        NSString *imageName = item.count > 2 ? item[2] : nil;
        DashboardMetricView *metric = [[DashboardMetricView alloc] initWithTitle:item[0] color:item[1] imageName:imageName];
        [row addSubview:metric];
        [metrics addObject:metric];
        [NSLayoutConstraint activateConstraints:@[
            [metric.topAnchor constraintEqualToAnchor:row.topAnchor],
            [metric.bottomAnchor constraintEqualToAnchor:row.bottomAnchor]
        ]];
        if (previous) {
            UIView *line = [self verticalDivider];
            [row addSubview:line];
            [NSLayoutConstraint activateConstraints:@[
                [line.leadingAnchor constraintEqualToAnchor:previous.trailingAnchor],
                [line.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
                [line.widthAnchor constraintEqualToConstant:0.5],
                [line.heightAnchor constraintEqualToConstant:92],
                [metric.leadingAnchor constraintEqualToAnchor:line.trailingAnchor],
                [metric.widthAnchor constraintEqualToAnchor:previous.widthAnchor]
            ]];
        } else {
            [metric.leadingAnchor constraintEqualToAnchor:row.leadingAnchor].active = YES;
        }
        previous = metric;
    }
    [previous.trailingAnchor constraintEqualToAnchor:row.trailingAnchor].active = YES;
    return metrics;
}

- (void)reloadBoard {
    [[RosterVault sharedVault] weaveAutomaticCheckIns];
    self.stats = [[RosterVault sharedVault] coachHubPulseStats];
    self.activities = [[RosterVault sharedVault] coachHubRecentPulse];
    [self updateMetricValues:self.todayMetrics keys:@[@"sessionsToday", @"completedToday", @"pendingToday", @"followUpsToday"]];
    [self updateMetricValues:self.weekMetrics keys:@[@"sessionsWeek", @"completedWeek", @"newClientsWeek", @"renewalFollowUpsWeek"]];
    [self rebuildAttentionGrid];
    [self rebuildActivityList];
}

- (void)updateMetricValues:(NSArray<DashboardMetricView *> *)views keys:(NSArray<NSString *> *)keys {
    for (NSInteger index = 0; index < views.count; index++) {
        views[index].valueLabel.text = [NSString stringWithFormat:@"%@", self.stats[keys[index]] ?: @0];
    }
}

- (void)rebuildAttentionGrid {
    for (UIView *view in self.attentionGrid.subviews) { [view removeFromSuperview]; }
    NSArray *items = @[
        @[@"Low Sessions", @"lowSessionClients", [self orange], @"Training_1"],
        @[@"Sessions Expiring", @"packageExpiringClients", [self orange], @"Training_2"],
        @[@"No Recent Session", @"noRecentSessionClients", [self purple], @"Training_3"],
        @[@"No Recent Contact", @"noRecentContactClients", [self blue], @"Training_4"]
    ];
    UIView *previous = nil;
    for (NSInteger index = 0; index < items.count; index++) {
        UIView *card = [self attentionCardWithTitle:items[index][0] value:[NSString stringWithFormat:@"%@", self.stats[items[index][1]] ?: @0] color:items[index][2] imageName:items[index][3]];
        [self.attentionGrid addSubview:card];
        [NSLayoutConstraint activateConstraints:@[
            [card.topAnchor constraintEqualToAnchor:self.attentionGrid.topAnchor],
            [card.bottomAnchor constraintEqualToAnchor:self.attentionGrid.bottomAnchor],
            [card.heightAnchor constraintEqualToConstant:132]
        ]];
        if (previous) {
            [NSLayoutConstraint activateConstraints:@[
                [card.leadingAnchor constraintEqualToAnchor:previous.trailingAnchor constant:10],
                [card.widthAnchor constraintEqualToAnchor:previous.widthAnchor]
            ]];
        } else {
            [card.leadingAnchor constraintEqualToAnchor:self.attentionGrid.leadingAnchor].active = YES;
        }
        previous = card;
    }
    [previous.trailingAnchor constraintEqualToAnchor:self.attentionGrid.trailingAnchor].active = YES;
}

- (UIView *)attentionCardWithTitle:(NSString *)title value:(NSString *)value color:(UIColor *)color imageName:(NSString *)imageName {
    UIView *card = [UIView new];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    card.backgroundColor = [UIColor colorWithWhite:1 alpha:0.60];
    card.layer.cornerRadius = 14;
    card.layer.cornerCurve = kCACornerCurveContinuous;
    card.layer.borderWidth = 1;
    card.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.52].CGColor;
    card.layer.shadowColor = [UIColor colorWithRed:0.24 green:0.34 blue:0.64 alpha:1].CGColor;
    card.layer.shadowOpacity = 0.08;
    card.layer.shadowRadius = 12;
    card.layer.shadowOffset = CGSizeMake(0, 7);
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage imageNamed:imageName]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.contentMode = UIViewContentModeScaleAspectFit;
    [card addSubview:icon];
    UILabel *label = [self label:title size:12 weight:UIFontWeightRegular color:[self navy]];
    label.textAlignment = NSTextAlignmentCenter;
    label.numberOfLines = 2;
    [card addSubview:label];
    UILabel *number = [self label:value size:23 weight:UIFontWeightMedium color:color];
    number.textAlignment = NSTextAlignmentCenter;
    [card addSubview:number];
    [NSLayoutConstraint activateConstraints:@[
        [icon.topAnchor constraintEqualToAnchor:card.topAnchor constant:18],
        [icon.centerXAnchor constraintEqualToAnchor:card.centerXAnchor],
        [icon.widthAnchor constraintEqualToConstant:24],
        [icon.heightAnchor constraintEqualToConstant:24],
        [label.topAnchor constraintEqualToAnchor:icon.bottomAnchor constant:12],
        [label.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:8],
        [label.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-8],
        [number.topAnchor constraintEqualToAnchor:label.bottomAnchor constant:8],
        [number.leadingAnchor constraintEqualToAnchor:card.leadingAnchor],
        [number.trailingAnchor constraintEqualToAnchor:card.trailingAnchor]
    ]];
    return card;
}

- (void)rebuildActivityList {
    for (UIView *view in self.activityCard.contentView.subviews) { [view removeFromSuperview]; }
    UIView *previous = nil;
    NSArray *items = [self.activities subarrayWithRange:NSMakeRange(0, MIN(self.activities.count, 3))];
    if (items.count == 0) {
        UILabel *empty = [self label:@"No recent activity yet" size:13 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
        [self.activityCard.contentView addSubview:empty];
        [NSLayoutConstraint activateConstraints:@[
            [empty.topAnchor constraintEqualToAnchor:self.activityCard.contentView.topAnchor constant:22],
            [empty.leadingAnchor constraintEqualToAnchor:self.activityCard.contentView.leadingAnchor],
            [empty.bottomAnchor constraintEqualToAnchor:self.activityCard.contentView.bottomAnchor constant:-22]
        ]];
        return;
    }
    for (NSInteger index = 0; index < items.count; index++) {
        UIView *row = [self activityRow:items[index] index:index];
        [self.activityCard.contentView addSubview:row];
        [NSLayoutConstraint activateConstraints:@[
            [row.leadingAnchor constraintEqualToAnchor:self.activityCard.contentView.leadingAnchor],
            [row.trailingAnchor constraintEqualToAnchor:self.activityCard.contentView.trailingAnchor],
            [row.heightAnchor constraintEqualToConstant:68],
            [row.topAnchor constraintEqualToAnchor:previous ? previous.bottomAnchor : self.activityCard.contentView.topAnchor]
        ]];
        if (index == items.count - 1) {
            [row.bottomAnchor constraintEqualToAnchor:self.activityCard.contentView.bottomAnchor].active = YES;
        } else {
            UIView *line = [self divider];
            [self.activityCard.contentView addSubview:line];
            [NSLayoutConstraint activateConstraints:@[
                [line.leadingAnchor constraintEqualToAnchor:self.activityCard.contentView.leadingAnchor],
                [line.trailingAnchor constraintEqualToAnchor:self.activityCard.contentView.trailingAnchor],
                [line.topAnchor constraintEqualToAnchor:row.bottomAnchor],
                [line.heightAnchor constraintEqualToConstant:0.5]
            ]];
        }
        previous = row;
    }
}

- (UIView *)activityRow:(NSDictionary *)item index:(NSInteger)index {
    UIView *row = [UIView new];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    UIColor *color = [self colorForActivity:item fallbackIndex:index];
    UIImageView *avatar = [self intakeAvatarWithSize:42 radius:21 fallbackColor:color];
    [row addSubview:avatar];
    UILabel *title = [self label:@"" size:13 weight:UIFontWeightRegular color:[self navy]];
    title.attributedText = [self attributedActivityTitle:item[@"title"] ?: @"Activity"];
    [row addSubview:title];
    UILabel *detail = [self label:item[@"detail"] ?: @"" size:11 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    [row addSubview:detail];
    UIImageView *status = [self activityStatusIconForItem:item color:color];
    [row addSubview:status];
    [NSLayoutConstraint activateConstraints:@[
        [avatar.leadingAnchor constraintEqualToAnchor:row.leadingAnchor],
        [avatar.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [avatar.widthAnchor constraintEqualToConstant:42],
        [avatar.heightAnchor constraintEqualToConstant:42],
        [title.leadingAnchor constraintEqualToAnchor:avatar.trailingAnchor constant:14],
        [title.topAnchor constraintEqualToAnchor:row.topAnchor constant:15],
        [title.trailingAnchor constraintLessThanOrEqualToAnchor:status.leadingAnchor constant:-12],
        [detail.leadingAnchor constraintEqualToAnchor:title.leadingAnchor],
        [detail.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:6],
        [status.trailingAnchor constraintEqualToAnchor:row.trailingAnchor],
        [status.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [status.widthAnchor constraintEqualToConstant:44],
        [status.heightAnchor constraintEqualToConstant:44]
    ]];
    return row;
}

- (NSAttributedString *)attributedActivityTitle:(NSString *)text {
    NSString *name = text;
    NSString *action = @"";
    NSString *subject = @"";
    UIColor *subjectColor = [self blue];
    
    NSArray *rules = @[
        @{[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"tNolkpeAn"]: @" completed ", @"action": @" completed ", @"color": [self blue]},
        @{[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"tNolkpeAn"]: @" scheduled ", @"action": @" scheduled ", @"color": [self orange]},
        @{[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"tNolkpeAn"]: @" cancelled ", @"action": @" cancelled ", @"color": [self red]},
        @{[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"tNolkpeAn"]: @" added ", @"action": @" added ", @"color": [self purple]}
    ];
    for (NSDictionary *rule in rules) {
        NSString *token = rule[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"tNolkpeAn"]];
        NSRange range = [text rangeOfString:token];
        if (range.location != NSNotFound) {
            name = [text substringToIndex:range.location];
            action = rule[@"action"];
            subject = [text substringFromIndex:range.location + range.length];
            subjectColor = rule[@"color"];
            break;
        }
    }
    if (action.length == 0) {
        NSRange joinedRange = [text rangeOfString:@" joined"];
        if (joinedRange.location != NSNotFound) {
            name = [text substringToIndex:joinedRange.location];
            action = @" joined";
            subject = @"";
        }
    }
    
    NSMutableAttributedString *result = [NSMutableAttributedString new];
    NSDictionary *nameAttrs = @{
        NSFontAttributeName: [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold],
        NSForegroundColorAttributeName: [self navy]
    };
    NSDictionary *actionAttrs = @{
        NSFontAttributeName: [UIFont systemFontOfSize:13 weight:UIFontWeightRegular],
        NSForegroundColorAttributeName: [CoachoryUI mutedInkColor]
    };
    NSDictionary *subjectAttrs = @{
        NSFontAttributeName: [UIFont systemFontOfSize:13 weight:UIFontWeightRegular],
        NSForegroundColorAttributeName: subjectColor
    };
    [result appendAttributedString:[[NSAttributedString alloc] initWithString:name attributes:nameAttrs]];
    if (action.length) {
        [result appendAttributedString:[[NSAttributedString alloc] initWithString:action attributes:actionAttrs]];
    }
    if (subject.length) {
        [result appendAttributedString:[[NSAttributedString alloc] initWithString:subject attributes:subjectAttrs]];
    }
    return result;
}

- (UIColor *)colorForActivity:(NSDictionary *)item fallbackIndex:(NSInteger)index {
    NSString *status = item[@"status"];
    NSString *type = item[@"type"];
    if ([status isEqualToString:@"completed"] || [status isEqualToString:@"contacted"]) { return [self green]; }
    if ([status isEqualToString:@"cancelled"] || [status isEqualToString:@"closed"]) { return [self red]; }
    if ([type isEqualToString:@"checkInCreated"]) { return [self purple]; }
    if ([type isEqualToString:@"clientCreated"]) { return [self blue]; }
    NSArray *colors = @[[self green], [self orange], [self purple], [self red]];
    return colors[index % colors.count];
}

- (UIImageView *)activityStatusIconForItem:(NSDictionary *)item color:(UIColor *)color {
    NSString *imageName = [self imageNameForActivityType:item[@"type"]];
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage imageNamed:imageName]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.contentMode = UIViewContentModeScaleAspectFit;
    icon.backgroundColor = icon.image ? UIColor.clearColor : [color colorWithAlphaComponent:0.16];
    icon.layer.cornerRadius = icon.image ? 0 : 14;
    icon.clipsToBounds = YES;
    return icon;
}

- (UIImageView *)intakeAvatarWithSize:(CGFloat)size radius:(CGFloat)radius fallbackColor:(UIColor *)color {
    UIImageView *avatar = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"Intake"]];
    avatar.translatesAutoresizingMaskIntoConstraints = NO;
    avatar.contentMode = UIViewContentModeScaleAspectFill;
    avatar.backgroundColor = [color colorWithAlphaComponent:0.16];
    avatar.layer.cornerRadius = radius;
    avatar.clipsToBounds = YES;
    return avatar;
}

- (NSString *)imageNameForActivityType:(NSString *)type {
    if ([type isEqualToString:@"clientCreated"]) { return @"Nutrition_1"; }
    if ([type isEqualToString:@"checkInCreated"]) { return @"Nutrition_2"; }
    if ([type isEqualToString:@"sessionStatus"]) { return @"Nutrition_3"; }
    return @"";
}

- (UIView *)sectionHeader:(NSString *)title imageName:(NSString *)imageName {
    UIView *header = [UIView new];
    header.translatesAutoresizingMaskIntoConstraints = NO;
    UIImageView *icon = [self regimenIconNamed:imageName];
    [header addSubview:icon];
    UILabel *label = [self label:title size:17 weight:UIFontWeightSemibold color:[self navy]];
    [header addSubview:label];
    [NSLayoutConstraint activateConstraints:@[
        [header.heightAnchor constraintEqualToConstant:38],
        [icon.leadingAnchor constraintEqualToAnchor:header.leadingAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:header.centerYAnchor],
        [icon.widthAnchor constraintEqualToConstant:30],
        [icon.heightAnchor constraintEqualToConstant:30],
        [label.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:10],
        [label.centerYAnchor constraintEqualToAnchor:icon.centerYAnchor],
        [label.trailingAnchor constraintLessThanOrEqualToAnchor:header.trailingAnchor]
    ]];
    return header;
}

- (void)addContentItem:(UIView *)item spacing:(CGFloat)spacing {
    item.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:item];
    NSLayoutYAxisAnchor *top = self.lastContentItem ? self.lastContentItem.bottomAnchor : self.contentView.topAnchor;
    [NSLayoutConstraint activateConstraints:@[
        [item.topAnchor constraintEqualToAnchor:top constant:(self.lastContentItem ? spacing : 0)],
        [item.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor],
        [item.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor]
    ]];
    self.lastContentItem = item;
}

- (UIView *)pill:(NSString *)text color:(UIColor *)color {
    UIView *pill = [UIView new];
    pill.translatesAutoresizingMaskIntoConstraints = NO;
    pill.backgroundColor = [color colorWithAlphaComponent:0.10];
    pill.layer.cornerRadius = 14;
    pill.clipsToBounds = YES;
    
    UIView *content = [UIView new];
    content.translatesAutoresizingMaskIntoConstraints = NO;
    [pill addSubview:content];
    
    UIImageView *icon = [UIImageView new];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.image = [UIImage imageNamed:@"Compound"];
    icon.contentMode = UIViewContentModeScaleAspectFit;
    [content addSubview:icon];
    
    UILabel *label = [UILabel new];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.text = text;
    label.textColor = color;
    label.textAlignment = NSTextAlignmentCenter;
    label.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    [content addSubview:label];
    
    [NSLayoutConstraint activateConstraints:@[
        [content.centerXAnchor constraintEqualToAnchor:pill.centerXAnchor],
        [content.centerYAnchor constraintEqualToAnchor:pill.centerYAnchor],
        [content.leadingAnchor constraintGreaterThanOrEqualToAnchor:pill.leadingAnchor constant:10],
        [content.trailingAnchor constraintLessThanOrEqualToAnchor:pill.trailingAnchor constant:-10],
        [icon.leadingAnchor constraintEqualToAnchor:content.leadingAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:content.centerYAnchor],
        [icon.widthAnchor constraintEqualToConstant:12],
        [icon.heightAnchor constraintEqualToConstant:12],
        [label.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:5],
        [label.trailingAnchor constraintEqualToAnchor:content.trailingAnchor],
        [label.centerYAnchor constraintEqualToAnchor:content.centerYAnchor],
        [content.topAnchor constraintEqualToAnchor:icon.topAnchor],
        [content.bottomAnchor constraintEqualToAnchor:icon.bottomAnchor]
    ]];
    
    [pill.heightAnchor constraintEqualToConstant:28].active = YES;
    [pill.widthAnchor constraintGreaterThanOrEqualToConstant:96].active = YES;
    return pill;
}

- (UILabel *)label:(NSString *)text size:(CGFloat)size weight:(UIFontWeight)weight color:(UIColor *)color {
    UILabel *label = [UILabel new];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.text = text;
    label.font = [UIFont systemFontOfSize:size weight:weight];
    label.textColor = color;
    label.adjustsFontSizeToFitWidth = YES;
    label.minimumScaleFactor = 0.75;
    return label;
}

- (UIImageView *)iconBlock:(UIColor *)color size:(CGFloat)size radius:(CGFloat)radius {
    UIImageView *icon = [UIImageView new];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.backgroundColor = [color colorWithAlphaComponent:0.16];
    icon.layer.cornerRadius = radius;
    icon.clipsToBounds = YES;
    return icon;
}

- (UIImageView *)regimenIconNamed:(NSString *)imageName {
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage imageNamed:imageName]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.contentMode = UIViewContentModeScaleAspectFit;
    icon.clipsToBounds = YES;
    return icon;
}

- (UIView *)divider {
    UIView *line = [UIView new];
    line.translatesAutoresizingMaskIntoConstraints = NO;
    line.backgroundColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.90 alpha:0.42];
    return line;
}

- (UIView *)verticalDivider {
    UIView *line = [UIView new];
    line.translatesAutoresizingMaskIntoConstraints = NO;
    line.backgroundColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.90 alpha:0.42];
    return line;
}

- (UIColor *)navy { return [UIColor colorWithRed:0.02 green:0.12 blue:0.36 alpha:1.0]; }
- (UIColor *)blue { return [UIColor colorWithRed:0.08 green:0.47 blue:1.0 alpha:1.0]; }
- (UIColor *)green { return [UIColor colorWithRed:0.10 green:0.73 blue:0.44 alpha:1.0]; }
- (UIColor *)orange { return [UIColor colorWithRed:1.00 green:0.48 blue:0.10 alpha:1.0]; }
- (UIColor *)purple { return [UIColor colorWithRed:0.48 green:0.30 blue:1.0 alpha:1.0]; }
- (UIColor *)red { return [UIColor colorWithRed:1.0 green:0.23 blue:0.23 alpha:1.0]; }

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
