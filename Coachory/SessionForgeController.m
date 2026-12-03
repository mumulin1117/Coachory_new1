#import "SessionForgeController.h"
#import "AppBackground.h"
#import "GlassCard.h"
#import "RosterVault.h"
#import "CoachoryUI.h"
#import "SessionEditController.h"
#import "SessionDetailController.h"

@interface SessionPulseMetric : UIView
@property (nonatomic) UILabel *valueLabel;
- (instancetype)initWithTitle:(NSString *)title color:(UIColor *)color imageName:(NSString *)imageName;
@end

@implementation SessionPulseMetric

- (instancetype)initWithTitle:(NSString *)title color:(UIColor *)color imageName:(NSString *)imageName {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        UIView *iconShell = [UIView new];
        iconShell.translatesAutoresizingMaskIntoConstraints = NO;
        iconShell.backgroundColor = [color colorWithAlphaComponent:0.16];
        iconShell.layer.cornerRadius = 18;
        iconShell.clipsToBounds = YES;
        [self addSubview:iconShell];
        
        UIImageView *icon = [UIImageView new];
        icon.translatesAutoresizingMaskIntoConstraints = NO;
        icon.image = [UIImage imageNamed:imageName];
        icon.contentMode = UIViewContentModeScaleAspectFit;
        [iconShell addSubview:icon];
        
        UILabel *titleLabel = [UILabel new];
        titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
        titleLabel.text = title;
        titleLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightRegular];
        titleLabel.textColor = [CoachoryUI mutedInkColor];
        titleLabel.textAlignment = NSTextAlignmentCenter;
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
            [iconShell.widthAnchor constraintEqualToConstant:36],
            [iconShell.heightAnchor constraintEqualToConstant:36],
            [icon.centerXAnchor constraintEqualToAnchor:iconShell.centerXAnchor],
            [icon.centerYAnchor constraintEqualToAnchor:iconShell.centerYAnchor],
            [icon.widthAnchor constraintEqualToConstant:36],
            [icon.heightAnchor constraintEqualToConstant:36],
            [titleLabel.topAnchor constraintEqualToAnchor:iconShell.bottomAnchor constant:12],
            [titleLabel.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
            [titleLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
            [titleLabel.heightAnchor constraintEqualToConstant:16],
            [self.valueLabel.topAnchor constraintEqualToAnchor:self.topAnchor constant:66],
            [self.valueLabel.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
            [self.valueLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
            [self.valueLabel.heightAnchor constraintEqualToConstant:32]
        ]];
    }
    return self;
}

@end

@interface SessionForgeController ()
@property (nonatomic) UIScrollView *scrollView;
@property (nonatomic) UIView *contentView;
@property (nonatomic) UIView *lastContentItem;
@property (nonatomic) NSInteger selectedScope;
@property (nonatomic) NSArray<NSDictionary *> *coachoryVisibleRows;
@property (nonatomic) NSArray<NSDictionary *> *coachoryUpcomingRows;
@property (nonatomic) NSArray<UIButton *> *scopeButtons;
@property (nonatomic) NSArray<SessionPulseMetric *> *metricViews;
@property (nonatomic) GlassCard *scheduleCard;
@property (nonatomic) GlassCard *upcomingCard;
@end

@implementation SessionForgeController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.navigationItem.title = @"";
    self.selectedScope = 0;
    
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
        [self.contentView.bottomAnchor constraintEqualToAnchor:self.scrollView.contentLayoutGuide.bottomAnchor constant:-112]
    ]];
    
    [self buildHeader];
    [self buildStatsCard];
    [self buildScopeBar];
    [self buildSections];
    [self buildAddButton];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(reloadSessions) name:CoachoryLedgerDidPulseNotification object:nil];
    [self reloadSessions];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    [self reloadSessions];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

