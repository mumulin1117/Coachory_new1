#import "SessionEditController.h"
#import "AppBackground.h"
#import "GlassCard.h"
#import "PrimaryButton.h"
#import "RosterVault.h"
#import "CoachoryUI.h"

@interface SessionRunePill : UIControl
@property (nonatomic, copy) NSString *value;
@property (nonatomic) UIColor *accentColor;
@property (nonatomic) UILabel *titleLabel;
@property (nonatomic) UIImageView *iconBlock;
@property (nonatomic) BOOL iconHidden;
@property (nonatomic) BOOL verticalLayout;
@property (nonatomic) NSLayoutConstraint *titleLeadingConstraint;
@property (nonatomic) NSLayoutConstraint *titleTrailingConstraint;
@property (nonatomic) NSLayoutConstraint *titleCenterXConstraint;
@property (nonatomic) NSLayoutConstraint *iconCenterYConstraint;
@property (nonatomic) NSLayoutConstraint *iconLeadingConstraint;
@property (nonatomic) NSLayoutConstraint *iconWidthConstraint;
@property (nonatomic) NSLayoutConstraint *iconHeightConstraint;
@property (nonatomic) NSLayoutConstraint *titleCenterYConstraint;
@property (nonatomic) UIFont *normalTitleFont;
@property (nonatomic) UIFont *selectedTitleFont;
- (instancetype)initWithTitle:(NSString *)title value:(NSString *)value color:(UIColor *)color;
@end

@implementation SessionRunePill

- (instancetype)initWithTitle:(NSString *)title value:(NSString *)value color:(UIColor *)color {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _value = [value copy];
        _accentColor = color;
        self.translatesAutoresizingMaskIntoConstraints = NO;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        self.layer.borderWidth = 1;
        self.layer.borderColor = [UIColor colorWithRed:0.72 green:0.77 blue:0.91 alpha:0.45].CGColor;
        
        self.iconBlock = [UIImageView new];
        self.iconBlock.translatesAutoresizingMaskIntoConstraints = NO;
        self.iconBlock.backgroundColor = [color colorWithAlphaComponent:0.18];
        self.iconBlock.layer.cornerRadius = 4;
        self.iconBlock.clipsToBounds = YES;
        [self addSubview:self.iconBlock];
        
        self.titleLabel = [UILabel new];
        self.titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
        self.titleLabel.text = title;
        self.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
        self.titleLabel.textColor = color;
        [self addSubview:self.titleLabel];
        self.normalTitleFont = self.titleLabel.font;
        self.selectedTitleFont = self.titleLabel.font;
        
        self.iconCenterYConstraint = [self.iconBlock.centerYAnchor constraintEqualToAnchor:self.centerYAnchor];
        self.iconLeadingConstraint = [self.iconBlock.leadingAnchor constraintGreaterThanOrEqualToAnchor:self.leadingAnchor constant:12];
        self.iconWidthConstraint = [self.iconBlock.widthAnchor constraintEqualToConstant:14];
        self.iconHeightConstraint = [self.iconBlock.heightAnchor constraintEqualToConstant:14];
        self.titleLeadingConstraint = [self.titleLabel.leadingAnchor constraintEqualToAnchor:self.iconBlock.trailingAnchor constant:7];
        self.titleTrailingConstraint = [self.titleLabel.trailingAnchor constraintLessThanOrEqualToAnchor:self.trailingAnchor constant:-10];
        self.titleCenterXConstraint = [self.titleLabel.centerXAnchor constraintEqualToAnchor:self.centerXAnchor constant:10];
        self.titleCenterYConstraint = [self.titleLabel.centerYAnchor constraintEqualToAnchor:self.centerYAnchor];
        [NSLayoutConstraint activateConstraints:@[
            self.iconCenterYConstraint,
            self.iconLeadingConstraint,
            self.iconWidthConstraint,
            self.iconHeightConstraint,
            self.titleLeadingConstraint,
            self.titleCenterYConstraint,
            self.titleTrailingConstraint,
            self.titleCenterXConstraint
        ]];
        [self applyStyle];
    }
    return self;
}

- (void)setSelected:(BOOL)selected {
    [super setSelected:selected];
    [self applyStyle];
}

