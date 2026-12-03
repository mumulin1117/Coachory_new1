#import "CoachoryUI.h"

@implementation CoachoryUI

+ (UITableViewCell *)valueCellInTableView:(UITableView *)tableView title:(NSString *)title value:(NSString *)value {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"value"];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"value"];
    }
    cell.textLabel.text = title;
    cell.detailTextLabel.text = value.length ? value : @"-";
    cell.detailTextLabel.numberOfLines = 2;
    return cell;
}

+ (NSString *)coachoryDisplayNameForCode:(NSString *)code {
    NSDictionary *map = @{
        @"trial": @"Trial", @"new": @"New", @"active": @"Active", @"paused": @"Paused", @"lost": @"Lost",
        @"scheduled": @"Scheduled", @"completed": @"Completed", @"cancelled": @"Cancelled", @"clientLeave": @"Client Leave", @"coachRescheduled": @"Coach Rescheduled", @"noShow": @"No-show",
        @"newPackage": @"New Sessions", @"renewalPackage": @"Session Renewal", @"sessionConsumed": @"Session Used", @"sessionDeduction": @"Session Used", @"manualIncrease": @"Manual Increase", @"manualDeduction": @"Manual Adjustment",
        @"trialFollowUp": @"Trial Check-in", @"renewalFollowUp": @"Session Renewal", @"trainingFeedback": @"Training Check-in", @"noRecentContact": @"No Recent Contact", @"noRecentSession": @"No Recent Session", @"pausedRecall": @"Paused Check-in", @"lostClientRecall": @"Lost Client Check-in", @"regularCheckIn": @"Regular Check-in",
        @"pending": @"Pending", @"contacted": @"Contacted", @"noReply": @"No Reply", @"needContinue": @"Need Continue", @"closed": @"Closed",
        @"high": @"High", @"medium": @"Medium", @"low": @"Low",
        @"phone": @"Phone", @"sms": @"SMS", @"inPerson": @"In Person", @"other": @"Other"
    };
    return map[code] ?: code ?: @"";
}

+ (UIColor *)colorForPriority:(NSString *)priority {
    if ([priority isEqualToString:@"high"]) { return UIColor.systemRedColor; }
    if ([priority isEqualToString:@"medium"]) { return UIColor.systemOrangeColor; }
    return UIColor.systemGrayColor;
}

+ (UIColor *)inkColor {
    return [UIColor colorWithRed:0.02 green:0.12 blue:0.36 alpha:1.0];
}

+ (UIColor *)mutedInkColor {
    return [UIColor colorWithRed:0.42 green:0.49 blue:0.66 alpha:1.0];
}

+ (UIColor *)panelColor {
    return [UIColor colorWithWhite:1.0 alpha:0.76];
}

+ (UILabel *)pillWithText:(NSString *)text textColor:(UIColor *)textColor fillColor:(UIColor *)fillColor {
    UILabel *label = [UILabel new];
    label.text = text;
    label.textColor = textColor;
    label.backgroundColor = fillColor;
    label.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    label.textAlignment = NSTextAlignmentCenter;
    label.layer.cornerRadius = 16;
    label.layer.masksToBounds = YES;
    label.translatesAutoresizingMaskIntoConstraints = NO;
    [label.heightAnchor constraintEqualToConstant:32].active = YES;
    return label;
}

+ (UIView *)avatarForName:(NSString *)name accentColor:(UIColor *)accentColor {
    return [self avatarForName:name accentColor:accentColor size:68];
}

+ (UIView *)avatarForName:(NSString *)name accentColor:(UIColor *)accentColor size:(CGFloat)size {
    UIView *container = [UIView new];
    container.translatesAutoresizingMaskIntoConstraints = NO;
    container.backgroundColor = [UIColor colorWithWhite:1 alpha:0.75];
    container.layer.cornerRadius = size / 2;
    container.layer.shadowColor = UIColor.whiteColor.CGColor;
    container.layer.shadowOpacity = 0.9;
    container.layer.shadowRadius = 10;
    container.layer.shadowOffset = CGSizeMake(0, 4);
    
    UILabel *label = [UILabel new];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.textAlignment = NSTextAlignmentCenter;
    label.textColor = [self inkColor];
    label.font = [UIFont systemFontOfSize:size * 0.35 weight:UIFontWeightBold];
    NSArray *parts = [name componentsSeparatedByString:@" "];
    NSMutableString *initials = [NSMutableString string];
    for (NSString *part in parts) {
        if (part.length > 0 && initials.length < 2) {
            [initials appendString:[[part substringToIndex:1] uppercaseString]];
        }
    }
    label.text = initials.length ? initials : @"学";
    [container addSubview:label];
    
    UIView *dot = [UIView new];
    dot.translatesAutoresizingMaskIntoConstraints = NO;
    dot.backgroundColor = accentColor;
    CGFloat dotSize = MAX(10, size * 0.18);
    dot.layer.cornerRadius = dotSize / 2;
    dot.layer.borderColor = UIColor.whiteColor.CGColor;
    dot.layer.borderWidth = 2;
    [container addSubview:dot];
    
    [NSLayoutConstraint activateConstraints:@[
        [container.widthAnchor constraintEqualToConstant:size],
        [container.heightAnchor constraintEqualToConstant:size],
        [label.centerXAnchor constraintEqualToAnchor:container.centerXAnchor],
        [label.centerYAnchor constraintEqualToAnchor:container.centerYAnchor],
        [dot.widthAnchor constraintEqualToConstant:dotSize],
        [dot.heightAnchor constraintEqualToConstant:dotSize],
        [dot.trailingAnchor constraintEqualToAnchor:container.trailingAnchor constant:-3],
        [dot.bottomAnchor constraintEqualToAnchor:container.bottomAnchor constant:-5]
    ]];
    return container;
}

+ (NSString *)compactDate:(NSString *)dateString {
    if (dateString.length == 0) { return @"--"; }
    NSDateFormatter *input = [NSDateFormatter new];
    input.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    input.dateFormat = @"yyyy-MM-dd";
    NSDate *date = [input dateFromString:dateString];
    if (!date) { return dateString.length ? dateString : @"--"; }
    NSDateFormatter *output = [NSDateFormatter new];
    output.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    output.dateFormat = @"MMM dd";
    return [output stringFromDate:date];
}

+ (UIImageSymbolConfiguration *)symbolConfigWithPointSize:(CGFloat)pointSize weight:(UIImageSymbolWeight)weight {
    return [UIImageSymbolConfiguration configurationWithPointSize:pointSize weight:weight];
}

@end
