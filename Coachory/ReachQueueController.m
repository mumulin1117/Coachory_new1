#import "ReachQueueController.h"
#import "AppBackground.h"
#import "GlassCard.h"
#import "RosterVault.h"
#import "CoachoryUI.h"
#import "ReachFormController.h"
#import "CoachoryMovementCuePad.h"

@interface CheckInDetailController : UIViewController
- (instancetype)initWithItemId:(NSString *)itemId;
@end

@interface CheckInMetricView : UIView
@property (nonatomic) UILabel *valueLabel;
- (instancetype)initWithTitle:(NSString *)title color:(UIColor *)color imageName:(NSString *)imageName;
@end

@implementation CheckInMetricView

- (instancetype)initWithTitle:(NSString *)title color:(UIColor *)color imageName:(NSString *)imageName {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        UIImageView *icon = [UIImageView new];
        icon.translatesAutoresizingMaskIntoConstraints = NO;
        icon.image = [UIImage imageNamed:imageName];
        icon.backgroundColor = UIColor.clearColor;
        icon.contentMode = UIViewContentModeScaleAspectFit;
        icon.layer.cornerRadius = 0;
        icon.clipsToBounds = YES;
        [self addSubview:icon];
        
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
            [icon.topAnchor constraintEqualToAnchor:self.topAnchor],
            [icon.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
            [icon.widthAnchor constraintEqualToConstant:36],
            [icon.heightAnchor constraintEqualToConstant:36],
            [titleLabel.topAnchor constraintEqualToAnchor:icon.bottomAnchor constant:12],
            [titleLabel.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
            [titleLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
            [self.valueLabel.topAnchor constraintEqualToAnchor:titleLabel.bottomAnchor constant:7],
            [self.valueLabel.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
            [self.valueLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
            [self.valueLabel.bottomAnchor constraintEqualToAnchor:self.bottomAnchor]
        ]];
    }
    return self;
}

@end

@interface CheckInDetailController ()
@property (nonatomic) NSString *itemId;
@property (nonatomic) UIScrollView *scrollView;
@property (nonatomic) UIView *contentView;
@property (nonatomic) UIView *lastContentItem;
@end

@implementation CheckInDetailController

- (instancetype)initWithItemId:(NSString *)itemId {
    self = [super init];
    if (self) { _itemId = itemId; }
    return self;
}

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
        [self.contentView.topAnchor constraintEqualToAnchor:self.scrollView.contentLayoutGuide.topAnchor constant:114],
        [self.contentView.leadingAnchor constraintEqualToAnchor:self.scrollView.frameLayoutGuide.leadingAnchor constant:12],
        [self.contentView.trailingAnchor constraintEqualToAnchor:self.scrollView.frameLayoutGuide.trailingAnchor constant:-12],
        [self.contentView.bottomAnchor constraintEqualToAnchor:self.scrollView.contentLayoutGuide.bottomAnchor constant:-24]
    ]];
    
    [self buildHeader];
    [self rebuildContent];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

- (NSMutableDictionary *)item {
    for (NSMutableDictionary *item in [RosterVault sharedVault].followUps) {
        if ([item[@"id"] isEqualToString:self.itemId]) { return item; }
    }
    return nil;
}