- (void)buildHeader {
    UIView *header = [UIView new];
    [self addContentItem:header spacing:0];
    
    UILabel *title = [self label:@"Sessions" size:34 weight:UIFontWeightSemibold color:[self navy]];
    [header addSubview:title];
    UILabel *subtitle = [self label:@"Manage your coaching schedule" size:14 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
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

- (void)buildStatsCard {
    GlassCard *card = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(16, 16, 18, 16)];
    card.cardCornerRadius = 16;
    
    UIImageView *icon = [self iconBlock:[self blue] size:28 radius:14];
    icon.image = [UIImage imageNamed:@"Plyomet_1"];
    icon.backgroundColor = UIColor.clearColor;
    icon.layer.cornerRadius = 0;
    icon.contentMode = UIViewContentModeScaleAspectFit;
    [card.contentView addSubview:icon];
    UILabel *title = [self label:@"Today's Sessions" size:17 weight:UIFontWeightSemibold color:[self navy]];
    [card.contentView addSubview:title];
    UIView *date = [self pill:[CoachoryUI compactDate:[RosterVault coachoryTodayString]] color:[self blue]];
    [card.contentView addSubview:date];
    
    UIView *metricRow = [UIView new];
    metricRow.translatesAutoresizingMaskIntoConstraints = NO;
    [card.contentView addSubview:metricRow];
    
    NSArray *items = @[
        @[@"Total", [self blue], @"Biome_1"],
        @[@"Completed", [self green], @"Biome_2"],
        @[@"Upcoming", [self orange], @"Biome_3"],
        @[@"Cancelled", [self purple], @"Biome_4"]
    ];
    NSMutableArray *metrics = [NSMutableArray array];
    UIView *previous = nil;
    for (NSArray *item in items) {
        SessionPulseMetric *metric = [[SessionPulseMetric alloc] initWithTitle:item[0] color:item[1] imageName:item[2]];
        [metricRow addSubview:metric];
        [metrics addObject:metric];
        [NSLayoutConstraint activateConstraints:@[
            [metric.topAnchor constraintEqualToAnchor:metricRow.topAnchor],
            [metric.bottomAnchor constraintEqualToAnchor:metricRow.bottomAnchor]
        ]];
        if (previous) {
            UIView *line = [self verticalDivider];
            [metricRow addSubview:line];
            [NSLayoutConstraint activateConstraints:@[
                [line.leadingAnchor constraintEqualToAnchor:previous.trailingAnchor],
                [line.centerYAnchor constraintEqualToAnchor:metricRow.centerYAnchor],
                [line.widthAnchor constraintEqualToConstant:0.5],
                [line.heightAnchor constraintEqualToConstant:92],
                [metric.leadingAnchor constraintEqualToAnchor:line.trailingAnchor],
                [metric.widthAnchor constraintEqualToAnchor:previous.widthAnchor]
            ]];
        } else {
            [metric.leadingAnchor constraintEqualToAnchor:metricRow.leadingAnchor].active = YES;
        }
        previous = metric;
    }
    [previous.trailingAnchor constraintEqualToAnchor:metricRow.trailingAnchor].active = YES;
    self.metricViews = metrics;
    
    [NSLayoutConstraint activateConstraints:@[
        [icon.topAnchor constraintEqualToAnchor:card.contentView.topAnchor],
        [icon.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [icon.widthAnchor constraintEqualToConstant:28],
        [icon.heightAnchor constraintEqualToConstant:28],
        [title.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:10],
        [title.centerYAnchor constraintEqualToAnchor:icon.centerYAnchor],
        [date.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [date.centerYAnchor constraintEqualToAnchor:icon.centerYAnchor],
        [metricRow.topAnchor constraintEqualToAnchor:icon.bottomAnchor constant:22],
        [metricRow.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor constant:-10],
        [metricRow.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor constant:10],
        [metricRow.heightAnchor constraintEqualToConstant:98],
        [metricRow.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor]
    ]];
    [self addContentItem:card spacing:14];
}

- (void)buildScopeBar {
    UIView *container = [UIView new];
    container.translatesAutoresizingMaskIntoConstraints = NO;
    container.backgroundColor = [UIColor colorWithWhite:1 alpha:0.62];
    container.layer.cornerRadius = 14;
    container.layer.cornerCurve = kCACornerCurveContinuous;
    container.layer.shadowColor = [UIColor colorWithRed:0.24 green:0.34 blue:0.64 alpha:1].CGColor;
    container.layer.shadowOpacity = 0.10;
    container.layer.shadowRadius = 12;
    container.layer.shadowOffset = CGSizeMake(0, 6);
    NSArray *titles = @[@"Today", @"This Week", @"All"];
    NSMutableArray *buttons = [NSMutableArray array];
    UIButton *previous = nil;
    for (NSInteger index = 0; index < titles.count; index++) {
        UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
        button.translatesAutoresizingMaskIntoConstraints = NO;
        button.tag = index;
        button.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
        [button setTitle:titles[index] forState:UIControlStateNormal];
        [button addTarget:self action:@selector(scopeTapped:) forControlEvents:UIControlEventTouchUpInside];
        [container addSubview:button];
        [buttons addObject:button];
        [NSLayoutConstraint activateConstraints:@[
            [button.topAnchor constraintEqualToAnchor:container.topAnchor constant:5],
            [button.bottomAnchor constraintEqualToAnchor:container.bottomAnchor constant:-5]
        ]];
        if (previous) {
            [NSLayoutConstraint activateConstraints:@[
                [button.leadingAnchor constraintEqualToAnchor:previous.trailingAnchor],
                [button.widthAnchor constraintEqualToAnchor:previous.widthAnchor]
            ]];
        } else {
            [button.leadingAnchor constraintEqualToAnchor:container.leadingAnchor constant:5].active = YES;
        }
        previous = button;
    }
    [previous.trailingAnchor constraintEqualToAnchor:container.trailingAnchor constant:-5].active = YES;
    self.scopeButtons = buttons;
    [self addContentItem:container spacing:18];
    [container.heightAnchor constraintEqualToConstant:52].active = YES;
}

- (void)buildSections {
    [self addSectionHeader:@"Today Schedule" color:[self purple] imageName:@"Plyomet_2" spacing:20];
    self.scheduleCard = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(0, 16, 0, 16)];
    self.scheduleCard.cardCornerRadius = 16;
    [self addContentItem:self.scheduleCard spacing:8];
    
    [self addSectionHeader:@"Upcoming" color:[self purple] imageName:@"Plyomet_3" spacing:20];
    self.upcomingCard = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(0, 16, 0, 16)];
    self.upcomingCard.cardCornerRadius = 16;
    [self addContentItem:self.upcomingCard spacing:8];
}

- (void)buildAddButton {
    [self.lastContentItem.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor].active = YES;
    
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    button.imageView.contentMode = UIViewContentModeScaleAspectFit;
    UIImage *icon = [[UIImage imageNamed:@"Surplus"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    [button setImage:icon forState:UIControlStateNormal];
    [button addTarget:self action:@selector(addSession) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:button];
    [NSLayoutConstraint activateConstraints:@[
        [button.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-16],
        [button.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor constant:-98],
        [button.widthAnchor constraintEqualToConstant:48],
        [button.heightAnchor constraintEqualToConstant:48]
    ]];
}

- (void)reloadSessions {
    NSMutableArray *visible = [NSMutableArray array];
    NSMutableArray *upcoming = [NSMutableArray array];
    for (NSDictionary *session in [RosterVault sharedVault].sessions) {
        BOOL isToday = [RosterVault coachoryIsDateStringToday:session[@"date"]];
        BOOL include = self.selectedScope == 2;
        if (self.selectedScope == 0) { include = isToday; }
        if (self.selectedScope == 1) { include = [RosterVault coachoryIsDateStringThisWeek:session[@"date"]]; }
        if (include) { [visible addObject:session]; }
        if ([RosterVault coachoryDaysSinceDateString:session[@"date"]] < 0) { [upcoming addObject:session]; }
    }
    self.coachoryVisibleRows = visible;
    self.coachoryUpcomingRows = [upcoming subarrayWithRange:NSMakeRange(0, MIN(upcoming.count, 2))];
    [self refreshMetrics];
    [self refreshScopeButtons];
    [self rebuildListInCard:self.scheduleCard items:self.coachoryVisibleRows empty:@"No sessions in this view" compact:NO];
    [self rebuildListInCard:self.upcomingCard items:self.coachoryUpcomingRows empty:@"No upcoming sessions" compact:YES];
}

- (void)refreshMetrics {
    NSInteger total = 0, completed = 0, upcoming = 0, cancelled = 0;
    for (NSDictionary *session in [RosterVault sharedVault].sessions) {
        if (![RosterVault coachoryIsDateStringToday:session[@"date"]]) { continue; }
        total += 1;
        if ([session[@"status"] isEqualToString:@"completed"]) { completed += 1; }
        else if ([session[@"status"] isEqualToString:@"cancelled"]) { cancelled += 1; }
        else { upcoming += 1; }
    }
    NSArray *values = @[@(total), @(completed), @(upcoming), @(cancelled)];
    for (NSInteger index = 0; index < self.metricViews.count; index++) {
        self.metricViews[index].valueLabel.text = [values[index] stringValue];
    }
}

- (void)refreshScopeButtons {
    for (UIButton *button in self.scopeButtons) {
        BOOL selected = button.tag == self.selectedScope;
        button.backgroundColor = selected ? [UIColor colorWithRed:0.86 green:0.91 blue:1 alpha:0.70] : UIColor.clearColor;
        button.layer.cornerRadius = 12;
        [button setTitleColor:selected ? [self navy] : [CoachoryUI mutedInkColor] forState:UIControlStateNormal];
    }
}

- (void)rebuildListInCard:(GlassCard *)card items:(NSArray<NSDictionary *> *)items empty:(NSString *)emptyText compact:(BOOL)compact {
    for (UIView *view in card.contentView.subviews) { [view removeFromSuperview]; }
    UIView *previous = nil;
    if (items.count == 0) {
        UILabel *empty = [self label:emptyText size:13 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
        [card.contentView addSubview:empty];
        [NSLayoutConstraint activateConstraints:@[
            [empty.topAnchor constraintEqualToAnchor:card.contentView.topAnchor constant:22],
            [empty.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
            [empty.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor constant:-22]
        ]];
        return;
    }
    for (NSInteger index = 0; index < items.count; index++) {
        UIView *row = [self sessionRow:items[index] compact:compact];
        [card.contentView addSubview:row];
        [NSLayoutConstraint activateConstraints:@[
            [row.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
            [row.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
            [row.heightAnchor constraintEqualToConstant:compact ? 72 : 84],
            [row.topAnchor constraintEqualToAnchor:previous ? previous.bottomAnchor : card.contentView.topAnchor]
        ]];
        if (index == items.count - 1) {
            [row.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor].active = YES;
        } else {
            UIView *line = [self divider];
            [card.contentView addSubview:line];
            [NSLayoutConstraint activateConstraints:@[
                [line.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
                [line.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
                [line.topAnchor constraintEqualToAnchor:row.bottomAnchor],
                [line.heightAnchor constraintEqualToConstant:0.5]
            ]];
        }
        previous = row;
    }
}

- (UIView *)sessionRow:(NSDictionary *)session compact:(BOOL)compact {
    UIView *row = [UIView new];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    NSDictionary *client = [[RosterVault sharedVault] rosterClientWithId:session[@"clientId"]];
    UIColor *accent = [self colorForStatus:session[@"status"]];
    
    UIImageView *avatar = [UIImageView new];
    avatar.translatesAutoresizingMaskIntoConstraints = NO;
    avatar.image = [UIImage imageNamed:@"Intake"];
    avatar.contentMode = UIViewContentModeScaleAspectFill;
    avatar.backgroundColor = [accent colorWithAlphaComponent:0.15];
    avatar.layer.cornerRadius = compact ? 22 : 26;
    avatar.clipsToBounds = YES;
    [row addSubview:avatar];
    
    UILabel *name = [self label:client[@"name"] ?: @"Client" size:compact ? 13 : 15 weight:UIFontWeightSemibold color:[self navy]];
    [row addSubview:name];
    UILabel *meta = [self label:[NSString stringWithFormat:@"%@  ·  %@ min  ·  %@", session[@"startTime"] ?: @"--", session[@"duration"] ?: @60, session[@"theme"] ?: @"Session"] size:compact ? 10 : 11 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    [row addSubview:meta];
    UIView *status = [self smallPill:[CoachoryUI coachoryDisplayNameForCode:session[@"status"]] color:accent imageName:[self statusIconNameForStatus:session[@"status"]]];
    [row addSubview:status];
    UIButton *tap = [UIButton buttonWithType:UIButtonTypeCustom];
    tap.translatesAutoresizingMaskIntoConstraints = NO;
    tap.accessibilityIdentifier = session[@"id"];
    [tap addTarget:self action:@selector(rowTapped:) forControlEvents:UIControlEventTouchUpInside];
    [row addSubview:tap];
    
    [NSLayoutConstraint activateConstraints:@[
        [avatar.leadingAnchor constraintEqualToAnchor:row.leadingAnchor],
        [avatar.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [avatar.widthAnchor constraintEqualToConstant:compact ? 44 : 52],
        [avatar.heightAnchor constraintEqualToConstant:compact ? 44 : 52],
        [name.leadingAnchor constraintEqualToAnchor:avatar.trailingAnchor constant:14],
        [name.topAnchor constraintEqualToAnchor:row.topAnchor constant:compact ? 16 : 18],
        [name.trailingAnchor constraintLessThanOrEqualToAnchor:status.leadingAnchor constant:-8],
        [meta.leadingAnchor constraintEqualToAnchor:name.leadingAnchor],
        [meta.trailingAnchor constraintLessThanOrEqualToAnchor:status.leadingAnchor constant:-8],
        [meta.topAnchor constraintEqualToAnchor:name.bottomAnchor constant:7],
        [status.trailingAnchor constraintEqualToAnchor:row.trailingAnchor],
        [status.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [status.widthAnchor constraintGreaterThanOrEqualToConstant:82],
        [tap.topAnchor constraintEqualToAnchor:row.topAnchor],
        [tap.leadingAnchor constraintEqualToAnchor:row.leadingAnchor],
        [tap.trailingAnchor constraintEqualToAnchor:row.trailingAnchor],
        [tap.bottomAnchor constraintEqualToAnchor:row.bottomAnchor]
    ]];
    return row;
}

- (void)addSectionHeader:(NSString *)title color:(UIColor *)color imageName:(NSString *)imageName spacing:(CGFloat)spacing {
    UIView *header = [UIView new];
    header.translatesAutoresizingMaskIntoConstraints = NO;
    UIImageView *icon = [self iconBlock:color size:28 radius:14];
    icon.image = [UIImage imageNamed:imageName];
    icon.backgroundColor = icon.image ? UIColor.clearColor : [color colorWithAlphaComponent:0.16];
    icon.layer.cornerRadius = icon.image ? 0 : 14;
    icon.contentMode = UIViewContentModeScaleAspectFit;
    [header addSubview:icon];
    UILabel *label = [self label:title size:17 weight:UIFontWeightSemibold color:[self navy]];
    [header addSubview:label];
    [NSLayoutConstraint activateConstraints:@[
        [header.heightAnchor constraintEqualToConstant:36],
        [icon.leadingAnchor constraintEqualToAnchor:header.leadingAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:header.centerYAnchor],
        [icon.widthAnchor constraintEqualToConstant:28],
        [icon.heightAnchor constraintEqualToConstant:28],
        [label.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:10],
        [label.centerYAnchor constraintEqualToAnchor:icon.centerYAnchor]
    ]];
    [self addContentItem:header spacing:spacing];
}

- (UIView *)smallPill:(NSString *)text color:(UIColor *)color imageName:(NSString *)imageName {
    UIView *pill = [UIView new];
    pill.translatesAutoresizingMaskIntoConstraints = NO;
    pill.backgroundColor = [color colorWithAlphaComponent:0.12];
    pill.layer.cornerRadius = 11;
    pill.clipsToBounds = YES;
    
    UIImageView *icon = [UIImageView new];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.image = [UIImage imageNamed:imageName];
    icon.contentMode = UIViewContentModeScaleAspectFit;
    [pill addSubview:icon];
    
    UILabel *label = [UILabel new];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.text = text.length ? text : @"Scheduled";
    label.textColor = color;
    label.textAlignment = NSTextAlignmentCenter;
    label.font = [UIFont systemFontOfSize:11 weight:UIFontWeightRegular];
    [pill addSubview:label];
    
    [NSLayoutConstraint activateConstraints:@[
        [icon.leadingAnchor constraintEqualToAnchor:pill.leadingAnchor constant:9],
        [icon.centerYAnchor constraintEqualToAnchor:pill.centerYAnchor],
        [icon.widthAnchor constraintEqualToConstant:11],
        [icon.heightAnchor constraintEqualToConstant:11],
        [label.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:5],
        [label.trailingAnchor constraintEqualToAnchor:pill.trailingAnchor constant:-9],
        [label.centerYAnchor constraintEqualToAnchor:pill.centerYAnchor]
    ]];
    [pill.heightAnchor constraintEqualToConstant:32].active = YES;
    return pill;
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
    label.text = text.length ? text : @"";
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

- (void)scopeTapped:(UIButton *)sender {
    self.selectedScope = sender.tag;
    [self reloadSessions];
    [self.view layoutIfNeeded];
    [self.scrollView setContentOffset:CGPointZero animated:NO];
}

- (void)addSession {
    SessionEditController *form = [SessionEditController new];
    form.hidesBottomBarWhenPushed = YES;
    [self.navigationController pushViewController:form animated:YES];
}

- (void)rowTapped:(UIButton *)sender {
    SessionDetailController *detail = [[SessionDetailController alloc] initWithSessionId:sender.accessibilityIdentifier];
    detail.hidesBottomBarWhenPushed = YES;
    [self.navigationController pushViewController:detail animated:YES];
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

- (UILabel *)label:(NSString *)text size:(CGFloat)size weight:(UIFontWeight)weight color:(UIColor *)color {
    UILabel *label = [UILabel new];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.text = text;
    label.font = [UIFont systemFontOfSize:size weight:weight];
    label.textColor = color;
    label.adjustsFontSizeToFitWidth = YES;
    label.minimumScaleFactor = 0.76;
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

- (UIColor *)colorForStatus:(NSString *)status {
    if ([status isEqualToString:@"completed"]) { return [self green]; }
    if ([status isEqualToString:@"cancelled"]) { return [self red]; }
    if ([status isEqualToString:@"noShow"]) { return [self purple]; }
    return [self orange];
}

- (NSString *)statusIconNameForStatus:(NSString *)status {
    if ([status isEqualToString:@"completed"]) { return @"Bench_2"; }
    if ([status isEqualToString:@"cancelled"]) { return @"Bench_3"; }
    return @"Bench_1";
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
