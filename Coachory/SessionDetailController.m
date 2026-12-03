#import "SessionDetailController.h"
#import "AppBackground.h"
#import "GlassCard.h"
#import "PrimaryButton.h"
#import "RosterVault.h"
#import "CoachoryUI.h"

@interface SessionDetailController () <UITextViewDelegate>
@property (nonatomic) NSString *sessionId;
@property (nonatomic) UIScrollView *scrollView;
@property (nonatomic) UIView *contentView;
@property (nonatomic) UIView *lastContentItem;
@property (nonatomic) UIView *statusPill;
@property (nonatomic) UITextView *suggestionTextView;
@property (nonatomic) UIView *recordOverlay;
@property (nonatomic) NSArray<UITextField *> *recordFields;
@end

@implementation SessionDetailController

- (instancetype)initWithSessionId:(NSString *)sessionId {
    self = [super init];
    if (self) { _sessionId = sessionId; }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"";
    [self installKeyboardDismissGesture];
    
    AppBackground *background = [AppBackground new];
    background.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:background];
    
    self.scrollView = [UIScrollView new];
    self.scrollView.translatesAutoresizingMaskIntoConstraints = NO;
    self.scrollView.showsVerticalScrollIndicator = NO;
    self.scrollView.keyboardDismissMode = UIScrollViewKeyboardDismissModeInteractive;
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
        [self.contentView.topAnchor constraintEqualToAnchor:self.scrollView.contentLayoutGuide.topAnchor constant:124],
        [self.contentView.leadingAnchor constraintEqualToAnchor:self.scrollView.frameLayoutGuide.leadingAnchor constant:12],
        [self.contentView.trailingAnchor constraintEqualToAnchor:self.scrollView.frameLayoutGuide.trailingAnchor constant:-12],
        [self.contentView.bottomAnchor constraintEqualToAnchor:self.scrollView.contentLayoutGuide.bottomAnchor constant:-24]
    ]];
    
    [self buildHeader];
    [self rebuildContent];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(rebuildContent) name:CoachoryLedgerDidPulseNotification object:nil];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

- (NSMutableDictionary *)session {
    for (NSMutableDictionary *session in [RosterVault sharedVault].sessions) {
        if ([session[@"id"] isEqualToString:self.sessionId]) { return session; }
    }
    return nil;
}

- (NSArray *)records {
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"sessionId == %@", self.sessionId];
    return [[RosterVault sharedVault].trainingRecords filteredArrayUsingPredicate:predicate];
}

