#import "CoachoryCapitalFlowAccountsController.h"

@interface CoachoryCapitalFlowAccountsController ()
@property (nonatomic, strong) UIStackView *coachoryCapitalFlowAccountsStack;
@end

@implementation CoachoryCapitalFlowAccountsController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self coachoryBuildAccountsSurface];
}

- (void)coachoryBuildAccountsSurface {
    self.view.backgroundColor = [UIColor colorWithRed:0.96 green:0.97 blue:0.99 alpha:1.0];

    UIScrollView *coachoryAccountsScroll = [UIScrollView new];
    coachoryAccountsScroll.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:coachoryAccountsScroll];

    self.coachoryCapitalFlowAccountsStack = [UIStackView new];
    self.coachoryCapitalFlowAccountsStack.axis = UILayoutConstraintAxisVertical;
    self.coachoryCapitalFlowAccountsStack.spacing = 14.0;
    self.coachoryCapitalFlowAccountsStack.layoutMargins = UIEdgeInsetsMake(24, 20, 28, 20);
    self.coachoryCapitalFlowAccountsStack.layoutMarginsRelativeArrangement = YES;
    self.coachoryCapitalFlowAccountsStack.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryAccountsScroll addSubview:self.coachoryCapitalFlowAccountsStack];

    UILabel *coachoryAccountsTitle = [UILabel new];
    coachoryAccountsTitle.text = @"Accounts and Cards";
    coachoryAccountsTitle.font = [UIFont systemFontOfSize:30 weight:UIFontWeightBold];
    [self.coachoryCapitalFlowAccountsStack addArrangedSubview:coachoryAccountsTitle];

    UILabel *coachoryAccountsSubtitle = [UILabel new];
    coachoryAccountsSubtitle.text = @"Keep every funding source organized in one place.";
    coachoryAccountsSubtitle.textColor = [UIColor colorWithWhite:0.38 alpha:1.0];
    coachoryAccountsSubtitle.numberOfLines = 0;
    [self.coachoryCapitalFlowAccountsStack addArrangedSubview:coachoryAccountsSubtitle];

    [self.coachoryCapitalFlowAccountsStack addArrangedSubview:[self coachoryAccountCardWithTitle:@"Everyday Checking" amount:@"$12,840.20" detail:@"Available balance  •  **** 2840" accentColor:[UIColor colorWithRed:0.16 green:0.42 blue:0.86 alpha:1.0]]];
    [self.coachoryCapitalFlowAccountsStack addArrangedSubview:[self coachoryAccountCardWithTitle:@"Growth Savings" amount:@"$24,500.30" detail:@"Interest rate  •  4.25% APY" accentColor:[UIColor colorWithRed:0.16 green:0.62 blue:0.45 alpha:1.0]]];
    [self.coachoryCapitalFlowAccountsStack addArrangedSubview:[self coachoryAccountCardWithTitle:@"Travel Card" amount:@"$1,240.00" detail:@"Available limit  •  **** 9218" accentColor:[UIColor colorWithRed:0.76 green:0.40 blue:0.20 alpha:1.0]]];

    UIButton *coachoryAddAccountButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [coachoryAddAccountButton setTitle:@"Add Account or Card" forState:UIControlStateNormal];
    [coachoryAddAccountButton setTitleColor:[UIColor colorWithRed:0.10 green:0.34 blue:0.82 alpha:1.0] forState:UIControlStateNormal];
    coachoryAddAccountButton.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    coachoryAddAccountButton.backgroundColor = UIColor.whiteColor;
    coachoryAddAccountButton.layer.cornerRadius = 14.0;
    coachoryAddAccountButton.contentEdgeInsets = UIEdgeInsetsMake(15, 18, 15, 18);
    [self.coachoryCapitalFlowAccountsStack addArrangedSubview:coachoryAddAccountButton];

    [NSLayoutConstraint activateConstraints:@[
        [coachoryAccountsScroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [coachoryAccountsScroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [coachoryAccountsScroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [coachoryAccountsScroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [self.coachoryCapitalFlowAccountsStack.topAnchor constraintEqualToAnchor:coachoryAccountsScroll.contentLayoutGuide.topAnchor],
        [self.coachoryCapitalFlowAccountsStack.leadingAnchor constraintEqualToAnchor:coachoryAccountsScroll.contentLayoutGuide.leadingAnchor],
        [self.coachoryCapitalFlowAccountsStack.trailingAnchor constraintEqualToAnchor:coachoryAccountsScroll.contentLayoutGuide.trailingAnchor],
        [self.coachoryCapitalFlowAccountsStack.bottomAnchor constraintEqualToAnchor:coachoryAccountsScroll.contentLayoutGuide.bottomAnchor],
        [self.coachoryCapitalFlowAccountsStack.widthAnchor constraintEqualToAnchor:coachoryAccountsScroll.frameLayoutGuide.widthAnchor]
    ]];
}

- (UIView *)coachoryAccountCardWithTitle:(NSString *)title amount:(NSString *)amount detail:(NSString *)detail accentColor:(UIColor *)accentColor {
    UIView *coachoryAccountCard = [UIView new];
    coachoryAccountCard.backgroundColor = UIColor.whiteColor;
    coachoryAccountCard.layer.cornerRadius = 16.0;
    coachoryAccountCard.layer.borderWidth = 1.0;
    coachoryAccountCard.layer.borderColor = [UIColor colorWithWhite:0.88 alpha:1.0].CGColor;

    UIView *coachoryAccentBar = [UIView new];
    coachoryAccentBar.backgroundColor = accentColor;
    coachoryAccentBar.layer.cornerRadius = 3.0;
    coachoryAccentBar.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryAccountCard addSubview:coachoryAccentBar];

    UILabel *coachoryAccountTitle = [UILabel new];
    coachoryAccountTitle.text = title;
    coachoryAccountTitle.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    coachoryAccountTitle.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryAccountCard addSubview:coachoryAccountTitle];

    UILabel *coachoryAccountAmount = [UILabel new];
    coachoryAccountAmount.text = amount;
    coachoryAccountAmount.font = [UIFont systemFontOfSize:25 weight:UIFontWeightBold];
    coachoryAccountAmount.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryAccountCard addSubview:coachoryAccountAmount];

    UILabel *coachoryAccountDetail = [UILabel new];
    coachoryAccountDetail.text = detail;
    coachoryAccountDetail.textColor = [UIColor colorWithWhite:0.42 alpha:1.0];
    coachoryAccountDetail.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
    coachoryAccountDetail.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryAccountCard addSubview:coachoryAccountDetail];

    [NSLayoutConstraint activateConstraints:@[
        [coachoryAccentBar.leadingAnchor constraintEqualToAnchor:coachoryAccountCard.leadingAnchor constant:16],
        [coachoryAccentBar.topAnchor constraintEqualToAnchor:coachoryAccountCard.topAnchor constant:16],
        [coachoryAccentBar.bottomAnchor constraintEqualToAnchor:coachoryAccountCard.bottomAnchor constant:-16],
        [coachoryAccentBar.widthAnchor constraintEqualToConstant:6],
        [coachoryAccountTitle.topAnchor constraintEqualToAnchor:coachoryAccountCard.topAnchor constant:17],
        [coachoryAccountTitle.leadingAnchor constraintEqualToAnchor:coachoryAccentBar.trailingAnchor constant:14],
        [coachoryAccountTitle.trailingAnchor constraintEqualToAnchor:coachoryAccountCard.trailingAnchor constant:-16],
        [coachoryAccountAmount.topAnchor constraintEqualToAnchor:coachoryAccountTitle.bottomAnchor constant:8],
        [coachoryAccountAmount.leadingAnchor constraintEqualToAnchor:coachoryAccountTitle.leadingAnchor],
        [coachoryAccountDetail.topAnchor constraintEqualToAnchor:coachoryAccountAmount.bottomAnchor constant:6],
        [coachoryAccountDetail.leadingAnchor constraintEqualToAnchor:coachoryAccountTitle.leadingAnchor],
        [coachoryAccountDetail.trailingAnchor constraintEqualToAnchor:coachoryAccountTitle.trailingAnchor],
        [coachoryAccountDetail.bottomAnchor constraintEqualToAnchor:coachoryAccountCard.bottomAnchor constant:-17]
    ]];

    return coachoryAccountCard;
}

@end
