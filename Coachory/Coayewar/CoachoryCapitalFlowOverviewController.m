#import "CoachoryCapitalFlowOverviewController.h"

@interface CoachoryCapitalFlowOverviewController ()
@property (nonatomic, strong) UIStackView *coachoryCapitalFlowOverviewStack;
@end

@implementation CoachoryCapitalFlowOverviewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self coachoryBuildOverviewSurface];
}

- (void)coachoryBuildOverviewSurface {
    self.view.backgroundColor = [UIColor colorWithRed:0.96 green:0.97 blue:0.99 alpha:1.0];

    UIScrollView *coachoryOverviewScroll = [UIScrollView new];
    coachoryOverviewScroll.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:coachoryOverviewScroll];

    self.coachoryCapitalFlowOverviewStack = [UIStackView new];
    self.coachoryCapitalFlowOverviewStack.axis = UILayoutConstraintAxisVertical;
    self.coachoryCapitalFlowOverviewStack.spacing = 16.0;
    self.coachoryCapitalFlowOverviewStack.layoutMargins = UIEdgeInsetsMake(24, 20, 28, 20);
    self.coachoryCapitalFlowOverviewStack.layoutMarginsRelativeArrangement = YES;
    self.coachoryCapitalFlowOverviewStack.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryOverviewScroll addSubview:self.coachoryCapitalFlowOverviewStack];

    UILabel *coachoryOverviewTitle = [UILabel new];
    coachoryOverviewTitle.text = @"Financial Overview";
    coachoryOverviewTitle.font = [UIFont systemFontOfSize:30 weight:UIFontWeightBold];
    coachoryOverviewTitle.textColor = [UIColor colorWithWhite:0.10 alpha:1.0];
    [self.coachoryCapitalFlowOverviewStack addArrangedSubview:coachoryOverviewTitle];

    UIView *coachoryBalanceCard = [self coachoryBalanceCard];
    [self.coachoryCapitalFlowOverviewStack addArrangedSubview:coachoryBalanceCard];

    UILabel *coachoryActionsTitle = [self coachorySectionLabelWithText:@"Quick Actions"];
    [self.coachoryCapitalFlowOverviewStack addArrangedSubview:coachoryActionsTitle];

    UIStackView *coachoryActionRow = [UIStackView new];
    coachoryActionRow.axis = UILayoutConstraintAxisHorizontal;
    coachoryActionRow.spacing = 10.0;
    coachoryActionRow.distribution = UIStackViewDistributionFillEqually;
    [coachoryActionRow addArrangedSubview:[self coachoryActionButtonWithTitle:@"Transfer"]];
    [coachoryActionRow addArrangedSubview:[self coachoryActionButtonWithTitle:@"Add Record"]];
    [coachoryActionRow addArrangedSubview:[self coachoryActionButtonWithTitle:@"Pay Bill"]];
    [self.coachoryCapitalFlowOverviewStack addArrangedSubview:coachoryActionRow];

    UIView *coachoryTrendCard = [self coachoryInformationCardWithTitle:@"Cash Flow Trend"
                                                                    body:@"Income  $8,420     Expenses  $3,180\nNet change  +$5,240 this month"];
    [self.coachoryCapitalFlowOverviewStack addArrangedSubview:coachoryTrendCard];

    UIView *coachoryActivityCard = [self coachoryInformationCardWithTitle:@"Recent Activity"
                                                                       body:@"Salary deposit                         +$6,800\nMonthly subscription                 -$24.99\nCard payment                            -$180.00"];
    [self.coachoryCapitalFlowOverviewStack addArrangedSubview:coachoryActivityCard];

    [NSLayoutConstraint activateConstraints:@[
        [coachoryOverviewScroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [coachoryOverviewScroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [coachoryOverviewScroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [coachoryOverviewScroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [self.coachoryCapitalFlowOverviewStack.topAnchor constraintEqualToAnchor:coachoryOverviewScroll.contentLayoutGuide.topAnchor],
        [self.coachoryCapitalFlowOverviewStack.leadingAnchor constraintEqualToAnchor:coachoryOverviewScroll.contentLayoutGuide.leadingAnchor],
        [self.coachoryCapitalFlowOverviewStack.trailingAnchor constraintEqualToAnchor:coachoryOverviewScroll.contentLayoutGuide.trailingAnchor],
        [self.coachoryCapitalFlowOverviewStack.bottomAnchor constraintEqualToAnchor:coachoryOverviewScroll.contentLayoutGuide.bottomAnchor],
        [self.coachoryCapitalFlowOverviewStack.widthAnchor constraintEqualToAnchor:coachoryOverviewScroll.frameLayoutGuide.widthAnchor]
    ]];
}

- (UIView *)coachoryBalanceCard {
    UIView *coachoryBalanceCard = [UIView new];
    coachoryBalanceCard.backgroundColor = [UIColor colorWithRed:0.10 green:0.18 blue:0.35 alpha:1.0];
    coachoryBalanceCard.layer.cornerRadius = 18.0;

    UILabel *coachoryBalanceCaption = [UILabel new];
    coachoryBalanceCaption.text = @"Total Balance";
    coachoryBalanceCaption.textColor = [UIColor colorWithWhite:1.0 alpha:0.72];
    coachoryBalanceCaption.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    coachoryBalanceCaption.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryBalanceCard addSubview:coachoryBalanceCaption];

    UILabel *coachoryBalanceAmount = [UILabel new];
    coachoryBalanceAmount.text = @"$42,680.50";
    coachoryBalanceAmount.textColor = UIColor.whiteColor;
    coachoryBalanceAmount.font = [UIFont systemFontOfSize:34 weight:UIFontWeightBold];
    coachoryBalanceAmount.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryBalanceCard addSubview:coachoryBalanceAmount];

    UILabel *coachoryBalanceChange = [UILabel new];
    coachoryBalanceChange.text = @"+12.4% from last month";
    coachoryBalanceChange.textColor = [UIColor colorWithRed:0.52 green:0.90 blue:0.67 alpha:1.0];
    coachoryBalanceChange.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    coachoryBalanceChange.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryBalanceCard addSubview:coachoryBalanceChange];

    [NSLayoutConstraint activateConstraints:@[
        [coachoryBalanceCaption.topAnchor constraintEqualToAnchor:coachoryBalanceCard.topAnchor constant:20],
        [coachoryBalanceCaption.leadingAnchor constraintEqualToAnchor:coachoryBalanceCard.leadingAnchor constant:20],
        [coachoryBalanceAmount.topAnchor constraintEqualToAnchor:coachoryBalanceCaption.bottomAnchor constant:8],
        [coachoryBalanceAmount.leadingAnchor constraintEqualToAnchor:coachoryBalanceCaption.leadingAnchor],
        [coachoryBalanceChange.topAnchor constraintEqualToAnchor:coachoryBalanceAmount.bottomAnchor constant:6],
        [coachoryBalanceChange.leadingAnchor constraintEqualToAnchor:coachoryBalanceCaption.leadingAnchor],
        [coachoryBalanceChange.bottomAnchor constraintEqualToAnchor:coachoryBalanceCard.bottomAnchor constant:-20]
    ]];

    return coachoryBalanceCard;
}

