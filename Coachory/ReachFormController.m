#import "ReachFormController.h"
#import "AppBackground.h"
#import "GlassCard.h"
#import "PrimaryButton.h"
#import "RosterVault.h"
#import "CoachoryUI.h"

@interface FollowUpLumaPill : UIControl
@property (nonatomic, copy) NSString *value;
@property (nonatomic) UIColor *accentColor;
@property (nonatomic) UILabel *titleLabel;
@property (nonatomic) UIImageView *iconBlock;
@property (nonatomic) NSLayoutConstraint *iconLeadingConstraint;
@property (nonatomic) NSLayoutConstraint *titleLeadingConstraint;
@property (nonatomic) NSLayoutConstraint *titleTrailingConstraint;
@property (nonatomic) NSLayoutConstraint *titleCenterXConstraint;
- (instancetype)initWithTitle:(NSString *)title value:(NSString *)value color:(UIColor *)color;
- (void)useCompactContentSpacing;
@end

@implementation FollowUpLumaPill

- (instancetype)initWithTitle:(NSString *)title value:(NSString *)value color:(UIColor *)color {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _value = [value copy];
        _accentColor = color;
        self.translatesAutoresizingMaskIntoConstraints = NO;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        self.layer.borderWidth = 1;
        
        self.iconBlock = [UIImageView new];
        self.iconBlock.translatesAutoresizingMaskIntoConstraints = NO;
        self.iconBlock.backgroundColor = [color colorWithAlphaComponent:0.18];
        self.iconBlock.layer.cornerRadius = 4;
        self.iconBlock.clipsToBounds = YES;
        [self addSubview:self.iconBlock];
        
        self.titleLabel = [UILabel new];
        self.titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
        self.titleLabel.text = title;
        self.titleLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightRegular];
        self.titleLabel.textColor = color;
        [self addSubview:self.titleLabel];
        
        self.iconLeadingConstraint = [self.iconBlock.leadingAnchor constraintGreaterThanOrEqualToAnchor:self.leadingAnchor constant:10];
        self.titleLeadingConstraint = [self.titleLabel.leadingAnchor constraintEqualToAnchor:self.iconBlock.trailingAnchor constant:7];
        self.titleTrailingConstraint = [self.titleLabel.trailingAnchor constraintLessThanOrEqualToAnchor:self.trailingAnchor constant:-8];
        self.titleCenterXConstraint = [self.titleLabel.centerXAnchor constraintEqualToAnchor:self.centerXAnchor constant:9];
        [NSLayoutConstraint activateConstraints:@[
            [self.iconBlock.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
            self.iconLeadingConstraint,
            [self.iconBlock.widthAnchor constraintEqualToConstant:13],
            [self.iconBlock.heightAnchor constraintEqualToConstant:13],
            self.titleLeadingConstraint,
            [self.titleLabel.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
            self.titleTrailingConstraint,
            self.titleCenterXConstraint
        ]];
        [self applyStyle];
    }
    return self;
}

- (void)useCompactContentSpacing {
    self.titleCenterXConstraint.active = NO;
    self.iconLeadingConstraint.constant = 8;
    self.titleLeadingConstraint.constant = 4;
    self.titleTrailingConstraint.constant = -8;
}

- (void)setSelected:(BOOL)selected {
    [super setSelected:selected];
    [self applyStyle];
}

- (void)applyStyle {
    self.backgroundColor = [self.accentColor colorWithAlphaComponent:self.isSelected ? 0.13 : 0.04];
    self.layer.borderColor = [self.accentColor colorWithAlphaComponent:self.isSelected ? 0.90 : 0.18].CGColor;
    self.titleLabel.textColor = self.isSelected ? self.accentColor : [UIColor colorWithRed:0.33 green:0.40 blue:0.58 alpha:1.0];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.layer.cornerRadius = 11;
}

@end

