#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface CoachoryUI : NSObject
+ (UITableViewCell *)valueCellInTableView:(UITableView *)tableView title:(NSString *)title value:(NSString *)value;
+ (NSString *)coachoryDisplayNameForCode:(NSString *)code;
+ (UIColor *)colorForPriority:(NSString *)priority;
+ (UIColor *)inkColor;
+ (UIColor *)mutedInkColor;
+ (UIColor *)panelColor;
+ (UILabel *)pillWithText:(NSString *)text textColor:(UIColor *)textColor fillColor:(UIColor *)fillColor;
+ (UIView *)avatarForName:(NSString *)name accentColor:(UIColor *)accentColor;
+ (UIView *)avatarForName:(NSString *)name accentColor:(UIColor *)accentColor size:(CGFloat)size;
+ (NSString *)compactDate:(NSString *)dateString;
+ (UIImageSymbolConfiguration *)symbolConfigWithPointSize:(CGFloat)pointSize weight:(UIImageSymbolWeight)weight;
@end

NS_ASSUME_NONNULL_END
