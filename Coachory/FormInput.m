#import "FormInput.h"

@interface FormInput ()
@property (nonatomic) UILabel *labelView;
@property (nonatomic) UIView *fieldShell;
@property (nonatomic) UIImageView *leadingIconView;
@property (nonatomic) UIImageView *chevronView;
@property (nonatomic) UITextField *textField;
@end

@implementation FormInput

- (instancetype)initWithLabel:(NSString *)label placeholder:(NSString *)placeholder style:(FormInputStyle)style {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _label = [label copy];
        _placeholder = [placeholder copy];
        _inputStyle = style;
        [self buildView];
        [self applyStyle];
    }
    return self;
}

- (instancetype)initWithFrame:(CGRect)frame {
    return [self initWithLabel:@"" placeholder:@"" style:FormInputStyleText];
}

- (void)buildView {
    self.translatesAutoresizingMaskIntoConstraints = NO;
    
    self.labelView = [UILabel new];
    self.labelView.translatesAutoresizingMaskIntoConstraints = NO;
    self.labelView.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    self.labelView.textColor = [UIColor colorWithRed:0.46 green:0.51 blue:0.64 alpha:1];
    [self addSubview:self.labelView];
    
    self.fieldShell = [UIView new];
    self.fieldShell.translatesAutoresizingMaskIntoConstraints = NO;
    self.fieldShell.backgroundColor = [UIColor colorWithWhite:1 alpha:0.52];
    self.fieldShell.layer.cornerRadius = 16;
    self.fieldShell.layer.cornerCurve = kCACornerCurveContinuous;
    self.fieldShell.layer.borderWidth = 1;
    self.fieldShell.layer.borderColor = [UIColor colorWithRed:0.63 green:0.69 blue:0.86 alpha:0.30].CGColor;
    [self addSubview:self.fieldShell];
    
    self.leadingIconView = [UIImageView new];
    self.leadingIconView.translatesAutoresizingMaskIntoConstraints = NO;
    self.leadingIconView.tintColor = [UIColor colorWithRed:0.08 green:0.47 blue:1.00 alpha:1];
    [self.fieldShell addSubview:self.leadingIconView];
    
    self.textField = [UITextField new];
    self.textField.translatesAutoresizingMaskIntoConstraints = NO;
    self.textField.textColor = [UIColor colorWithRed:0.09 green:0.17 blue:0.37 alpha:1];
    self.textField.font = [UIFont systemFontOfSize:16 weight:UIFontWeightRegular];
    [self.fieldShell addSubview:self.textField];
    
    self.chevronView = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.down"]];
    self.chevronView.translatesAutoresizingMaskIntoConstraints = NO;
    self.chevronView.tintColor = [UIColor colorWithRed:0.54 green:0.58 blue:0.68 alpha:1];
    [self.fieldShell addSubview:self.chevronView];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.labelView.topAnchor constraintEqualToAnchor:self.topAnchor],
        [self.labelView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
        [self.labelView.trailingAnchor constraintLessThanOrEqualToAnchor:self.trailingAnchor],
        [self.fieldShell.topAnchor constraintEqualToAnchor:self.labelView.bottomAnchor constant:8],
        [self.fieldShell.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
        [self.fieldShell.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
        [self.fieldShell.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
        [self.fieldShell.heightAnchor constraintEqualToConstant:54],
        [self.leadingIconView.leadingAnchor constraintEqualToAnchor:self.fieldShell.leadingAnchor constant:14],
        [self.leadingIconView.centerYAnchor constraintEqualToAnchor:self.fieldShell.centerYAnchor],
        [self.leadingIconView.widthAnchor constraintEqualToConstant:20],
        [self.leadingIconView.heightAnchor constraintEqualToConstant:20],
        [self.chevronView.trailingAnchor constraintEqualToAnchor:self.fieldShell.trailingAnchor constant:-14],
        [self.chevronView.centerYAnchor constraintEqualToAnchor:self.fieldShell.centerYAnchor],
        [self.chevronView.widthAnchor constraintEqualToConstant:14],
        [self.chevronView.heightAnchor constraintEqualToConstant:14],
        [self.textField.leadingAnchor constraintEqualToAnchor:self.leadingIconView.trailingAnchor constant:10],
        [self.textField.trailingAnchor constraintEqualToAnchor:self.chevronView.leadingAnchor constant:-10],
        [self.textField.centerYAnchor constraintEqualToAnchor:self.fieldShell.centerYAnchor]
    ]];
}

- (void)setLabel:(NSString *)label { _label = [label copy]; [self applyStyle]; }
- (void)setPlaceholder:(NSString *)placeholder { _placeholder = [placeholder copy]; [self applyStyle]; }
- (void)setLeadingIcon:(UIImage *)leadingIcon { _leadingIcon = leadingIcon; [self applyStyle]; }
- (void)setInputStyle:(FormInputStyle)inputStyle { _inputStyle = inputStyle; [self applyStyle]; }

- (void)applyStyle {
    self.labelView.text = self.label;
    self.textField.placeholder = self.placeholder;
    self.leadingIconView.image = self.leadingIcon;
    self.leadingIconView.hidden = self.leadingIcon == nil;
    self.chevronView.hidden = self.inputStyle != FormInputStyleSelect;
    self.textField.userInteractionEnabled = self.inputStyle == FormInputStyleText;
}

@end