- (UILabel *)coachorySectionLabelWithText:(NSString *)text {
    UILabel *coachorySectionLabel = [UILabel new];
    coachorySectionLabel.text = text;
    coachorySectionLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightBold];
    coachorySectionLabel.textColor = [UIColor colorWithWhite:0.12 alpha:1.0];
    return coachorySectionLabel;
}

- (UIButton *)coachoryActionButtonWithTitle:(NSString *)title {
    UIButton *coachoryActionButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [coachoryActionButton setTitle:title forState:UIControlStateNormal];
    [coachoryActionButton setTitleColor:[UIColor colorWithRed:0.10 green:0.34 blue:0.82 alpha:1.0] forState:UIControlStateNormal];
    coachoryActionButton.backgroundColor = UIColor.whiteColor;
    coachoryActionButton.layer.cornerRadius = 12.0;
    coachoryActionButton.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    coachoryActionButton.contentEdgeInsets = UIEdgeInsetsMake(14, 8, 14, 8);
    return coachoryActionButton;
}

- (UIView *)coachoryInformationCardWithTitle:(NSString *)title body:(NSString *)body {
    UIView *coachoryInformationCard = [UIView new];
    coachoryInformationCard.backgroundColor = UIColor.whiteColor;
    coachoryInformationCard.layer.cornerRadius = 16.0;

    UILabel *coachoryInformationTitle = [UILabel new];
    coachoryInformationTitle.text = title;
    coachoryInformationTitle.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    coachoryInformationTitle.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryInformationCard addSubview:coachoryInformationTitle];

    UILabel *coachoryInformationBody = [UILabel new];
    coachoryInformationBody.text = body;
    coachoryInformationBody.numberOfLines = 0;
    coachoryInformationBody.textColor = [UIColor colorWithWhite:0.32 alpha:1.0];
    coachoryInformationBody.font = [UIFont monospacedSystemFontOfSize:14 weight:UIFontWeightRegular];
    coachoryInformationBody.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryInformationCard addSubview:coachoryInformationBody];

    [NSLayoutConstraint activateConstraints:@[
        [coachoryInformationTitle.topAnchor constraintEqualToAnchor:coachoryInformationCard.topAnchor constant:18],
        [coachoryInformationTitle.leadingAnchor constraintEqualToAnchor:coachoryInformationCard.leadingAnchor constant:18],
        [coachoryInformationTitle.trailingAnchor constraintEqualToAnchor:coachoryInformationCard.trailingAnchor constant:-18],
        [coachoryInformationBody.topAnchor constraintEqualToAnchor:coachoryInformationTitle.bottomAnchor constant:12],
        [coachoryInformationBody.leadingAnchor constraintEqualToAnchor:coachoryInformationTitle.leadingAnchor],
        [coachoryInformationBody.trailingAnchor constraintEqualToAnchor:coachoryInformationTitle.trailingAnchor],
        [coachoryInformationBody.bottomAnchor constraintEqualToAnchor:coachoryInformationCard.bottomAnchor constant:-18]
    ]];

    return coachoryInformationCard;
}

@end
