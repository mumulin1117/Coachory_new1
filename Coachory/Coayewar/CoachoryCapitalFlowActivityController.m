#import "CoachoryCapitalFlowActivityController.h"

@interface CoachoryCapitalFlowActivityController ()
@property (nonatomic, strong) UIStackView *coachoryCapitalFlowActivityStack;
@end

@implementation CoachoryCapitalFlowActivityController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self coachoryBuildActivitySurface];
}

- (void)coachoryBuildActivitySurface {
    self.view.backgroundColor = [UIColor colorWithRed:0.96 green:0.97 blue:0.99 alpha:1.0];

    UIScrollView *coachoryActivityScroll = [UIScrollView new];
    coachoryActivityScroll.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:coachoryActivityScroll];

    self.coachoryCapitalFlowActivityStack = [UIStackView new];
    self.coachoryCapitalFlowActivityStack.axis = UILayoutConstraintAxisVertical;
    self.coachoryCapitalFlowActivityStack.spacing = 14.0;
    self.coachoryCapitalFlowActivityStack.layoutMargins = UIEdgeInsetsMake(24, 20, 28, 20);
    self.coachoryCapitalFlowActivityStack.layoutMarginsRelativeArrangement = YES;
    self.coachoryCapitalFlowActivityStack.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryActivityScroll addSubview:self.coachoryCapitalFlowActivityStack];

    UILabel *coachoryActivityTitle = [UILabel new];
    coachoryActivityTitle.text = @"Income and Expenses";
    coachoryActivityTitle.font = [UIFont systemFontOfSize:30 weight:UIFontWeightBold];
    [self.coachoryCapitalFlowActivityStack addArrangedSubview:coachoryActivityTitle];

    UISegmentedControl *coachoryActivityFilter = [[UISegmentedControl alloc] initWithItems:@[@"All", @"Income", @"Expenses"]];
    coachoryActivityFilter.selectedSegmentIndex = 0;
    [self.coachoryCapitalFlowActivityStack addArrangedSubview:coachoryActivityFilter];

    UILabel *coachoryMonthLabel = [UILabel new];
    coachoryMonthLabel.text = @"March 2026                                      $5,240 net";
    coachoryMonthLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    coachoryMonthLabel.textColor = [UIColor colorWithWhite:0.34 alpha:1.0];
    [self.coachoryCapitalFlowActivityStack addArrangedSubview:coachoryMonthLabel];

    [self.coachoryCapitalFlowActivityStack addArrangedSubview:[self coachoryActivityRowWithTitle:@"Salary Deposit" detail:@"Mar 28  •  Income" amount:@"+$6,800.00" amountColor:[UIColor colorWithRed:0.12 green:0.58 blue:0.36 alpha:1.0]]];
    [self.coachoryCapitalFlowActivityStack addArrangedSubview:[self coachoryActivityRowWithTitle:@"Rent Payment" detail:@"Mar 03  •  Housing" amount:@"-$1,450.00" amountColor:[UIColor colorWithRed:0.72 green:0.22 blue:0.22 alpha:1.0]]];
    [self.coachoryCapitalFlowActivityStack addArrangedSubview:[self coachoryActivityRowWithTitle:@"Market Purchase" detail:@"Mar 02  •  Groceries" amount:@"-$180.00" amountColor:[UIColor colorWithRed:0.72 green:0.22 blue:0.22 alpha:1.0]]];
    [self.coachoryCapitalFlowActivityStack addArrangedSubview:[self coachoryActivityRowWithTitle:@"Freelance Payment" detail:@"Mar 01  •  Income" amount:@"+$1,520.00" amountColor:[UIColor colorWithRed:0.12 green:0.58 blue:0.36 alpha:1.0]]];

    UIButton *coachoryAddActivityButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [coachoryAddActivityButton setTitle:@"Add Income or Expense" forState:UIControlStateNormal];
    [coachoryAddActivityButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    coachoryAddActivityButton.backgroundColor = [UIColor colorWithRed:0.10 green:0.34 blue:0.82 alpha:1.0];
    coachoryAddActivityButton.layer.cornerRadius = 14.0;
    coachoryAddActivityButton.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    coachoryAddActivityButton.contentEdgeInsets = UIEdgeInsetsMake(15, 18, 15, 18);
    [self.coachoryCapitalFlowActivityStack addArrangedSubview:coachoryAddActivityButton];

    [NSLayoutConstraint activateConstraints:@[
        [coachoryActivityScroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [coachoryActivityScroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [coachoryActivityScroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [coachoryActivityScroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [self.coachoryCapitalFlowActivityStack.topAnchor constraintEqualToAnchor:coachoryActivityScroll.contentLayoutGuide.topAnchor],
        [self.coachoryCapitalFlowActivityStack.leadingAnchor constraintEqualToAnchor:coachoryActivityScroll.contentLayoutGuide.leadingAnchor],
        [self.coachoryCapitalFlowActivityStack.trailingAnchor constraintEqualToAnchor:coachoryActivityScroll.contentLayoutGuide.trailingAnchor],
        [self.coachoryCapitalFlowActivityStack.bottomAnchor constraintEqualToAnchor:coachoryActivityScroll.contentLayoutGuide.bottomAnchor],
        [self.coachoryCapitalFlowActivityStack.widthAnchor constraintEqualToAnchor:coachoryActivityScroll.frameLayoutGuide.widthAnchor]
    ]];
}

- (UIView *)coachoryActivityRowWithTitle:(NSString *)title detail:(NSString *)detail amount:(NSString *)amount amountColor:(UIColor *)amountColor {
    UIView *coachoryActivityRow = [UIView new];
    coachoryActivityRow.backgroundColor = UIColor.whiteColor;
    coachoryActivityRow.layer.cornerRadius = 14.0;

    UILabel *coachoryActivityName = [UILabel new];
    coachoryActivityName.text = title;
    coachoryActivityName.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    coachoryActivityName.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryActivityRow addSubview:coachoryActivityName];

    UILabel *coachoryActivityDetail = [UILabel new];
    coachoryActivityDetail.text = detail;
    coachoryActivityDetail.textColor = [UIColor colorWithWhite:0.46 alpha:1.0];
    coachoryActivityDetail.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
    coachoryActivityDetail.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryActivityRow addSubview:coachoryActivityDetail];

    UILabel *coachoryActivityAmount = [UILabel new];
    coachoryActivityAmount.text = amount;
    coachoryActivityAmount.textColor = amountColor;
    coachoryActivityAmount.font = [UIFont systemFontOfSize:16 weight:UIFontWeightBold];
    coachoryActivityAmount.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryActivityRow addSubview:coachoryActivityAmount];

    [NSLayoutConstraint activateConstraints:@[
        [coachoryActivityName.topAnchor constraintEqualToAnchor:coachoryActivityRow.topAnchor constant:16],
        [coachoryActivityName.leadingAnchor constraintEqualToAnchor:coachoryActivityRow.leadingAnchor constant:16],
        [coachoryActivityName.trailingAnchor constraintLessThanOrEqualToAnchor:coachoryActivityAmount.leadingAnchor constant:-12],
        [coachoryActivityDetail.topAnchor constraintEqualToAnchor:coachoryActivityName.bottomAnchor constant:5],
        [coachoryActivityDetail.leadingAnchor constraintEqualToAnchor:coachoryActivityName.leadingAnchor],
        [coachoryActivityDetail.bottomAnchor constraintEqualToAnchor:coachoryActivityRow.bottomAnchor constant:-16],
        [coachoryActivityAmount.centerYAnchor constraintEqualToAnchor:coachoryActivityRow.centerYAnchor],
        [coachoryActivityAmount.trailingAnchor constraintEqualToAnchor:coachoryActivityRow.trailingAnchor constant:-16]
    ]];

    return coachoryActivityRow;
}

@end
