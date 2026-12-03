#import "CoachorySessionPackValueShelfController.h"
#import "AppBackground.h"
#import "GlassCard.h"
#import "CoachorySessionPackValueBank.h"
#import "CoachoryUI.h"

@interface CoachorySessionPackShelfTile : UIControl
@property (nonatomic) UIImageView *packMarkView;
@property (nonatomic) UILabel *packTitleLabel;
@property (nonatomic) UILabel *packPriceLabel;
@property (nonatomic, copy) NSString *productMark;
@end

@implementation CoachorySessionPackShelfTile

- (instancetype)initWithProductMark:(NSString *)productMark {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _productMark = [productMark copy];
        [self coachoryShapeTrainingPackTile];
    }
    return self;
}

- (void)coachoryShapeTrainingPackTile {
    self.translatesAutoresizingMaskIntoConstraints = NO;
    self.backgroundColor = [UIColor colorWithWhite:1 alpha:0.82];
    self.layer.cornerRadius = 14;
    self.layer.cornerCurve = kCACornerCurveContinuous;
    self.layer.borderWidth = 0.7;
    self.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.95].CGColor;
    self.layer.shadowColor = [UIColor colorWithRed:0.29 green:0.24 blue:0.60 alpha:1.0].CGColor;
    self.layer.shadowOpacity = 0.08;
    self.layer.shadowRadius = 14;
    self.layer.shadowOffset = CGSizeMake(0, 8);
    
    self.packMarkView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"coachory_sessionpack_value_mark"]];
    self.packMarkView.translatesAutoresizingMaskIntoConstraints = NO;
    self.packMarkView.contentMode = UIViewContentModeScaleAspectFit;
    [self addSubview:self.packMarkView];
    
    self.packTitleLabel = [UILabel new];
    self.packTitleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.packTitleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    self.packTitleLabel.textColor = [CoachoryUI inkColor];
    [self addSubview:self.packTitleLabel];
    
    self.packPriceLabel = [UILabel new];
    self.packPriceLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.packPriceLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    self.packPriceLabel.textColor = [UIColor colorWithRed:0.35 green:0.29 blue:1.00 alpha:1.0];
    self.packPriceLabel.textAlignment = NSTextAlignmentRight;
    [self addSubview:self.packPriceLabel];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.packMarkView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:14],
        [self.packMarkView.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [self.packMarkView.widthAnchor constraintEqualToConstant:34],
        [self.packMarkView.heightAnchor constraintEqualToConstant:34],
        [self.packTitleLabel.leadingAnchor constraintEqualToAnchor:self.packMarkView.trailingAnchor constant:12],
        [self.packTitleLabel.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [self.packTitleLabel.trailingAnchor constraintLessThanOrEqualToAnchor:self.packPriceLabel.leadingAnchor constant:-10],
        [self.packPriceLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-14],
        [self.packPriceLabel.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [self.packPriceLabel.widthAnchor constraintGreaterThanOrEqualToConstant:72],
        [self.heightAnchor constraintEqualToConstant:64]
    ]];
}

@end

@interface CoachorySessionPackValueShelfController ()
@property (nonatomic) UIScrollView *trainingPackScroll;
@property (nonatomic) UIView *trainingPackCanvas;
@property (nonatomic) UILabel *availableCreditsLabel;
@property (nonatomic) NSMutableArray<CoachorySessionPackShelfTile *> *trainingPackTiles;
@end

@implementation CoachorySessionPackValueShelfController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"";
    self.trainingPackTiles = [NSMutableArray array];
    [self coachoryBuildPackShelfStage];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refreshTrainingPackShelf) name:CoachorySessionPackValueDidShiftNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(showTrainingPackStumble:) name:CoachorySessionPackValueDidStumbleNotification object:nil];
    [self refreshTrainingPackShelf];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    [self refreshTrainingPackShelf];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

