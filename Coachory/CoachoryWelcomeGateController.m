#import "CoachoryWelcomeGateController.h"
#import "AppBackground.h"
#import "AppRootController.h"
#import "GlassCard.h"
#import "PrimaryButton.h"
#import "CoachoryUI.h"

@interface CoachoryWelcomeGateController ()
@property (nonatomic) UIScrollView *scrollView;
@property (nonatomic) UIView *contentView;
@property (nonatomic) UIButton *coachoryTermsToggle;
@property (nonatomic) PrimaryButton *coachoryContinueCTA;
@property (nonatomic) UITextField *coachoryEmailEntry;
@property (nonatomic) UITextField *coachoryPasswordEntry;
@property (nonatomic) BOOL coachoryTermsAccepted;
@end

@implementation CoachoryWelcomeGateController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.whiteColor;
    [self installCoachoryKeyboardRetreat];
    [self buildCoachoryWelcomeView];
    [self refreshCoachoryTermsState];
}

- (void)buildCoachoryWelcomeView {
    AppBackground *background = [AppBackground new];
    background.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:background];
    
    self.scrollView = [UIScrollView new];
    self.scrollView.translatesAutoresizingMaskIntoConstraints = NO;
    self.scrollView.showsVerticalScrollIndicator = NO;
    self.scrollView.alwaysBounceVertical = YES;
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
        [self.contentView.topAnchor constraintEqualToAnchor:self.scrollView.contentLayoutGuide.topAnchor],
        [self.contentView.leadingAnchor constraintEqualToAnchor:self.scrollView.frameLayoutGuide.leadingAnchor],
        [self.contentView.trailingAnchor constraintEqualToAnchor:self.scrollView.frameLayoutGuide.trailingAnchor],
        [self.contentView.bottomAnchor constraintEqualToAnchor:self.scrollView.contentLayoutGuide.bottomAnchor],
        [self.contentView.widthAnchor constraintEqualToAnchor:self.scrollView.frameLayoutGuide.widthAnchor]
    ]];
    
    [self buildCoachoryWelcomeHero];
    [self buildCoachoryEntryCard];
    [self buildCoachoryEntryFootnote];
}

