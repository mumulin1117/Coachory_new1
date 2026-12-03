#import "ClientEditController.h"
#import "AppBackground.h"
#import "GlassCard.h"
#import "PrimaryButton.h"
#import "RosterVault.h"
#import "CoachoryUI.h"
#import "CoachorySessionPackValueBank.h"
#import "CoachorySessionPackValueShelfController.h"

@interface CoachoryChoicePill : UIControl
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *value;
@property (nonatomic) UIColor *accentColor;
@property (nonatomic) UIImageView *iconBlock;
@property (nonatomic) UILabel *titleLabel;
@property (nonatomic) UIView *contentGroup;
- (instancetype)initWithTitle:(NSString *)title value:(NSString *)value accentColor:(UIColor *)accentColor;
@end

@interface CoachoryChoiceFlowView : UIView
@property (nonatomic) CGFloat itemHeight;
@property (nonatomic) CGFloat horizontalSpacing;
@property (nonatomic) CGFloat verticalSpacing;
@property (nonatomic) CGFloat fixedItemWidth;
@property (nonatomic) NSInteger equalColumns;
@end

@implementation CoachoryChoicePill

- (instancetype)initWithTitle:(NSString *)title value:(NSString *)value accentColor:(UIColor *)accentColor {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _title = [title copy];
        _value = [value copy];
        _accentColor = accentColor;
        [self buildView];
        [self applyStyle];
    }
    return self;
}

- (void)buildView {
    self.translatesAutoresizingMaskIntoConstraints = NO;
    self.layer.cornerCurve = kCACornerCurveContinuous;
    
    self.contentGroup = [UIView new];
    self.contentGroup.translatesAutoresizingMaskIntoConstraints = NO;
    self.contentGroup.userInteractionEnabled = NO;
    [self addSubview:self.contentGroup];
    
    self.iconBlock = [UIImageView new];
    self.iconBlock.translatesAutoresizingMaskIntoConstraints = NO;
    self.iconBlock.userInteractionEnabled = NO;
    self.iconBlock.contentMode = UIViewContentModeScaleAspectFit;
    self.iconBlock.backgroundColor = [self.accentColor colorWithAlphaComponent:0.22];
    self.iconBlock.layer.cornerRadius = 4;
    self.iconBlock.clipsToBounds = YES;
    [self.contentGroup addSubview:self.iconBlock];
    
    self.titleLabel = [UILabel new];
    self.titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.titleLabel.userInteractionEnabled = NO;
    self.titleLabel.text = self.title;
    self.titleLabel.font = [UIFont systemFontOfSize:10 weight:UIFontWeightRegular];
    self.titleLabel.textColor = self.accentColor;
    [self.contentGroup addSubview:self.titleLabel];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.contentGroup.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
        [self.contentGroup.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [self.contentGroup.leadingAnchor constraintGreaterThanOrEqualToAnchor:self.leadingAnchor constant:6],
        [self.contentGroup.trailingAnchor constraintLessThanOrEqualToAnchor:self.trailingAnchor constant:-6],
        [self.iconBlock.leadingAnchor constraintEqualToAnchor:self.contentGroup.leadingAnchor],
        [self.iconBlock.centerYAnchor constraintEqualToAnchor:self.contentGroup.centerYAnchor],
        [self.iconBlock.widthAnchor constraintEqualToConstant:12],
        [self.iconBlock.heightAnchor constraintEqualToConstant:12],
        [self.titleLabel.leadingAnchor constraintEqualToAnchor:self.iconBlock.trailingAnchor constant:8],
        [self.titleLabel.trailingAnchor constraintEqualToAnchor:self.contentGroup.trailingAnchor],
        [self.titleLabel.centerYAnchor constraintEqualToAnchor:self.contentGroup.centerYAnchor],
        [self.contentGroup.topAnchor constraintEqualToAnchor:self.iconBlock.topAnchor],
        [self.contentGroup.bottomAnchor constraintEqualToAnchor:self.iconBlock.bottomAnchor]
    ]];
}

- (void)setSelected:(BOOL)selected {
    [super setSelected:selected];
    [self applyStyle];
}

- (void)applyStyle {
    self.backgroundColor = [self.accentColor colorWithAlphaComponent:self.isSelected ? 0.20 : 0.10];
    self.layer.borderWidth = self.isSelected ? 0.8 : 0;
    self.layer.borderColor = [self.accentColor colorWithAlphaComponent:0.28].CGColor;
    self.titleLabel.textColor = self.accentColor;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.layer.cornerRadius = 11;
}

@end

@implementation CoachoryChoiceFlowView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        _itemHeight = 30;
        _horizontalSpacing = 10;
        _verticalSpacing = 9;
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat x = 0;
    CGFloat y = 0;
    CGFloat maxWidth = CGRectGetWidth(self.bounds);
    for (CoachoryChoicePill *pill in self.subviews) {
        CGFloat textWidth = [pill.title sizeWithAttributes:@{NSFontAttributeName: pill.titleLabel.font}].width;
        CGFloat width = self.fixedItemWidth > 0 ? self.fixedItemWidth : MIN(MAX(74, textWidth + 40), 176);
        if (self.equalColumns > 0) {
            width = floor((maxWidth - self.horizontalSpacing * (self.equalColumns - 1)) / self.equalColumns);
        }
        if (x > 0 && x + width > maxWidth) {
            x = 0;
            y += self.itemHeight + self.verticalSpacing;
        }
        pill.frame = CGRectMake(x, y, width, self.itemHeight);
        x += width + self.horizontalSpacing;
    }
}

@end

@interface CoachorySoftTextView : UITextView
@end

@implementation CoachorySoftTextView

- (instancetype)initWithFrame:(CGRect)frame textContainer:(NSTextContainer *)textContainer {
    self = [super initWithFrame:frame textContainer:textContainer];
    if (self) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        self.backgroundColor = [UIColor colorWithWhite:1 alpha:0.48];
        self.layer.cornerRadius = 13;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        self.layer.borderWidth = 1;
        self.layer.borderColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.90 alpha:0.45].CGColor;
        self.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
        self.textColor = [UIColor colorWithRed:0.08 green:0.14 blue:0.34 alpha:1.0];
        self.textContainerInset = UIEdgeInsetsMake(10, 10, 10, 10);
    }
    return self;
}

@end

