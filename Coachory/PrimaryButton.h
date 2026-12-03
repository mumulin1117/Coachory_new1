#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface PrimaryButton : UIButton

@property (nonatomic, getter=isLoading) BOOL loading;
@property (nonatomic) CGFloat buttonHeight;
@property (nonatomic) CGFloat buttonCornerRadius;

- (instancetype)initWithTitle:(NSString *)title;

@end

NS_ASSUME_NONNULL_END