- (void)buildHeader {
    UIView *header = [UIView new];
    header.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:header];
    
    UIButton *back = [self headerButton:@"chevron.left"];
    [back addTarget:self action:@selector(cancel) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:back];
    
    UILabel *title = [self label:@"Session Detail" size:24 weight:UIFontWeightSemibold color:[self navy]];
    [header addSubview:title];
    
    UILabel *subtitle = [self label:@"Review training session" size:12 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    [header addSubview:subtitle];
    
    [NSLayoutConstraint activateConstraints:@[
        [header.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [header.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [header.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [header.heightAnchor constraintEqualToConstant:78],
        [back.leadingAnchor constraintEqualToAnchor:header.leadingAnchor constant:12],
        [back.topAnchor constraintEqualToAnchor:header.topAnchor constant:8],
        [back.widthAnchor constraintEqualToConstant:36],
        [back.heightAnchor constraintEqualToConstant:36],
        [title.leadingAnchor constraintEqualToAnchor:back.trailingAnchor constant:14],
        [title.topAnchor constraintEqualToAnchor:header.topAnchor constant:10],
        [subtitle.leadingAnchor constraintEqualToAnchor:title.leadingAnchor],
        [subtitle.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:1]
    ]];
}

- (void)rebuildContent {
    for (UIView *view in self.contentView.subviews) { [view removeFromSuperview]; }
    self.lastContentItem = nil;
    [self buildOverviewCard];
    [self buildTrainingRecordSection];
    [self buildAddTrainingRecordButton];
    [self buildSuggestionSection];
    [self buildCompletionButton];
}

- (void)buildOverviewCard {
    NSMutableDictionary *session = [self session];
    NSDictionary *client = [[RosterVault sharedVault] rosterClientWithId:session[@"clientId"]];
    NSDictionary *balance = [[RosterVault sharedVault] activeSessionBankForClientId:session[@"clientId"]];
    
    GlassCard *card = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(16, 16, 16, 16)];
    card.cardCornerRadius = 16;
    
    UIImageView *avatar = [UIImageView new];
    avatar.translatesAutoresizingMaskIntoConstraints = NO;
    avatar.image = [UIImage imageNamed:@"Intake"];
    avatar.contentMode = UIViewContentModeScaleAspectFill;
    avatar.backgroundColor = [[self blue] colorWithAlphaComponent:0.12];
    avatar.layer.cornerRadius = 30;
    avatar.clipsToBounds = YES;
    [card.contentView addSubview:avatar];
    
    UILabel *name = [self label:client[@"name"] ?: @"Client" size:18 weight:UIFontWeightSemibold color:[self navy]];
    [card.contentView addSubview:name];
    
    UIView *themeRow = [self iconTextRow:session[@"theme"] ?: @"Training Session" color:[self purple] fontSize:13 imageName:[self themeIconNameForTheme:session[@"theme"]]];
    [card.contentView addSubview:themeRow];
    
    UIView *metaRow = [self metaRowWithSession:session];
    [card.contentView addSubview:metaRow];
    
    self.statusPill = [self pill:[CoachoryUI coachoryDisplayNameForCode:session[@"status"]] color:[self statusColor:session[@"status"]] fill:[[self statusColor:session[@"status"]] colorWithAlphaComponent:0.13] imageName:[self statusIconNameForStatus:session[@"status"]]];
    [card.contentView addSubview:self.statusPill];
    
    UIView *divider = [self divider];
    [card.contentView addSubview:divider];
    
    UIView *completedMetric = [self metricBlockWithTitle:@"Completed" value:[NSString stringWithFormat:@"%ld", (long)[self completedSessionCountForClientId:session[@"clientId"]]] unit:@"sessions" color:[self blue] imageName:@"Curl"];
    UIView *remainingMetric = [self metricBlockWithTitle:@"Remaining" value:[NSString stringWithFormat:@"%@", balance[@"remainingSessions"] ?: @0] unit:@"sessions" color:[self purple] imageName:@"Flexion"];
    [card.contentView addSubview:completedMetric];
    [card.contentView addSubview:remainingMetric];
    
    UIView *verticalLine = [self verticalDivider];
    [card.contentView addSubview:verticalLine];
    
    [NSLayoutConstraint activateConstraints:@[
        [avatar.topAnchor constraintEqualToAnchor:card.contentView.topAnchor],
        [avatar.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [avatar.widthAnchor constraintEqualToConstant:60],
        [avatar.heightAnchor constraintEqualToConstant:60],
        [name.leadingAnchor constraintEqualToAnchor:avatar.trailingAnchor constant:16],
        [name.topAnchor constraintEqualToAnchor:avatar.topAnchor constant:7],
        [themeRow.leadingAnchor constraintEqualToAnchor:name.leadingAnchor],
        [themeRow.topAnchor constraintEqualToAnchor:name.bottomAnchor constant:9],
        [metaRow.leadingAnchor constraintEqualToAnchor:name.leadingAnchor],
        [metaRow.topAnchor constraintEqualToAnchor:themeRow.bottomAnchor constant:14],
        [self.statusPill.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [self.statusPill.topAnchor constraintEqualToAnchor:card.contentView.topAnchor constant:12],
        [self.statusPill.widthAnchor constraintGreaterThanOrEqualToConstant:96],
        [divider.topAnchor constraintEqualToAnchor:metaRow.bottomAnchor constant:20],
        [divider.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [divider.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [divider.heightAnchor constraintEqualToConstant:0.5],
        [completedMetric.topAnchor constraintEqualToAnchor:divider.bottomAnchor constant:16],
        [completedMetric.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor constant:8],
        [completedMetric.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor],
        [remainingMetric.topAnchor constraintEqualToAnchor:completedMetric.topAnchor],
        [remainingMetric.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor constant:-8],
        [remainingMetric.bottomAnchor constraintEqualToAnchor:completedMetric.bottomAnchor],
        [remainingMetric.widthAnchor constraintEqualToAnchor:completedMetric.widthAnchor],
        [verticalLine.centerXAnchor constraintEqualToAnchor:card.contentView.centerXAnchor],
        [verticalLine.topAnchor constraintEqualToAnchor:completedMetric.topAnchor],
        [verticalLine.bottomAnchor constraintEqualToAnchor:completedMetric.bottomAnchor],
        [verticalLine.widthAnchor constraintEqualToConstant:0.5]
    ]];
    [self addContentItem:card spacing:0];
}

- (void)buildTrainingRecordSection {
    [self addSectionHeader:@"Training Record" color:[self purple] imageName:@"Glutes_1" spacing:20];
    GlassCard *card = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(0, 16, 0, 16)];
    card.cardCornerRadius = 16;
    NSArray *records = [self records];
    UIView *previous = nil;
    if (records.count == 0) {
        UILabel *empty = [self label:@"No training records yet" size:13 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
        [card.contentView addSubview:empty];
        [NSLayoutConstraint activateConstraints:@[
            [empty.topAnchor constraintEqualToAnchor:card.contentView.topAnchor constant:22],
            [empty.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
            [empty.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor constant:-22]
        ]];
    } else {
        for (NSInteger index = 0; index < records.count; index++) {
            UIView *row = [self recordRow:records[index]];
            [card.contentView addSubview:row];
            [NSLayoutConstraint activateConstraints:@[
                [row.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
                [row.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
                [row.heightAnchor constraintEqualToConstant:68],
                [row.topAnchor constraintEqualToAnchor:previous ? previous.bottomAnchor : card.contentView.topAnchor]
            ]];
            if (index == records.count - 1) {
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
    [self addContentItem:card spacing:8];
}

- (void)buildSuggestionSection {
    [self addSectionHeader:@"Next Suggestion" color:[self purple] imageName:@"Glutes_2" spacing:20];
    GlassCard *card = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(14, 13, 14, 13)];
    card.cardCornerRadius = 16;
    NSMutableDictionary *session = [self session];
    self.suggestionTextView = [self textViewWithText:session[@"nextSuggestion"] placeholder:@"Add focus, movements to avoid, or reminders for next time..."];
    [card.contentView addSubview:self.suggestionTextView];
    [NSLayoutConstraint activateConstraints:@[
        [self.suggestionTextView.topAnchor constraintEqualToAnchor:card.contentView.topAnchor],
        [self.suggestionTextView.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [self.suggestionTextView.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [self.suggestionTextView.heightAnchor constraintEqualToConstant:80],
        [self.suggestionTextView.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor]
    ]];
    [self addContentItem:card spacing:8];
}

- (void)buildAddTrainingRecordButton {
    UIButton *edit = [UIButton buttonWithType:UIButtonTypeSystem];
    edit.translatesAutoresizingMaskIntoConstraints = NO;
    [edit setTitle:@"Add Training Record" forState:UIControlStateNormal];
    edit.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    edit.backgroundColor = [UIColor colorWithWhite:1 alpha:0.36];
    edit.layer.cornerRadius = 12;
    edit.layer.cornerCurve = kCACornerCurveContinuous;
    edit.layer.borderWidth = 1;
    edit.layer.borderColor = [self blue].CGColor;
    [edit addTarget:self action:@selector(addRecord) forControlEvents:UIControlEventTouchUpInside];
    [self addContentItem:edit spacing:12];
    [edit.heightAnchor constraintEqualToConstant:48].active = YES;
}

- (void)buildCompletionButton {
    BOOL completed = [[[self session] objectForKey:@"status"] isEqualToString:@"completed"];
    PrimaryButton *complete = [[PrimaryButton alloc] initWithTitle:completed ? @"Completed" : @"Mark Completed"];
    complete.buttonHeight = 48;
    complete.buttonCornerRadius = 12;
    complete.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    complete.enabled = !completed;
    [complete addTarget:self action:@selector(markCompleted) forControlEvents:UIControlEventTouchUpInside];
    [self addContentItem:complete spacing:20];
    [complete.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor].active = YES;
}

- (void)addSectionHeader:(NSString *)title color:(UIColor *)color imageName:(NSString *)imageName spacing:(CGFloat)spacing {
    UIView *header = [UIView new];
    header.translatesAutoresizingMaskIntoConstraints = NO;
    UIImageView *icon = [UIImageView new];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.image = [UIImage imageNamed:imageName];
    icon.contentMode = UIViewContentModeScaleAspectFit;
    icon.backgroundColor = [color colorWithAlphaComponent:0.15];
    icon.layer.cornerRadius = icon.image ? 0 : 14;
    icon.clipsToBounds = YES;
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

- (UIView *)recordRow:(NSDictionary *)record {
    UIView *row = [UIView new];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    UIImageView *icon = [self iconBlock:[self orange] size:40 radius:20];
    [row addSubview:icon];
    UILabel *title = [self label:record[@"exerciseName"] ?: @"Exercise" size:15 weight:UIFontWeightSemibold color:[self navy]];
    [row addSubview:title];
    NSString *detail = [self recordDetail:record];
    UILabel *subtitle = [self label:detail.length ? detail : record[@"notes"] ?: @"" size:12 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    [row addSubview:subtitle];
    UIImageView *chevron = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.right"]];
    chevron.translatesAutoresizingMaskIntoConstraints = NO;
    chevron.tintColor = [CoachoryUI mutedInkColor];
    [row addSubview:chevron];
    [NSLayoutConstraint activateConstraints:@[
        [icon.leadingAnchor constraintEqualToAnchor:row.leadingAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [icon.widthAnchor constraintEqualToConstant:40],
        [icon.heightAnchor constraintEqualToConstant:40],
        [title.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:14],
        [title.topAnchor constraintEqualToAnchor:row.topAnchor constant:14],
        [subtitle.leadingAnchor constraintEqualToAnchor:title.leadingAnchor],
        [subtitle.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:5],
        [chevron.trailingAnchor constraintEqualToAnchor:row.trailingAnchor constant:-4],
        [chevron.centerYAnchor constraintEqualToAnchor:row.centerYAnchor]
    ]];
    return row;
}

- (NSString *)recordDetail:(NSDictionary *)record {
    NSMutableArray *parts = [NSMutableArray array];
    if ([record[@"sets"] integerValue] > 0) { [parts addObject:[NSString stringWithFormat:@"%@ sets", record[@"sets"]]]; }
    if ([record[@"reps"] integerValue] > 0) { [parts addObject:[NSString stringWithFormat:@"%@ reps", record[@"reps"]]]; }
    if ([record[@"weight"] integerValue] > 0) { [parts addObject:[NSString stringWithFormat:@"%@ kg", record[@"weight"]]]; }
    if ([record[@"duration"] integerValue] > 0) { [parts addObject:[NSString stringWithFormat:@"%@ min", record[@"duration"]]]; }
    return [parts componentsJoinedByString:@"  ·  "];
}

- (UIView *)metaRowWithSession:(NSDictionary *)session {
    UIView *row = [UIView new];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    NSArray *texts = @[session[@"date"] ?: @"-", session[@"startTime"] ?: @"-", [NSString stringWithFormat:@"%@ min", session[@"duration"] ?: @0]];
    NSArray *images = @[@"Kettlebell_2", @"Kettlebell_2", @"Kettlebell_3"];
    UIView *previous = nil;
    for (NSInteger index = 0; index < texts.count; index++) {
        UIView *item = [self iconTextRow:texts[index] color:[CoachoryUI mutedInkColor] fontSize:12 imageName:images[index]];
        [row addSubview:item];
        [NSLayoutConstraint activateConstraints:@[
            [item.topAnchor constraintEqualToAnchor:row.topAnchor],
            [item.bottomAnchor constraintEqualToAnchor:row.bottomAnchor],
            [item.leadingAnchor constraintEqualToAnchor:previous ? previous.trailingAnchor : row.leadingAnchor constant:previous ? 14 : 0]
        ]];
        previous = item;
    }
    [previous.trailingAnchor constraintLessThanOrEqualToAnchor:row.trailingAnchor].active = YES;
    return row;
}

- (UIView *)iconTextRow:(NSString *)text color:(UIColor *)color fontSize:(CGFloat)fontSize imageName:(NSString *)imageName {
    UIView *row = [UIView new];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    UIView *iconShell = [UIView new];
    iconShell.translatesAutoresizingMaskIntoConstraints = NO;
    iconShell.backgroundColor = [color colorWithAlphaComponent:0.10];
    iconShell.layer.cornerRadius = 10;
    iconShell.clipsToBounds = YES;
    [row addSubview:iconShell];
    
    UIImageView *icon = [UIImageView new];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.image = [UIImage imageNamed:imageName];
    icon.contentMode = UIViewContentModeScaleAspectFit;
    [iconShell addSubview:icon];
    UILabel *label = [self label:text size:fontSize weight:UIFontWeightRegular color:color];
    [row addSubview:label];
    [NSLayoutConstraint activateConstraints:@[
        [iconShell.leadingAnchor constraintEqualToAnchor:row.leadingAnchor],
        [iconShell.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [iconShell.widthAnchor constraintEqualToConstant:20],
        [iconShell.heightAnchor constraintEqualToConstant:20],
        [icon.centerXAnchor constraintEqualToAnchor:iconShell.centerXAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:iconShell.centerYAnchor],
        [icon.widthAnchor constraintEqualToConstant:12],
        [icon.heightAnchor constraintEqualToConstant:12],
        [label.leadingAnchor constraintEqualToAnchor:iconShell.trailingAnchor constant:7],
        [label.topAnchor constraintEqualToAnchor:row.topAnchor],
        [label.bottomAnchor constraintEqualToAnchor:row.bottomAnchor],
        [label.trailingAnchor constraintEqualToAnchor:row.trailingAnchor]
    ]];
    return row;
}

- (UIView *)metricBlockWithTitle:(NSString *)title value:(NSString *)value unit:(NSString *)unit color:(UIColor *)color imageName:(NSString *)imageName {
    UIView *block = [UIView new];
    block.translatesAutoresizingMaskIntoConstraints = NO;
    UIImageView *icon = [self iconBlock:color size:44 radius:22];
    icon.image = [UIImage imageNamed:imageName];
    icon.backgroundColor = icon.image ? UIColor.clearColor : [color colorWithAlphaComponent:0.16];
    icon.layer.cornerRadius = icon.image ? 0 : 22;
    icon.contentMode = UIViewContentModeScaleAspectFit;
    [block addSubview:icon];
    UILabel *titleLabel = [self label:title size:12 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    [block addSubview:titleLabel];
    UILabel *valueLabel = [self label:value size:28 weight:UIFontWeightRegular color:color];
    valueLabel.tag = 81;
    [block addSubview:valueLabel];
    UILabel *unitLabel = [self label:unit size:11 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    [block addSubview:unitLabel];
    [NSLayoutConstraint activateConstraints:@[
        [icon.leadingAnchor constraintEqualToAnchor:block.leadingAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:block.centerYAnchor],
        [icon.widthAnchor constraintEqualToConstant:44],
        [icon.heightAnchor constraintEqualToConstant:44],
        [titleLabel.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:14],
        [titleLabel.topAnchor constraintEqualToAnchor:block.topAnchor constant:2],
        [valueLabel.leadingAnchor constraintEqualToAnchor:titleLabel.leadingAnchor],
        [valueLabel.topAnchor constraintEqualToAnchor:titleLabel.bottomAnchor constant:6],
        [unitLabel.leadingAnchor constraintEqualToAnchor:valueLabel.trailingAnchor constant:6],
        [unitLabel.lastBaselineAnchor constraintEqualToAnchor:valueLabel.lastBaselineAnchor],
        [unitLabel.trailingAnchor constraintLessThanOrEqualToAnchor:block.trailingAnchor],
        [block.heightAnchor constraintEqualToConstant:56]
    ]];
    return block;
}

- (UIView *)pill:(NSString *)text color:(UIColor *)color fill:(UIColor *)fill imageName:(NSString *)imageName {
    UIView *pill = [UIView new];
    pill.translatesAutoresizingMaskIntoConstraints = NO;
    pill.backgroundColor = fill;
    pill.layer.cornerRadius = 14;
    pill.layer.cornerCurve = kCACornerCurveContinuous;
    pill.clipsToBounds = YES;
    
    UIImageView *icon = [UIImageView new];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.image = [UIImage imageNamed:imageName];
    icon.contentMode = UIViewContentModeScaleAspectFit;
    [pill addSubview:icon];
    
    UILabel *label = [UILabel new];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.text = text.length ? text : @"Scheduled";
    label.textAlignment = NSTextAlignmentCenter;
    label.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    label.textColor = color;
    [pill addSubview:label];
    
    [NSLayoutConstraint activateConstraints:@[
        [icon.leadingAnchor constraintEqualToAnchor:pill.leadingAnchor constant:10],
        [icon.centerYAnchor constraintEqualToAnchor:pill.centerYAnchor],
        [icon.widthAnchor constraintEqualToConstant:11],
        [icon.heightAnchor constraintEqualToConstant:11],
        [label.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:5],
        [label.trailingAnchor constraintEqualToAnchor:pill.trailingAnchor constant:-10],
        [label.centerYAnchor constraintEqualToAnchor:pill.centerYAnchor]
    ]];
    [pill.heightAnchor constraintEqualToConstant:36].active = YES;
    return pill;
}

- (UITextView *)textViewWithText:(NSString *)text placeholder:(NSString *)placeholder {
    UITextView *view = [UITextView new];
    view.translatesAutoresizingMaskIntoConstraints = NO;
    view.text = [text length] ? text : placeholder;
    view.textColor = [text length] ? [self navy] : [UIColor colorWithRed:0.58 green:0.62 blue:0.76 alpha:1.0];
    view.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    view.backgroundColor = [UIColor colorWithWhite:1 alpha:0.42];
    view.layer.cornerRadius = 13;
    view.layer.cornerCurve = kCACornerCurveContinuous;
    view.layer.borderWidth = 1;
    view.layer.borderColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.90 alpha:0.38].CGColor;
    view.textContainerInset = UIEdgeInsetsMake(10, 10, 10, 10);
    view.delegate = self;
    return view;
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

- (UILabel *)label:(NSString *)text size:(CGFloat)size weight:(UIFontWeight)weight color:(UIColor *)color {
    UILabel *label = [UILabel new];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.text = text;
    label.font = [UIFont systemFontOfSize:size weight:weight];
    label.textColor = color;
    label.numberOfLines = 0;
    return label;
}

- (UIButton *)headerButton:(NSString *)imageName {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    button.backgroundColor = [UIColor colorWithWhite:1 alpha:0.72];
    button.layer.cornerRadius = 10;
    BOOL isBack = [imageName isEqualToString:@"chevron.left"];
    UIImage *image = isBack ? [UIImage imageNamed:@"Stamina"] : [UIImage systemImageNamed:imageName];
    [button setImage:[image imageWithRenderingMode:isBack ? UIImageRenderingModeAlwaysOriginal : UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    button.imageView.contentMode = UIViewContentModeScaleAspectFit;
    CGSize size = isBack ? CGSizeMake(28, 28) : CGSizeMake(20, 20);
    [button.imageView.widthAnchor constraintEqualToConstant:size.width].active = YES;
    [button.imageView.heightAnchor constraintEqualToConstant:size.height].active = YES;
    return button;
}

- (UIColor *)statusColor:(NSString *)status {
    if ([status isEqualToString:@"completed"]) { return [self green]; }
    if ([status isEqualToString:@"cancelled"]) { return [self red]; }
    return [self orange];
}

- (NSInteger)completedSessionCountForClientId:(NSString *)clientId {
    NSInteger count = 0;
    for (NSDictionary *session in [RosterVault sharedVault].sessions) {
        if ([session[@"clientId"] isEqualToString:clientId] && [session[@"status"] isEqualToString:@"completed"]) {
            count += 1;
        }
    }
    return count;
}

- (NSString *)statusIconNameForStatus:(NSString *)status {
    if ([status isEqualToString:@"completed"]) { return @"Bench_2"; }
    if ([status isEqualToString:@"cancelled"]) { return @"Bench_3"; }
    return @"Bench_1";
}

- (NSString *)themeIconNameForTheme:(NSString *)theme {
    if ([theme containsString:@"Lower"]) { return @"Deficit_1"; }
    if ([theme containsString:@"Upper"]) { return @"Deficit_2"; }
    if ([theme containsString:@"Core"]) { return @"Deficit_3"; }
    if ([theme containsString:@"Stretch"]) { return @"Deficit_4"; }
    if ([theme containsString:@"Trial"]) { return @"Deficit_5"; }
    return @"Deficit_1";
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

- (void)addRecord {
    [self.view endEditing:YES];
    if (self.recordOverlay.superview) { return; }
    
    UIView *overlay = [UIView new];
    overlay.translatesAutoresizingMaskIntoConstraints = NO;
    overlay.backgroundColor = [UIColor colorWithRed:0.06 green:0.10 blue:0.22 alpha:0.26];
    self.recordOverlay = overlay;
    [self.view addSubview:overlay];
    
    GlassCard *card = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(18, 16, 16, 16)];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    card.cardCornerRadius = 18;
    card.opaqueBackground = YES;
    [overlay addSubview:card];
    
    UILabel *title = [self label:@"Training Record" size:20 weight:UIFontWeightSemibold color:[self navy]];
    [card.contentView addSubview:title];
    UILabel *subtitle = [self label:@"Add exercise details" size:12 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    [card.contentView addSubview:subtitle];
    
    UITextField *exercise = [self recordFieldWithPlaceholder:@"Exercise name" numeric:NO];
    UITextField *sets = [self recordFieldWithPlaceholder:@"Sets" numeric:YES];
    UITextField *reps = [self recordFieldWithPlaceholder:@"Reps" numeric:YES];
    UITextField *weight = [self recordFieldWithPlaceholder:@"Weight kg" numeric:YES];
    UITextField *duration = [self recordFieldWithPlaceholder:@"Duration min" numeric:YES];
    UITextField *notes = [self recordFieldWithPlaceholder:@"Notes" numeric:NO];
    self.recordFields = @[exercise, sets, reps, weight, duration, notes];
    for (UITextField *field in self.recordFields) { [card.contentView addSubview:field]; }
    
    UIButton *cancel = [UIButton buttonWithType:UIButtonTypeSystem];
    cancel.translatesAutoresizingMaskIntoConstraints = NO;
    [cancel setTitle:@"Cancel" forState:UIControlStateNormal];
    cancel.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    cancel.backgroundColor = [UIColor colorWithWhite:1 alpha:0.40];
    cancel.layer.cornerRadius = 12;
    cancel.layer.borderWidth = 1;
    cancel.layer.borderColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.90 alpha:0.45].CGColor;
    [cancel addTarget:self action:@selector(dismissRecordOverlay) forControlEvents:UIControlEventTouchUpInside];
    [card.contentView addSubview:cancel];
    
    PrimaryButton *save = [[PrimaryButton alloc] initWithTitle:@"Save"];
    save.translatesAutoresizingMaskIntoConstraints = NO;
    save.buttonHeight = 44;
    save.buttonCornerRadius = 12;
    save.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    [save addTarget:self action:@selector(saveRecordOverlay) forControlEvents:UIControlEventTouchUpInside];
    [card.contentView addSubview:save];
    
    [NSLayoutConstraint activateConstraints:@[
        [overlay.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [overlay.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [overlay.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [overlay.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        
        [card.centerYAnchor constraintEqualToAnchor:overlay.centerYAnchor constant:-8],
        [card.leadingAnchor constraintEqualToAnchor:overlay.leadingAnchor constant:18],
        [card.trailingAnchor constraintEqualToAnchor:overlay.trailingAnchor constant:-18],
        
        [title.topAnchor constraintEqualToAnchor:card.contentView.topAnchor],
        [title.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [subtitle.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:3],
        [subtitle.leadingAnchor constraintEqualToAnchor:title.leadingAnchor],
        
        [exercise.topAnchor constraintEqualToAnchor:subtitle.bottomAnchor constant:18],
        [exercise.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [exercise.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [exercise.heightAnchor constraintEqualToConstant:46],
        
        [sets.topAnchor constraintEqualToAnchor:exercise.bottomAnchor constant:10],
        [sets.leadingAnchor constraintEqualToAnchor:exercise.leadingAnchor],
        [sets.heightAnchor constraintEqualToConstant:44],
        [reps.topAnchor constraintEqualToAnchor:sets.topAnchor],
        [reps.leadingAnchor constraintEqualToAnchor:sets.trailingAnchor constant:10],
        [reps.trailingAnchor constraintEqualToAnchor:exercise.trailingAnchor],
        [reps.widthAnchor constraintEqualToAnchor:sets.widthAnchor],
        [reps.heightAnchor constraintEqualToAnchor:sets.heightAnchor],
        
        [weight.topAnchor constraintEqualToAnchor:sets.bottomAnchor constant:10],
        [weight.leadingAnchor constraintEqualToAnchor:exercise.leadingAnchor],
        [weight.heightAnchor constraintEqualToConstant:44],
        [duration.topAnchor constraintEqualToAnchor:weight.topAnchor],
        [duration.leadingAnchor constraintEqualToAnchor:weight.trailingAnchor constant:10],
        [duration.trailingAnchor constraintEqualToAnchor:exercise.trailingAnchor],
        [duration.widthAnchor constraintEqualToAnchor:weight.widthAnchor],
        [duration.heightAnchor constraintEqualToAnchor:weight.heightAnchor],
        
        [notes.topAnchor constraintEqualToAnchor:weight.bottomAnchor constant:10],
        [notes.leadingAnchor constraintEqualToAnchor:exercise.leadingAnchor],
        [notes.trailingAnchor constraintEqualToAnchor:exercise.trailingAnchor],
        [notes.heightAnchor constraintEqualToConstant:46],
        
        [cancel.topAnchor constraintEqualToAnchor:notes.bottomAnchor constant:16],
        [cancel.leadingAnchor constraintEqualToAnchor:exercise.leadingAnchor],
        [cancel.heightAnchor constraintEqualToConstant:44],
        [save.topAnchor constraintEqualToAnchor:cancel.topAnchor],
        [save.leadingAnchor constraintEqualToAnchor:cancel.trailingAnchor constant:10],
        [save.trailingAnchor constraintEqualToAnchor:exercise.trailingAnchor],
        [save.widthAnchor constraintEqualToAnchor:cancel.widthAnchor],
        [save.heightAnchor constraintEqualToAnchor:cancel.heightAnchor],
        [save.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor]
    ]];
    
    overlay.alpha = 0;
    card.transform = CGAffineTransformMakeScale(0.96, 0.96);
    [UIView animateWithDuration:0.18 animations:^{
        overlay.alpha = 1;
        card.transform = CGAffineTransformIdentity;
    }];
}

- (UITextField *)recordFieldWithPlaceholder:(NSString *)placeholder numeric:(BOOL)numeric {
    UITextField *field = [UITextField new];
    field.translatesAutoresizingMaskIntoConstraints = NO;
    field.placeholder = placeholder;
    field.textColor = [self navy];
    field.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
    field.keyboardType = numeric ? UIKeyboardTypeNumberPad : UIKeyboardTypeDefault;
    field.backgroundColor = [UIColor colorWithWhite:1 alpha:0.48];
    field.layer.cornerRadius = 12;
    field.layer.cornerCurve = kCACornerCurveContinuous;
    field.layer.borderWidth = 1;
    field.layer.borderColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.90 alpha:0.42].CGColor;
    field.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 12, 1)];
    field.leftViewMode = UITextFieldViewModeAlways;
    field.rightView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 12, 1)];
    field.rightViewMode = UITextFieldViewModeAlways;
    return field;
}

- (void)saveRecordOverlay {
    NSArray<UITextField *> *fields = self.recordFields;
    if (fields.count < 6) { return; }
    [[RosterVault sharedVault] appendMovementRecordForSessionId:self.sessionId
                                                    exercise:fields[0].text
                                                        sets:[fields[1].text integerValue]
                                                        reps:[fields[2].text integerValue]
                                                      weight:[fields[3].text integerValue]
                                                    duration:[fields[4].text integerValue]
                                                       notes:fields[5].text];
    [self dismissRecordOverlay];
}

- (void)dismissRecordOverlay {
    [self.view endEditing:YES];
    UIView *overlay = self.recordOverlay;
    self.recordOverlay = nil;
    self.recordFields = nil;
    [UIView animateWithDuration:0.16 animations:^{
        overlay.alpha = 0;
    } completion:^(__unused BOOL finished) {
        [overlay removeFromSuperview];
    }];
}

- (void)markCompleted {
    NSMutableDictionary *session = [self session];
    session[@"nextSuggestion"] = [self cleanedText:self.suggestionTextView placeholder:@"Add focus, movements to avoid, or reminders for next time..."];
    session[@"updatedAt"] = [[NSDate date] description];
    [[RosterVault sharedVault] finishCoachorySession:session consumeBalance:YES];
}

- (NSString *)cleanedText:(UITextView *)textView placeholder:(NSString *)placeholder {
    NSString *text = [textView.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    return [text isEqualToString:placeholder] ? @"" : text;
}

- (void)textViewDidBeginEditing:(UITextView *)textView {
    NSString *placeholder = [self placeholderForTextView:textView];
    if (placeholder.length && [textView.text isEqualToString:placeholder]) {
        textView.text = @"";
        textView.textColor = [self navy];
    }
}

- (void)textViewDidEndEditing:(UITextView *)textView {
    NSString *placeholder = [self placeholderForTextView:textView];
    NSString *text = [textView.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (placeholder.length && text.length == 0) {
        textView.text = placeholder;
        textView.textColor = [UIColor colorWithRed:0.58 green:0.62 blue:0.76 alpha:1.0];
    }
}

- (NSString *)placeholderForTextView:(UITextView *)textView {
    if (textView == self.suggestionTextView) { return @"Add focus, movements to avoid, or reminders for next time..."; }
    return @"";
}

- (void)installKeyboardDismissGesture {
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissKeyboard)];
    tap.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tap];
}

- (void)dismissKeyboard {
    [self.view endEditing:YES];
}

- (void)cancel {
    [self.navigationController popViewControllerAnimated:YES];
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