- (void)buildCoachoryWelcomeHero {
    UILabel *title = [self coachoryLabel:@"Welcome" size:46 weight:UIFontWeightSemibold color:[self coachoryNavy]];
    [self.contentView addSubview:title];
    
    UILabel *subtitle = [self coachoryLabel:@"Sign in to manage your clients and sessions" size:16 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    subtitle.numberOfLines = 2;
    [self.contentView addSubview:subtitle];
    
    [NSLayoutConstraint activateConstraints:@[
        [title.topAnchor constraintEqualToAnchor:self.contentView.safeAreaLayoutGuide.topAnchor constant:118],
        [title.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:36],
        [title.trailingAnchor constraintLessThanOrEqualToAnchor:self.contentView.trailingAnchor constant:-24],
        [subtitle.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:10],
        [subtitle.leadingAnchor constraintEqualToAnchor:title.leadingAnchor],
        [subtitle.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-26]
    ]];
}

- (void)buildCoachoryEntryCard {
    GlassCard *card = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(26, 28, 28, 28)];
    card.cardCornerRadius = 24;
    card.opaqueBackground = NO;
    [self.contentView addSubview:card];
    
    UIImageView *mark = [UIImageView new];
    mark.translatesAutoresizingMaskIntoConstraints = NO;
    mark.backgroundColor = [UIColor colorWithRed:0.61 green:0.64 blue:1.00 alpha:0.16];
    mark.tintColor = [self coachoryPurple];
    mark.image = [UIImage systemImageNamed:@"figure.run"];
    mark.contentMode = UIViewContentModeCenter;
    mark.layer.cornerRadius = 38;
    mark.layer.cornerCurve = kCACornerCurveContinuous;
    mark.layer.borderWidth = 1;
    mark.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.9].CGColor;
    mark.clipsToBounds = YES;
    [card.contentView addSubview:mark];
    
    UILabel *sparkA = [self coachoryLabel:@"*" size:26 weight:UIFontWeightSemibold color:[self coachoryOrange]];
    [card.contentView addSubview:sparkA];
    UILabel *sparkB = [self coachoryLabel:@"*" size:22 weight:UIFontWeightSemibold color:[self coachoryPurple]];
    [card.contentView addSubview:sparkB];
    
    UILabel *emailLabel = [self coachoryEntryFieldTitle:@"Email"];
    [card.contentView addSubview:emailLabel];
    UIView *emailShell = [self coachoryEntryFieldShellWithIcon:@"envelope" placeholder:@"Enter your email" secure:NO textField:&_coachoryEmailEntry];
    [card.contentView addSubview:emailShell];
    
    UILabel *passwordLabel = [self coachoryEntryFieldTitle:@"Password"];
    [card.contentView addSubview:passwordLabel];
    UIView *passwordShell = [self coachoryEntryFieldShellWithIcon:@"lock" placeholder:@"Enter your password" secure:YES textField:&_coachoryPasswordEntry];
    [card.contentView addSubview:passwordShell];
    UIButton *eye = [UIButton buttonWithType:UIButtonTypeSystem];
    eye.translatesAutoresizingMaskIntoConstraints = NO;
    [eye setImage:[UIImage systemImageNamed:@"eye"] forState:UIControlStateNormal];
    eye.tintColor = [CoachoryUI mutedInkColor];
    [eye addTarget:self action:@selector(toggleCoachoryPasswordVisibility:) forControlEvents:UIControlEventTouchUpInside];
    [passwordShell addSubview:eye];
    
    UIView *infoDot = [self coachoryIconBubble:@"info.circle" color:[self coachoryPurple] size:28];
    [card.contentView addSubview:infoDot];
    UILabel *info = [self coachoryLabel:@"Your first sign in will automatically create your account." size:13 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    info.numberOfLines = 2;
    [card.contentView addSubview:info];
    
    UIView *termsShell = [UIView new];
    termsShell.translatesAutoresizingMaskIntoConstraints = NO;
    termsShell.backgroundColor = [UIColor colorWithWhite:1 alpha:0.48];
    termsShell.layer.cornerRadius = 14;
    termsShell.layer.cornerCurve = kCACornerCurveContinuous;
    termsShell.layer.borderWidth = 0.8;
    termsShell.layer.borderColor = [UIColor colorWithRed:0.61 green:0.66 blue:0.88 alpha:0.35].CGColor;
    [card.contentView addSubview:termsShell];
    
    self.coachoryTermsToggle = [UIButton buttonWithType:UIButtonTypeSystem];
    self.coachoryTermsToggle.translatesAutoresizingMaskIntoConstraints = NO;
    self.coachoryTermsToggle.layer.cornerRadius = 6;
    self.coachoryTermsToggle.layer.borderWidth = 1.4;
    [self.coachoryTermsToggle addTarget:self action:@selector(coachoryTermsTapped) forControlEvents:UIControlEventTouchUpInside];
    [termsShell addSubview:self.coachoryTermsToggle];
    
    UILabel *terms = [self coachoryLabel:@"I agree to the Terms of Service and Privacy Policy." size:13 weight:UIFontWeightRegular color:[self coachoryNavy]];
    terms.numberOfLines = 2;
    [termsShell addSubview:terms];
    
    self.coachoryContinueCTA = [[PrimaryButton alloc] initWithTitle:@"Continue"];
    self.coachoryContinueCTA.buttonHeight = 54;
    self.coachoryContinueCTA.buttonCornerRadius = 18;
    self.coachoryContinueCTA.titleLabel.font = [UIFont systemFontOfSize:20 weight:UIFontWeightSemibold];
    [self.coachoryContinueCTA addTarget:self action:@selector(continueIntoCoachory) forControlEvents:UIControlEventTouchUpInside];
    [card.contentView addSubview:self.coachoryContinueCTA];
    UIImageView *arrow = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"arrow.right"]];
    arrow.translatesAutoresizingMaskIntoConstraints = NO;
    arrow.tintColor = UIColor.whiteColor;
    arrow.userInteractionEnabled = NO;
    [self.coachoryContinueCTA addSubview:arrow];
    
    [NSLayoutConstraint activateConstraints:@[
        [card.topAnchor constraintEqualToAnchor:self.contentView.safeAreaLayoutGuide.topAnchor constant:270],
        [card.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:26],
        [card.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-26],
        [mark.topAnchor constraintEqualToAnchor:card.contentView.topAnchor constant:4],
        [mark.centerXAnchor constraintEqualToAnchor:card.contentView.centerXAnchor],
        [mark.widthAnchor constraintEqualToConstant:76],
        [mark.heightAnchor constraintEqualToConstant:76],
        [sparkA.leadingAnchor constraintEqualToAnchor:mark.trailingAnchor constant:-8],
        [sparkA.topAnchor constraintEqualToAnchor:mark.topAnchor constant:4],
        [sparkB.trailingAnchor constraintEqualToAnchor:mark.leadingAnchor constant:6],
        [sparkB.bottomAnchor constraintEqualToAnchor:mark.bottomAnchor constant:-8],
        [emailLabel.topAnchor constraintEqualToAnchor:mark.bottomAnchor constant:46],
        [emailLabel.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [emailShell.topAnchor constraintEqualToAnchor:emailLabel.bottomAnchor constant:10],
        [emailShell.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [emailShell.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [emailShell.heightAnchor constraintEqualToConstant:54],
        [passwordLabel.topAnchor constraintEqualToAnchor:emailShell.bottomAnchor constant:26],
        [passwordLabel.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [passwordShell.topAnchor constraintEqualToAnchor:passwordLabel.bottomAnchor constant:10],
        [passwordShell.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [passwordShell.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [passwordShell.heightAnchor constraintEqualToConstant:54],
        [eye.trailingAnchor constraintEqualToAnchor:passwordShell.trailingAnchor constant:-16],
        [eye.centerYAnchor constraintEqualToAnchor:passwordShell.centerYAnchor],
        [eye.widthAnchor constraintEqualToConstant:28],
        [eye.heightAnchor constraintEqualToConstant:28],
        [infoDot.topAnchor constraintEqualToAnchor:passwordShell.bottomAnchor constant:24],
        [infoDot.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor constant:2],
        [infoDot.widthAnchor constraintEqualToConstant:28],
        [infoDot.heightAnchor constraintEqualToConstant:28],
        [info.leadingAnchor constraintEqualToAnchor:infoDot.trailingAnchor constant:10],
        [info.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [info.centerYAnchor constraintEqualToAnchor:infoDot.centerYAnchor],
        [termsShell.topAnchor constraintEqualToAnchor:infoDot.bottomAnchor constant:24],
        [termsShell.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [termsShell.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [termsShell.heightAnchor constraintEqualToConstant:62],
        [self.coachoryTermsToggle.leadingAnchor constraintEqualToAnchor:termsShell.leadingAnchor constant:18],
        [self.coachoryTermsToggle.centerYAnchor constraintEqualToAnchor:termsShell.centerYAnchor],
        [self.coachoryTermsToggle.widthAnchor constraintEqualToConstant:22],
        [self.coachoryTermsToggle.heightAnchor constraintEqualToConstant:22],
        [terms.leadingAnchor constraintEqualToAnchor:self.coachoryTermsToggle.trailingAnchor constant:14],
        [terms.trailingAnchor constraintEqualToAnchor:termsShell.trailingAnchor constant:-12],
        [terms.centerYAnchor constraintEqualToAnchor:termsShell.centerYAnchor],
        [self.coachoryContinueCTA.topAnchor constraintEqualToAnchor:termsShell.bottomAnchor constant:26],
        [self.coachoryContinueCTA.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [self.coachoryContinueCTA.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [self.coachoryContinueCTA.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor],
        [arrow.trailingAnchor constraintEqualToAnchor:self.coachoryContinueCTA.trailingAnchor constant:-24],
        [arrow.centerYAnchor constraintEqualToAnchor:self.coachoryContinueCTA.centerYAnchor],
        [arrow.widthAnchor constraintEqualToConstant:24],
        [arrow.heightAnchor constraintEqualToConstant:24]
    ]];
}

- (void)buildCoachoryEntryFootnote {
    UIView *icon = [self coachoryIconBubble:@"person" color:[self coachoryPurple] size:42];
    [self.contentView addSubview:icon];
    
    UILabel *note = [self coachoryLabel:@"Already have an account?\nJust sign in with the same email." size:14 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    note.numberOfLines = 2;
    [self.contentView addSubview:note];
    
    [NSLayoutConstraint activateConstraints:@[
        [icon.topAnchor constraintEqualToAnchor:self.coachoryContinueCTA.superview.superview.bottomAnchor constant:34],
        [icon.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:92],
        [icon.widthAnchor constraintEqualToConstant:42],
        [icon.heightAnchor constraintEqualToConstant:42],
        [note.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:16],
        [note.trailingAnchor constraintLessThanOrEqualToAnchor:self.contentView.trailingAnchor constant:-26],
        [note.centerYAnchor constraintEqualToAnchor:icon.centerYAnchor],
        [note.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-70]
    ]];
}

- (UIView *)coachoryEntryFieldShellWithIcon:(NSString *)iconName placeholder:(NSString *)placeholder secure:(BOOL)secure textField:(UITextField * __strong *)textField {
    UIView *shell = [UIView new];
    shell.translatesAutoresizingMaskIntoConstraints = NO;
    shell.backgroundColor = [UIColor colorWithWhite:1 alpha:0.42];
    shell.layer.cornerRadius = 14;
    shell.layer.cornerCurve = kCACornerCurveContinuous;
    shell.layer.borderWidth = 0.9;
    shell.layer.borderColor = [UIColor colorWithRed:0.54 green:0.56 blue:0.95 alpha:0.38].CGColor;
    
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:iconName]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [self coachoryPurple];
    icon.contentMode = UIViewContentModeScaleAspectFit;
    [shell addSubview:icon];
    
    UITextField *field = [UITextField new];
    field.translatesAutoresizingMaskIntoConstraints = NO;
    field.placeholder = placeholder;
    field.secureTextEntry = secure;
    field.textColor = [self coachoryNavy];
    field.font = [UIFont systemFontOfSize:16 weight:UIFontWeightRegular];
    field.autocapitalizationType = UITextAutocapitalizationTypeNone;
    field.autocorrectionType = UITextAutocorrectionTypeNo;
    if (secure) {
        field.textContentType = UITextContentTypePassword;
    } else {
        field.keyboardType = UIKeyboardTypeEmailAddress;
        field.textContentType = UITextContentTypeEmailAddress;
    }
    [shell addSubview:field];
    *textField = field;
    
    [NSLayoutConstraint activateConstraints:@[
        [icon.leadingAnchor constraintEqualToAnchor:shell.leadingAnchor constant:14],
        [icon.centerYAnchor constraintEqualToAnchor:shell.centerYAnchor],
        [icon.widthAnchor constraintEqualToConstant:22],
        [icon.heightAnchor constraintEqualToConstant:22],
        [field.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:14],
        [field.trailingAnchor constraintEqualToAnchor:shell.trailingAnchor constant:-46],
        [field.centerYAnchor constraintEqualToAnchor:shell.centerYAnchor]
    ]];
    return shell;
}

- (void)installCoachoryKeyboardRetreat {
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(retreatCoachoryKeyboard)];
    tap.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tap];
}

- (void)retreatCoachoryKeyboard {
    [self.view endEditing:YES];
}

- (UILabel *)coachoryEntryFieldTitle:(NSString *)text {
    return [self coachoryLabel:text size:15 weight:UIFontWeightSemibold color:[self coachoryNavy]];
}

- (UIView *)coachoryIconBubble:(NSString *)imageName color:(UIColor *)color size:(CGFloat)size {
    UIImageView *view = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:imageName]];
    view.translatesAutoresizingMaskIntoConstraints = NO;
    view.tintColor = color;
    view.backgroundColor = [color colorWithAlphaComponent:0.12];
    view.contentMode = UIViewContentModeCenter;
    view.layer.cornerRadius = size / 2.0;
    view.clipsToBounds = YES;
    return view;
}

- (UILabel *)coachoryLabel:(NSString *)text size:(CGFloat)size weight:(UIFontWeight)weight color:(UIColor *)color {
    UILabel *label = [UILabel new];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.text = text;
    label.font = [UIFont systemFontOfSize:size weight:weight];
    label.textColor = color;
    label.adjustsFontSizeToFitWidth = YES;
    label.minimumScaleFactor = 0.76;
    return label;
}

- (void)coachoryTermsTapped {
    self.coachoryTermsAccepted = !self.coachoryTermsAccepted;
    [self refreshCoachoryTermsState];
}

- (void)refreshCoachoryTermsState {
    self.coachoryTermsToggle.backgroundColor = self.coachoryTermsAccepted ? [self coachoryBlue] : UIColor.clearColor;
    self.coachoryTermsToggle.layer.borderColor = (self.coachoryTermsAccepted ? [self coachoryBlue] : [self coachoryPurple]).CGColor;
    UIImage *check = self.coachoryTermsAccepted ? [UIImage systemImageNamed:@"checkmark"] : nil;
    [self.coachoryTermsToggle setImage:check forState:UIControlStateNormal];
    self.coachoryTermsToggle.tintColor = UIColor.whiteColor;
}

- (void)toggleCoachoryPasswordVisibility:(UIButton *)sender {
    self.coachoryPasswordEntry.secureTextEntry = !self.coachoryPasswordEntry.secureTextEntry;
    NSString *imageName = self.coachoryPasswordEntry.secureTextEntry ? @"eye" : @"eye.slash";
    [sender setImage:[UIImage systemImageNamed:imageName] forState:UIControlStateNormal];
}

- (void)continueIntoCoachory {
    [self openCoachoryWorkspace];
}

- (void)openCoachoryWorkspace {
    UIWindow *window = self.view.window;
    if (!window) { return; }
    UIViewController *root = [AppRootController new];
    [UIView transitionWithView:window duration:0.25 options:UIViewAnimationOptionTransitionCrossDissolve animations:^{
        window.rootViewController = root;
    } completion:nil];
}

- (UIColor *)coachoryNavy { return [UIColor colorWithRed:0.02 green:0.14 blue:0.39 alpha:1]; }
- (UIColor *)coachoryBlue { return [UIColor colorWithRed:0.06 green:0.44 blue:1.00 alpha:1]; }
- (UIColor *)coachoryPurple { return [UIColor colorWithRed:0.50 green:0.35 blue:1.00 alpha:1]; }
- (UIColor *)coachoryOrange { return [UIColor colorWithRed:1.00 green:0.48 blue:0.08 alpha:1]; }

@end
