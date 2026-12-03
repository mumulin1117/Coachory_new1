#import "CoachoryCapitalFlowPortfolioController.h"

@interface CoachoryCapitalFlowPortfolioController ()
@property (nonatomic, strong) UIStackView *coachoryCapitalFlowPortfolioStack;
@end

@implementation CoachoryCapitalFlowPortfolioController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self coachoryBuildPortfolioSurface];
}

- (void)coachoryBuildPortfolioSurface {
    self.view.backgroundColor = [UIColor colorWithRed:0.96 green:0.97 blue:0.99 alpha:1.0];

    UIScrollView *coachoryPortfolioScroll = [UIScrollView new];
    coachoryPortfolioScroll.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:coachoryPortfolioScroll];

    self.coachoryCapitalFlowPortfolioStack = [UIStackView new];
    self.coachoryCapitalFlowPortfolioStack.axis = UILayoutConstraintAxisVertical;
    self.coachoryCapitalFlowPortfolioStack.spacing = 14.0;
    self.coachoryCapitalFlowPortfolioStack.layoutMargins = UIEdgeInsetsMake(24, 20, 28, 20);
    self.coachoryCapitalFlowPortfolioStack.layoutMarginsRelativeArrangement = YES;
    self.coachoryCapitalFlowPortfolioStack.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryPortfolioScroll addSubview:self.coachoryCapitalFlowPortfolioStack];

    UILabel *coachoryPortfolioTitle = [UILabel new];
    coachoryPortfolioTitle.text = @"Investment Portfolio";
    coachoryPortfolioTitle.font = [UIFont systemFontOfSize:30 weight:UIFontWeightBold];
    [self.coachoryCapitalFlowPortfolioStack addArrangedSubview:coachoryPortfolioTitle];

    UIView *coachoryPortfolioValueCard = [self coachoryPortfolioValueCard];
    [self.coachoryCapitalFlowPortfolioStack addArrangedSubview:coachoryPortfolioValueCard];

    [self.coachoryCapitalFlowPortfolioStack addArrangedSubview:[self coachoryPortfolioPanelWithTitle:@"Allocation" body:@"Cash                         32%\nIndex Funds                 41%\nBonds                         17%\nOther                          10%"]];
    [self.coachoryCapitalFlowPortfolioStack addArrangedSubview:[self coachoryPortfolioPanelWithTitle:@"Top Holdings" body:@"Global Index Fund             $8,420.00\nTechnology Fund                $5,240.00\nTreasury Bond ETF               $3,680.00"]];

    UIButton *coachoryPortfolioAction = [UIButton buttonWithType:UIButtonTypeSystem];
    [coachoryPortfolioAction setTitle:@"Review Allocation" forState:UIControlStateNormal];
    [coachoryPortfolioAction setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    coachoryPortfolioAction.backgroundColor = [UIColor colorWithRed:0.10 green:0.34 blue:0.82 alpha:1.0];
    coachoryPortfolioAction.layer.cornerRadius = 14.0;
    coachoryPortfolioAction.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    coachoryPortfolioAction.contentEdgeInsets = UIEdgeInsetsMake(15, 18, 15, 18);
    [self.coachoryCapitalFlowPortfolioStack addArrangedSubview:coachoryPortfolioAction];

    [NSLayoutConstraint activateConstraints:@[
        [coachoryPortfolioScroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [coachoryPortfolioScroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [coachoryPortfolioScroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [coachoryPortfolioScroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [self.coachoryCapitalFlowPortfolioStack.topAnchor constraintEqualToAnchor:coachoryPortfolioScroll.contentLayoutGuide.topAnchor],
        [self.coachoryCapitalFlowPortfolioStack.leadingAnchor constraintEqualToAnchor:coachoryPortfolioScroll.contentLayoutGuide.leadingAnchor],
        [self.coachoryCapitalFlowPortfolioStack.trailingAnchor constraintEqualToAnchor:coachoryPortfolioScroll.contentLayoutGuide.trailingAnchor],
        [self.coachoryCapitalFlowPortfolioStack.bottomAnchor constraintEqualToAnchor:coachoryPortfolioScroll.contentLayoutGuide.bottomAnchor],
        [self.coachoryCapitalFlowPortfolioStack.widthAnchor constraintEqualToAnchor:coachoryPortfolioScroll.frameLayoutGuide.widthAnchor]
    ]];
}

- (UIView *)coachoryPortfolioValueCard {
    UIView *coachoryPortfolioValueCard = [UIView new];
    coachoryPortfolioValueCard.backgroundColor = [UIColor colorWithRed:0.12 green:0.33 blue:0.25 alpha:1.0];
    coachoryPortfolioValueCard.layer.cornerRadius = 18.0;

    UILabel *coachoryPortfolioCaption = [UILabel new];
    coachoryPortfolioCaption.text = @"Portfolio Value";
    coachoryPortfolioCaption.textColor = [UIColor colorWithWhite:1.0 alpha:0.72];
    coachoryPortfolioCaption.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    coachoryPortfolioCaption.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryPortfolioValueCard addSubview:coachoryPortfolioCaption];

    UILabel *coachoryPortfolioAmount = [UILabel new];
    coachoryPortfolioAmount.text = @"$28,460.00";
    coachoryPortfolioAmount.textColor = UIColor.whiteColor;
    coachoryPortfolioAmount.font = [UIFont systemFontOfSize:32 weight:UIFontWeightBold];
    coachoryPortfolioAmount.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryPortfolioValueCard addSubview:coachoryPortfolioAmount];

    UILabel *coachoryPortfolioReturn = [UILabel new];
    coachoryPortfolioReturn.text = @"+$2,840.00  •  +11.1% overall return";
    coachoryPortfolioReturn.textColor = [UIColor colorWithRed:0.59 green:0.94 blue:0.72 alpha:1.0];
    coachoryPortfolioReturn.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    coachoryPortfolioReturn.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryPortfolioValueCard addSubview:coachoryPortfolioReturn];

    [NSLayoutConstraint activateConstraints:@[
        [coachoryPortfolioCaption.topAnchor constraintEqualToAnchor:coachoryPortfolioValueCard.topAnchor constant:20],
        [coachoryPortfolioCaption.leadingAnchor constraintEqualToAnchor:coachoryPortfolioValueCard.leadingAnchor constant:20],
        [coachoryPortfolioAmount.topAnchor constraintEqualToAnchor:coachoryPortfolioCaption.bottomAnchor constant:8],
        [coachoryPortfolioAmount.leadingAnchor constraintEqualToAnchor:coachoryPortfolioCaption.leadingAnchor],
        [coachoryPortfolioReturn.topAnchor constraintEqualToAnchor:coachoryPortfolioAmount.bottomAnchor constant:6],
        [coachoryPortfolioReturn.leadingAnchor constraintEqualToAnchor:coachoryPortfolioCaption.leadingAnchor],
        [coachoryPortfolioReturn.bottomAnchor constraintEqualToAnchor:coachoryPortfolioValueCard.bottomAnchor constant:-20]
    ]];

    return coachoryPortfolioValueCard;
}

- (UIView *)coachoryPortfolioPanelWithTitle:(NSString *)title body:(NSString *)body {
    UIView *coachoryPortfolioPanel = [UIView new];
    coachoryPortfolioPanel.backgroundColor = UIColor.whiteColor;
    coachoryPortfolioPanel.layer.cornerRadius = 16.0;

    UILabel *coachoryPortfolioPanelTitle = [UILabel new];
    coachoryPortfolioPanelTitle.text = title;
    coachoryPortfolioPanelTitle.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    coachoryPortfolioPanelTitle.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryPortfolioPanel addSubview:coachoryPortfolioPanelTitle];

    UILabel *coachoryPortfolioPanelBody = [UILabel new];
    coachoryPortfolioPanelBody.text = body;
    coachoryPortfolioPanelBody.numberOfLines = 0;
    coachoryPortfolioPanelBody.textColor = [UIColor colorWithWhite:0.34 alpha:1.0];
    coachoryPortfolioPanelBody.font = [UIFont monospacedSystemFontOfSize:14 weight:UIFontWeightRegular];
    coachoryPortfolioPanelBody.translatesAutoresizingMaskIntoConstraints = NO;
    [coachoryPortfolioPanel addSubview:coachoryPortfolioPanelBody];

    [NSLayoutConstraint activateConstraints:@[
        [coachoryPortfolioPanelTitle.topAnchor constraintEqualToAnchor:coachoryPortfolioPanel.topAnchor constant:18],
        [coachoryPortfolioPanelTitle.leadingAnchor constraintEqualToAnchor:coachoryPortfolioPanel.leadingAnchor constant:18],
        [coachoryPortfolioPanelTitle.trailingAnchor constraintEqualToAnchor:coachoryPortfolioPanel.trailingAnchor constant:-18],
        [coachoryPortfolioPanelBody.topAnchor constraintEqualToAnchor:coachoryPortfolioPanelTitle.bottomAnchor constant:12],
        [coachoryPortfolioPanelBody.leadingAnchor constraintEqualToAnchor:coachoryPortfolioPanelTitle.leadingAnchor],
        [coachoryPortfolioPanelBody.trailingAnchor constraintEqualToAnchor:coachoryPortfolioPanelTitle.trailingAnchor],
        [coachoryPortfolioPanelBody.bottomAnchor constraintEqualToAnchor:coachoryPortfolioPanel.bottomAnchor constant:-18]
    ]];

    return coachoryPortfolioPanel;
}

@end
