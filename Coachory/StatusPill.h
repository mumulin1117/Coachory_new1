#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, StatusPillVariant) {
    StatusPillVariantBlue,
    StatusPillVariantGreen,
    StatusPillVariantOrange,
    StatusPillVariantRed,
    StatusPillVariantPurple,
    StatusPillVariantGray
};

@interface StatusPill : UIView

@property (nonatomic, copy) NSString *label;
@property (nonatomic, nullable) UIImage *icon;
@property (nonatomic) StatusPillVariant variant;
@property (nonatomic, getter=isSelected) BOOL selected;
@property (nonatomic, getter=isCompact) BOOL compact;
@property (nonatomic, getter=isFilterOption) BOOL filterOption;
@property (nonatomic, getter=isRoundedCompact) BOOL roundedCompact;

- (instancetype)initWithLabel:(NSString *)label variant:(StatusPillVariant)variant icon:(nullable UIImage *)icon;

@end

NS_ASSUME_NONNULL_END
