#import "ClientDetailController.h"
#import "RosterVault.h"
#import "CoachoryUI.h"
#import "ClientEditController.h"
#import "BalanceTrailController.h"
#import "AppBackground.h"
#import "GlassCard.h"
#import "StatusPill.h"
#import "CoachoryMovementCuePad.h"

typedef NS_ENUM(NSInteger, DetailCardKind) {
    DetailCardKindProfile,
    DetailCardKindSessions,
    DetailCardKindFollowUps,
    DetailCardKindNotes
};

@interface DetailInsetLabel : UILabel
@property (nonatomic) UIEdgeInsets contentInsets;
@end

@implementation DetailInsetLabel

- (void)drawTextInRect:(CGRect)rect {
    [super drawTextInRect:UIEdgeInsetsInsetRect(rect, self.contentInsets)];
}

- (CGRect)textRectForBounds:(CGRect)bounds limitedToNumberOfLines:(NSInteger)numberOfLines {
    CGRect insetBounds = UIEdgeInsetsInsetRect(bounds, self.contentInsets);
    CGRect textRect = [super textRectForBounds:insetBounds limitedToNumberOfLines:numberOfLines];
    textRect.origin.x -= self.contentInsets.left;
    textRect.origin.y -= self.contentInsets.top;
    textRect.size.width += self.contentInsets.left + self.contentInsets.right;
    textRect.size.height += self.contentInsets.top + self.contentInsets.bottom;
    return textRect;
}

@end

@interface DetailCardCell : UITableViewCell
@property (nonatomic) GlassCard *card;
@property (nonatomic) UILabel *titleLabel;
@property (nonatomic) UIImageView *titleIcon;
- (void)configureWithKind:(DetailCardKind)kind client:(NSDictionary *)client package:(NSDictionary *)package sessions:(NSArray *)sessions followUps:(NSArray *)followUps risks:(NSArray<NSString *> *)risks;
@end

@implementation DetailCardCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = UIColor.clearColor;
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.card = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(14, 13, 14, 13)];
        self.card.cardCornerRadius = 16;
        [self.contentView addSubview:self.card];
        [NSLayoutConstraint activateConstraints:@[
            [self.card.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:6],
            [self.card.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:12],
            [self.card.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-12],
            [self.card.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-6]
        ]];
    }
    return self;
}

- (void)prepareForReuse {
    [super prepareForReuse];
    for (UIView *view in self.card.contentView.subviews) {
        [view removeFromSuperview];
    }
}

- (void)configureWithKind:(DetailCardKind)kind client:(NSDictionary *)client package:(NSDictionary *)package sessions:(NSArray *)sessions followUps:(NSArray *)followUps risks:(NSArray<NSString *> *)risks {
    UIColor *accent = [self accentForKind:kind];
    [self addCardTitle:[self titleForKind:kind] accent:accent];
    if (kind == DetailCardKindProfile) {
        [self addTrainingProfileForClient:client];
    } else if (kind == DetailCardKindSessions) {
        [self addSessions:sessions];
    } else if (kind == DetailCardKindFollowUps) {
        [self addFollowUps:followUps];
    } else {
        [self addNotesForClient:client risks:risks];
    }
}

- (void)addCardTitle:(NSString *)title accent:(UIColor *)accent {
    UIImageView *icon = [self iconBlockWithColor:accent size:28 radius:14];
    icon.image = [UIImage imageNamed:[self titleIconNameForTitle:title]];
    icon.backgroundColor = icon.image ? UIColor.clearColor : [accent colorWithAlphaComponent:0.16];
    icon.layer.cornerRadius = icon.image ? 0 : 14;
    icon.contentMode = UIViewContentModeScaleAspectFit;
    [self.card.contentView addSubview:icon];
    
    UILabel *label = [UILabel new];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.text = title;
    label.textColor = [CoachoryUI inkColor];
    label.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    [self.card.contentView addSubview:label];
    
    [NSLayoutConstraint activateConstraints:@[
        [icon.topAnchor constraintEqualToAnchor:self.card.contentView.topAnchor],
        [icon.leadingAnchor constraintEqualToAnchor:self.card.contentView.leadingAnchor],
        [icon.widthAnchor constraintEqualToConstant:28],
        [icon.heightAnchor constraintEqualToConstant:28],
        [label.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:9],
        [label.centerYAnchor constraintEqualToAnchor:icon.centerYAnchor]
    ]];
}

- (void)addTrainingProfileForClient:(NSDictionary *)client {
    NSString *goalText = client[@"goal"] ?: @"Training Goal";
    NSString *frequencyText = client[@"trainingFrequency"] ?: @"Flexible";
    UIView *goal = [self profileItemWithTitle:@"Goal" value:goalText color:[self goalColorForGoal:goalText] imageName:[self goalIconNameForGoal:goalText]];
    UIView *frequency = [self profileItemWithTitle:@"Frequency" value:frequencyText color:[self frequencyColorForText:frequencyText] imageName:[self frequencyIconNameForText:frequencyText]];
    UIView *limitation = [self profileItemWithTitle:@"Limitation" value:[client[@"limitations"] length] ? client[@"limitations"] : @"None" color:[self orange] imageName:@"Wellness"];
    [self.card.contentView addSubview:goal];
    [self.card.contentView addSubview:frequency];
    [self.card.contentView addSubview:limitation];
    UIView *lineOne = [self dividerLine];
    UIView *lineRight = [self dividerLine];
    [self.card.contentView addSubview:lineOne];
    [self.card.contentView addSubview:lineRight];
    
    [NSLayoutConstraint activateConstraints:@[
        [goal.topAnchor constraintEqualToAnchor:self.card.contentView.topAnchor constant:40],
        [goal.leadingAnchor constraintEqualToAnchor:self.card.contentView.leadingAnchor],
        [goal.widthAnchor constraintEqualToAnchor:self.card.contentView.widthAnchor multiplier:0.45],
        [frequency.topAnchor constraintEqualToAnchor:goal.bottomAnchor constant:10],
        [frequency.leadingAnchor constraintEqualToAnchor:goal.leadingAnchor],
        [frequency.widthAnchor constraintEqualToAnchor:goal.widthAnchor],
        [limitation.topAnchor constraintEqualToAnchor:goal.topAnchor],
        [limitation.leadingAnchor constraintEqualToAnchor:self.card.contentView.centerXAnchor constant:18],
        [limitation.trailingAnchor constraintEqualToAnchor:self.card.contentView.trailingAnchor],
        [lineOne.leadingAnchor constraintEqualToAnchor:goal.leadingAnchor],
        [lineOne.trailingAnchor constraintEqualToAnchor:goal.trailingAnchor],
        [lineOne.topAnchor constraintEqualToAnchor:goal.bottomAnchor constant:5],
        [lineOne.heightAnchor constraintEqualToConstant:0.5],
        [lineRight.leadingAnchor constraintEqualToAnchor:limitation.leadingAnchor],
        [lineRight.trailingAnchor constraintEqualToAnchor:limitation.trailingAnchor],
        [lineRight.topAnchor constraintEqualToAnchor:limitation.bottomAnchor constant:5],
        [lineRight.heightAnchor constraintEqualToConstant:0.5],
        [frequency.bottomAnchor constraintEqualToAnchor:self.card.contentView.bottomAnchor],
        [limitation.bottomAnchor constraintLessThanOrEqualToAnchor:self.card.contentView.bottomAnchor]
    ]];
}