- (void)setIconHidden:(BOOL)iconHidden {
    _iconHidden = iconHidden;
    self.iconBlock.hidden = iconHidden;
    self.titleLeadingConstraint.active = !iconHidden;
    self.titleTrailingConstraint.active = !iconHidden;
    self.titleCenterXConstraint.active = !iconHidden;
    if (iconHidden) {
        [NSLayoutConstraint activateConstraints:@[
            [self.titleLabel.leadingAnchor constraintGreaterThanOrEqualToAnchor:self.leadingAnchor constant:8],
            [self.titleLabel.trailingAnchor constraintLessThanOrEqualToAnchor:self.trailingAnchor constant:-8],
            [self.titleLabel.centerXAnchor constraintEqualToAnchor:self.centerXAnchor]
        ]];
    }
}

- (void)setVerticalLayout:(BOOL)verticalLayout {
    _verticalLayout = verticalLayout;
    if (!verticalLayout) { return; }
    self.iconCenterYConstraint.active = NO;
    self.iconLeadingConstraint.active = NO;
    self.titleLeadingConstraint.active = NO;
    self.titleTrailingConstraint.active = NO;
    self.titleCenterXConstraint.active = NO;
    self.titleCenterYConstraint.active = NO;
    self.titleLabel.textAlignment = NSTextAlignmentCenter;
    [NSLayoutConstraint activateConstraints:@[
        [self.iconBlock.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
        [self.iconBlock.bottomAnchor constraintEqualToAnchor:self.centerYAnchor constant:-2],
        [self.titleLabel.topAnchor constraintEqualToAnchor:self.iconBlock.bottomAnchor constant:6],
        [self.titleLabel.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:5],
        [self.titleLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-5]
    ]];
}

- (void)applyStyle {
    self.backgroundColor = [self.accentColor colorWithAlphaComponent:self.isSelected ? 0.13 : 0.04];
    self.layer.borderColor = [self.accentColor colorWithAlphaComponent:self.isSelected ? 0.95 : 0.20].CGColor;
    self.titleLabel.textColor = self.isSelected ? self.accentColor : [UIColor colorWithRed:0.33 green:0.40 blue:0.58 alpha:1.0];
    self.titleLabel.font = self.isSelected ? self.selectedTitleFont : self.normalTitleFont;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.layer.cornerRadius = 12;
}

@end

@interface SessionEditController () <UITextViewDelegate>
@property (nonatomic) UIScrollView *scrollView;
@property (nonatomic) UIView *contentView;
@property (nonatomic) UIView *lastContentItem;
@property (nonatomic) NSMutableDictionary *sessionDraftClient;
@property (nonatomic) NSString *sessionDraftDate;
@property (nonatomic) NSString *sessionDraftTime;
@property (nonatomic) NSString *sessionDraftTheme;
@property (nonatomic) NSString *coachoryStatusChoice;
@property (nonatomic) NSInteger sessionDraftMinutes;
@property (nonatomic) UITextView *notesTextView;
@property (nonatomic) UILabel *clientNameLabel;
@property (nonatomic) UILabel *clientMetaLabel;
@property (nonatomic) UILabel *dateValueLabel;
@property (nonatomic) UILabel *timeValueLabel;
@property (nonatomic) NSMutableArray<SessionRunePill *> *durationPills;
@property (nonatomic) NSMutableArray<SessionRunePill *> *themePills;
@property (nonatomic) NSMutableArray<SessionRunePill *> *statusPills;
@end

@implementation SessionEditController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"";
    self.sessionDraftClient = [RosterVault sharedVault].clients.firstObject;
    self.sessionDraftDate = [RosterVault coachoryTodayString];
    self.sessionDraftTime = @"08:30";
    self.sessionDraftTheme = @"Lower Body";
    self.coachoryStatusChoice = @"scheduled";
    self.sessionDraftMinutes = 60;
    self.durationPills = [NSMutableArray array];
    self.themePills = [NSMutableArray array];
    self.statusPills = [NSMutableArray array];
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
        [self.contentView.topAnchor constraintEqualToAnchor:self.scrollView.contentLayoutGuide.topAnchor constant:74],
        [self.contentView.leadingAnchor constraintEqualToAnchor:self.scrollView.frameLayoutGuide.leadingAnchor constant:12],
        [self.contentView.trailingAnchor constraintEqualToAnchor:self.scrollView.frameLayoutGuide.trailingAnchor constant:-12],
        [self.contentView.bottomAnchor constraintEqualToAnchor:self.scrollView.contentLayoutGuide.bottomAnchor constant:-24]
    ]];
    
    [self buildHeader];
    [self buildClientSection];
    [self buildDateTimeSection];
    [self buildDurationSection];
    [self buildThemeSection];
    [self buildStatusSection];
    [self buildNotesSection];
    [self.lastContentItem.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor].active = YES;
    [self refreshSelections];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