@interface ClientEditController () <UITextViewDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate>
@property (nonatomic) NSString *clientId;
@property (nonatomic) UIScrollView *scrollView;
@property (nonatomic) UIView *contentView;
@property (nonatomic) UIView *lastContentItem;
@property (nonatomic) NSMutableDictionary<NSString *, UITextField *> *fields;
@property (nonatomic) NSMutableArray<CoachoryChoicePill *> *statusPills;
@property (nonatomic) NSMutableArray<CoachoryChoicePill *> *goalPills;
@property (nonatomic) NSMutableArray<CoachoryChoicePill *> *frequencyPills;
@property (nonatomic) NSMutableArray<CoachoryChoicePill *> *tagPills;
@property (nonatomic) NSString *coachoryStatusChoice;
@property (nonatomic) NSString *coachoryGoalChoice;
@property (nonatomic) NSString *coachoryRhythmChoice;
@property (nonatomic) NSString *coachoryGenderChoice;
@property (nonatomic) NSMutableSet<NSString *> *coachoryTagChoices;
@property (nonatomic) CoachorySoftTextView *injuryTextView;
@property (nonatomic) CoachorySoftTextView *notesTextView;
@property (nonatomic) UISwitch *packageSwitch;
@property (nonatomic) NSArray<UITextField *> *packageFields;
@property (nonatomic) UIImageView *avatarImageView;
@property (nonatomic) UIImage *selectedAvatarImage;
@property (nonatomic) BOOL avatarChanged;
@property (nonatomic) UILabel *traineeFormValueCueLabel;
@end

@implementation ClientEditController

- (instancetype)initWithClientId:(NSString *)clientId {
    self = [super init];
    if (self) { _clientId = clientId; }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"";
    self.fields = [NSMutableDictionary dictionary];
    self.statusPills = [NSMutableArray array];
    self.goalPills = [NSMutableArray array];
    self.frequencyPills = [NSMutableArray array];
    self.tagPills = [NSMutableArray array];
    self.coachoryTagChoices = [NSMutableSet set];
    self.coachoryStatusChoice = @"new";
    self.coachoryGoalChoice = @"Fat Loss";
    self.coachoryRhythmChoice = @"2x/week";
    self.coachoryGenderChoice = @"Female";
    [self.coachoryTagChoices addObject:@"High Intent"];
    
    self.view.backgroundColor = UIColor.clearColor;
    [self installKeyboardDismissGesture];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refreshTraineeFormValueCue) name:CoachorySessionPackValueDidShiftNotification object:nil];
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
    
    [self buildHeaderOverlay];
    [self buildProfileSection];
    [self buildStatusSection];
    [self buildGoalSection];
    [self buildPlanSection];
    [self buildTagsSection];
    [self buildPackageSection];
    [self buildNotesSection];
    [self.lastContentItem.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor].active = YES;
    [self populateIfNeeded];
    [self refreshChoiceStates];
    [self refreshTraineeFormValueCue];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    [self refreshTraineeFormValueCue];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