- (UIView *)profileItemWithTitle:(NSString *)title value:(NSString *)value color:(UIColor *)color imageName:(NSString *)imageName {
    UIView *view = [UIView new];
    view.translatesAutoresizingMaskIntoConstraints = NO;
    UIImageView *icon = [self iconBlockWithColor:color size:30 radius:15];
    [self applyPaddedImageNamed:imageName toImageView:icon canvasSize:30 iconSize:16];
    icon.backgroundColor = [color colorWithAlphaComponent:0.16];
    icon.layer.cornerRadius = 15;
    icon.contentMode = UIViewContentModeScaleAspectFit;
    [view addSubview:icon];
    UILabel *titleLabel = [self label:title size:10 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    UILabel *valueLabel = [self label:value.length ? value : @"--" size:12 weight:UIFontWeightRegular color:[CoachoryUI inkColor]];
    valueLabel.numberOfLines = 1;
    valueLabel.adjustsFontSizeToFitWidth = YES;
    valueLabel.minimumScaleFactor = 0.75;
    [view addSubview:titleLabel];
    [view addSubview:valueLabel];
    [NSLayoutConstraint activateConstraints:@[
        [icon.leadingAnchor constraintEqualToAnchor:view.leadingAnchor],
        [icon.topAnchor constraintEqualToAnchor:view.topAnchor],
        [icon.widthAnchor constraintEqualToConstant:30],
        [icon.heightAnchor constraintEqualToConstant:30],
        [titleLabel.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:8],
        [titleLabel.topAnchor constraintEqualToAnchor:view.topAnchor],
        [titleLabel.trailingAnchor constraintLessThanOrEqualToAnchor:view.trailingAnchor],
        [valueLabel.leadingAnchor constraintEqualToAnchor:titleLabel.leadingAnchor],
        [valueLabel.topAnchor constraintEqualToAnchor:titleLabel.bottomAnchor constant:4],
        [valueLabel.trailingAnchor constraintEqualToAnchor:view.trailingAnchor],
        [valueLabel.bottomAnchor constraintEqualToAnchor:view.bottomAnchor]
    ]];
    return view;
}

- (void)addSessions:(NSArray *)sessions {
    NSInteger count = MIN(3, sessions.count);
    UIView *previous = nil;
    if (count == 0) {
        UILabel *empty = [self label:@"No recent sessions" size:13 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
        [self.card.contentView addSubview:empty];
        [NSLayoutConstraint activateConstraints:@[
            [empty.topAnchor constraintEqualToAnchor:self.card.contentView.topAnchor constant:48],
            [empty.leadingAnchor constraintEqualToAnchor:self.card.contentView.leadingAnchor],
            [empty.bottomAnchor constraintEqualToAnchor:self.card.contentView.bottomAnchor]
        ]];
        return;
    }
    for (NSInteger index = 0; index < count; index++) {
        NSDictionary *session = sessions[index];
        UIView *row = [self sessionRow:session];
        [self.card.contentView addSubview:row];
        UIView *line = index < count - 1 ? [self dividerLine] : nil;
        if (line) { [self.card.contentView addSubview:line]; }
        [NSLayoutConstraint activateConstraints:@[
            [row.leadingAnchor constraintEqualToAnchor:self.card.contentView.leadingAnchor],
            [row.trailingAnchor constraintEqualToAnchor:self.card.contentView.trailingAnchor],
            [row.heightAnchor constraintEqualToConstant:48],
            [row.topAnchor constraintEqualToAnchor:previous ? previous.bottomAnchor : self.card.contentView.topAnchor constant:previous ? 0 : 40]
        ]];
        if (line) {
            [NSLayoutConstraint activateConstraints:@[
                [line.leadingAnchor constraintEqualToAnchor:self.card.contentView.leadingAnchor],
                [line.trailingAnchor constraintEqualToAnchor:self.card.contentView.trailingAnchor],
                [line.topAnchor constraintEqualToAnchor:row.bottomAnchor],
                [line.heightAnchor constraintEqualToConstant:0.5]
            ]];
        }
        previous = row;
    }
    [previous.bottomAnchor constraintEqualToAnchor:self.card.contentView.bottomAnchor].active = YES;
}

- (UIView *)sessionRow:(NSDictionary *)session {
    UIView *row = [UIView new];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    UILabel *date = [self label:[CoachoryUI compactDate:session[@"date"]] size:12 weight:UIFontWeightRegular color:[CoachoryUI inkColor]];
    date.numberOfLines = 2;
    UIImageView *icon = [self iconBlockWithColor:[self blue] size:28 radius:14];
    [self applyPaddedImageNamed:[self sessionThemeIconName:session[@"theme"]] toImageView:icon canvasSize:28 iconSize:16];
    icon.backgroundColor = [[self blue] colorWithAlphaComponent:0.16];
    icon.layer.cornerRadius = 14;
    icon.contentMode = UIViewContentModeScaleAspectFit;
    UILabel *title = [self label:session[@"theme"] ?: @"Session" size:13 weight:UIFontWeightRegular color:[CoachoryUI inkColor]];
    UILabel *subtitle = [self label:[NSString stringWithFormat:@"%@ · %@ min", session[@"startTime"] ?: @"--", session[@"duration"] ?: @60] size:10 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    UIColor *statusColor = [self sessionStatusColor:session[@"status"]];
    UIView *status = [self statusIconPill:[CoachoryUI coachoryDisplayNameForCode:session[@"status"]] imageName:[self sessionStatusIconName:session[@"status"]] color:statusColor fill:[statusColor colorWithAlphaComponent:0.13]];
    [row addSubview:date];
    [row addSubview:icon];
    [row addSubview:title];
    [row addSubview:subtitle];
    [row addSubview:status];
    [NSLayoutConstraint activateConstraints:@[
        [date.leadingAnchor constraintEqualToAnchor:row.leadingAnchor],
        [date.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [date.widthAnchor constraintEqualToConstant:42],
        [icon.leadingAnchor constraintEqualToAnchor:date.trailingAnchor constant:8],
        [icon.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [icon.widthAnchor constraintEqualToConstant:28],
        [icon.heightAnchor constraintEqualToConstant:28],
        [title.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:10],
        [title.topAnchor constraintEqualToAnchor:row.topAnchor constant:7],
        [title.trailingAnchor constraintLessThanOrEqualToAnchor:status.leadingAnchor constant:-8],
        [subtitle.leadingAnchor constraintEqualToAnchor:title.leadingAnchor],
        [subtitle.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:2],
        [subtitle.trailingAnchor constraintLessThanOrEqualToAnchor:status.leadingAnchor constant:-8],
        [status.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [status.trailingAnchor constraintEqualToAnchor:row.trailingAnchor]
    ]];
    return row;
}

- (void)addFollowUps:(NSArray *)followUps {
    NSInteger count = MIN(2, followUps.count);
    UIView *previous = nil;
    if (count == 0) {
        UILabel *empty = [self label:@"No recent check-ins" size:13 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
        [self.card.contentView addSubview:empty];
        [NSLayoutConstraint activateConstraints:@[
            [empty.topAnchor constraintEqualToAnchor:self.card.contentView.topAnchor constant:48],
            [empty.leadingAnchor constraintEqualToAnchor:self.card.contentView.leadingAnchor],
            [empty.bottomAnchor constraintEqualToAnchor:self.card.contentView.bottomAnchor]
        ]];
        return;
    }
    for (NSInteger index = 0; index < count; index++) {
        NSDictionary *item = followUps[index];
        UIView *row = [self followUpRow:item];
        [self.card.contentView addSubview:row];
        UIView *line = index < count - 1 ? [self dividerLine] : nil;
        if (line) { [self.card.contentView addSubview:line]; }
        [NSLayoutConstraint activateConstraints:@[
            [row.leadingAnchor constraintEqualToAnchor:self.card.contentView.leadingAnchor],
            [row.trailingAnchor constraintEqualToAnchor:self.card.contentView.trailingAnchor],
            [row.heightAnchor constraintEqualToConstant:54],
            [row.topAnchor constraintEqualToAnchor:previous ? previous.bottomAnchor : self.card.contentView.topAnchor constant:previous ? 0 : 40]
        ]];
        if (line) {
            [NSLayoutConstraint activateConstraints:@[
                [line.leadingAnchor constraintEqualToAnchor:self.card.contentView.leadingAnchor],
                [line.trailingAnchor constraintEqualToAnchor:self.card.contentView.trailingAnchor],
                [line.topAnchor constraintEqualToAnchor:row.bottomAnchor],
                [line.heightAnchor constraintEqualToConstant:0.5]
            ]];
        }
        previous = row;
    }
    [previous.bottomAnchor constraintEqualToAnchor:self.card.contentView.bottomAnchor].active = YES;
}

- (UIView *)followUpRow:(NSDictionary *)item {
    UIView *row = [UIView new];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    UILabel *date = [self label:[CoachoryUI compactDate:item[@"followUpDate"]] size:12 weight:UIFontWeightRegular color:[self purple]];
    UIImageView *icon = [self iconBlockWithColor:[self purple] size:28 radius:14];
    [self applyPaddedImageNamed:[self checkInIconName:item[@"type"]] toImageView:icon canvasSize:28 iconSize:16];
    icon.backgroundColor = [[self purple] colorWithAlphaComponent:0.16];
    icon.layer.cornerRadius = 14;
    icon.contentMode = UIViewContentModeScaleAspectFit;
    UILabel *title = [self label:[CoachoryUI coachoryDisplayNameForCode:item[@"type"]] size:13 weight:UIFontWeightRegular color:[CoachoryUI inkColor]];
    NSString *method = [CoachoryUI coachoryDisplayNameForCode:item[@"method"]];
    UILabel *subtitle = [self label:[NSString stringWithFormat:@"Via %@", method.length ? method : @"Phone"] size:10 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    NSString *result = [item[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"rfeUsFurlLt"]] length] ? item[[CoachoryMovementCuePad coachFlowFoldRoutineSheet:@"rfeUsFurlLt"]] : item[@"status"];
    UIColor *statusColor = [self checkInResultColor:result];
    UIView *status = [self statusIconPill:[self checkInResultTitle:result] imageName:[self checkInResultIconName:result] color:statusColor fill:[statusColor colorWithAlphaComponent:0.13]];
    [row addSubview:date];
    [row addSubview:icon];
    [row addSubview:title];
    [row addSubview:subtitle];
    [row addSubview:status];
    [NSLayoutConstraint activateConstraints:@[
        [date.leadingAnchor constraintEqualToAnchor:row.leadingAnchor],
        [date.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [date.widthAnchor constraintEqualToConstant:42],
        [icon.leadingAnchor constraintEqualToAnchor:date.trailingAnchor constant:8],
        [icon.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [icon.widthAnchor constraintEqualToConstant:28],
        [icon.heightAnchor constraintEqualToConstant:28],
        [title.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:10],
        [title.topAnchor constraintEqualToAnchor:row.topAnchor constant:9],
        [subtitle.leadingAnchor constraintEqualToAnchor:title.leadingAnchor],
        [subtitle.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:3],
        [status.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [status.trailingAnchor constraintEqualToAnchor:row.trailingAnchor]
    ]];
    return row;
}

- (void)addNotesForClient:(NSDictionary *)client risks:(NSArray<NSString *> *)risks {
    NSArray *tags = [client[@"tags"] isKindOfClass:NSArray.class] ? client[@"tags"] : @[];
    DetailInsetLabel *note = [DetailInsetLabel new];
    note.translatesAutoresizingMaskIntoConstraints = NO;
    note.text = [client[@"notes"] length] ? client[@"notes"] : @"No notes yet.";
    note.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
    note.textColor = [CoachoryUI inkColor];
    note.contentInsets = UIEdgeInsetsMake(12, 12, 12, 12);
    note.numberOfLines = 0;
    note.backgroundColor = [UIColor colorWithWhite:1 alpha:0.32];
    note.layer.cornerRadius = 12;
    note.layer.masksToBounds = YES;
    [self.card.contentView addSubview:note];
    
    UIView *previousTag = nil;
    UIView *firstTag = nil;
    NSInteger tagCount = MIN(tags.count, 3);
    for (NSInteger index = 0; index < tagCount; index++) {
        NSString *tag = tags[index];
        UIColor *color = [self tagColorForText:tag];
        UIView *tagView = [self tagIconPill:tag color:color fill:[color colorWithAlphaComponent:0.12]];
        [self.card.contentView addSubview:tagView];
        [NSLayoutConstraint activateConstraints:@[
            [tagView.topAnchor constraintEqualToAnchor:self.card.contentView.topAnchor constant:40]
        ]];
        if (previousTag) {
            [tagView.leadingAnchor constraintEqualToAnchor:previousTag.trailingAnchor constant:10].active = YES;
        } else {
            [tagView.leadingAnchor constraintEqualToAnchor:self.card.contentView.leadingAnchor].active = YES;
            firstTag = tagView;
        }
        [tagView.trailingAnchor constraintLessThanOrEqualToAnchor:self.card.contentView.trailingAnchor].active = YES;
        previousTag = tagView;
    }
    NSLayoutYAxisAnchor *noteTopAnchor = previousTag ? previousTag.bottomAnchor : self.card.contentView.topAnchor;
    CGFloat noteTop = previousTag ? 12 : 40;
    [NSLayoutConstraint activateConstraints:@[
        [note.topAnchor constraintEqualToAnchor:noteTopAnchor constant:noteTop],
        [note.leadingAnchor constraintEqualToAnchor:self.card.contentView.leadingAnchor],
        [note.trailingAnchor constraintEqualToAnchor:self.card.contentView.trailingAnchor],
        [note.bottomAnchor constraintEqualToAnchor:self.card.contentView.bottomAnchor],
        [note.heightAnchor constraintGreaterThanOrEqualToConstant:54]
    ]];
    (void)firstTag;
}

- (UILabel *)label:(NSString *)text size:(CGFloat)size weight:(UIFontWeight)weight color:(UIColor *)color {
    UILabel *label = [UILabel new];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.text = text ?: @"";
    label.font = [UIFont systemFontOfSize:size weight:weight];
    label.textColor = color;
    return label;
}

- (UIView *)dividerLine {
    UIView *line = [UIView new];
    line.translatesAutoresizingMaskIntoConstraints = NO;
    line.backgroundColor = [UIColor colorWithRed:0.78 green:0.82 blue:0.94 alpha:0.35];
    return line;
}

- (UILabel *)pill:(NSString *)text color:(UIColor *)color fill:(UIColor *)fill {
    UILabel *label = [self label:text.length ? text : @"--" size:11 weight:UIFontWeightRegular color:color];
    label.backgroundColor = fill;
    label.textAlignment = NSTextAlignmentCenter;
    label.layer.cornerRadius = 11;
    label.layer.masksToBounds = YES;
    [label.heightAnchor constraintEqualToConstant:24].active = YES;
    [label.widthAnchor constraintGreaterThanOrEqualToConstant:68].active = YES;
    return label;
}

- (UIView *)tagIconPill:(NSString *)text color:(UIColor *)color fill:(UIColor *)fill {
    UIView *view = [UIView new];
    view.translatesAutoresizingMaskIntoConstraints = NO;
    view.backgroundColor = fill;
    view.layer.cornerRadius = 11;
    view.layer.masksToBounds = YES;
    
    UIImageView *icon = [self iconBlockWithColor:color size:10 radius:5];
    [self applyPaddedImageNamed:[self tagIconName:text] toImageView:icon canvasSize:10 iconSize:6];
    icon.backgroundColor = [color colorWithAlphaComponent:0.16];
    icon.layer.cornerRadius = 5;
    icon.contentMode = UIViewContentModeScaleAspectFit;
    [view addSubview:icon];
    
    UILabel *label = [self label:text.length ? text : @"--" size:9 weight:UIFontWeightRegular color:color];
    label.adjustsFontSizeToFitWidth = YES;
    label.minimumScaleFactor = 0.80;
    [view addSubview:label];
    
    [NSLayoutConstraint activateConstraints:@[
        [view.heightAnchor constraintEqualToConstant:22],
        [icon.leadingAnchor constraintEqualToAnchor:view.leadingAnchor constant:8],
        [icon.centerYAnchor constraintEqualToAnchor:view.centerYAnchor],
        [icon.widthAnchor constraintEqualToConstant:10],
        [icon.heightAnchor constraintEqualToConstant:10],
        [label.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:5],
        [label.trailingAnchor constraintEqualToAnchor:view.trailingAnchor constant:-8],
        [label.centerYAnchor constraintEqualToAnchor:view.centerYAnchor]
    ]];
    return view;
}

- (UIView *)statusIconPill:(NSString *)text color:(UIColor *)color fill:(UIColor *)fill {
    return [self statusIconPill:text imageName:[self statusIconName:text] color:color fill:fill];
}

- (UIView *)statusIconPill:(NSString *)text imageName:(NSString *)imageName color:(UIColor *)color fill:(UIColor *)fill {
    UIView *view = [UIView new];
    view.translatesAutoresizingMaskIntoConstraints = NO;
    view.backgroundColor = fill;
    view.layer.cornerRadius = 11;
    view.layer.masksToBounds = YES;
    
    UIImageView *icon = [self iconBlockWithColor:color size:10 radius:5];
    [self applyPaddedImageNamed:imageName toImageView:icon canvasSize:10 iconSize:6];
    icon.backgroundColor = [color colorWithAlphaComponent:0.16];
    icon.layer.cornerRadius = 5;
    icon.contentMode = UIViewContentModeScaleAspectFit;
    [view addSubview:icon];
    
    UILabel *label = [self label:text.length ? text : @"--" size:9 weight:UIFontWeightRegular color:color];
    [view addSubview:label];
    
    [NSLayoutConstraint activateConstraints:@[
        [view.heightAnchor constraintEqualToConstant:22],
        [view.widthAnchor constraintGreaterThanOrEqualToConstant:72],
        [icon.leadingAnchor constraintEqualToAnchor:view.leadingAnchor constant:9],
        [icon.centerYAnchor constraintEqualToAnchor:view.centerYAnchor],
        [icon.widthAnchor constraintEqualToConstant:10],
        [icon.heightAnchor constraintEqualToConstant:10],
        [label.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:5],
        [label.trailingAnchor constraintEqualToAnchor:view.trailingAnchor constant:-9],
        [label.centerYAnchor constraintEqualToAnchor:view.centerYAnchor]
    ]];
    return view;
}

- (UIImageView *)iconBlockWithColor:(UIColor *)color size:(CGFloat)size radius:(CGFloat)radius {
    UIImageView *view = [UIImageView new];
    view.translatesAutoresizingMaskIntoConstraints = NO;
    view.backgroundColor = [color colorWithAlphaComponent:0.16];
    view.layer.cornerRadius = radius;
    view.clipsToBounds = YES;
    return view;
}

- (void)applyPaddedImageNamed:(NSString *)imageName toImageView:(UIImageView *)imageView canvasSize:(CGFloat)canvasSize iconSize:(CGFloat)iconSize {
    UIImage *image = [UIImage imageNamed:imageName];
    if (!image) {
        imageView.image = nil;
        return;
    }
    UIGraphicsImageRendererFormat *format = [UIGraphicsImageRendererFormat defaultFormat];
    format.opaque = NO;
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(canvasSize, canvasSize) format:format];
    UIImage *paddedImage = [renderer imageWithActions:^(__unused UIGraphicsImageRendererContext *context) {
        CGRect rect = CGRectMake((canvasSize - iconSize) / 2.0, (canvasSize - iconSize) / 2.0, iconSize, iconSize);
        [image drawInRect:rect];
    }];
    imageView.image = paddedImage;
}

- (UIColor *)accentForKind:(DetailCardKind)kind {
    if (kind == DetailCardKindSessions) { return [self blue]; }
    if (kind == DetailCardKindFollowUps) { return [self purple]; }
    if (kind == DetailCardKindNotes) { return [self orange]; }
    return [self orange];
}

- (NSString *)titleForKind:(DetailCardKind)kind {
    if (kind == DetailCardKindSessions) { return @"Recent Sessions"; }
    if (kind == DetailCardKindFollowUps) { return @"Recent Check-ins"; }
    if (kind == DetailCardKindNotes) { return @"Notes & Tags"; }
    return @"Training Profile";
}

- (NSString *)titleIconNameForTitle:(NSString *)title {
    if ([title isEqualToString:@"Training Profile"]) { return @"Habit_4"; }
    if ([title isEqualToString:@"Recent Sessions"]) { return @"Habit_6"; }
    if ([title isEqualToString:@"Recent Check-ins"]) { return @"Habit_5"; }
    if ([title isEqualToString:@"Notes & Tags"]) { return @"Habit_7"; }
    return @"Habit_1";
}

- (NSString *)goalIconNameForGoal:(NSString *)goal {
    if ([goal containsString:@"Fat"]) { return @"Bike_1"; }
    if ([goal containsString:@"Muscle"]) { return @"Bike_2"; }
    if ([goal containsString:@"Body"]) { return @"Bike_3"; }
    if ([goal containsString:@"Posture"]) { return @"Bike_4"; }
    if ([goal containsString:@"Strength"]) { return @"Bike_5"; }
    return @"Bike_1";
}

- (UIColor *)goalColorForGoal:(NSString *)goal {
    if ([goal containsString:@"Fat"]) { return [UIColor colorWithRed:1.00 green:0.23 blue:0.23 alpha:1.0]; }
    if ([goal containsString:@"Muscle"]) { return [self blue]; }
    if ([goal containsString:@"Body"]) { return [self purple]; }
    if ([goal containsString:@"Posture"]) { return [self orange]; }
    if ([goal containsString:@"Strength"]) { return [self green]; }
    return [self blue];
}

- (NSString *)frequencyIconNameForText:(NSString *)text {
    if ([text containsString:@"1x"]) { return @"Mat_1"; }
    if ([text containsString:@"2x"]) { return @"Mat_2"; }
    if ([text containsString:@"3x"]) { return @"Mat_3"; }
    return @"Mat_4";
}

- (UIColor *)frequencyColorForText:(NSString *)text {
    if ([text containsString:@"1x"]) { return [self purple]; }
    if ([text containsString:@"2x"]) { return [self blue]; }
    if ([text containsString:@"3x"]) { return [self green]; }
    return [self orange];
}

- (NSString *)sessionThemeIconName:(NSString *)theme {
    if ([theme containsString:@"Lower"]) { return @"Deficit_1"; }
    if ([theme containsString:@"Upper"]) { return @"Deficit_2"; }
    if ([theme containsString:@"Core"]) { return @"Deficit_3"; }
    if ([theme containsString:@"Stretch"]) { return @"Deficit_4"; }
    if ([theme containsString:@"Trial"]) { return @"Deficit_5"; }
    return @"Deficit_1";
}

- (NSString *)sessionStatusIconName:(NSString *)status {
    if ([status isEqualToString:@"scheduled"]) { return @"Bench_1"; }
    if ([status isEqualToString:@"completed"]) { return @"Bench_2"; }
    if ([status isEqualToString:@"cancelled"]) { return @"Bench_3"; }
    return @"Bench_1";
}

- (UIColor *)sessionStatusColor:(NSString *)status {
    if ([status isEqualToString:@"completed"]) { return [self green]; }
    if ([status isEqualToString:@"cancelled"]) { return [UIColor colorWithRed:1.0 green:0.23 blue:0.23 alpha:1.0]; }
    return [self orange];
}

- (NSString *)checkInIconName:(NSString *)type {
    if ([type containsString:@"renewal"]) { return @"Sled_2"; }
    if ([type containsString:@"training"]) { return @"Sled_1"; }
    if ([type containsString:@"noRecent"]) { return @"Sled_3"; }
    return @"Sled_1";
}

- (NSString *)statusIconName:(NSString *)status {
    if ([status containsString:@"Completed"] || [status containsString:@"Scheduled"] || [status containsString:@"Pending"]) { return @"Sled_1"; }
    if ([status containsString:@"Need"]) { return @"Sled_2"; }
    return @"Sled_3";
}

- (NSString *)checkInResultTitle:(NSString *)result {
    if ([result isEqualToString:@"contacted"]) { return @"Contacted"; }
    if ([result isEqualToString:@"needContinue"]) { return @"Need Continue"; }
    if ([result isEqualToString:@"notNow"] || [result isEqualToString:@"closed"]) { return @"Not Now"; }
    return [CoachoryUI coachoryDisplayNameForCode:result];
}

- (NSString *)checkInResultIconName:(NSString *)result {
    if ([result isEqualToString:@"contacted"]) { return @"Sled_1"; }
    if ([result isEqualToString:@"needContinue"]) { return @"Sled_2"; }
    if ([result isEqualToString:@"notNow"] || [result isEqualToString:@"closed"]) { return @"Sled_3"; }
    return @"Sled_2";
}

- (UIColor *)checkInResultColor:(NSString *)result {
    if ([result isEqualToString:@"contacted"]) { return [self green]; }
    if ([result isEqualToString:@"needContinue"]) { return [self purple]; }
    if ([result isEqualToString:@"notNow"] || [result isEqualToString:@"closed"]) { return [UIColor colorWithRed:1.0 green:0.23 blue:0.23 alpha:1.0]; }
    return [self purple];
}

- (NSString *)tagIconName:(NSString *)text {
    if ([text containsString:@"High"] || [text containsString:@"Value"]) { return @"Calendar_1"; }
    if ([text containsString:@"Encouragement"]) { return @"Calendar_3"; }
    if ([text containsString:@"Renewal"]) { return @"Calendar_4"; }
    return @"Calendar_2";
}

- (UIColor *)tagColorForText:(NSString *)text {
    if ([text containsString:@"High Intent"]) { return [self green]; }
    if ([text containsString:@"High Value"]) { return [self blue]; }
    if ([text containsString:@"Encouragement"]) { return [self purple]; }
    if ([text containsString:@"Renewal"]) { return [self orange]; }
    return [self purple];
}

- (UIColor *)blue { return [UIColor colorWithRed:0.08 green:0.47 blue:1.0 alpha:1.0]; }
- (UIColor *)green { return [UIColor colorWithRed:0.10 green:0.73 blue:0.44 alpha:1.0]; }
- (UIColor *)orange { return [UIColor colorWithRed:1.00 green:0.48 blue:0.10 alpha:1.0]; }
- (UIColor *)purple { return [UIColor colorWithRed:0.48 green:0.30 blue:1.0 alpha:1.0]; }

@end

@interface ClientDetailController ()
@property (nonatomic) NSString *clientId;
@end

@implementation ClientDetailController

- (instancetype)initWithClientId:(NSString *)clientId {
    self = [super initWithStyle:UITableViewStylePlain];
    if (self) { _clientId = clientId; }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"";
    self.view.backgroundColor = UIColor.clearColor;
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.backgroundView = [AppBackground new];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.showsVerticalScrollIndicator = NO;
    self.tableView.contentInset = UIEdgeInsetsMake(0, 0, 24, 0);
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 170;
    [self.tableView registerClass:DetailCardCell.class forCellReuseIdentifier:@"detailCard"];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(reload) name:CoachoryLedgerDidPulseNotification object:nil];
    [self rebuildHeader];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

- (void)reload {
    [self rebuildHeader];
    [self.tableView reloadData];
}

- (NSMutableDictionary *)client { return [[RosterVault sharedVault] rosterClientWithId:self.clientId]; }
- (NSMutableDictionary *)package { return [[RosterVault sharedVault] activeSessionBankForClientId:self.clientId]; }

- (void)editClient {
    ClientEditController *edit = [[ClientEditController alloc] initWithClientId:self.clientId];
    [self.navigationController pushViewController:edit animated:YES];
}

- (void)goBack {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)rebuildHeader {
    NSDictionary *client = [self client];
    NSDictionary *package = [self package] ?: @{};
    if (!client) { return; }
    
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 301)];
    header.backgroundColor = UIColor.clearColor;
    
    UIButton *backButton = [self headerButtonWithImage:@"chevron.left"];
    [backButton addTarget:self action:@selector(goBack) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:backButton];
    
    UILabel *pageTitle = [self label:@"Client Detail" size:24 weight:UIFontWeightSemibold color:[CoachoryUI inkColor]];
    [header addSubview:pageTitle];
    
    UIButton *moreButton = [self headerButtonWithImage:@"ellipsis"];
    [moreButton addTarget:self action:@selector(editClient) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:moreButton];
    
    GlassCard *card = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(14, 13, 14, 13)];
    card.cardCornerRadius = 16;
    [header addSubview:card];
    
    UIImageView *avatar = [UIImageView new];
    avatar.translatesAutoresizingMaskIntoConstraints = NO;
    avatar.image = [self avatarImageForClient:client] ?: [UIImage imageNamed:@"Intake"];
    avatar.backgroundColor = [UIColor colorWithRed:0.89 green:0.92 blue:1.0 alpha:0.88];
    avatar.layer.cornerRadius = 32;
    avatar.layer.borderWidth = 2;
    avatar.layer.borderColor = UIColor.whiteColor.CGColor;
    avatar.clipsToBounds = YES;
    avatar.contentMode = UIViewContentModeScaleAspectFill;
    [card.contentView addSubview:avatar];
    
    UILabel *name = [self label:client[@"name"] ?: @"Client" size:20 weight:UIFontWeightSemibold color:[CoachoryUI inkColor]];
    [card.contentView addSubview:name];
    
    StatusPill *status = [[StatusPill alloc] initWithLabel:[CoachoryUI coachoryDisplayNameForCode:client[@"status"]] variant:[self statusVariantForClient:client] icon:nil];
    status.compact = YES;
    status.roundedCompact = YES;
    [card.contentView addSubview:status];
    
    NSArray *tags = [client[@"tags"] isKindOfClass:NSArray.class] ? client[@"tags"] : @[];
    NSString *primaryTag = tags.firstObject;
    UIView *tag = nil;
    if (primaryTag.length > 0) {
        UIColor *tagColor = [self tagColorForText:primaryTag];
        tag = [self iconPill:primaryTag color:tagColor fill:[tagColor colorWithAlphaComponent:0.12]];
        [card.contentView addSubview:tag];
    }
    
    NSMutableArray<NSString *> *metaParts = [NSMutableArray arrayWithArray:@[
        [NSString stringWithFormat:@"Gender: %@", [client[@"gender"] length] ? client[@"gender"] : @"-"],
        [NSString stringWithFormat:@"Age: %@", [client[@"age"] integerValue] > 0 ? [NSString stringWithFormat:@"%@", client[@"age"]] : @"-"]
    ]];
    if ([client[@"goal"] length]) { [metaParts addObject:client[@"goal"]]; }
    UILabel *meta = [self label:[metaParts componentsJoinedByString:@"  ·  "] size:12 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    [card.contentView addSubview:meta];
    
    UIView *divider = [UIView new];
    divider.translatesAutoresizingMaskIntoConstraints = NO;
    divider.backgroundColor = [UIColor colorWithRed:0.78 green:0.82 blue:0.94 alpha:0.65];
    [card.contentView addSubview:divider];
    
    NSArray *metricTitles = @[@"Total Sessions", @"Used", @"Remaining", @"Expires On"];
    NSArray *metricValues = @[
        [NSString stringWithFormat:@"%@", package[@"totalSessions"] ?: @0],
        [NSString stringWithFormat:@"%@", package[@"usedSessions"] ?: @0],
        [NSString stringWithFormat:@"%@", package[@"remainingSessions"] ?: @0],
        [CoachoryUI compactDate:package[@"expireDate"]]
    ];
    NSArray *metricColors = @[[self blue], [self green], [self orange], [self purple]];
    NSMutableArray *metricViews = [NSMutableArray array];
    for (NSInteger index = 0; index < metricTitles.count; index++) {
        UIView *metric = [self metricBlockWithTitle:metricTitles[index] value:metricValues[index] color:metricColors[index]];
        [card.contentView addSubview:metric];
        [metricViews addObject:metric];
    }
    
    [NSLayoutConstraint activateConstraints:@[
        [backButton.leadingAnchor constraintEqualToAnchor:header.leadingAnchor constant:12],
        [backButton.topAnchor constraintEqualToAnchor:header.topAnchor constant:24],
        [backButton.widthAnchor constraintEqualToConstant:36],
        [backButton.heightAnchor constraintEqualToConstant:36],
        [pageTitle.leadingAnchor constraintEqualToAnchor:backButton.trailingAnchor constant:14],
        [pageTitle.centerYAnchor constraintEqualToAnchor:backButton.centerYAnchor],
        [moreButton.trailingAnchor constraintEqualToAnchor:header.trailingAnchor constant:-12],
        [moreButton.centerYAnchor constraintEqualToAnchor:backButton.centerYAnchor],
        [moreButton.widthAnchor constraintEqualToConstant:36],
        [moreButton.heightAnchor constraintEqualToConstant:36],
        [card.topAnchor constraintEqualToAnchor:header.topAnchor constant:74],
        [card.leadingAnchor constraintEqualToAnchor:header.leadingAnchor constant:12],
        [card.trailingAnchor constraintEqualToAnchor:header.trailingAnchor constant:-12],
        [card.bottomAnchor constraintEqualToAnchor:header.bottomAnchor constant:-8],
        [avatar.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [avatar.topAnchor constraintEqualToAnchor:card.contentView.topAnchor],
        [avatar.widthAnchor constraintEqualToConstant:64],
        [avatar.heightAnchor constraintEqualToConstant:64],
        [name.leadingAnchor constraintEqualToAnchor:avatar.trailingAnchor constant:14],
        [name.topAnchor constraintEqualToAnchor:avatar.topAnchor],
        [status.leadingAnchor constraintEqualToAnchor:name.trailingAnchor constant:8],
        [status.centerYAnchor constraintEqualToAnchor:name.centerYAnchor],
        [meta.leadingAnchor constraintEqualToAnchor:name.leadingAnchor],
        [meta.trailingAnchor constraintLessThanOrEqualToAnchor:card.contentView.trailingAnchor],
        [divider.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [divider.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [divider.topAnchor constraintEqualToAnchor:meta.bottomAnchor constant:14],
        [divider.heightAnchor constraintEqualToConstant:0.5]
    ]];
    if (tag) {
        [NSLayoutConstraint activateConstraints:@[
            [tag.leadingAnchor constraintEqualToAnchor:name.leadingAnchor],
            [tag.topAnchor constraintEqualToAnchor:name.bottomAnchor constant:5],
            [meta.topAnchor constraintEqualToAnchor:tag.bottomAnchor constant:5]
        ]];
    } else {
        [meta.topAnchor constraintEqualToAnchor:name.bottomAnchor constant:5].active = YES;
    }
    
    UIView *previousMetric = nil;
    UIView *firstMetric = nil;
    for (NSInteger index = 0; index < metricViews.count; index++) {
        UIView *metric = metricViews[index];
        [NSLayoutConstraint activateConstraints:@[
            [metric.topAnchor constraintEqualToAnchor:divider.bottomAnchor constant:10],
            [metric.heightAnchor constraintEqualToConstant:96]
        ]];
        if (previousMetric) {
            [metric.leadingAnchor constraintEqualToAnchor:previousMetric.trailingAnchor constant:10].active = YES;
            [metric.widthAnchor constraintEqualToAnchor:firstMetric.widthAnchor].active = YES;
        } else {
            [metric.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor].active = YES;
            firstMetric = metric;
        }
        if (index == metricViews.count - 1) {
            [metric.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor].active = YES;
        }
        previousMetric = metric;
    }
    
    self.tableView.tableHeaderView = header;
}

- (UIButton *)headerButtonWithImage:(NSString *)name {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    button.backgroundColor = [UIColor colorWithWhite:1 alpha:0.72];
    button.layer.cornerRadius = 10;
    BOOL isBack = [name isEqualToString:@"chevron.left"];
    UIImage *image = isBack ? [UIImage imageNamed:@"Stamina"] : [UIImage systemImageNamed:name];
    [button setImage:[image imageWithRenderingMode:isBack ? UIImageRenderingModeAlwaysOriginal : UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    button.imageView.contentMode = UIViewContentModeScaleAspectFit;
    CGSize size = isBack ? CGSizeMake(28, 28) : CGSizeMake(20, 20);
    [button.imageView.widthAnchor constraintEqualToConstant:size.width].active = YES;
    [button.imageView.heightAnchor constraintEqualToConstant:size.height].active = YES;
    return button;
}

- (UIView *)metricBlockWithTitle:(NSString *)title value:(NSString *)value color:(UIColor *)color {
    UIView *view = [UIView new];
    view.translatesAutoresizingMaskIntoConstraints = NO;
    view.backgroundColor = [color colorWithAlphaComponent:0.07];
    view.layer.cornerRadius = 13;
    view.layer.cornerCurve = kCACornerCurveContinuous;
    UIImageView *icon = [self iconBlockWithColor:color size:24 radius:12];
    icon.image = [UIImage imageNamed:[self metricIconNameForTitle:title]];
    icon.backgroundColor = UIColor.clearColor;
    icon.layer.cornerRadius = 0;
    icon.contentMode = UIViewContentModeScaleAspectFit;
    UILabel *titleLabel = [self label:title size:8 weight:UIFontWeightRegular color:[CoachoryUI mutedInkColor]];
    UILabel *valueLabel = [self label:value.length ? value : @"--" size:15 weight:UIFontWeightSemibold color:color];
    valueLabel.textAlignment = NSTextAlignmentCenter;
    valueLabel.backgroundColor = [UIColor colorWithWhite:1 alpha:0.58];
    valueLabel.layer.cornerRadius = 11;
    valueLabel.layer.masksToBounds = YES;
    valueLabel.adjustsFontSizeToFitWidth = YES;
    valueLabel.minimumScaleFactor = 0.65;
    [view addSubview:icon];
    [view addSubview:titleLabel];
    [view addSubview:valueLabel];
    [NSLayoutConstraint activateConstraints:@[
        [icon.centerXAnchor constraintEqualToAnchor:view.centerXAnchor],
        [icon.topAnchor constraintEqualToAnchor:view.topAnchor constant:7],
        [icon.widthAnchor constraintEqualToConstant:24],
        [icon.heightAnchor constraintEqualToConstant:24],
        [titleLabel.centerXAnchor constraintEqualToAnchor:view.centerXAnchor],
        [titleLabel.topAnchor constraintEqualToAnchor:icon.bottomAnchor constant:5],
        [titleLabel.widthAnchor constraintLessThanOrEqualToAnchor:view.widthAnchor constant:-8],
        [valueLabel.centerXAnchor constraintEqualToAnchor:view.centerXAnchor],
        [valueLabel.topAnchor constraintEqualToAnchor:titleLabel.bottomAnchor constant:10],
        [valueLabel.widthAnchor constraintEqualToAnchor:view.widthAnchor constant:-18],
        [valueLabel.heightAnchor constraintEqualToConstant:22],
        [valueLabel.bottomAnchor constraintLessThanOrEqualToAnchor:view.bottomAnchor constant:-7]
    ]];
    return view;
}

- (UILabel *)label:(NSString *)text size:(CGFloat)size weight:(UIFontWeight)weight color:(UIColor *)color {
    UILabel *label = [UILabel new];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.text = text ?: @"";
    label.font = [UIFont systemFontOfSize:size weight:weight];
    label.textColor = color;
    return label;
}

- (UILabel *)pill:(NSString *)text color:(UIColor *)color fill:(UIColor *)fill {
    UILabel *label = [self label:text.length ? text : @"--" size:11 weight:UIFontWeightRegular color:color];
    label.backgroundColor = fill;
    label.textAlignment = NSTextAlignmentCenter;
    label.layer.cornerRadius = 11;
    label.layer.masksToBounds = YES;
    [label.heightAnchor constraintEqualToConstant:22].active = YES;
    [label.widthAnchor constraintGreaterThanOrEqualToConstant:62].active = YES;
    return label;
}

- (UIView *)iconPill:(NSString *)text color:(UIColor *)color fill:(UIColor *)fill {
    UIView *view = [UIView new];
    view.translatesAutoresizingMaskIntoConstraints = NO;
    view.backgroundColor = fill;
    view.layer.cornerRadius = 11;
    view.layer.masksToBounds = YES;
    
    UIImageView *icon = [UIImageView new];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.image = [UIImage imageNamed:[self iconPillImageNameForText:text]];
    icon.backgroundColor = icon.image ? UIColor.clearColor : [color colorWithAlphaComponent:0.22];
    icon.layer.cornerRadius = icon.image ? 0 : 3;
    icon.contentMode = UIViewContentModeScaleAspectFit;
    icon.clipsToBounds = YES;
    [view addSubview:icon];
    
    UILabel *label = [self label:text.length ? text : @"--" size:11 weight:UIFontWeightRegular color:color];
    [view addSubview:label];
    
    [NSLayoutConstraint activateConstraints:@[
        [view.heightAnchor constraintEqualToConstant:22],
        [view.widthAnchor constraintGreaterThanOrEqualToConstant:78],
        [icon.leadingAnchor constraintEqualToAnchor:view.leadingAnchor constant:9],
        [icon.centerYAnchor constraintEqualToAnchor:view.centerYAnchor],
        [icon.widthAnchor constraintEqualToConstant:12],
        [icon.heightAnchor constraintEqualToConstant:12],
        [label.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:7],
        [label.trailingAnchor constraintEqualToAnchor:view.trailingAnchor constant:-10],
        [label.centerYAnchor constraintEqualToAnchor:view.centerYAnchor]
    ]];
    return view;
}

- (UIImageView *)iconBlockWithColor:(UIColor *)color size:(CGFloat)size radius:(CGFloat)radius {
    UIImageView *view = [UIImageView new];
    view.translatesAutoresizingMaskIntoConstraints = NO;
    view.backgroundColor = [color colorWithAlphaComponent:0.16];
    view.layer.cornerRadius = radius;
    view.clipsToBounds = YES;
    return view;
}

- (NSString *)metricIconNameForTitle:(NSString *)title {
    if ([title containsString:@"Total"]) { return @"Cardio_1"; }
    if ([title containsString:@"Used"]) { return @"Cardio_2"; }
    if ([title containsString:@"Remaining"]) { return @"Cardio_3"; }
    if ([title containsString:@"Expires"]) { return @"Cardio_4"; }
    return @"Cardio_1";
}

- (UIImage *)avatarImageForClient:(NSDictionary *)client {
    NSString *fileName = client[@"avatarFile"];
    if (!fileName.length) { return nil; }
    NSString *documents = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    NSString *path = [[documents stringByAppendingPathComponent:@"CoachoryClientPortraits"] stringByAppendingPathComponent:fileName];
    UIImage *coachoryPortrait = [UIImage imageWithContentsOfFile:path];
    if (coachoryPortrait) { return coachoryPortrait; }
    NSString *legacyPath = [[documents stringByAppendingPathComponent:@"ClientAvatars"] stringByAppendingPathComponent:fileName];
    return [UIImage imageWithContentsOfFile:legacyPath];
}

- (NSString *)iconPillImageNameForText:(NSString *)text {
    if ([text containsString:@"Low"]) { return @"Calendar_4"; }
    if ([text containsString:@"High"]) { return @"Calendar_1"; }
    if ([text containsString:@"Value"]) { return @"Calendar_2"; }
    if ([text containsString:@"Recent"]) { return @"Calendar_3"; }
    return @"Calendar_3";
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 4; }
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return 1; }
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewAutomaticDimension;
}

- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) { return 150; }
    if (indexPath.section == 1) { return 120; }
    if (indexPath.section == 2) { return 130; }
    return 150;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    DetailCardCell *cell = [tableView dequeueReusableCellWithIdentifier:@"detailCard" forIndexPath:indexPath];
    DetailCardKind kind = indexPath.section == 0 ? DetailCardKindProfile : (indexPath.section == 1 ? DetailCardKindSessions : (indexPath.section == 2 ? DetailCardKindFollowUps : DetailCardKindNotes));
    NSDictionary *client = [self client] ?: @{};
    NSDictionary *package = [self package] ?: @{};
    NSArray *risks = [[RosterVault sharedVault] coachoryRiskLabelsForClient:client];
    [cell configureWithKind:kind client:client package:package sessions:[self sessions] followUps:[self followUps] risks:risks];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 1) {
        [self.navigationController pushViewController:[[BalanceTrailController alloc] initWithClientId:self.clientId] animated:YES];
    }
}

- (NSArray *)sessions {
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"clientId == %@", self.clientId];
    return [[RosterVault sharedVault].sessions filteredArrayUsingPredicate:predicate];
}

- (NSArray *)followUps {
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"clientId == %@", self.clientId];
    return [[RosterVault sharedVault].followUps filteredArrayUsingPredicate:predicate];
}

- (UIColor *)tagColorForText:(NSString *)text {
    if ([text containsString:@"High Intent"]) { return [self green]; }
    if ([text containsString:@"High Value"]) { return [self blue]; }
    if ([text containsString:@"Encouragement"]) { return [self purple]; }
    if ([text containsString:@"Renewal"]) { return [self orange]; }
    return [self purple];
}

- (UIColor *)blue { return [UIColor colorWithRed:0.08 green:0.47 blue:1.0 alpha:1.0]; }
- (UIColor *)green { return [UIColor colorWithRed:0.10 green:0.73 blue:0.44 alpha:1.0]; }
- (UIColor *)orange { return [UIColor colorWithRed:1.00 green:0.48 blue:0.10 alpha:1.0]; }
- (UIColor *)purple { return [UIColor colorWithRed:0.48 green:0.30 blue:1.0 alpha:1.0]; }

- (StatusPillVariant)statusVariantForClient:(NSDictionary *)client {
    NSString *status = client[@"status"];
    if ([status isEqualToString:@"trial"]) { return StatusPillVariantPurple; }
    if ([status isEqualToString:@"paused"]) { return StatusPillVariantOrange; }
    if ([status isEqualToString:@"new"]) { return StatusPillVariantBlue; }
    return StatusPillVariantGreen;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
