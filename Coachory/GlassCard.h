#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface GlassCard : UIView

@property (nonatomic) UIEdgeInsets contentInsets;
@property (nonatomic) CGFloat cardCornerRadius;
@property (nonatomic) BOOL showsAccentPattern;
@property (nonatomic) BOOL opaqueBackground;
@property (nonatomic, readonly) UIView *contentView;

- (instancetype)initWithContentInsets:(UIEdgeInsets)contentInsets;

@end

NS_ASSUME_NONNULL_END