- (void)coachoryBuildPackShelfStage {
    AppBackground *background = [AppBackground new];
    background.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:background];
    
    self.trainingPackScroll = [UIScrollView new];
    self.trainingPackScroll.translatesAutoresizingMaskIntoConstraints = NO;
    self.trainingPackScroll.showsVerticalScrollIndicator = NO;
    [self.view addSubview:self.trainingPackScroll];
    
    self.trainingPackCanvas = [UIView new];
    self.trainingPackCanvas.translatesAutoresizingMaskIntoConstraints = NO;
    [self.trainingPackScroll addSubview:self.trainingPackCanvas];
    
    [NSLayoutConstraint activateConstraints:@[
        [background.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [background.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [background.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [background.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [self.trainingPackScroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [self.trainingPackScroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.trainingPackScroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.trainingPackScroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [self.trainingPackCanvas.topAnchor constraintEqualToAnchor:self.trainingPackScroll.contentLayoutGuide.topAnchor constant:74],
        [self.trainingPackCanvas.leadingAnchor constraintEqualToAnchor:self.trainingPackScroll.frameLayoutGuide.leadingAnchor constant:12],
        [self.trainingPackCanvas.trailingAnchor constraintEqualToAnchor:self.trainingPackScroll.frameLayoutGuide.trailingAnchor constant:-12],
        [self.trainingPackCanvas.bottomAnchor constraintEqualToAnchor:self.trainingPackScroll.contentLayoutGuide.bottomAnchor constant:-28]
    ]];
    
    [self coachoryBuildPackShelfHeader];
    [self coachoryBuildPackShelfBalanceCard];
    [self coachoryBuildPackShelfOptions];
}

- (void)coachoryBuildPackShelfHeader {
    UIView *header = [UIView new];
    header.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:header];
    
    UIButton *back = [UIButton buttonWithType:UIButtonTypeCustom];
    back.translatesAutoresizingMaskIntoConstraints = NO;
    back.backgroundColor = [UIColor colorWithWhite:1 alpha:0.72];
    back.layer.cornerRadius = 10;
    [back setImage:[[UIImage imageNamed:@"Stamina"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
    [back addTarget:self action:@selector(closePackShelf) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:back];
    
    UILabel *title = [UILabel new];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = @"Recharge Credits";
    title.font = [UIFont systemFontOfSize:24 weight:UIFontWeightSemibold];
    title.textColor = [CoachoryUI inkColor];
    [header addSubview:title];
    
    UILabel *subtitle = [UILabel new];
    subtitle.translatesAutoresizingMaskIntoConstraints = NO;
    subtitle.text = @"Add credits for new trainee profiles";
    subtitle.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    subtitle.textColor = [CoachoryUI mutedInkColor];
    [header addSubview:subtitle];
    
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
        [title.trailingAnchor constraintLessThanOrEqualToAnchor:header.trailingAnchor constant:-12],
        [subtitle.trailingAnchor constraintLessThanOrEqualToAnchor:header.trailingAnchor constant:-12]
    ]];
}

- (void)coachoryBuildPackShelfBalanceCard {
    GlassCard *card = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(18, 18, 18, 18)];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    card.cardCornerRadius = 18;
    [self.trainingPackCanvas addSubview:card];
    
    UIImageView *mark = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"coachory_sessionpack_value_mark"]];
    mark.translatesAutoresizingMaskIntoConstraints = NO;
    mark.contentMode = UIViewContentModeScaleAspectFit;
    [card.contentView addSubview:mark];
    
    UILabel *title = [UILabel new];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = @"Available Credits";
    title.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    title.textColor = [CoachoryUI inkColor];
    [card.contentView addSubview:title];
    
    self.availableCreditsLabel = [UILabel new];
    self.availableCreditsLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.availableCreditsLabel.font = [UIFont systemFontOfSize:28 weight:UIFontWeightSemibold];
    self.availableCreditsLabel.textColor = [UIColor colorWithRed:0.35 green:0.29 blue:1.00 alpha:1.0];
    [card.contentView addSubview:self.availableCreditsLabel];
    
    UILabel *cue = [UILabel new];
    cue.translatesAutoresizingMaskIntoConstraints = NO;
    cue.text = @"The first 5 trainee profiles are free. Each new profile after that uses 50 Credits.";
    cue.numberOfLines = 0;
    cue.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    cue.textColor = [CoachoryUI mutedInkColor];
    [card.contentView addSubview:cue];
    
    [NSLayoutConstraint activateConstraints:@[
        [card.topAnchor constraintEqualToAnchor:self.trainingPackCanvas.topAnchor],
        [card.leadingAnchor constraintEqualToAnchor:self.trainingPackCanvas.leadingAnchor],
        [card.trailingAnchor constraintEqualToAnchor:self.trainingPackCanvas.trailingAnchor],
        [card.heightAnchor constraintEqualToConstant:126],
        [mark.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [mark.topAnchor constraintEqualToAnchor:card.contentView.topAnchor],
        [mark.widthAnchor constraintEqualToConstant:44],
        [mark.heightAnchor constraintEqualToConstant:44],
        [title.leadingAnchor constraintEqualToAnchor:mark.trailingAnchor constant:12],
        [title.topAnchor constraintEqualToAnchor:mark.topAnchor constant:1],
        [self.availableCreditsLabel.leadingAnchor constraintEqualToAnchor:title.leadingAnchor],
        [self.availableCreditsLabel.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:1],
        [cue.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [cue.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [cue.topAnchor constraintEqualToAnchor:mark.bottomAnchor constant:16]
    ]];
}

- (void)coachoryBuildPackShelfOptions {
    UILabel *sectionTitle = [UILabel new];
    sectionTitle.translatesAutoresizingMaskIntoConstraints = NO;
    sectionTitle.text = @"Credit Packs";
    sectionTitle.font = [UIFont systemFontOfSize:18 weight:UIFontWeightSemibold];
    sectionTitle.textColor = [CoachoryUI inkColor];
    [self.trainingPackCanvas addSubview:sectionTitle];
    
    UIView *previous = sectionTitle;
    NSArray *productMarks = [CoachorySessionPackValueBank sharedBank].sessionPackProductMarks;
    for (NSString *productMark in productMarks) {
        CoachorySessionPackShelfTile *tile = [[CoachorySessionPackShelfTile alloc] initWithProductMark:productMark];
        [tile addTarget:self action:@selector(trainingPackTapped:) forControlEvents:UIControlEventTouchUpInside];
        [self.trainingPackCanvas addSubview:tile];
        [self.trainingPackTiles addObject:tile];
        
        [NSLayoutConstraint activateConstraints:@[
            [tile.topAnchor constraintEqualToAnchor:previous.bottomAnchor constant:(previous == sectionTitle ? 12 : 10)],
            [tile.leadingAnchor constraintEqualToAnchor:self.trainingPackCanvas.leadingAnchor],
            [tile.trailingAnchor constraintEqualToAnchor:self.trainingPackCanvas.trailingAnchor]
        ]];
        previous = tile;
    }
    
    [NSLayoutConstraint activateConstraints:@[
        [sectionTitle.topAnchor constraintEqualToAnchor:self.trainingPackCanvas.topAnchor constant:146],
        [sectionTitle.leadingAnchor constraintEqualToAnchor:self.trainingPackCanvas.leadingAnchor constant:4],
        [previous.bottomAnchor constraintEqualToAnchor:self.trainingPackCanvas.bottomAnchor]
    ]];
}

- (void)refreshTrainingPackShelf {
    self.availableCreditsLabel.text = [NSString stringWithFormat:@"%ld", (long)[CoachorySessionPackValueBank sharedBank].availableSessionCredits];
    for (CoachorySessionPackShelfTile *tile in self.trainingPackTiles) {
        tile.packTitleLabel.text = [[CoachorySessionPackValueBank sharedBank] creditTitleForProductMark:tile.productMark];
        tile.packPriceLabel.text = [[CoachorySessionPackValueBank sharedBank] shelfPriceForProductMark:tile.productMark];
    }
}

- (void)trainingPackTapped:(CoachorySessionPackShelfTile *)tile {
    [[CoachorySessionPackValueBank sharedBank] purchaseTrainingPackWithProductMark:tile.productMark];
}

- (void)showTrainingPackStumble:(NSNotification *)notification {
    if (!self.view.window || self.presentedViewController) { return; }
    NSString *message = notification.userInfo[CoachorySessionPackValueStumbleTextKey] ?: @"Purchase failed. Please try again.";
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Purchase Not Completed"
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)closePackShelf {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
