#import <UIKit/UIKit.h>
#import "StatusPill.h"

NS_ASSUME_NONNULL_BEGIN

@interface MetricItem : UIView

@property (nonatomic, copy) NSString *label;
@property (nonatomic, copy) NSString *value;
@property (nonatomic, copy, nullable) NSString *subtitle;
@property (nonatomic, nullable) UIImage *icon;
@property (nonatomic) StatusPillVariant variant;

- (instancetype)initWithIcon:(nullable UIImage *)icon label:(NSString *)label value:(NSString *)value variant:(StatusPillVariant)variant subtitle:(nullable NSString *)subtitle;

@end

NS_ASSUME_NONNULL_END