- (void)buildHeaderOverlay {
    UIView *header = [UIView new];
    header.translatesAutoresizingMaskIntoConstraints = NO;
    header.backgroundColor = UIColor.clearColor;
    [self.view addSubview:header];
    
    UIButton *back = [UIButton buttonWithType:UIButtonTypeCustom];
    back.translatesAutoresizingMaskIntoConstraints = NO;
    back.backgroundColor = [UIColor colorWithWhite:1 alpha:0.72];
    back.layer.cornerRadius = 10;
    UIImage *backIcon = [[UIImage imageNamed:@"Stamina"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    [back setImage:backIcon forState:UIControlStateNormal];
    back.imageView.contentMode = UIViewContentModeScaleAspectFit;
    [back.imageView.widthAnchor constraintEqualToConstant:28].active = YES;
    [back.imageView.heightAnchor constraintEqualToConstant:28].active = YES;
    [back addTarget:self action:@selector(cancel) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:back];
    
    UILabel *title = [UILabel new];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = self.clientId ? @"Edit Client" : @"New Client";
    title.font = [UIFont systemFontOfSize:24 weight:UIFontWeightSemibold];
    title.textColor = [UIColor colorWithRed:0.02 green:0.12 blue:0.36 alpha:1.0];
    [header addSubview:title];
    
    UILabel *subtitle = [UILabel new];
    subtitle.translatesAutoresizingMaskIntoConstraints = NO;
    subtitle.text = self.clientId ? @"Update client profile" : @"Add a new client profile";
    subtitle.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    subtitle.textColor = [UIColor colorWithRed:0.46 green:0.51 blue:0.64 alpha:1.0];
    [header addSubview:subtitle];
    
    UIButton *save = [UIButton buttonWithType:UIButtonTypeCustom];
    save.translatesAutoresizingMaskIntoConstraints = NO;
    UIImage *saveIcon = [[UIImage imageNamed:@"Cable"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    [save setImage:saveIcon forState:UIControlStateNormal];
    save.imageView.contentMode = UIViewContentModeScaleAspectFit;
    [save addTarget:self action:@selector(saveClient) forControlEvents:UIControlEventTouchUpInside];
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

- (void)buildProfileSection {
    GlassCard *card = [self sectionCardWithTitle:@"1. Profile" color:[self blue] imageName:@"Habit_1"];
    UIView *avatar = [self avatarPickerPlaceholder];
    [card.contentView addSubview:avatar];
    
    UITextField *name = [self textFieldForKey:@"name" placeholder:@"Enter full name"];
    UITextField *gender = [self textFieldForKey:@"gender" placeholder:@"Select gender"];
    gender.text = self.coachoryGenderChoice;
    gender.userInteractionEnabled = NO;
    UITextField *age = [self textFieldForKey:@"age" placeholder:@"Enter age"];
    age.keyboardType = UIKeyboardTypeNumberPad;
    UITextField *source = [self textFieldForKey:@"source" placeholder:@"How did you hear about you?"];
    
    UIView *contactRow = [UIView new];
    contactRow.translatesAutoresizingMaskIntoConstraints = NO;
    UIView *genderGroup = [self fieldGroupWithTitle:@"Gender" color:[self navy] field:gender];
    UIView *ageGroup = [self fieldGroupWithTitle:@"Age" color:[self navy] field:age];
    [self addTapTargetToGenderGroup:genderGroup];
    [contactRow addSubview:genderGroup];
    [contactRow addSubview:ageGroup];
    
    UIView *right = [UIView new];
    right.translatesAutoresizingMaskIntoConstraints = NO;
    UIView *nameGroup = [self fieldGroupWithTitle:@"Full Name" color:[self navy] field:name];
    [right addSubview:nameGroup];
    [right addSubview:contactRow];
    [card.contentView addSubview:right];
    
    UIView *sourceGroup = [self fieldGroupWithTitle:@"Source" color:[self navy] field:source];
    [card.contentView addSubview:sourceGroup];

    self.traineeFormValueCueLabel = [UILabel new];
    self.traineeFormValueCueLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.traineeFormValueCueLabel.textColor = [CoachoryUI mutedInkColor];
    self.traineeFormValueCueLabel.font = [UIFont systemFontOfSize:10 weight:UIFontWeightRegular];
    self.traineeFormValueCueLabel.numberOfLines = 0;
    [card.contentView addSubview:self.traineeFormValueCueLabel];
    
    [NSLayoutConstraint activateConstraints:@[
        [avatar.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [avatar.topAnchor constraintEqualToAnchor:card.contentView.topAnchor constant:38],
        [avatar.widthAnchor constraintEqualToConstant:92],
        [avatar.heightAnchor constraintEqualToConstant:92],
        [right.leadingAnchor constraintEqualToAnchor:avatar.trailingAnchor constant:18],
        [right.topAnchor constraintEqualToAnchor:card.contentView.topAnchor constant:36],
        [right.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [nameGroup.topAnchor constraintEqualToAnchor:right.topAnchor],
        [nameGroup.leadingAnchor constraintEqualToAnchor:right.leadingAnchor],
        [nameGroup.trailingAnchor constraintEqualToAnchor:right.trailingAnchor],
        [contactRow.topAnchor constraintEqualToAnchor:nameGroup.bottomAnchor constant:10],
        [contactRow.leadingAnchor constraintEqualToAnchor:right.leadingAnchor],
        [contactRow.trailingAnchor constraintEqualToAnchor:right.trailingAnchor],
        [contactRow.bottomAnchor constraintEqualToAnchor:right.bottomAnchor],
        [genderGroup.topAnchor constraintEqualToAnchor:contactRow.topAnchor],
        [genderGroup.leadingAnchor constraintEqualToAnchor:contactRow.leadingAnchor],
        [genderGroup.bottomAnchor constraintEqualToAnchor:contactRow.bottomAnchor],
        [ageGroup.topAnchor constraintEqualToAnchor:contactRow.topAnchor],
        [ageGroup.leadingAnchor constraintEqualToAnchor:genderGroup.trailingAnchor constant:10],
        [ageGroup.trailingAnchor constraintEqualToAnchor:contactRow.trailingAnchor],
        [ageGroup.bottomAnchor constraintEqualToAnchor:contactRow.bottomAnchor],
        [ageGroup.widthAnchor constraintEqualToAnchor:genderGroup.widthAnchor],
        [sourceGroup.topAnchor constraintEqualToAnchor:avatar.bottomAnchor constant:22],
        [sourceGroup.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [sourceGroup.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [self.traineeFormValueCueLabel.topAnchor constraintEqualToAnchor:sourceGroup.bottomAnchor constant:8],
        [self.traineeFormValueCueLabel.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [self.traineeFormValueCueLabel.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [self.traineeFormValueCueLabel.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor]
    ]];
    [self addContentItem:card spacing:0];
}

- (void)buildStatusSection {
    GlassCard *card = [self sectionCardWithTitle:@"2. Status" color:[self purple] imageName:@"Habit_2"];
    CoachoryChoiceFlowView *row = [self choiceFlowWithHeight:30];
    row.equalColumns = 4;
    NSArray *items = @[
        @[@"Trial", @"trial", [self purple], @"Elliptical_1"],
        @[@"New", @"new", [self blue], @"Elliptical_2"],
        @[@"Active", @"active", [self green], @"Elliptical_3"],
        @[@"Paused", @"paused", [self orange], @"Elliptical_4"]
    ];
    for (NSArray *item in items) {
        CoachoryChoicePill *pill = [[CoachoryChoicePill alloc] initWithTitle:item[0] value:item[1] accentColor:item[2]];
        pill.iconBlock.image = [UIImage imageNamed:item[3]];
        pill.iconBlock.backgroundColor = UIColor.clearColor;
        pill.iconBlock.layer.cornerRadius = 0;
        [pill addTarget:self action:@selector(statusTapped:) forControlEvents:UIControlEventTouchUpInside];
        [self addChoicePill:pill toFlow:row];
        [self.statusPills addObject:pill];
    }
    [card.contentView addSubview:row];
    [self pinView:row inCard:card top:40 bottom:0];
    [self addContentItem:card spacing:12];
}

- (void)buildGoalSection {
    GlassCard *card = [self sectionCardWithTitle:@"3. Training Goal" color:[self purple] imageName:@"Habit_3"];
    CoachoryChoiceFlowView *grid = [self choiceFlowWithHeight:69];
    grid.equalColumns = 3;
    NSArray *items = @[
        @[@"Fat Loss", @"Fat Loss", [self red], @"Bike_1"],
        @[@"Muscle Gain", @"Muscle Gain", [self blue], @"Bike_2"],
        @[@"Body Shaping", @"Body Shaping", [self purple], @"Bike_3"],
        @[@"Posture", @"Posture", [self orange], @"Bike_4"],
        @[@"Strength", @"Strength", [self green], @"Bike_5"]
    ];
    for (NSArray *item in items) {
        CoachoryChoicePill *pill = [[CoachoryChoicePill alloc] initWithTitle:item[0] value:item[1] accentColor:item[2]];
        pill.iconBlock.image = [UIImage imageNamed:item[3]];
        pill.iconBlock.backgroundColor = UIColor.clearColor;
        pill.iconBlock.layer.cornerRadius = 0;
        [pill addTarget:self action:@selector(goalTapped:) forControlEvents:UIControlEventTouchUpInside];
        [self addChoicePill:pill toFlow:grid];
        [self.goalPills addObject:pill];
    }
    [card.contentView addSubview:grid];
    [self pinView:grid inCard:card top:40 bottom:0];
    [self addContentItem:card spacing:12];
}

- (void)buildPlanSection {
    GlassCard *card = [self sectionCardWithTitle:@"4. Training Plan" color:[self blue] imageName:@"Habit_4"];
    
    UILabel *frequency = [self smallLabel:@"Frequency"];
    [card.contentView addSubview:frequency];
    
    CoachoryChoiceFlowView *row = [self choiceFlowWithHeight:30];
    row.equalColumns = 4;
    NSArray *items = @[
        @[@"1x/week", @"1x/week", [self purple], @"Mat_1"],
        @[@"2x/week", @"2x/week", [self blue], @"Mat_2"],
        @[@"3x/week", @"3x/week", [self green], @"Mat_3"],
        @[@"Flexible", @"Flexible", [self orange], @"Mat_4"]
    ];
    for (NSArray *item in items) {
        CoachoryChoicePill *pill = [[CoachoryChoicePill alloc] initWithTitle:item[0] value:item[1] accentColor:item[2]];
        pill.iconBlock.image = [UIImage imageNamed:item[3]];
        pill.iconBlock.backgroundColor = UIColor.clearColor;
        pill.iconBlock.layer.cornerRadius = 0;
        [pill addTarget:self action:@selector(frequencyTapped:) forControlEvents:UIControlEventTouchUpInside];
        [self addChoicePill:pill toFlow:row];
        [self.frequencyPills addObject:pill];
    }
    [card.contentView addSubview:row];
    
    UILabel *injuryLabel = [self smallLabel:@"Limitations / Injury Note"];
    [card.contentView addSubview:injuryLabel];
    self.injuryTextView = [CoachorySoftTextView new];
    self.injuryTextView.delegate = self;
    self.injuryTextView.text = @"Add any injuries, limitations, or important notes...";
    self.injuryTextView.textColor = [UIColor colorWithRed:0.58 green:0.62 blue:0.76 alpha:1.0];
    [card.contentView addSubview:self.injuryTextView];
    
    [NSLayoutConstraint activateConstraints:@[
        [frequency.topAnchor constraintEqualToAnchor:card.contentView.topAnchor constant:40],
        [frequency.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [row.topAnchor constraintEqualToAnchor:frequency.bottomAnchor constant:8],
        [row.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [row.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [injuryLabel.topAnchor constraintEqualToAnchor:row.bottomAnchor constant:14],
        [injuryLabel.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [self.injuryTextView.topAnchor constraintEqualToAnchor:injuryLabel.bottomAnchor constant:8],
        [self.injuryTextView.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [self.injuryTextView.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [self.injuryTextView.heightAnchor constraintEqualToConstant:60],
        [self.injuryTextView.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor]
    ]];
    [self addContentItem:card spacing:12];
}

- (void)buildTagsSection {
    GlassCard *card = [self sectionCardWithTitle:@"5. Tags" color:[self purple] imageName:@"Habit_5"];
    CoachoryChoiceFlowView *grid = [self choiceFlowWithHeight:69];
    NSArray *items = @[
        @[@"High Intent", @"High Intent", [self green], @"Calendar_1"],
        @[@"Needs Encouragement", @"Needs Encouragement", [self blue], @"Calendar_2"],
        @[@"High Value", @"High Value", [self purple], @"Calendar_3"],
        @[@"Session Renewal", @"Session Renewal", [self orange], @"Calendar_4"]
    ];
    for (NSArray *item in items) {
        CoachoryChoicePill *pill = [[CoachoryChoicePill alloc] initWithTitle:item[0] value:item[1] accentColor:item[2]];
        pill.iconBlock.image = [UIImage imageNamed:item[3]];
        pill.iconBlock.backgroundColor = UIColor.clearColor;
        pill.iconBlock.layer.cornerRadius = 0;
        [pill addTarget:self action:@selector(tagTapped:) forControlEvents:UIControlEventTouchUpInside];
        [self addChoicePill:pill toFlow:grid];
        [self.tagPills addObject:pill];
    }
    [card.contentView addSubview:grid];
    [self pinView:grid inCard:card top:40 bottom:0];
    [self addContentItem:card spacing:12];
}

- (void)buildPackageSection {
    GlassCard *card = [self sectionCardWithTitle:@"6. Initial Sessions" color:[self purple] imageName:@"Habit_6" trailingText:@"(Optional)"];
    
    UILabel *addLabel = [UILabel new];
    addLabel.translatesAutoresizingMaskIntoConstraints = NO;
    addLabel.text = @"Add Sessions";
    addLabel.font = [UIFont systemFontOfSize:10 weight:UIFontWeightRegular];
    addLabel.textColor = [self blue];
    [card.contentView addSubview:addLabel];
    
    self.packageSwitch = [UISwitch new];
    self.packageSwitch.translatesAutoresizingMaskIntoConstraints = NO;
    self.packageSwitch.on = YES;
    self.packageSwitch.transform = CGAffineTransformMakeScale(0.70, 0.70);
    self.packageSwitch.onTintColor = UIColor.systemBlueColor;
    [self.packageSwitch addTarget:self action:@selector(packageSwitchChanged:) forControlEvents:UIControlEventValueChanged];
    [card.contentView addSubview:self.packageSwitch];
    
    UIView *row = [UIView new];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    UITextField *sessionsField = [self textFieldForKey:@"sessions" placeholder:@"e.g. 10"];
    UITextField *purchaseField = [self textFieldForKey:@"purchaseDate" placeholder:@"e.g. May 12"];
    UITextField *expireField = [self textFieldForKey:@"expire" placeholder:@"e.g. Jun 12"];
    self.packageFields = @[sessionsField, purchaseField, expireField];
    UIView *sessionsGroup = [self fieldGroupWithTitle:@"Sessions" color:[self navy] field:sessionsField];
    UIView *purchaseGroup = [self fieldGroupWithTitle:@"Start Date" color:[self navy] field:purchaseField];
    UIView *expireGroup = [self fieldGroupWithTitle:@"Valid Until" color:[self navy] field:expireField];
    [row addSubview:sessionsGroup];
    [row addSubview:purchaseGroup];
    [row addSubview:expireGroup];
    [card.contentView addSubview:row];
    
    [NSLayoutConstraint activateConstraints:@[
        [addLabel.trailingAnchor constraintEqualToAnchor:self.packageSwitch.leadingAnchor constant:5],
        [addLabel.centerYAnchor constraintEqualToAnchor:self.packageSwitch.centerYAnchor],
        [self.packageSwitch.topAnchor constraintEqualToAnchor:card.contentView.topAnchor constant:2],
        [self.packageSwitch.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor constant:6],
        [row.topAnchor constraintEqualToAnchor:card.contentView.topAnchor constant:48],
        [row.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [row.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [row.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor],
        [sessionsGroup.topAnchor constraintEqualToAnchor:row.topAnchor],
        [sessionsGroup.leadingAnchor constraintEqualToAnchor:row.leadingAnchor],
        [sessionsGroup.bottomAnchor constraintEqualToAnchor:row.bottomAnchor],
        [purchaseGroup.topAnchor constraintEqualToAnchor:row.topAnchor],
        [purchaseGroup.leadingAnchor constraintEqualToAnchor:sessionsGroup.trailingAnchor constant:10],
        [purchaseGroup.bottomAnchor constraintEqualToAnchor:row.bottomAnchor],
        [expireGroup.topAnchor constraintEqualToAnchor:row.topAnchor],
        [expireGroup.leadingAnchor constraintEqualToAnchor:purchaseGroup.trailingAnchor constant:10],
        [expireGroup.trailingAnchor constraintEqualToAnchor:row.trailingAnchor],
        [expireGroup.bottomAnchor constraintEqualToAnchor:row.bottomAnchor],
        [purchaseGroup.widthAnchor constraintEqualToAnchor:sessionsGroup.widthAnchor],
        [expireGroup.widthAnchor constraintEqualToAnchor:sessionsGroup.widthAnchor]
    ]];
    [self updatePackageFieldsState];
    [self addContentItem:card spacing:12];
}

- (void)buildNotesSection {
    GlassCard *card = [self sectionCardWithTitle:@"7. Notes" color:[self purple] imageName:@"Habit_7"];
    UILabel *label = [self smallLabel:@"Coach Note (Optional)"];
    [card.contentView addSubview:label];
    self.notesTextView = [CoachorySoftTextView new];
    self.notesTextView.delegate = self;
    self.notesTextView.text = @"Add any additional notes about this client...";
    self.notesTextView.textColor = [UIColor colorWithRed:0.58 green:0.62 blue:0.76 alpha:1.0];
    [card.contentView addSubview:self.notesTextView];
    [NSLayoutConstraint activateConstraints:@[
        [label.topAnchor constraintEqualToAnchor:card.contentView.topAnchor constant:40],
        [label.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [self.notesTextView.topAnchor constraintEqualToAnchor:label.bottomAnchor constant:8],
        [self.notesTextView.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [self.notesTextView.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [self.notesTextView.heightAnchor constraintEqualToConstant:60],
        [self.notesTextView.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor]
    ]];
    [self addContentItem:card spacing:12];
}

- (void)addContentItem:(UIView *)item spacing:(CGFloat)spacing {
    item.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:item];
    NSLayoutYAxisAnchor *topAnchor = self.lastContentItem ? self.lastContentItem.bottomAnchor : self.contentView.topAnchor;
    CGFloat topSpacing = self.lastContentItem ? spacing : 0;
    [NSLayoutConstraint activateConstraints:@[
        [item.topAnchor constraintEqualToAnchor:topAnchor constant:topSpacing],
        [item.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor],
        [item.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor]
    ]];
    self.lastContentItem = item;
}

- (GlassCard *)sectionCardWithTitle:(NSString *)title color:(UIColor *)color {
    return [self sectionCardWithTitle:title color:color imageName:nil trailingText:nil];
}

- (GlassCard *)sectionCardWithTitle:(NSString *)title color:(UIColor *)color trailingText:(NSString *)trailingText {
    return [self sectionCardWithTitle:title color:color imageName:nil trailingText:trailingText];
}

- (GlassCard *)sectionCardWithTitle:(NSString *)title color:(UIColor *)color imageName:(NSString *)imageName {
    return [self sectionCardWithTitle:title color:color imageName:imageName trailingText:nil];
}

- (GlassCard *)sectionCardWithTitle:(NSString *)title color:(UIColor *)color imageName:(NSString *)imageName trailingText:(NSString *)trailingText {
    GlassCard *card = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(14, 13, 14, 13)];
    card.cardCornerRadius = 16;
    card.opaqueBackground = NO;
    
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage imageNamed:imageName]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.contentMode = UIViewContentModeScaleAspectFit;
    icon.backgroundColor = icon.image ? UIColor.clearColor : [color colorWithAlphaComponent:0.16];
    icon.layer.cornerRadius = icon.image ? 0 : 14;
    icon.clipsToBounds = YES;
    [card.contentView addSubview:icon];
    
    UILabel *label = [UILabel new];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.text = title;
    label.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    label.textColor = [self navy];
    [card.contentView addSubview:label];
    
    UILabel *trailingLabel = nil;
    if (trailingText.length > 0) {
        trailingLabel = [UILabel new];
        trailingLabel.translatesAutoresizingMaskIntoConstraints = NO;
        trailingLabel.text = trailingText;
        trailingLabel.font = [UIFont systemFontOfSize:10 weight:UIFontWeightRegular];
        trailingLabel.textColor = [CoachoryUI mutedInkColor];
        [card.contentView addSubview:trailingLabel];
    }
    
    [NSLayoutConstraint activateConstraints:@[
        [icon.topAnchor constraintEqualToAnchor:card.contentView.topAnchor],
        [icon.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [icon.widthAnchor constraintEqualToConstant:28],
        [icon.heightAnchor constraintEqualToConstant:28],
        [label.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:9],
        [label.centerYAnchor constraintEqualToAnchor:icon.centerYAnchor],
        [label.trailingAnchor constraintLessThanOrEqualToAnchor:card.contentView.trailingAnchor]
    ]];
    if (trailingLabel) {
        [NSLayoutConstraint activateConstraints:@[
            [trailingLabel.leadingAnchor constraintEqualToAnchor:label.trailingAnchor constant:4],
            [trailingLabel.firstBaselineAnchor constraintEqualToAnchor:label.firstBaselineAnchor],
            [trailingLabel.trailingAnchor constraintLessThanOrEqualToAnchor:card.contentView.trailingAnchor]
        ]];
    }
    return card;
}

- (UIView *)avatarPickerPlaceholder {
    UIView *container = [UIView new];
    container.translatesAutoresizingMaskIntoConstraints = NO;
    container.clipsToBounds = NO;
    
    UIImageView *avatar = [UIImageView new];
    avatar.translatesAutoresizingMaskIntoConstraints = NO;
    avatar.image = [UIImage imageNamed:@"Intake"];
    avatar.backgroundColor = [UIColor colorWithRed:0.89 green:0.92 blue:1 alpha:0.78];
    avatar.layer.cornerRadius = 46;
    avatar.layer.borderWidth = 2;
    avatar.layer.borderColor = UIColor.whiteColor.CGColor;
    avatar.clipsToBounds = YES;
    avatar.contentMode = UIViewContentModeScaleAspectFill;
    [container addSubview:avatar];
    self.avatarImageView = avatar;
    
    UILabel *plus = [UILabel new];
    plus.translatesAutoresizingMaskIntoConstraints = NO;
    plus.text = @"+";
    plus.textAlignment = NSTextAlignmentCenter;
    plus.textColor = UIColor.whiteColor;
    plus.font = [UIFont systemFontOfSize:19 weight:UIFontWeightMedium];
    plus.backgroundColor = [self blue];
    plus.layer.cornerRadius = 16;
    plus.clipsToBounds = YES;
    [container addSubview:plus];
    [container bringSubviewToFront:plus];
    
    UIButton *tap = [UIButton buttonWithType:UIButtonTypeCustom];
    tap.translatesAutoresizingMaskIntoConstraints = NO;
    [tap addTarget:self action:@selector(showAvatarPickerOptions) forControlEvents:UIControlEventTouchUpInside];
    [container addSubview:tap];
    [container bringSubviewToFront:tap];
    
    [NSLayoutConstraint activateConstraints:@[
        [avatar.topAnchor constraintEqualToAnchor:container.topAnchor],
        [avatar.leadingAnchor constraintEqualToAnchor:container.leadingAnchor],
        [avatar.trailingAnchor constraintEqualToAnchor:container.trailingAnchor],
        [avatar.bottomAnchor constraintEqualToAnchor:container.bottomAnchor],
        [plus.trailingAnchor constraintEqualToAnchor:container.trailingAnchor constant:2],
        [plus.bottomAnchor constraintEqualToAnchor:container.bottomAnchor constant:2],
        [plus.widthAnchor constraintEqualToConstant:32],
        [plus.heightAnchor constraintEqualToConstant:32],
        [tap.topAnchor constraintEqualToAnchor:container.topAnchor],
        [tap.leadingAnchor constraintEqualToAnchor:container.leadingAnchor],
        [tap.trailingAnchor constraintEqualToAnchor:container.trailingAnchor],
        [tap.bottomAnchor constraintEqualToAnchor:container.bottomAnchor]
    ]];
    return container;
}

- (UITextField *)textFieldForKey:(NSString *)key placeholder:(NSString *)placeholder {
    UITextField *field = [UITextField new];
    field.translatesAutoresizingMaskIntoConstraints = NO;
    field.placeholder = placeholder;
    field.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    field.textColor = [self navy];
    field.backgroundColor = [UIColor colorWithWhite:1 alpha:0.48];
    field.layer.cornerRadius = 11;
    field.layer.cornerCurve = kCACornerCurveContinuous;
    field.layer.borderWidth = 1;
    field.layer.borderColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.90 alpha:0.45].CGColor;
    field.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 12, 1)];
    field.leftViewMode = UITextFieldViewModeAlways;
    [field.heightAnchor constraintEqualToConstant:38].active = YES;
    self.fields[key] = field;
    return field;
}

- (UIView *)fieldGroupWithTitle:(NSString *)title color:(UIColor *)color field:(UITextField *)field {
    UIView *group = [UIView new];
    group.translatesAutoresizingMaskIntoConstraints = NO;
    
    NSString *fieldIconName = [self iconNameForFieldGroupTitle:title];
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage imageNamed:fieldIconName]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.contentMode = UIViewContentModeScaleAspectFit;
    icon.backgroundColor = icon.image ? UIColor.clearColor : [color colorWithAlphaComponent:0.20];
    icon.layer.cornerRadius = icon.image ? 0 : 4;
    icon.clipsToBounds = YES;
    [group addSubview:icon];
    
    UILabel *label = [self smallLabel:title];
    [group addSubview:label];
    [group addSubview:field];
    
    [NSLayoutConstraint activateConstraints:@[
        [icon.topAnchor constraintEqualToAnchor:group.topAnchor],
        [icon.leadingAnchor constraintEqualToAnchor:group.leadingAnchor],
        [icon.widthAnchor constraintEqualToConstant:12],
        [icon.heightAnchor constraintEqualToConstant:12],
        [label.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:6],
        [label.centerYAnchor constraintEqualToAnchor:icon.centerYAnchor],
        [label.trailingAnchor constraintLessThanOrEqualToAnchor:group.trailingAnchor],
        [field.topAnchor constraintEqualToAnchor:icon.bottomAnchor constant:5],
        [field.leadingAnchor constraintEqualToAnchor:group.leadingAnchor],
        [field.trailingAnchor constraintEqualToAnchor:group.trailingAnchor],
        [field.bottomAnchor constraintEqualToAnchor:group.bottomAnchor]
    ]];
    return group;
}

- (NSString *)iconNameForFieldGroupTitle:(NSString *)title {
    if ([title isEqualToString:@"Source"]) { return @"Treadmill"; }
    if ([title isEqualToString:@"Sessions"] || [title isEqualToString:@"Start Date"] || [title isEqualToString:@"Valid Until"]) { return @"Routine"; }
    if ([title isEqualToString:@"Full Name"] || [title isEqualToString:@"Gender"] || [title isEqualToString:@"Age"]) { return @"Wellness"; }
    return nil;
}

- (void)addTapTargetToGenderGroup:(UIView *)group {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    button.backgroundColor = UIColor.clearColor;
    [button addTarget:self action:@selector(showGenderPicker) forControlEvents:UIControlEventTouchUpInside];
    [group addSubview:button];
    
    [NSLayoutConstraint activateConstraints:@[
        [button.topAnchor constraintEqualToAnchor:group.topAnchor],
        [button.leadingAnchor constraintEqualToAnchor:group.leadingAnchor],
        [button.trailingAnchor constraintEqualToAnchor:group.trailingAnchor],
        [button.bottomAnchor constraintEqualToAnchor:group.bottomAnchor]
    ]];
}

- (UILabel *)smallLabel:(NSString *)text {
    UILabel *label = [UILabel new];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.text = text;
    label.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    label.textColor = [self navy];
    return label;
}

- (CoachoryChoiceFlowView *)choiceFlowWithHeight:(CGFloat)height {
    CoachoryChoiceFlowView *flow = [CoachoryChoiceFlowView new];
    [flow.heightAnchor constraintEqualToConstant:height].active = YES;
    return flow;
}

- (void)addChoicePill:(CoachoryChoicePill *)pill toFlow:(CoachoryChoiceFlowView *)flow {
    pill.translatesAutoresizingMaskIntoConstraints = YES;
    [flow addSubview:pill];
}

- (void)pinView:(UIView *)view inCard:(GlassCard *)card top:(CGFloat)top bottom:(CGFloat)bottom {
    [NSLayoutConstraint activateConstraints:@[
        [view.topAnchor constraintEqualToAnchor:card.contentView.topAnchor constant:top],
        [view.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [view.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [view.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor constant:-bottom]
    ]];
}

- (void)statusTapped:(CoachoryChoicePill *)pill {
    self.coachoryStatusChoice = pill.value;
    [self refreshChoiceStates];
}

- (void)goalTapped:(CoachoryChoicePill *)pill {
    self.coachoryGoalChoice = pill.value;
    self.fields[@"goal"].text = pill.value;
    [self refreshChoiceStates];
}

- (void)frequencyTapped:(CoachoryChoicePill *)pill {
    self.coachoryRhythmChoice = pill.value;
    [self refreshChoiceStates];
}

- (void)tagTapped:(CoachoryChoicePill *)pill {
    if ([self.coachoryTagChoices containsObject:pill.value]) {
        [self.coachoryTagChoices removeObject:pill.value];
    } else {
        [self.coachoryTagChoices addObject:pill.value];
    }
    [self refreshChoiceStates];
}

- (void)showGenderPicker {
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Choose Gender" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    NSArray<NSString *> *items = @[@"Female", @"Male", @"Other", @"Prefer not to say"];
    for (NSString *item in items) {
        [sheet addAction:[UIAlertAction actionWithTitle:item style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
            self.coachoryGenderChoice = item;
            self.fields[@"gender"].text = item;
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:sheet animated:YES completion:nil];
}

- (void)packageSwitchChanged:(UISwitch *)sender {
    [self updatePackageFieldsState];
}

- (void)showAvatarPickerOptions {
    [self.view endEditing:YES];
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Profile Photo" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    UIAlertAction *camera = [UIAlertAction actionWithTitle:@"Take Photo" style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
        [self presentAvatarPickerWithSource:UIImagePickerControllerSourceTypeCamera];
    }];
    camera.enabled = [UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeCamera];
    [sheet addAction:camera];
    [sheet addAction:[UIAlertAction actionWithTitle:@"Choose from Library" style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
        [self presentAvatarPickerWithSource:UIImagePickerControllerSourceTypePhotoLibrary];
    }]];
    [sheet addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:sheet animated:YES completion:nil];
}

- (void)presentAvatarPickerWithSource:(UIImagePickerControllerSourceType)sourceType {
    if (![UIImagePickerController isSourceTypeAvailable:sourceType]) { return; }
    UIImagePickerController *picker = [UIImagePickerController new];
    picker.sourceType = sourceType;
    picker.delegate = self;
    picker.allowsEditing = YES;
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<UIImagePickerControllerInfoKey,id> *)info {
    UIImage *image = info[UIImagePickerControllerEditedImage] ?: info[UIImagePickerControllerOriginalImage];
    if (image) {
        self.selectedAvatarImage = image;
        self.avatarImageView.image = image;
        self.avatarChanged = YES;
    }
    [picker dismissViewControllerAnimated:YES completion:nil];
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
}

- (NSString *)persistAvatarImage:(UIImage *)image forClientId:(NSString *)clientId {
    if (!image || !clientId.length) { return @""; }
    NSData *data = UIImageJPEGRepresentation(image, 0.82);
    if (!data.length) { return @""; }
    NSString *directory = [self avatarDirectoryPath];
    [[NSFileManager defaultManager] createDirectoryAtPath:directory withIntermediateDirectories:YES attributes:nil error:nil];
    NSString *fileName = [NSString stringWithFormat:@"%@.jpg", clientId];
    NSString *path = [directory stringByAppendingPathComponent:fileName];
    return [data writeToFile:path atomically:YES] ? fileName : @"";
}

- (UIImage *)avatarImageForClient:(NSDictionary *)client {
    NSString *fileName = client[@"avatarFile"];
    if (!fileName.length) { return nil; }
    UIImage *coachoryPortrait = [UIImage imageWithContentsOfFile:[[self avatarDirectoryPath] stringByAppendingPathComponent:fileName]];
    if (coachoryPortrait) { return coachoryPortrait; }
    return [UIImage imageWithContentsOfFile:[[self legacyAvatarDirectoryPath] stringByAppendingPathComponent:fileName]];
}

- (NSString *)avatarDirectoryPath {
    NSString *documents = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    return [documents stringByAppendingPathComponent:@"CoachoryClientPortraits"];
}

- (NSString *)legacyAvatarDirectoryPath {
    NSString *documents = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    return [documents stringByAppendingPathComponent:@"ClientAvatars"];
}

- (void)updatePackageFieldsState {
    BOOL enabled = self.packageSwitch.isOn;
    for (UITextField *field in self.packageFields) {
        field.enabled = enabled;
        field.alpha = enabled ? 1.0 : 0.42;
    }
}

- (void)refreshChoiceStates {
    for (CoachoryChoicePill *pill in self.statusPills) {
        pill.selected = [pill.value isEqualToString:self.coachoryStatusChoice];
    }
    for (CoachoryChoicePill *pill in self.goalPills) {
        pill.selected = [pill.value isEqualToString:self.coachoryGoalChoice];
    }
    for (CoachoryChoicePill *pill in self.frequencyPills) {
        pill.selected = [pill.value isEqualToString:self.coachoryRhythmChoice];
    }
    for (CoachoryChoicePill *pill in self.tagPills) {
        pill.selected = [self.coachoryTagChoices containsObject:pill.value];
    }
}

- (void)populateIfNeeded {
    NSMutableDictionary *client = [[RosterVault sharedVault] rosterClientWithId:self.clientId];
    if (!client) {
        self.fields[@"goal"].text = self.coachoryGoalChoice;
        self.fields[@"gender"].text = self.coachoryGenderChoice;
        return;
    }
    self.fields[@"name"].text = client[@"name"];
    self.coachoryGenderChoice = [client[@"gender"] length] ? client[@"gender"] : @"Female";
    self.fields[@"gender"].text = self.coachoryGenderChoice;
    if ([client[@"age"] integerValue] > 0) {
        self.fields[@"age"].text = [NSString stringWithFormat:@"%@", client[@"age"]];
    }
    self.fields[@"source"].text = client[@"source"];
    self.packageSwitch.on = NO;
    [self updatePackageFieldsState];
    UIImage *avatarImage = [self avatarImageForClient:client];
    if (avatarImage) {
        self.avatarImageView.image = avatarImage;
    }
    self.coachoryGoalChoice = [client[@"goal"] length] ? client[@"goal"] : @"Fat Loss";
    self.fields[@"goal"].text = self.coachoryGoalChoice;
    self.coachoryStatusChoice = [client[@"status"] length] ? client[@"status"] : @"new";
    self.coachoryRhythmChoice = [client[@"trainingFrequency"] length] ? client[@"trainingFrequency"] : @"2x/week";
    self.injuryTextView.text = [client[@"limitations"] length] ? client[@"limitations"] : @"";
    self.injuryTextView.textColor = [self navy];
    self.notesTextView.text = [client[@"notes"] length] ? client[@"notes"] : @"";
    self.notesTextView.textColor = [self navy];
    for (NSString *tag in client[@"tags"]) {
        [self.coachoryTagChoices addObject:tag];
    }
}

- (void)saveClient {
    if (![self validateBeforeSave]) { return; }
    
    NSString *injuryText = [self cleanedTextViewText:self.injuryTextView placeholder:@"Add any injuries, limitations, or important notes..."];
    NSString *notesText = [self cleanedTextViewText:self.notesTextView placeholder:@"Add any additional notes about this client..."];
    NSArray *tags = self.coachoryTagChoices.allObjects;
    
    NSMutableDictionary *client = [[RosterVault sharedVault] rosterClientWithId:self.clientId];
    if (client) {
        client[@"name"] = self.fields[@"name"].text.length ? self.fields[@"name"].text : @"Untitled Client";
        client[@"gender"] = self.coachoryGenderChoice.length ? self.coachoryGenderChoice : @"";
        client[@"age"] = @([self.fields[@"age"].text integerValue]);
        client[@"source"] = self.fields[@"source"].text.length ? self.fields[@"source"].text : @"Other";
        client[@"goal"] = self.coachoryGoalChoice ?: @"";
        client[@"trainingFrequency"] = self.coachoryRhythmChoice ?: @"Flexible";
        client[@"limitations"] = injuryText ?: @"";
        client[@"status"] = self.coachoryStatusChoice ?: @"new";
        client[@"tags"] = tags ?: @[];
        client[@"notes"] = notesText ?: @"";
        client[@"updatedAt"] = [[NSDate date] description];
    } else {
        NSInteger rosterCount = [RosterVault sharedVault].clients.count;
        if (![[CoachorySessionPackValueBank sharedBank] spendTraineeFormValueForRosterCount:rosterCount]) {
            [self showSessionValueShortagePrompt];
            return;
        }
        client = [[RosterVault sharedVault] enrollCoachoryClientWithName:self.fields[@"name"].text goal:self.coachoryGoalChoice status:self.coachoryStatusChoice tags:tags notes:notesText];
        client[@"gender"] = self.coachoryGenderChoice.length ? self.coachoryGenderChoice : @"";
        client[@"age"] = @([self.fields[@"age"].text integerValue]);
        client[@"source"] = self.fields[@"source"].text.length ? self.fields[@"source"].text : @"Other";
        client[@"trainingFrequency"] = self.coachoryRhythmChoice ?: @"Flexible";
        client[@"limitations"] = injuryText ?: @"";
    }
    if (self.avatarChanged && self.selectedAvatarImage) {
        NSString *avatarFile = [self persistAvatarImage:self.selectedAvatarImage forClientId:client[@"id"]];
        if (avatarFile.length) {
            client[@"avatarFile"] = avatarFile;
        }
    }
    
    NSInteger sessions = [self.fields[@"sessions"].text integerValue];
    if (self.packageSwitch.isOn && sessions > 0) {
        NSString *purchaseDate = self.fields[@"purchaseDate"].text.length ? self.fields[@"purchaseDate"].text : [RosterVault coachoryTodayString];
        [[RosterVault sharedVault] openSessionBankForClientId:client[@"id"] packageName:@"Initial Sessions" totalSessions:sessions purchaseDate:purchaseDate expireDate:self.fields[@"expire"].text notes:@"Initial sessions" transactionType:@"newPackage"];
    }
    [[RosterVault sharedVault] save];
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)refreshTraineeFormValueCue {
    if (!self.traineeFormValueCueLabel) { return; }
    if (self.clientId.length > 0) {
        self.traineeFormValueCueLabel.text = @"Editing this profile does not use Credits.";
        return;
    }
    NSInteger rosterCount = [RosterVault sharedVault].clients.count;
    NSInteger formCost = [[CoachorySessionPackValueBank sharedBank] traineeFormCostForRosterCount:rosterCount];
    if (formCost == 0) {
        self.traineeFormValueCueLabel.text = [NSString stringWithFormat:@"%ld of %ld free trainee profiles used. This profile is free.",
                                             (long)MIN(rosterCount, [CoachorySessionPackValueBank sharedBank].freeTraineeFormLimit),
                                             (long)[CoachorySessionPackValueBank sharedBank].freeTraineeFormLimit];
    } else {
        NSInteger credits = [CoachorySessionPackValueBank sharedBank].availableSessionCredits;
        self.traineeFormValueCueLabel.text = [NSString stringWithFormat:@"This profile uses %ld Credits. Available: %ld.",
                                             (long)formCost,
                                             (long)credits];
    }
}

- (void)showSessionValueShortagePrompt {
    NSInteger formCost = [[CoachorySessionPackValueBank sharedBank] traineeFormCostForRosterCount:[RosterVault sharedVault].clients.count];
    NSString *message = [NSString stringWithFormat:@"Adding a trainee after the first %ld free profiles uses %ld Credits.",
                         (long)[CoachorySessionPackValueBank sharedBank].freeTraineeFormLimit,
                         (long)formCost];
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Not Enough Credits" message:message preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    __weak typeof(self) weakSelf = self;
    [alert addAction:[UIAlertAction actionWithTitle:@"Recharge" style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
        CoachorySessionPackValueShelfController *shelf = [CoachorySessionPackValueShelfController new];
        shelf.hidesBottomBarWhenPushed = YES;
        [weakSelf.navigationController pushViewController:shelf animated:YES];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (BOOL)validateBeforeSave {
    NSString *name = [self trimmedText:self.fields[@"name"].text];
    if (name.length == 0) {
        [self showValidationMessage:@"Please enter the client's full name."];
        return NO;
    }
    
    NSString *age = [self trimmedText:self.fields[@"age"].text];
    if (age.length > 0 && ![self isPositiveIntegerString:age allowZero:NO]) {
        [self showValidationMessage:@"Age must be a valid number."];
        return NO;
    }
    
    if (self.packageSwitch.isOn) {
        NSString *sessions = [self trimmedText:self.fields[@"sessions"].text];
        if (![self isPositiveIntegerString:sessions allowZero:NO]) {
            [self showValidationMessage:@"Initial Sessions must be a positive number."];
            return NO;
        }
    }
    
    return YES;
}

- (NSString *)trimmedText:(NSString *)text {
    return [text ?: @"" stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
}

- (BOOL)isPositiveIntegerString:(NSString *)text allowZero:(BOOL)allowZero {
    if (text.length == 0) { return NO; }
    NSScanner *scanner = [NSScanner scannerWithString:text];
    NSInteger value = 0;
    if (![scanner scanInteger:&value] || !scanner.isAtEnd) { return NO; }
    return allowZero ? value >= 0 : value > 0;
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
    if (textView == self.injuryTextView) { return @"Add any injuries, limitations, or important notes..."; }
    if (textView == self.notesTextView) { return @"Add any additional notes about this client..."; }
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

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