- (void)buildHeader {
    UIView *header = [UIView new];
    header.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:header];
    
    UIButton *back = [self imageHeaderButton:@"Stamina" imageSize:CGSizeMake(28, 28)];
    [back addTarget:self action:@selector(cancel) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:back];
    
    UILabel *title = [self label:@"New Session" size:24 weight:UIFontWeightSemibold color:[self navy]];
    [header addSubview:title];
    
    UILabel *subtitle = [self label:@"Plan a coaching session" size:12 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    [header addSubview:subtitle];
    
    UIButton *save = [UIButton buttonWithType:UIButtonTypeCustom];
    save.translatesAutoresizingMaskIntoConstraints = NO;
    UIImage *saveIcon = [[UIImage imageNamed:@"Cable"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    [save setImage:saveIcon forState:UIControlStateNormal];
    save.imageView.contentMode = UIViewContentModeScaleAspectFit;
    [save addTarget:self action:@selector(saveSession) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:save];
    
    [NSLayoutConstraint activateConstraints:@[
        [header.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [header.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [header.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [header.heightAnchor constraintEqualToConstant:74],
        [back.leadingAnchor constraintEqualToAnchor:header.leadingAnchor constant:12],
        [back.topAnchor constraintEqualToAnchor:header.topAnchor constant:8],
        [back.widthAnchor constraintEqualToConstant:36],
        [back.heightAnchor constraintEqualToConstant:36],
        [title.leadingAnchor constraintEqualToAnchor:back.trailingAnchor constant:14],
        [title.topAnchor constraintEqualToAnchor:header.topAnchor constant:10],
        [subtitle.leadingAnchor constraintEqualToAnchor:title.leadingAnchor],
        [subtitle.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:1],
        [save.trailingAnchor constraintEqualToAnchor:header.trailingAnchor constant:-12],
        [save.centerYAnchor constraintEqualToAnchor:back.centerYAnchor],
        [save.widthAnchor constraintEqualToConstant:54],
        [save.heightAnchor constraintEqualToConstant:28]
    ]];
}

- (void)buildClientSection {
    GlassCard *card = [self sectionCardWithTitle:@"Client" color:[self purple] imageName:@"Kettlebell_1"];
    
    UIView *box = [UIView new];
    box.translatesAutoresizingMaskIntoConstraints = NO;
    box.backgroundColor = [UIColor colorWithWhite:1 alpha:0.38];
    box.layer.cornerRadius = 14;
    box.layer.cornerCurve = kCACornerCurveContinuous;
    box.layer.borderWidth = 1;
    box.layer.borderColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.90 alpha:0.42].CGColor;
    [card.contentView addSubview:box];
    
    UIImageView *avatar = [UIImageView new];
    avatar.translatesAutoresizingMaskIntoConstraints = NO;
    avatar.image = [UIImage imageNamed:@"Intake"];
    avatar.contentMode = UIViewContentModeScaleAspectFill;
    avatar.backgroundColor = [[self blue] colorWithAlphaComponent:0.13];
    avatar.layer.cornerRadius = 28;
    avatar.clipsToBounds = YES;
    [box addSubview:avatar];
    
    self.clientNameLabel = [self label:@"Client" size:16 weight:UIFontWeightSemibold color:[self navy]];
    [box addSubview:self.clientNameLabel];
    
    self.clientMetaLabel = [self label:@"Select client" size:12 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    [box addSubview:self.clientMetaLabel];
    
    UIImageView *chevron = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.down"]];
    chevron.translatesAutoresizingMaskIntoConstraints = NO;
    chevron.tintColor = [CoachoryUI mutedInkColor];
    [box addSubview:chevron];
    
    UIButton *tap = [UIButton buttonWithType:UIButtonTypeCustom];
    tap.translatesAutoresizingMaskIntoConstraints = NO;
    [tap addTarget:self action:@selector(chooseClient) forControlEvents:UIControlEventTouchUpInside];
    [box addSubview:tap];
    
    [NSLayoutConstraint activateConstraints:@[
        [box.topAnchor constraintEqualToAnchor:card.contentView.topAnchor constant:40],
        [box.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [box.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [box.heightAnchor constraintEqualToConstant:76],
        [box.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor],
        [avatar.leadingAnchor constraintEqualToAnchor:box.leadingAnchor constant:16],
        [avatar.centerYAnchor constraintEqualToAnchor:box.centerYAnchor],
        [avatar.widthAnchor constraintEqualToConstant:56],
        [avatar.heightAnchor constraintEqualToConstant:56],
        [self.clientNameLabel.leadingAnchor constraintEqualToAnchor:avatar.trailingAnchor constant:16],
        [self.clientNameLabel.topAnchor constraintEqualToAnchor:avatar.topAnchor constant:8],
        [self.clientMetaLabel.leadingAnchor constraintEqualToAnchor:self.clientNameLabel.leadingAnchor],
        [self.clientMetaLabel.topAnchor constraintEqualToAnchor:self.clientNameLabel.bottomAnchor constant:4],
        [chevron.trailingAnchor constraintEqualToAnchor:box.trailingAnchor constant:-18],
        [chevron.centerYAnchor constraintEqualToAnchor:box.centerYAnchor],
        [tap.topAnchor constraintEqualToAnchor:box.topAnchor],
        [tap.leadingAnchor constraintEqualToAnchor:box.leadingAnchor],
        [tap.trailingAnchor constraintEqualToAnchor:box.trailingAnchor],
        [tap.bottomAnchor constraintEqualToAnchor:box.bottomAnchor]
    ]];
    [self addContentItem:card spacing:0];
}

- (void)buildDateTimeSection {
    GlassCard *card = [self sectionCardWithTitle:@"Date & Time" color:[self blue] imageName:@"Kettlebell_2"];
    UIView *dateBox = [self valueBoxWithTitle:@"Date"];
    UIView *timeBox = [self valueBoxWithTitle:@"Start Time"];
    self.dateValueLabel = [self label:self.sessionDraftDate size:16 weight:UIFontWeightRegular color:[self navy]];
    self.timeValueLabel = [self label:self.sessionDraftTime size:16 weight:UIFontWeightRegular color:[self navy]];
    [dateBox addSubview:self.dateValueLabel];
    [timeBox addSubview:self.timeValueLabel];
    [card.contentView addSubview:dateBox];
    [card.contentView addSubview:timeBox];
    [self addTapToView:dateBox selector:@selector(editDate)];
    [self addTapToView:timeBox selector:@selector(editTime)];
    
    [NSLayoutConstraint activateConstraints:@[
        [dateBox.topAnchor constraintEqualToAnchor:card.contentView.topAnchor constant:40],
        [dateBox.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [dateBox.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor],
        [timeBox.topAnchor constraintEqualToAnchor:dateBox.topAnchor],
        [timeBox.leadingAnchor constraintEqualToAnchor:dateBox.trailingAnchor constant:10],
        [timeBox.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [timeBox.bottomAnchor constraintEqualToAnchor:dateBox.bottomAnchor],
        [timeBox.widthAnchor constraintEqualToAnchor:dateBox.widthAnchor],
        [self.dateValueLabel.leadingAnchor constraintEqualToAnchor:dateBox.leadingAnchor constant:14],
        [self.dateValueLabel.bottomAnchor constraintEqualToAnchor:dateBox.bottomAnchor constant:-13],
        [self.timeValueLabel.leadingAnchor constraintEqualToAnchor:timeBox.leadingAnchor constant:14],
        [self.timeValueLabel.bottomAnchor constraintEqualToAnchor:timeBox.bottomAnchor constant:-13]
    ]];
    [self addContentItem:card spacing:12];
}

- (void)buildDurationSection {
    GlassCard *card = [self sectionCardWithTitle:@"Duration" color:[self green] imageName:@"Kettlebell_3"];
    UIView *row = [UIView new];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    [card.contentView addSubview:row];
    NSArray *items = @[@[@"30 min", @30], @[@"45 min", @45], @[@"60 min", @60], @[@"90 min", @90]];
    UIView *previous = nil;
    for (NSArray *item in items) {
        SessionRunePill *pill = [[SessionRunePill alloc] initWithTitle:item[0] value:[item[1] stringValue] color:[self blue]];
        pill.iconHidden = YES;
        [pill addTarget:self action:@selector(durationTapped:) forControlEvents:UIControlEventTouchUpInside];
        [row addSubview:pill];
        [self.durationPills addObject:pill];
        [NSLayoutConstraint activateConstraints:@[
            [pill.topAnchor constraintEqualToAnchor:row.topAnchor],
            [pill.bottomAnchor constraintEqualToAnchor:row.bottomAnchor],
            [pill.heightAnchor constraintEqualToConstant:40]
        ]];
        if (previous) {
            [NSLayoutConstraint activateConstraints:@[
                [pill.leadingAnchor constraintEqualToAnchor:previous.trailingAnchor constant:10],
                [pill.widthAnchor constraintEqualToAnchor:previous.widthAnchor]
            ]];
        } else {
            [pill.leadingAnchor constraintEqualToAnchor:row.leadingAnchor].active = YES;
        }
        previous = pill;
    }
    [previous.trailingAnchor constraintEqualToAnchor:row.trailingAnchor].active = YES;
    [self pinView:row inCard:card top:40 bottom:0];
    [self addContentItem:card spacing:12];
}

- (void)buildThemeSection {
    GlassCard *card = [self sectionCardWithTitle:@"Training Theme" color:[self purple] imageName:@"Kettlebell_4"];
    UIView *row = [UIView new];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    [card.contentView addSubview:row];
    NSArray *items = @[
        @[@"Lower Body", @"Lower Body", [self purple], @"Deficit_1"],
        @[@"Upper Body", @"Upper Body", [self blue], @"Deficit_2"],
        @[@"Core", @"Core", [self orange], @"Deficit_3"],
        @[@"Stretching", @"Stretching", [self purple], @"Deficit_4"],
        @[@"Trial", @"Trial Session", [CoachoryUI mutedInkColor], @"Deficit_5"]
    ];
    UIView *previous = nil;
    for (NSArray *item in items) {
        SessionRunePill *pill = [[SessionRunePill alloc] initWithTitle:item[0] value:item[1] color:item[2]];
        pill.iconBlock.image = [UIImage imageNamed:item[3]];
        pill.iconBlock.backgroundColor = UIColor.clearColor;
        pill.iconBlock.layer.cornerRadius = 0;
        pill.iconWidthConstraint.constant = 16;
        pill.iconHeightConstraint.constant = 16;
        pill.normalTitleFont = [UIFont systemFontOfSize:8 weight:UIFontWeightRegular];
        pill.selectedTitleFont = [UIFont systemFontOfSize:8 weight:UIFontWeightSemibold];
        pill.titleLabel.font = pill.normalTitleFont;
        pill.verticalLayout = YES;
        [pill addTarget:self action:@selector(themeTapped:) forControlEvents:UIControlEventTouchUpInside];
        [row addSubview:pill];
        [self.themePills addObject:pill];
        [NSLayoutConstraint activateConstraints:@[
            [pill.topAnchor constraintEqualToAnchor:row.topAnchor],
            [pill.bottomAnchor constraintEqualToAnchor:row.bottomAnchor],
            [pill.heightAnchor constraintEqualToConstant:58]
        ]];
        if (previous) {
            [NSLayoutConstraint activateConstraints:@[
                [pill.leadingAnchor constraintEqualToAnchor:previous.trailingAnchor constant:8],
                [pill.widthAnchor constraintEqualToAnchor:previous.widthAnchor]
            ]];
        } else {
            [pill.leadingAnchor constraintEqualToAnchor:row.leadingAnchor].active = YES;
        }
        previous = pill;
    }
    [previous.trailingAnchor constraintEqualToAnchor:row.trailingAnchor].active = YES;
    [self pinView:row inCard:card top:40 bottom:0];
    [self addContentItem:card spacing:12];
}

- (void)buildStatusSection {
    GlassCard *card = [self sectionCardWithTitle:@"Status" color:[self orange] imageName:@"Kettlebell_5"];
    UIView *row = [UIView new];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    [card.contentView addSubview:row];
    NSArray *items = @[
        @[@"Scheduled", @"scheduled", [self orange], @"Bench_1"],
        @[@"Completed", @"completed", [self green], @"Bench_2"],
        @[@"Cancelled", @"cancelled", [self red], @"Bench_3"]
    ];
    UIView *previous = nil;
    for (NSArray *item in items) {
        SessionRunePill *pill = [[SessionRunePill alloc] initWithTitle:item[0] value:item[1] color:item[2]];
        pill.iconBlock.image = [UIImage imageNamed:item[3]];
        pill.iconBlock.backgroundColor = UIColor.clearColor;
        pill.iconBlock.layer.cornerRadius = 0;
        pill.iconWidthConstraint.constant = 11;
        pill.iconHeightConstraint.constant = 11;
        pill.titleLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightRegular];
        pill.normalTitleFont = pill.titleLabel.font;
        pill.selectedTitleFont = pill.titleLabel.font;
        [pill addTarget:self action:@selector(statusTapped:) forControlEvents:UIControlEventTouchUpInside];
        [row addSubview:pill];
        [self.statusPills addObject:pill];
        [NSLayoutConstraint activateConstraints:@[
            [pill.topAnchor constraintEqualToAnchor:row.topAnchor],
            [pill.bottomAnchor constraintEqualToAnchor:row.bottomAnchor],
            [pill.heightAnchor constraintEqualToConstant:40]
        ]];
        if (previous) {
            [NSLayoutConstraint activateConstraints:@[
                [pill.leadingAnchor constraintEqualToAnchor:previous.trailingAnchor constant:10],
                [pill.widthAnchor constraintEqualToAnchor:previous.widthAnchor]
            ]];
        } else {
            [pill.leadingAnchor constraintEqualToAnchor:row.leadingAnchor].active = YES;
        }
        previous = pill;
    }
    [previous.trailingAnchor constraintEqualToAnchor:row.trailingAnchor].active = YES;
    [self pinView:row inCard:card top:40 bottom:0];
    [self addContentItem:card spacing:12];
}

- (void)buildNotesSection {
    GlassCard *card = [self sectionCardWithTitle:@"Session Notes" color:[self purple] imageName:@"Kettlebell_6"];
    self.notesTextView = [self textViewWithPlaceholder:@"Add notes for this session..."];
    [card.contentView addSubview:self.notesTextView];
    [NSLayoutConstraint activateConstraints:@[
        [self.notesTextView.topAnchor constraintEqualToAnchor:card.contentView.topAnchor constant:40],
        [self.notesTextView.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [self.notesTextView.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [self.notesTextView.heightAnchor constraintEqualToConstant:62],
        [self.notesTextView.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor]
    ]];
    [self addContentItem:card spacing:12];
}

- (GlassCard *)sectionCardWithTitle:(NSString *)title color:(UIColor *)color imageName:(NSString *)imageName {
    GlassCard *card = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(14, 13, 14, 13)];
    card.cardCornerRadius = 16;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage imageNamed:imageName]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.contentMode = UIViewContentModeScaleAspectFit;
    icon.backgroundColor = icon.image ? UIColor.clearColor : [color colorWithAlphaComponent:0.16];
    icon.layer.cornerRadius = icon.image ? 0 : 14;
    icon.clipsToBounds = YES;
    [card.contentView addSubview:icon];
    UILabel *label = [self label:title size:14 weight:UIFontWeightSemibold color:[self navy]];
    [card.contentView addSubview:label];
    [NSLayoutConstraint activateConstraints:@[
        [icon.topAnchor constraintEqualToAnchor:card.contentView.topAnchor],
        [icon.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [icon.widthAnchor constraintEqualToConstant:28],
        [icon.heightAnchor constraintEqualToConstant:28],
        [label.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:9],
        [label.centerYAnchor constraintEqualToAnchor:icon.centerYAnchor],
        [label.trailingAnchor constraintLessThanOrEqualToAnchor:card.contentView.trailingAnchor]
    ]];
    return card;
}

- (UIView *)valueBoxWithTitle:(NSString *)title {
    UIView *box = [UIView new];
    box.translatesAutoresizingMaskIntoConstraints = NO;
    box.backgroundColor = [UIColor colorWithWhite:1 alpha:0.34];
    box.layer.cornerRadius = 14;
    box.layer.cornerCurve = kCACornerCurveContinuous;
    box.layer.borderWidth = 1;
    box.layer.borderColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.90 alpha:0.42].CGColor;
    [box.heightAnchor constraintEqualToConstant:70].active = YES;
    UILabel *label = [self label:title size:12 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    [box addSubview:label];
    [NSLayoutConstraint activateConstraints:@[
        [label.leadingAnchor constraintEqualToAnchor:box.leadingAnchor constant:14],
        [label.topAnchor constraintEqualToAnchor:box.topAnchor constant:12]
    ]];
    return box;
}

- (UITextView *)textViewWithPlaceholder:(NSString *)placeholder {
    UITextView *view = [UITextView new];
    view.translatesAutoresizingMaskIntoConstraints = NO;
    view.text = placeholder;
    view.textColor = [UIColor colorWithRed:0.58 green:0.62 blue:0.76 alpha:1.0];
    view.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    view.backgroundColor = [UIColor colorWithWhite:1 alpha:0.40];
    view.layer.cornerRadius = 13;
    view.layer.cornerCurve = kCACornerCurveContinuous;
    view.layer.borderWidth = 1;
    view.layer.borderColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.90 alpha:0.45].CGColor;
    view.textContainerInset = UIEdgeInsetsMake(10, 10, 10, 10);
    view.delegate = self;
    return view;
}

- (UILabel *)label:(NSString *)text size:(CGFloat)size weight:(UIFontWeight)weight color:(UIColor *)color {
    UILabel *label = [UILabel new];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.text = text;
    label.font = [UIFont systemFontOfSize:size weight:weight];
    label.textColor = color;
    return label;
}

- (UIButton *)headerButton:(NSString *)imageName {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    button.backgroundColor = [UIColor colorWithWhite:1 alpha:0.72];
    button.layer.cornerRadius = 10;
    [button setImage:[UIImage systemImageNamed:imageName] forState:UIControlStateNormal];
    return button;
}

- (UIButton *)imageHeaderButton:(NSString *)imageName imageSize:(CGSize)imageSize {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    button.backgroundColor = [UIColor colorWithWhite:1 alpha:0.72];
    button.layer.cornerRadius = 10;
    UIImage *image = [[UIImage imageNamed:imageName] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    [button setImage:image forState:UIControlStateNormal];
    button.imageView.contentMode = UIViewContentModeScaleAspectFit;
    [button.imageView.widthAnchor constraintEqualToConstant:imageSize.width].active = YES;
    [button.imageView.heightAnchor constraintEqualToConstant:imageSize.height].active = YES;
    return button;
}

- (void)addContentItem:(UIView *)item spacing:(CGFloat)spacing {
    item.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:item];
    NSLayoutYAxisAnchor *topAnchor = self.lastContentItem ? self.lastContentItem.bottomAnchor : self.contentView.topAnchor;
    [NSLayoutConstraint activateConstraints:@[
        [item.topAnchor constraintEqualToAnchor:topAnchor constant:(self.lastContentItem ? spacing : 0)],
        [item.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor],
        [item.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor]
    ]];
    self.lastContentItem = item;
}

- (void)pinView:(UIView *)view inCard:(GlassCard *)card top:(CGFloat)top bottom:(CGFloat)bottom {
    [NSLayoutConstraint activateConstraints:@[
        [view.topAnchor constraintEqualToAnchor:card.contentView.topAnchor constant:top],
        [view.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [view.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [view.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor constant:-bottom]
    ]];
}

- (void)addTapToView:(UIView *)view selector:(SEL)selector {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    [button addTarget:self action:selector forControlEvents:UIControlEventTouchUpInside];
    [view addSubview:button];
    [NSLayoutConstraint activateConstraints:@[
        [button.topAnchor constraintEqualToAnchor:view.topAnchor],
        [button.leadingAnchor constraintEqualToAnchor:view.leadingAnchor],
        [button.trailingAnchor constraintEqualToAnchor:view.trailingAnchor],
        [button.bottomAnchor constraintEqualToAnchor:view.bottomAnchor]
    ]];
}

- (void)chooseClient {
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Choose Client" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    for (NSMutableDictionary *client in [RosterVault sharedVault].clients) {
        [sheet addAction:[UIAlertAction actionWithTitle:client[@"name"] style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
            self.sessionDraftClient = client;
            [self refreshClient];
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:sheet animated:YES completion:nil];
}

- (void)editDate {
    [self showDatePickerWithTitle:@"Date" mode:UIDatePickerModeDate initialDate:[self dateFromSelectedDate] handler:^(NSDate *date) {
        self.sessionDraftDate = [[self sessionDateFormatter] stringFromDate:date];
        self.dateValueLabel.text = self.sessionDraftDate;
    }];
}

- (void)editTime {
    [self showDatePickerWithTitle:@"Start Time" mode:UIDatePickerModeTime initialDate:[self dateFromSelectedTime] handler:^(NSDate *date) {
        self.sessionDraftTime = [[self sessionTimeFormatter] stringFromDate:date];
        self.timeValueLabel.text = self.sessionDraftTime;
    }];
}

- (void)showDatePickerWithTitle:(NSString *)title mode:(UIDatePickerMode)mode initialDate:(NSDate *)initialDate handler:(void (^)(NSDate *date))handler {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title message:nil preferredStyle:UIAlertControllerStyleAlert];
    UIDatePicker *picker = [UIDatePicker new];
    picker.translatesAutoresizingMaskIntoConstraints = NO;
    picker.datePickerMode = mode;
    picker.date = initialDate ?: [NSDate date];
    if (@available(iOS 13.4, *)) {
        picker.preferredDatePickerStyle = UIDatePickerStyleWheels;
    }
    [alert.view addSubview:picker];
    
    [NSLayoutConstraint activateConstraints:@[
        [picker.topAnchor constraintEqualToAnchor:alert.view.topAnchor constant:52],
        [picker.leadingAnchor constraintEqualToAnchor:alert.view.leadingAnchor constant:8],
        [picker.trailingAnchor constraintEqualToAnchor:alert.view.trailingAnchor constant:-8],
        [picker.heightAnchor constraintEqualToConstant:180],
        [alert.view.heightAnchor constraintGreaterThanOrEqualToConstant:292]
    ]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Done" style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
        handler(picker.date);
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (NSDate *)dateFromSelectedDate {
    return [[self sessionDateFormatter] dateFromString:self.sessionDraftDate] ?: [NSDate date];
}

- (NSDate *)dateFromSelectedTime {
    return [[self sessionTimeFormatter] dateFromString:self.sessionDraftTime] ?: [NSDate date];
}

- (NSDateFormatter *)sessionDateFormatter {
    NSDateFormatter *formatter = [NSDateFormatter new];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    formatter.dateFormat = @"yyyy-MM-dd";
    return formatter;
}

- (NSDateFormatter *)sessionTimeFormatter {
    NSDateFormatter *formatter = [NSDateFormatter new];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    formatter.dateFormat = @"HH:mm";
    return formatter;
}

- (void)durationTapped:(SessionRunePill *)pill {
    self.sessionDraftMinutes = [pill.value integerValue];
    [self refreshSelections];
}

- (void)themeTapped:(SessionRunePill *)pill {
    self.sessionDraftTheme = pill.value;
    [self refreshSelections];
}

- (void)statusTapped:(SessionRunePill *)pill {
    self.coachoryStatusChoice = pill.value;
    [self refreshSelections];
}

- (void)refreshSelections {
    [self refreshClient];
    for (SessionRunePill *pill in self.durationPills) {
        pill.selected = [pill.value integerValue] == self.sessionDraftMinutes;
    }
    for (SessionRunePill *pill in self.themePills) {
        pill.selected = [pill.value isEqualToString:self.sessionDraftTheme];
    }
    for (SessionRunePill *pill in self.statusPills) {
        pill.selected = [pill.value isEqualToString:self.coachoryStatusChoice];
    }
}

- (void)refreshClient {
    self.clientNameLabel.text = self.sessionDraftClient[@"name"] ?: @"Choose Client";
    NSDictionary *package = [[RosterVault sharedVault] activeSessionBankForClientId:self.sessionDraftClient[@"id"]];
    NSString *status = [CoachoryUI coachoryDisplayNameForCode:self.sessionDraftClient[@"status"] ?: @"active"];
    NSString *left = package ? [NSString stringWithFormat:@"%@ sessions left", package[@"remainingSessions"]] : @"No sessions";
    self.clientMetaLabel.text = [NSString stringWithFormat:@"%@  ·  %@", status, left];
}

- (void)saveSession {
    if (!self.sessionDraftClient) {
        [self showValidationMessage:@"Please choose a client first."];
        return;
    }
    NSString *notes = [self cleanedTextViewText:self.notesTextView placeholder:@"Add notes for this session..."];
    [[RosterVault sharedVault] scheduleCoachorySessionForClientId:self.sessionDraftClient[@"id"] date:self.sessionDraftDate startTime:self.sessionDraftTime duration:self.sessionDraftMinutes theme:self.sessionDraftTheme status:self.coachoryStatusChoice notes:notes];
    [[RosterVault sharedVault] save];
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)showValidationMessage:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Missing Information" message:message preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (NSString *)cleanedTextViewText:(UITextView *)textView placeholder:(NSString *)placeholder {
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
    if (textView == self.notesTextView) { return @"Add notes for this session..."; }
    return @"";
}

- (void)cancel {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)installKeyboardDismissGesture {
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissKeyboard)];
    tap.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tap];
}

- (void)dismissKeyboard {
    [self.view endEditing:YES];
}

- (UIColor *)navy { return [UIColor colorWithRed:0.02 green:0.12 blue:0.36 alpha:1.0]; }
- (UIColor *)blue { return [UIColor colorWithRed:0.08 green:0.47 blue:1.0 alpha:1.0]; }
- (UIColor *)green { return [UIColor colorWithRed:0.10 green:0.73 blue:0.44 alpha:1.0]; }
- (UIColor *)orange { return [UIColor colorWithRed:1.00 green:0.48 blue:0.10 alpha:1.0]; }
- (UIColor *)purple { return [UIColor colorWithRed:0.48 green:0.30 blue:1.0 alpha:1.0]; }
- (UIColor *)red { return [UIColor colorWithRed:1.0 green:0.23 blue:0.23 alpha:1.0]; }

@end