@interface ReachFormController () <UITextViewDelegate>
@property (nonatomic) UIScrollView *scrollView;
@property (nonatomic) UIView *contentView;
@property (nonatomic) UIView *lastContentItem;
@property (nonatomic) NSMutableDictionary *sessionDraftClient;
@property (nonatomic) NSString *selectedType;
@property (nonatomic) NSString *checkInMethodChoice;
@property (nonatomic) NSString *checkInOutcomeChoice;
@property (nonatomic) NSString *checkInPriorityChoice;
@property (nonatomic) UILabel *clientNameLabel;
@property (nonatomic) UILabel *clientMetaLabel;
@property (nonatomic) UITextField *typeField;
@property (nonatomic) UITextField *reasonField;
@property (nonatomic) UITextField *dateField;
@property (nonatomic) UITextField *nextDateField;
@property (nonatomic) UITextView *contentTextView;
@property (nonatomic) UITextView *feedbackTextView;
@property (nonatomic) UITextView *notesTextView;
@property (nonatomic) NSMutableArray<FollowUpLumaPill *> *methodPills;
@property (nonatomic) NSMutableArray<FollowUpLumaPill *> *resultPills;
@property (nonatomic) NSMutableArray<FollowUpLumaPill *> *priorityPills;
@end

@implementation ReachFormController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"";
    self.sessionDraftClient = [RosterVault sharedVault].clients.firstObject;
    self.selectedType = @"renewalFollowUp";
    self.checkInMethodChoice = @"phone";
    self.checkInOutcomeChoice = @"needContinue";
    self.checkInPriorityChoice = @"medium";
    self.methodPills = [NSMutableArray array];
    self.resultPills = [NSMutableArray array];
    self.priorityPills = [NSMutableArray array];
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
    [self buildDetailsSection];
    [self buildCommunicationSection];
    [self buildConversationSection];
    [self buildOutcomeSection];
    [self buildNotesSection];
    [self.lastContentItem.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor].active = YES;
    [self refreshClient];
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
    
    UIButton *back = [self headerButton:@"chevron.left"];
    [back addTarget:self action:@selector(cancel) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:back];
    
    UILabel *title = [self label:@"New Check-in" size:24 weight:UIFontWeightSemibold color:[self navy]];
    [header addSubview:title];
    
    UILabel *subtitle = [self label:@"Record a client touchpoint" size:12 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    [header addSubview:subtitle];
    
    UIButton *save = [UIButton buttonWithType:UIButtonTypeCustom];
    save.translatesAutoresizingMaskIntoConstraints = NO;
    UIImage *saveIcon = [[UIImage imageNamed:@"Cable"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    [save setImage:saveIcon forState:UIControlStateNormal];
    save.imageView.contentMode = UIViewContentModeScaleAspectFit;
    [save addTarget:self action:@selector(saveFollowUp) forControlEvents:UIControlEventTouchUpInside];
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
    GlassCard *card = [self sectionCardWithTitle:@"Client" color:[self purple] imageName:@"Foamroller_1"];
    UIImageView *avatar = [UIImageView new];
    avatar.translatesAutoresizingMaskIntoConstraints = NO;
    avatar.image = [UIImage imageNamed:@"Intake"];
    avatar.contentMode = UIViewContentModeScaleAspectFill;
    avatar.backgroundColor = [[self blue] colorWithAlphaComponent:0.14];
    avatar.layer.cornerRadius = 28;
    avatar.clipsToBounds = YES;
    [card.contentView addSubview:avatar];
    
    self.clientNameLabel = [self label:@"Client" size:16 weight:UIFontWeightSemibold color:[self navy]];
    [card.contentView addSubview:self.clientNameLabel];
    
    self.clientMetaLabel = [self label:@"Active client" size:12 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    [card.contentView addSubview:self.clientMetaLabel];
    
    UIImageView *chevron = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.right"]];
    chevron.translatesAutoresizingMaskIntoConstraints = NO;
    chevron.tintColor = [CoachoryUI mutedInkColor];
    [card.contentView addSubview:chevron];
    
    UIButton *tap = [UIButton buttonWithType:UIButtonTypeCustom];
    tap.translatesAutoresizingMaskIntoConstraints = NO;
    [tap addTarget:self action:@selector(chooseClient) forControlEvents:UIControlEventTouchUpInside];
    [card.contentView addSubview:tap];
    
    [NSLayoutConstraint activateConstraints:@[
        [avatar.topAnchor constraintEqualToAnchor:card.contentView.topAnchor constant:40],
        [avatar.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor constant:8],
        [avatar.widthAnchor constraintEqualToConstant:56],
        [avatar.heightAnchor constraintEqualToConstant:56],
        [avatar.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor constant:-6],
        [self.clientNameLabel.leadingAnchor constraintEqualToAnchor:avatar.trailingAnchor constant:16],
        [self.clientNameLabel.topAnchor constraintEqualToAnchor:avatar.topAnchor constant:9],
        [self.clientMetaLabel.leadingAnchor constraintEqualToAnchor:self.clientNameLabel.leadingAnchor],
        [self.clientMetaLabel.topAnchor constraintEqualToAnchor:self.clientNameLabel.bottomAnchor constant:4],
        [chevron.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor constant:-12],
        [chevron.centerYAnchor constraintEqualToAnchor:avatar.centerYAnchor],
        [tap.topAnchor constraintEqualToAnchor:card.contentView.topAnchor],
        [tap.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [tap.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [tap.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor]
    ]];
    [self addContentItem:card spacing:0];
}

- (void)buildDetailsSection {
    GlassCard *card = [self sectionCardWithTitle:@"Check-in Details" color:[self blue] imageName:@"Foamroller_2"];
    self.typeField = [self textField:@"Session Renewal"];
    self.typeField.text = @"Session Renewal";
    self.typeField.inputView = [UIView new];
    self.reasonField = [self textField:@"Only 2 sessions left"];
    self.dateField = [self textField:@"Apr 24, 2025"];
    self.dateField.inputView = [UIView new];
    self.dateField.text = [[self reachDateFormatter] stringFromDate:[NSDate date]];
    [self addFieldRowTitle:@"Type" field:self.typeField topAnchor:card.contentView.topAnchor top:44 card:card];
    [self addFieldRowTitle:@"Reason" field:self.reasonField topAnchor:self.typeField.bottomAnchor top:11 card:card];
    [self addFieldRowTitle:@"Check-in Date" field:self.dateField topAnchor:self.reasonField.bottomAnchor top:11 card:card];
    [self.dateField.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor].active = YES;
    [self addTapOverlayForView:self.typeField inView:card.contentView selector:@selector(chooseType)];
    [self addTapOverlayForView:self.dateField inView:card.contentView selector:@selector(editFollowDate)];
    [self addContentItem:card spacing:12];
}

- (void)buildCommunicationSection {
    GlassCard *card = [self sectionCardWithTitle:@"Communication" color:[self purple] imageName:@"Foamroller_3"];
    UIView *row = [UIView new];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    [card.contentView addSubview:row];
    NSArray *items = @[
        @[@"Phone", @"phone", [self blue], @"Pulley_1"],
        @[@"SMS", @"sms", [self orange], @"Pulley_2"],
        @[@"In Person", @"inPerson", [self purple], @"Pulley_3"]
    ];
    [self addPills:items toRow:row target:self action:@selector(methodTapped:) storage:self.methodPills height:38 spacing:8];
    [self pinView:row inCard:card top:42 bottom:0];
    [self addContentItem:card spacing:12];
}

- (void)buildConversationSection {
    GlassCard *card = [self sectionCardWithTitle:@"Conversation" color:[self purple] imageName:@"Foamroller_4"];
    UILabel *contentLabel = [self label:@"Content" size:12 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    UILabel *feedbackLabel = [self label:@"Client Feedback" size:12 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    self.contentTextView = [self textViewWithPlaceholder:@"Add conversation content..."];
    self.feedbackTextView = [self textViewWithPlaceholder:@"Optional feedback after contact"];
    [card.contentView addSubview:contentLabel];
    [card.contentView addSubview:self.contentTextView];
    [card.contentView addSubview:feedbackLabel];
    [card.contentView addSubview:self.feedbackTextView];
    [NSLayoutConstraint activateConstraints:@[
        [contentLabel.topAnchor constraintEqualToAnchor:card.contentView.topAnchor constant:48],
        [contentLabel.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [self.contentTextView.topAnchor constraintEqualToAnchor:contentLabel.topAnchor constant:-8],
        [self.contentTextView.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor constant:110],
        [self.contentTextView.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [self.contentTextView.heightAnchor constraintEqualToConstant:62],
        [feedbackLabel.topAnchor constraintEqualToAnchor:self.contentTextView.bottomAnchor constant:18],
        [feedbackLabel.leadingAnchor constraintEqualToAnchor:contentLabel.leadingAnchor],
        [self.feedbackTextView.topAnchor constraintEqualToAnchor:feedbackLabel.topAnchor constant:-8],
        [self.feedbackTextView.leadingAnchor constraintEqualToAnchor:self.contentTextView.leadingAnchor],
        [self.feedbackTextView.trailingAnchor constraintEqualToAnchor:self.contentTextView.trailingAnchor],
        [self.feedbackTextView.heightAnchor constraintEqualToConstant:62],
        [self.feedbackTextView.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor]
    ]];
    [self addContentItem:card spacing:12];
}

- (void)buildOutcomeSection {
    GlassCard *card = [self sectionCardWithTitle:@"Outcome" color:[self purple] imageName:@"Foamroller_5"];
    UILabel *resultLabel = [self label:@"Result" size:12 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    UILabel *nextLabel = [self label:@"Next Check-in" size:12 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    UILabel *priorityLabel = [self label:@"Priority" size:12 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    UIView *resultRow = [UIView new];
    resultRow.translatesAutoresizingMaskIntoConstraints = NO;
    UIView *priorityRow = [UIView new];
    priorityRow.translatesAutoresizingMaskIntoConstraints = NO;
    self.nextDateField = [self textField:@"Apr 27, 2025"];
    [card.contentView addSubview:resultLabel];
    [card.contentView addSubview:resultRow];
    [card.contentView addSubview:nextLabel];
    [card.contentView addSubview:self.nextDateField];
    [card.contentView addSubview:priorityLabel];
    [card.contentView addSubview:priorityRow];
    [self addFlexiblePills:@[
        @[@"Contacted", @"contacted", [self green], @"Sled_1"],
        @[@"Need Continue", @"needContinue", [self purple], @"Sled_2"],
        @[@"Not Now", @"notNow", [self red], @"Sled_3"]
    ] toRow:resultRow target:self action:@selector(resultTapped:) storage:self.resultPills height:34 spacing:8];
    [self setPillFontSize:9 forPills:self.resultPills];
    [self addFlexiblePills:@[
        @[@"High", @"high", [self red], @"Plyobox_1"],
        @[@"Medium", @"medium", [self orange], @"Plyobox_2"],
        @[@"Low", @"low", [self green], @"Plyobox_3"]
    ] toRow:priorityRow target:self action:@selector(priorityTapped:) storage:self.priorityPills height:34 spacing:10];
    [self setPillFontSize:9 forPills:self.priorityPills];
    [self addTapToView:self.nextDateField selector:@selector(editNextDate)];
    
    [NSLayoutConstraint activateConstraints:@[
        [resultLabel.topAnchor constraintEqualToAnchor:card.contentView.topAnchor constant:48],
        [resultLabel.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [resultRow.topAnchor constraintEqualToAnchor:resultLabel.topAnchor constant:-8],
        [resultRow.leadingAnchor constraintEqualToAnchor:resultLabel.trailingAnchor constant:18],
        [resultRow.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [resultRow.heightAnchor constraintEqualToConstant:34],
        [nextLabel.topAnchor constraintEqualToAnchor:resultRow.bottomAnchor constant:18],
        [nextLabel.leadingAnchor constraintEqualToAnchor:resultLabel.leadingAnchor],
        [self.nextDateField.topAnchor constraintEqualToAnchor:nextLabel.topAnchor constant:-10],
        [self.nextDateField.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor constant:120],
        [self.nextDateField.trailingAnchor constraintEqualToAnchor:resultRow.trailingAnchor],
        [priorityLabel.topAnchor constraintEqualToAnchor:self.nextDateField.bottomAnchor constant:18],
        [priorityLabel.leadingAnchor constraintEqualToAnchor:resultLabel.leadingAnchor],
        [priorityRow.topAnchor constraintEqualToAnchor:priorityLabel.topAnchor constant:-8],
        [priorityRow.leadingAnchor constraintEqualToAnchor:priorityLabel.trailingAnchor constant:18],
        [priorityRow.trailingAnchor constraintEqualToAnchor:resultRow.trailingAnchor],
        [priorityRow.heightAnchor constraintEqualToConstant:34],
        [priorityRow.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor]
    ]];
    [self addContentItem:card spacing:12];
}

- (void)buildNotesSection {
    GlassCard *card = [self sectionCardWithTitle:@"Notes" color:[self purple] imageName:@"Foamroller_6"];
    self.notesTextView = [self textViewWithPlaceholder:@"Add any additional notes..."];
    [card.contentView addSubview:self.notesTextView];
    [NSLayoutConstraint activateConstraints:@[
        [self.notesTextView.topAnchor constraintEqualToAnchor:card.contentView.topAnchor constant:40],
        [self.notesTextView.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [self.notesTextView.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [self.notesTextView.heightAnchor constraintEqualToConstant:54],
        [self.notesTextView.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor]
    ]];
    [self addContentItem:card spacing:12];
}

- (void)addFieldRowTitle:(NSString *)title field:(UITextField *)field topAnchor:(NSLayoutYAxisAnchor *)topAnchor top:(CGFloat)top card:(GlassCard *)card {
    UILabel *label = [self label:title size:12 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    [card.contentView addSubview:label];
    [card.contentView addSubview:field];
    [NSLayoutConstraint activateConstraints:@[
        [label.topAnchor constraintEqualToAnchor:topAnchor constant:top + 10],
        [label.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [field.topAnchor constraintEqualToAnchor:topAnchor constant:top],
        [field.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor constant:150],
        [field.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [field.heightAnchor constraintEqualToConstant:38]
    ]];
}

- (void)addPills:(NSArray<NSArray *> *)items toRow:(UIView *)row target:(id)target action:(SEL)action storage:(NSMutableArray *)storage height:(CGFloat)height spacing:(CGFloat)spacing {
    UIView *previous = nil;
    for (NSArray *item in items) {
        FollowUpLumaPill *pill = [[FollowUpLumaPill alloc] initWithTitle:item[0] value:item[1] color:item[2]];
        if (item.count > 3) {
            pill.iconBlock.image = [UIImage imageNamed:item[3]];
            pill.iconBlock.backgroundColor = UIColor.clearColor;
            pill.iconBlock.layer.cornerRadius = 0;
        }
        [pill addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];
        [row addSubview:pill];
        [storage addObject:pill];
        [NSLayoutConstraint activateConstraints:@[
            [pill.topAnchor constraintEqualToAnchor:row.topAnchor],
            [pill.bottomAnchor constraintEqualToAnchor:row.bottomAnchor],
            [pill.heightAnchor constraintEqualToConstant:height]
        ]];
        if (previous) {
            [NSLayoutConstraint activateConstraints:@[
                [pill.leadingAnchor constraintEqualToAnchor:previous.trailingAnchor constant:spacing],
                [pill.widthAnchor constraintEqualToAnchor:previous.widthAnchor]
            ]];
        } else {
            [pill.leadingAnchor constraintEqualToAnchor:row.leadingAnchor].active = YES;
        }
        previous = pill;
    }
    [previous.trailingAnchor constraintEqualToAnchor:row.trailingAnchor].active = YES;
}

- (void)addFlexiblePills:(NSArray<NSArray *> *)items toRow:(UIView *)row target:(id)target action:(SEL)action storage:(NSMutableArray *)storage height:(CGFloat)height spacing:(CGFloat)spacing {
    NSMutableArray<FollowUpLumaPill *> *pills = [NSMutableArray array];
    for (NSArray *item in items) {
        FollowUpLumaPill *pill = [[FollowUpLumaPill alloc] initWithTitle:item[0] value:item[1] color:item[2]];
        [pill useCompactContentSpacing];
        if (item.count > 3 && [item[3] length] > 0) {
            pill.iconBlock.image = [UIImage imageNamed:item[3]];
            pill.iconBlock.backgroundColor = UIColor.clearColor;
            pill.iconBlock.layer.cornerRadius = 0;
            for (NSLayoutConstraint *constraint in pill.iconBlock.constraints) {
                if (constraint.firstAttribute == NSLayoutAttributeWidth || constraint.firstAttribute == NSLayoutAttributeHeight) {
                    constraint.constant = 10;
                }
            }
        }
        pill.titleLabel.font = [UIFont systemFontOfSize:9 weight:UIFontWeightRegular];
        CGFloat titleWidth = [item[0] sizeWithAttributes:@{NSFontAttributeName: pill.titleLabel.font}].width;
        CGFloat iconWidth = (item.count > 3 && [item[3] length] > 0) ? 10 : 13;
        CGFloat pillWidth = ceil(titleWidth) + iconWidth + 4 + 16;
        [pill addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];
        [row addSubview:pill];
        [storage addObject:pill];
        [NSLayoutConstraint activateConstraints:@[
            [pill.topAnchor constraintEqualToAnchor:row.topAnchor],
            [pill.bottomAnchor constraintEqualToAnchor:row.bottomAnchor],
            [pill.heightAnchor constraintEqualToConstant:height],
            [pill.widthAnchor constraintEqualToConstant:pillWidth]
        ]];
        [pills addObject:pill];
    }
    UIView *next = nil;
    for (FollowUpLumaPill *pill in pills.reverseObjectEnumerator) {
        if (next) {
            [pill.trailingAnchor constraintEqualToAnchor:next.leadingAnchor constant:-spacing].active = YES;
        } else {
            [pill.trailingAnchor constraintEqualToAnchor:row.trailingAnchor].active = YES;
        }
        next = pill;
    }
    [pills.firstObject.leadingAnchor constraintGreaterThanOrEqualToAnchor:row.leadingAnchor].active = YES;
}

- (void)setPillFontSize:(CGFloat)fontSize forPills:(NSArray<FollowUpLumaPill *> *)pills {
    for (FollowUpLumaPill *pill in pills) {
        pill.titleLabel.font = [UIFont systemFontOfSize:fontSize weight:UIFontWeightRegular];
    }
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
        [label.centerYAnchor constraintEqualToAnchor:icon.centerYAnchor]
    ]];
    return card;
}

- (UITextField *)textField:(NSString *)placeholder {
    UITextField *field = [UITextField new];
    field.translatesAutoresizingMaskIntoConstraints = NO;
    field.placeholder = placeholder;
    field.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    field.textColor = [self navy];
    field.backgroundColor = [UIColor colorWithWhite:1 alpha:0.42];
    field.layer.cornerRadius = 11;
    field.layer.cornerCurve = kCACornerCurveContinuous;
    field.layer.borderWidth = 1;
    field.layer.borderColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.90 alpha:0.45].CGColor;
    field.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 12, 1)];
    field.leftViewMode = UITextFieldViewModeAlways;
    return field;
}

- (UITextView *)textViewWithPlaceholder:(NSString *)placeholder {
    UITextView *view = [UITextView new];
    view.translatesAutoresizingMaskIntoConstraints = NO;
    view.text = placeholder;
    view.textColor = [UIColor colorWithRed:0.58 green:0.62 blue:0.76 alpha:1.0];
    view.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    view.backgroundColor = [UIColor colorWithWhite:1 alpha:0.42];
    view.layer.cornerRadius = 13;
    view.layer.cornerCurve = kCACornerCurveContinuous;
    view.layer.borderWidth = 1;
    view.layer.borderColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.90 alpha:0.45].CGColor;
    view.textContainerInset = UIEdgeInsetsMake(9, 10, 9, 10);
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
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    button.backgroundColor = [UIColor colorWithWhite:1 alpha:0.72];
    button.layer.cornerRadius = 10;
    UIImage *image = [[UIImage imageNamed:[imageName isEqualToString:@"chevron.left"] ? @"Stamina" : imageName] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    [button setImage:image forState:UIControlStateNormal];
    button.imageView.contentMode = UIViewContentModeScaleAspectFit;
    CGSize size = [imageName isEqualToString:@"chevron.left"] ? CGSizeMake(28, 28) : CGSizeMake(20, 20);
    [button.imageView.widthAnchor constraintEqualToConstant:size.width].active = YES;
    [button.imageView.heightAnchor constraintEqualToConstant:size.height].active = YES;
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

- (void)addTapOverlayForView:(UIView *)view inView:(UIView *)container selector:(SEL)selector {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    [button addTarget:self action:selector forControlEvents:UIControlEventTouchUpInside];
    [container addSubview:button];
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

- (void)chooseType {
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Check-in Type" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    NSDictionary *types = @{
        @"Session Renewal": @"renewalFollowUp",
        @"Training Feedback": @"trainingFeedback",
        @"No Recent Contact": @"noRecentContact",
        @"No Recent Session": @"noRecentSession",
        @"Regular Check-in": @"regularCheckIn"
    };
    for (NSString *title in types) {
        [sheet addAction:[UIAlertAction actionWithTitle:title style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
            self.selectedType = types[title];
            self.typeField.text = title;
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:sheet animated:YES completion:nil];
}

- (void)editFollowDate { [self pickDateWithTitle:@"Check-in Date" field:self.dateField]; }
- (void)editNextDate { [self pickDateWithTitle:@"Next Check-in" field:self.nextDateField]; }

- (void)pickDateWithTitle:(NSString *)title field:(UITextField *)field {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title message:nil preferredStyle:UIAlertControllerStyleAlert];
    UIDatePicker *picker = [UIDatePicker new];
    picker.translatesAutoresizingMaskIntoConstraints = NO;
    picker.datePickerMode = UIDatePickerModeDate;
    picker.date = [self dateFromText:field.text] ?: [NSDate date];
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
        field.text = [[self reachDateFormatter] stringFromDate:picker.date];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (NSDate *)dateFromText:(NSString *)text {
    return [[self reachDateFormatter] dateFromString:text];
}

- (NSDateFormatter *)reachDateFormatter {
    NSDateFormatter *formatter = [NSDateFormatter new];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    formatter.dateFormat = @"MMM dd, yyyy";
    return formatter;
}

- (void)prompt:(NSString *)title text:(NSString *)text field:(UITextField *)field {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title message:nil preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.text = text;
    }];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Done" style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
        field.text = alert.textFields.firstObject.text ?: @"";
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)methodTapped:(FollowUpLumaPill *)pill {
    self.checkInMethodChoice = pill.value;
    [self refreshSelections];
}

- (void)resultTapped:(FollowUpLumaPill *)pill {
    self.checkInOutcomeChoice = pill.value;
    [self refreshSelections];
}

- (void)priorityTapped:(FollowUpLumaPill *)pill {
    self.checkInPriorityChoice = pill.value;
    [self refreshSelections];
}

- (void)refreshSelections {
    for (FollowUpLumaPill *pill in self.methodPills) {
        pill.selected = [pill.value isEqualToString:self.checkInMethodChoice];
    }
    for (FollowUpLumaPill *pill in self.resultPills) {
        pill.selected = [pill.value isEqualToString:self.checkInOutcomeChoice];
    }
    for (FollowUpLumaPill *pill in self.priorityPills) {
        pill.selected = [pill.value isEqualToString:self.checkInPriorityChoice];
    }
}

- (void)refreshClient {
    self.clientNameLabel.text = self.sessionDraftClient[@"name"] ?: @"Choose Client";
    NSString *status = [CoachoryUI coachoryDisplayNameForCode:self.sessionDraftClient[@"status"] ?: @"active"];
    self.clientMetaLabel.text = [NSString stringWithFormat:@"%@ client", status.length ? status : @"Active"];
}

- (void)saveFollowUp {
    if (!self.sessionDraftClient) {
        [self showValidationMessage:@"Please choose a client first."];
        return;
    }
    NSString *content = [self cleanedTextViewText:self.contentTextView placeholder:@"Add conversation content..."];
    NSString *feedback = [self cleanedTextViewText:self.feedbackTextView placeholder:@"Optional feedback after contact"];
    NSString *notes = [self cleanedTextViewText:self.notesTextView placeholder:@"Add any additional notes..."];
    NSString *status = [self.checkInOutcomeChoice isEqualToString:@"renewed"] ? @"completed" : ([self.checkInOutcomeChoice isEqualToString:@"notNow"] ? @"closed" : @"needContinue");
    [[RosterVault sharedVault] createCoachoryCheckInForClientId:self.sessionDraftClient[@"id"] type:self.selectedType reason:self.reasonField.text priority:self.checkInPriorityChoice status:status followUpDate:self.dateField.text method:self.checkInMethodChoice content:content clientFeedback:feedback result:self.checkInOutcomeChoice nextFollowUpDate:self.nextDateField.text source:@"manual" notes:notes];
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
    if (textView == self.contentTextView) { return @"Add conversation content..."; }
    if (textView == self.feedbackTextView) { return @"Optional feedback after contact"; }
    if (textView == self.notesTextView) { return @"Add any additional notes..."; }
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