- (void)buildHeader {
    UIView *header = [UIView new];
    header.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:header];
    
    UIButton *back = [UIButton buttonWithType:UIButtonTypeCustom];
    back.translatesAutoresizingMaskIntoConstraints = NO;
    back.backgroundColor = [UIColor colorWithWhite:1 alpha:0.72];
    back.layer.cornerRadius = 10;
    [back setImage:[[UIImage imageNamed:@"Stamina"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
    back.imageView.contentMode = UIViewContentModeScaleAspectFit;
    [back addTarget:self action:@selector(goBack) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:back];
    
    UILabel *title = [self label:@"Check-in Detail" size:24 weight:UIFontWeightMedium color:[self navy]];
    [header addSubview:title];
    UILabel *subtitle = [self label:@"Review client touchpoint" size:12 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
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
    [self buildClientCard];
    [self buildDetailsCard];
    [self buildConversationCard];
    [self buildOutcomeCard];
    [self buildActionButtons];
}

- (void)buildClientCard {
    NSMutableDictionary *item = [self item];
    NSDictionary *client = [[RosterVault sharedVault] rosterClientWithId:item[@"clientId"]];
    GlassCard *card = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(16, 16, 16, 16)];
    card.cardCornerRadius = 16;
    UIImageView *avatar = [UIImageView new];
    avatar.translatesAutoresizingMaskIntoConstraints = NO;
    avatar.image = [UIImage imageNamed:@"Intake"];
    avatar.contentMode = UIViewContentModeScaleAspectFill;
    avatar.backgroundColor = [[self purple] colorWithAlphaComponent:0.14];
    avatar.layer.cornerRadius = 26;
    avatar.clipsToBounds = YES;
    [card.contentView addSubview:avatar];
    UILabel *name = [self label:client[@"name"] ?: @"Client" size:18 weight:UIFontWeightSemibold color:[self navy]];
    [card.contentView addSubview:name];
    UILabel *meta = [self label:[CoachoryUI coachoryDisplayNameForCode:client[@"status"] ?: @"active"] size:12 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    [card.contentView addSubview:meta];
    UIView *status = [self pill:[CoachoryUI coachoryDisplayNameForCode:item[@"status"]] color:[self colorForStatus:item[@"status"]]];
    [card.contentView addSubview:status];
    [NSLayoutConstraint activateConstraints:@[
        [avatar.topAnchor constraintEqualToAnchor:card.contentView.topAnchor],
        [avatar.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [avatar.widthAnchor constraintEqualToConstant:52],
        [avatar.heightAnchor constraintEqualToConstant:52],
        [name.leadingAnchor constraintEqualToAnchor:avatar.trailingAnchor constant:14],
        [name.topAnchor constraintEqualToAnchor:avatar.topAnchor constant:5],
        [name.trailingAnchor constraintLessThanOrEqualToAnchor:status.leadingAnchor constant:-10],
        [meta.leadingAnchor constraintEqualToAnchor:name.leadingAnchor],
        [meta.topAnchor constraintEqualToAnchor:name.bottomAnchor constant:6],
        [meta.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor],
        [status.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [status.centerYAnchor constraintEqualToAnchor:avatar.centerYAnchor],
        [status.widthAnchor constraintGreaterThanOrEqualToConstant:88]
    ]];
    [self addContentItem:card spacing:0];
}

- (void)buildDetailsCard {
    NSMutableDictionary *item = [self item];
    GlassCard *card = [self cardWithTitle:@"Check-in Details" imageName:@"Foamroller_2"];
    [self addInfoRows:@[
        @[@"Type", [CoachoryUI coachoryDisplayNameForCode:item[@"type"]] ?: @"-"],
        @[@"Reason", [item[@"reason"] length] ? item[@"reason"] : @"-"],
        @[@"Date", item[@"followUpDate"] ?: @"-"],
        @[@"Method", [CoachoryUI coachoryDisplayNameForCode:item[@"method"]] ?: @"-"]
    ] toCard:card top:46];
    [self addContentItem:card spacing:14];
}

- (void)buildConversationCard {
    NSMutableDictionary *item = [self item];
    GlassCard *card = [self cardWithTitle:@"Conversation" imageName:@"Foamroller_4"];
    [self addInfoRows:@[
        @[@"Content", [item[@"content"] length] ? item[@"content"] : @"-"],
        @[@"Client Feedback", [item[@"clientFeedback"] length] ? item[@"clientFeedback"] : @"-"],
        @[@"Notes", [item[@"notes"] length] ? item[@"notes"] : @"-"]
    ] toCard:card top:46];
    [self addContentItem:card spacing:14];
}

- (void)buildOutcomeCard {
    NSMutableDictionary *item = [self item];
    GlassCard *card = [self cardWithTitle:@"Outcome" imageName:@"Foamroller_5"];
    [self addInfoRows:@[
        @[@"Result", [CoachoryUI coachoryDisplayNameForCode:item[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"rfeUsFurlLt"]]] ?: @"-"],
        @[@"Next Check-in", [item[@"nextFollowUpDate"] length] ? item[@"nextFollowUpDate"] : @"-"],
        @[@"Priority", [CoachoryUI coachoryDisplayNameForCode:item[@"priority"]] ?: @"-"]
    ] toCard:card top:46];
    [self addContentItem:card spacing:14];
}

- (void)buildActionButtons {
    UIView *row = [UIView new];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    UIButton *contacted = [self actionButton:@"Contacted" color:[self green] action:@selector(markContacted)];
    UIButton *needContinue = [self actionButton:@"Need Continue" color:[self purple] action:@selector(markNeedContinue)];
    UIButton *closed = [self actionButton:[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"CklxoGsVe"] color:[self orange] action:@selector(markClosed)];
    [row addSubview:contacted];
    [row addSubview:needContinue];
    [row addSubview:closed];
    [NSLayoutConstraint activateConstraints:@[
        [contacted.topAnchor constraintEqualToAnchor:row.topAnchor],
        [contacted.leadingAnchor constraintEqualToAnchor:row.leadingAnchor],
        [contacted.bottomAnchor constraintEqualToAnchor:row.bottomAnchor],
        [needContinue.topAnchor constraintEqualToAnchor:contacted.topAnchor],
        [needContinue.leadingAnchor constraintEqualToAnchor:contacted.trailingAnchor constant:8],
        [needContinue.widthAnchor constraintEqualToAnchor:contacted.widthAnchor],
        [needContinue.bottomAnchor constraintEqualToAnchor:contacted.bottomAnchor],
        [closed.topAnchor constraintEqualToAnchor:contacted.topAnchor],
        [closed.leadingAnchor constraintEqualToAnchor:needContinue.trailingAnchor constant:8],
        [closed.trailingAnchor constraintEqualToAnchor:row.trailingAnchor],
        [closed.widthAnchor constraintEqualToAnchor:contacted.widthAnchor],
        [closed.bottomAnchor constraintEqualToAnchor:contacted.bottomAnchor],
        [row.heightAnchor constraintEqualToConstant:44]
    ]];
    [self addContentItem:row spacing:20];
    [row.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor].active = YES;
}

- (GlassCard *)cardWithTitle:(NSString *)title imageName:(NSString *)imageName {
    GlassCard *card = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(14, 13, 14, 13)];
    card.cardCornerRadius = 16;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage imageNamed:imageName]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.contentMode = UIViewContentModeScaleAspectFit;
    [card.contentView addSubview:icon];
    UILabel *label = [self label:title size:16 weight:UIFontWeightSemibold color:[self navy]];
    [card.contentView addSubview:label];
    [NSLayoutConstraint activateConstraints:@[
        [icon.topAnchor constraintEqualToAnchor:card.contentView.topAnchor],
        [icon.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [icon.widthAnchor constraintEqualToConstant:28],
        [icon.heightAnchor constraintEqualToConstant:28],
        [label.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:10],
        [label.centerYAnchor constraintEqualToAnchor:icon.centerYAnchor]
    ]];
    return card;
}

- (void)addInfoRows:(NSArray<NSArray<NSString *> *> *)rows toCard:(GlassCard *)card top:(CGFloat)top {
    UILabel *previous = nil;
    for (NSArray<NSString *> *row in rows) {
        UILabel *label = [self label:row[0] size:12 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
        UILabel *value = [self label:row[1] size:13 weight:UIFontWeightRegular color:[self navy]];
        value.numberOfLines = 0;
        [card.contentView addSubview:label];
        [card.contentView addSubview:value];
        [NSLayoutConstraint activateConstraints:@[
            [label.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
            [label.topAnchor constraintEqualToAnchor:previous ? previous.bottomAnchor : card.contentView.topAnchor constant:previous ? 18 : top],
            [label.widthAnchor constraintEqualToConstant:96],
            [value.leadingAnchor constraintEqualToAnchor:label.trailingAnchor constant:12],
            [value.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
            [value.topAnchor constraintEqualToAnchor:label.topAnchor]
        ]];
        previous = value;
    }
    [previous.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor].active = YES;
}

- (UIButton *)actionButton:(NSString *)title color:(UIColor *)color action:(SEL)action {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    [button setTitle:title forState:UIControlStateNormal];
    [button setTitleColor:color forState:UIControlStateNormal];
    button.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    button.backgroundColor = [color colorWithAlphaComponent:0.12];
    button.layer.cornerRadius = 12;
    button.layer.borderWidth = 1;
    button.layer.borderColor = [color colorWithAlphaComponent:0.28].CGColor;
    [button addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return button;
}

- (UIView *)pill:(NSString *)text color:(UIColor *)color {
    UILabel *pill = [self label:text.length ? text : @"Pending" size:11 weight:UIFontWeightRegular color:color];
    pill.textAlignment = NSTextAlignmentCenter;
    pill.backgroundColor = [color colorWithAlphaComponent:0.12];
    pill.layer.cornerRadius = 11;
    pill.clipsToBounds = YES;
    [pill.heightAnchor constraintEqualToConstant:30].active = YES;
    return pill;
}

- (void)markContacted { [self updateStatus:@"contacted" result:@"contacted"]; }
- (void)markNeedContinue { [self updateStatus:@"needContinue" result:@"needContinue"]; }
- (void)markClosed { [self updateStatus:@"closed" result:@"notNow"]; }

- (void)updateStatus:(NSString *)status result:(NSString *)result {
    NSMutableDictionary *item = [self item];
    item[@"status"] = status;
    item[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"rfeUsFurlLt"]] = result;
    if ([status isEqualToString:@"closed"]) { item[@"closedAt"] = [RosterVault coachoryTodayString]; }
    [[RosterVault sharedVault] save];
    [self rebuildContent];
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
    label.numberOfLines = 1;
    label.adjustsFontSizeToFitWidth = YES;
    label.minimumScaleFactor = 0.76;
    return label;
}

- (UIColor *)colorForStatus:(NSString *)status {
    if ([status isEqualToString:@"contacted"] || [status isEqualToString:@"completed"]) { return [self green]; }
    if ([status isEqualToString:@"needContinue"]) { return [self purple]; }
    if ([status isEqualToString:@"closed"]) { return [CoachoryUI mutedInkColor]; }
    return [self purple];
}

- (void)goBack { [self.navigationController popViewControllerAnimated:YES]; }
- (UIColor *)navy { return [UIColor colorWithRed:0.02 green:0.12 blue:0.36 alpha:1.0]; }
- (UIColor *)green { return [UIColor colorWithRed:0.10 green:0.73 blue:0.44 alpha:1.0]; }
- (UIColor *)orange { return [UIColor colorWithRed:1.00 green:0.48 blue:0.10 alpha:1.0]; }
- (UIColor *)purple { return [UIColor colorWithRed:0.48 green:0.30 blue:1.0 alpha:1.0]; }

@end

@interface ReachQueueController ()
@property (nonatomic) UIScrollView *scrollView;
@property (nonatomic) UIView *contentView;
@property (nonatomic) UIView *lastContentItem;
@property (nonatomic) NSInteger selectedScope;
@property (nonatomic) NSArray<NSMutableDictionary *> *coachoryVisibleRows;
@property (nonatomic) NSArray<NSMutableDictionary *> *coachoryUpcomingRows;
@property (nonatomic) NSArray<UIButton *> *scopeButtons;
@property (nonatomic) NSArray<CheckInMetricView *> *metricViews;
@property (nonatomic) GlassCard *taskCard;
@property (nonatomic) GlassCard *upcomingCard;
@end

@implementation ReachQueueController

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
        [self.contentView.bottomAnchor constraintEqualToAnchor:self.scrollView.contentLayoutGuide.bottomAnchor constant:-24]
    ]];
    
    [self buildHeader];
    [self buildScopeBar];
    [self buildMetricsCard];
    [self buildTaskSections];
    [self buildAddButton];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(reloadCheckIns) name:CoachoryLedgerDidPulseNotification object:nil];
    [self reloadCheckIns];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    [self reloadCheckIns];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

- (void)buildHeader {
    UIView *header = [UIView new];
    [self addContentItem:header spacing:0];
    
    UILabel *title = [self label:@"Check-ins" size:34 weight:UIFontWeightSemibold color:[self navy]];
    [header addSubview:title];
    UILabel *subtitle = [self label:@"Manage client touchpoints" size:14 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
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
    [self addContentItem:container spacing:18];
    
    NSArray *titles = @[@"Today", @"Pending", @"All"];
    NSMutableArray *buttons = [NSMutableArray array];
    UIButton *previous = nil;
    for (NSInteger index = 0; index < titles.count; index++) {
        UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
        button.translatesAutoresizingMaskIntoConstraints = NO;
        button.tag = index;
        button.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
        [button setTitle:titles[index] forState:UIControlStateNormal];
        [button addTarget:self action:@selector(scopeTapped:) forControlEvents:UIControlEventTouchUpInside];
        [container addSubview:button];
        [buttons addObject:button];
        [NSLayoutConstraint activateConstraints:@[
            [button.topAnchor constraintEqualToAnchor:container.topAnchor constant:8],
            [button.bottomAnchor constraintEqualToAnchor:container.bottomAnchor constant:-8]
        ]];
        if (previous) {
            [NSLayoutConstraint activateConstraints:@[
                [button.leadingAnchor constraintEqualToAnchor:previous.trailingAnchor],
                [button.widthAnchor constraintEqualToAnchor:previous.widthAnchor]
            ]];
        } else {
            [button.leadingAnchor constraintEqualToAnchor:container.leadingAnchor constant:8].active = YES;
        }
        previous = button;
    }
    [previous.trailingAnchor constraintEqualToAnchor:container.trailingAnchor constant:-8].active = YES;
    self.scopeButtons = buttons;
    
    [NSLayoutConstraint activateConstraints:@[
        [container.heightAnchor constraintEqualToConstant:52]
    ]];
}

- (void)buildMetricsCard {
    GlassCard *card = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(18, 16, 18, 16)];
    card.cardCornerRadius = 16;
    NSArray *items = @[
        @[@"Today", [self blue], @"Crunch_1"],
        @[@"High Priority", [self orange], @"Crunch_2"],
        @[@"Need Reply", [self purple], @"Crunch_3"],
        @[@"Renewals", [self green], @"Crunch_4"]
    ];
    NSMutableArray *metrics = [NSMutableArray array];
    UIView *previous = nil;
    for (NSArray *item in items) {
        CheckInMetricView *metric = [[CheckInMetricView alloc] initWithTitle:item[0] color:item[1] imageName:item[2]];
        [card.contentView addSubview:metric];
        [metrics addObject:metric];
        [NSLayoutConstraint activateConstraints:@[
            [metric.topAnchor constraintEqualToAnchor:card.contentView.topAnchor],
            [metric.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor]
        ]];
        if (previous) {
            UIView *line = [self verticalDivider];
            [card.contentView addSubview:line];
            [NSLayoutConstraint activateConstraints:@[
                [line.leadingAnchor constraintEqualToAnchor:previous.trailingAnchor],
                [line.centerYAnchor constraintEqualToAnchor:card.contentView.centerYAnchor],
                [line.widthAnchor constraintEqualToConstant:0.5],
                [line.heightAnchor constraintEqualToConstant:92],
                [metric.leadingAnchor constraintEqualToAnchor:line.trailingAnchor],
                [metric.widthAnchor constraintEqualToAnchor:previous.widthAnchor]
            ]];
        } else {
            [metric.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor constant:-10].active = YES;
        }
        previous = metric;
    }
    [previous.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor constant:10].active = YES;
    self.metricViews = metrics;
    [self addContentItem:card spacing:12];
}

- (void)buildTaskSections {
    UILabel *taskTitle = [self label:@"Today's Tasks" size:18 weight:UIFontWeightSemibold color:[self navy]];
    [self addContentItem:taskTitle spacing:20];
    
    self.taskCard = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(0, 16, 0, 16)];
    self.taskCard.cardCornerRadius = 16;
    [self addContentItem:self.taskCard spacing:8];
    
    UIView *upcomingHeader = [UIView new];
    upcomingHeader.translatesAutoresizingMaskIntoConstraints = NO;
    UILabel *upcomingTitle = [self label:@"Upcoming" size:18 weight:UIFontWeightSemibold color:[self navy]];
    [upcomingHeader addSubview:upcomingTitle];
    [NSLayoutConstraint activateConstraints:@[
        [upcomingHeader.heightAnchor constraintEqualToConstant:28],
        [upcomingTitle.leadingAnchor constraintEqualToAnchor:upcomingHeader.leadingAnchor],
        [upcomingTitle.centerYAnchor constraintEqualToAnchor:upcomingHeader.centerYAnchor],
        [upcomingTitle.trailingAnchor constraintLessThanOrEqualToAnchor:upcomingHeader.trailingAnchor]
    ]];
    [self addContentItem:upcomingHeader spacing:22];
    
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
    [button addTarget:self action:@selector(addCheckIn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:button];
    [NSLayoutConstraint activateConstraints:@[
        [button.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-16],
        [button.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor constant:-98],
        [button.widthAnchor constraintEqualToConstant:48],
        [button.heightAnchor constraintEqualToConstant:48]
    ]];
}

- (void)reloadCheckIns {
    [[RosterVault sharedVault] weaveAutomaticCheckIns];
    NSSet *unfinished = [NSSet setWithArray:@[@"pending", @"contacted", @"noReply", @"needContinue"]];
    NSMutableArray *visible = [NSMutableArray array];
    NSMutableArray *upcoming = [NSMutableArray array];
    for (NSMutableDictionary *item in [RosterVault sharedVault].followUps) {
        BOOL isToday = [RosterVault coachoryIsDateStringToday:item[@"followUpDate"]];
        BOOL isUpcoming = [RosterVault coachoryDaysSinceDateString:item[@"followUpDate"]] < 0;
        BOOL include = self.selectedScope == 2;
        if (self.selectedScope == 0) { include = isToday; }
        if (self.selectedScope == 1) { include = [unfinished containsObject:item[@"status"]]; }
        if (include) { [visible addObject:item]; }
        if (isUpcoming && [unfinished containsObject:item[@"status"]]) { [upcoming addObject:item]; }
    }
    self.coachoryVisibleRows = visible;
    self.coachoryUpcomingRows = [upcoming subarrayWithRange:NSMakeRange(0, MIN(upcoming.count, 2))];
    [self refreshScopeButtons];
    [self refreshMetrics];
    [self rebuildListInCard:self.taskCard items:self.coachoryVisibleRows empty:@"No check-ins in this view"];
    [self rebuildListInCard:self.upcomingCard items:self.coachoryUpcomingRows empty:@"No upcoming check-ins"];
}

- (void)refreshScopeButtons {
    for (UIButton *button in self.scopeButtons) {
        BOOL selected = button.tag == self.selectedScope;
        button.backgroundColor = selected ? [UIColor colorWithRed:0.86 green:0.91 blue:1 alpha:0.70] : UIColor.clearColor;
        button.layer.cornerRadius = 12;
        [button setTitleColor:selected ? [self navy] : [CoachoryUI mutedInkColor] forState:UIControlStateNormal];
    }
}

- (void)refreshMetrics {
    NSInteger today = 0, high = 0, needReply = 0, renewals = 0;
    for (NSDictionary *item in [RosterVault sharedVault].followUps) {
        if ([RosterVault coachoryIsDateStringToday:item[@"followUpDate"]]) { today += 1; }
        if ([item[@"priority"] isEqualToString:@"high"]) { high += 1; }
        if ([item[@"status"] isEqualToString:@"pending"] || [item[@"status"] isEqualToString:@"noReply"] || [item[@"status"] isEqualToString:@"needContinue"]) { needReply += 1; }
        if ([item[@"type"] isEqualToString:@"renewalFollowUp"]) { renewals += 1; }
    }
    NSArray *values = @[@(today), @(high), @(needReply), @(renewals)];
    for (NSInteger index = 0; index < self.metricViews.count; index++) {
        self.metricViews[index].valueLabel.text = [values[index] stringValue];
    }
}

- (void)rebuildListInCard:(GlassCard *)card items:(NSArray<NSMutableDictionary *> *)items empty:(NSString *)emptyText {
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
        UIView *row = [self taskRow:items[index]];
        [card.contentView addSubview:row];
        [NSLayoutConstraint activateConstraints:@[
            [row.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
            [row.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
            [row.heightAnchor constraintEqualToConstant:84],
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

- (UIView *)taskRow:(NSMutableDictionary *)item {
    UIView *row = [UIView new];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    NSDictionary *client = [[RosterVault sharedVault] rosterClientWithId:item[@"clientId"]];
    UIImageView *avatar = [UIImageView new];
    avatar.translatesAutoresizingMaskIntoConstraints = NO;
    avatar.image = [UIImage imageNamed:@"Intake"];
    avatar.contentMode = UIViewContentModeScaleAspectFill;
    avatar.backgroundColor = [[self colorForPriority:item[@"priority"]] colorWithAlphaComponent:0.16];
    avatar.layer.cornerRadius = 26;
    avatar.clipsToBounds = YES;
    [row addSubview:avatar];
    
    UILabel *name = [self label:client[@"name"] ?: @"Client" size:14 weight:UIFontWeightSemibold color:[self navy]];
    [row addSubview:name];
    UILabel *type = [self label:[CoachoryUI coachoryDisplayNameForCode:item[@"type"]] size:12 weight:UIFontWeightRegular color:[self purple]];
    [row addSubview:type];
    UILabel *reason = [self label:[item[@"reason"] length] ? item[@"reason"] : [self fallbackReasonForItem:item] size:11 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    [row addSubview:reason];
    
    UILabel *priority = [self smallPill:[CoachoryUI coachoryDisplayNameForCode:item[@"priority"]] color:[self colorForPriority:item[@"priority"]]];
    [row addSubview:priority];
    UILabel *status = [self smallPill:[CoachoryUI coachoryDisplayNameForCode:item[@"status"]] color:[self colorForStatus:item[@"status"]]];
    [row addSubview:status];
    
    UILabel *time = [self label:[self displayTimeForItem:item] size:12 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    time.textAlignment = NSTextAlignmentRight;
    [row addSubview:time];
    UIImageView *chevron = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.right"]];
    chevron.translatesAutoresizingMaskIntoConstraints = NO;
    chevron.tintColor = [CoachoryUI mutedInkColor];
    [row addSubview:chevron];
    
    UIButton *tap = [UIButton buttonWithType:UIButtonTypeCustom];
    tap.translatesAutoresizingMaskIntoConstraints = NO;
    tap.accessibilityIdentifier = item[@"id"];
    [tap addTarget:self action:@selector(rowTapped:) forControlEvents:UIControlEventTouchUpInside];
    [row addSubview:tap];
    
    [NSLayoutConstraint activateConstraints:@[
        [avatar.leadingAnchor constraintEqualToAnchor:row.leadingAnchor],
        [avatar.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [avatar.widthAnchor constraintEqualToConstant:52],
        [avatar.heightAnchor constraintEqualToConstant:52],
        [name.leadingAnchor constraintEqualToAnchor:avatar.trailingAnchor constant:14],
        [name.topAnchor constraintEqualToAnchor:row.topAnchor constant:14],
        [name.trailingAnchor constraintLessThanOrEqualToAnchor:priority.leadingAnchor constant:-8],
        [type.leadingAnchor constraintEqualToAnchor:name.leadingAnchor],
        [type.trailingAnchor constraintLessThanOrEqualToAnchor:priority.leadingAnchor constant:-8],
        [type.topAnchor constraintEqualToAnchor:name.bottomAnchor constant:4],
        [reason.leadingAnchor constraintEqualToAnchor:name.leadingAnchor],
        [reason.trailingAnchor constraintLessThanOrEqualToAnchor:priority.leadingAnchor constant:-8],
        [reason.topAnchor constraintEqualToAnchor:type.bottomAnchor constant:4],
        [priority.trailingAnchor constraintEqualToAnchor:time.leadingAnchor constant:-12],
        [priority.topAnchor constraintEqualToAnchor:row.topAnchor constant:14],
        [priority.widthAnchor constraintEqualToConstant:74],
        [status.trailingAnchor constraintEqualToAnchor:priority.trailingAnchor],
        [status.topAnchor constraintEqualToAnchor:priority.bottomAnchor constant:7],
        [status.widthAnchor constraintEqualToConstant:74],
        [time.trailingAnchor constraintEqualToAnchor:chevron.leadingAnchor constant:-12],
        [time.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [time.widthAnchor constraintEqualToConstant:64],
        [chevron.trailingAnchor constraintEqualToAnchor:row.trailingAnchor constant:-2],
        [chevron.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [tap.topAnchor constraintEqualToAnchor:row.topAnchor],
        [tap.leadingAnchor constraintEqualToAnchor:row.leadingAnchor],
        [tap.trailingAnchor constraintEqualToAnchor:row.trailingAnchor],
        [tap.bottomAnchor constraintEqualToAnchor:row.bottomAnchor]
    ]];
    return row;
}

- (NSString *)fallbackReasonForItem:(NSDictionary *)item {
    if ([item[@"type"] isEqualToString:@"renewalFollowUp"]) { return @"Sessions are running low"; }
    if ([item[@"type"] isEqualToString:@"trialFollowUp"]) { return @"Trial session needs a check-in"; }
    if ([item[@"type"] isEqualToString:@"noRecentContact"]) { return @"No recent contact"; }
    if ([item[@"type"] isEqualToString:@"trainingFeedback"]) { return @"Training feedback due"; }
    return @"Client touchpoint";
}

- (NSString *)displayTimeForItem:(NSDictionary *)item {
    NSString *date = item[@"followUpDate"];
    if ([RosterVault coachoryIsDateStringToday:date]) { return @"Today"; }
    if ([RosterVault coachoryDaysSinceDateString:date] == -1) { return @"Tomorrow"; }
    return [CoachoryUI compactDate:date];
}

- (UILabel *)smallPill:(NSString *)text color:(UIColor *)color {
    UILabel *pill = [UILabel new];
    pill.translatesAutoresizingMaskIntoConstraints = NO;
    pill.text = text.length ? text : @"Pending";
    pill.textColor = color;
    pill.textAlignment = NSTextAlignmentCenter;
    pill.font = [UIFont systemFontOfSize:10 weight:UIFontWeightRegular];
    pill.backgroundColor = [color colorWithAlphaComponent:0.12];
    pill.layer.cornerRadius = 9;
    pill.clipsToBounds = YES;
    [pill.heightAnchor constraintEqualToConstant:24].active = YES;
    return pill;
}

- (void)scopeTapped:(UIButton *)sender {
    self.selectedScope = sender.tag;
    [self reloadCheckIns];
    [self.view layoutIfNeeded];
    [self.scrollView setContentOffset:CGPointZero animated:NO];
}

- (void)showAllScope {
    self.selectedScope = 2;
    [self reloadCheckIns];
    [self.view layoutIfNeeded];
    [self.scrollView setContentOffset:CGPointZero animated:NO];
}

- (void)addCheckIn {
    ReachFormController *form = [ReachFormController new];
    form.hidesBottomBarWhenPushed = YES;
    [self.navigationController pushViewController:form animated:YES];
}

- (void)rowTapped:(UIButton *)sender {
    CheckInDetailController *detail = [[CheckInDetailController alloc] initWithItemId:sender.accessibilityIdentifier];
    detail.hidesBottomBarWhenPushed = YES;
    [self.navigationController pushViewController:detail animated:YES];
}

- (NSMutableDictionary *)itemWithId:(NSString *)itemId {
    for (NSMutableDictionary *item in [RosterVault sharedVault].followUps) {
        if ([item[@"id"] isEqualToString:itemId]) { return item; }
    }
    return nil;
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
    label.numberOfLines = 1;
    label.adjustsFontSizeToFitWidth = YES;
    label.minimumScaleFactor = 0.76;
    return label;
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

- (UIColor *)colorForPriority:(NSString *)priority {
    if ([priority isEqualToString:@"high"]) { return [self orange]; }
    if ([priority isEqualToString:@"low"]) { return [self green]; }
    return [self orange];
}

- (UIColor *)colorForStatus:(NSString *)status {
    if ([status isEqualToString:@"contacted"] || [status isEqualToString:@"completed"]) { return [self green]; }
    if ([status isEqualToString:@"noReply"]) { return [self blue]; }
    if ([status isEqualToString:@"needContinue"]) { return [self purple]; }
    if ([status isEqualToString:@"closed"]) { return [CoachoryUI mutedInkColor]; }
    return [self purple];
}

- (UIColor *)navy { return [UIColor colorWithRed:0.02 green:0.12 blue:0.36 alpha:1.0]; }
- (UIColor *)blue { return [UIColor colorWithRed:0.08 green:0.47 blue:1.0 alpha:1.0]; }
- (UIColor *)green { return [UIColor colorWithRed:0.10 green:0.73 blue:0.44 alpha:1.0]; }
- (UIColor *)orange { return [UIColor colorWithRed:1.00 green:0.48 blue:0.10 alpha:1.0]; }
- (UIColor *)purple { return [UIColor colorWithRed:0.48 green:0.30 blue:1.0 alpha:1.0]; }

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
