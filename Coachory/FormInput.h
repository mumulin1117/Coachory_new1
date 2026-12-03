#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, FormInputStyle) {
    FormInputStyleText,
    FormInputStyleSelect
};

@interface FormInput : UIView

@property (nonatomic, readonly) UITextField *textField;
@property (nonatomic, copy) NSString *label;
@property (nonatomic, copy) NSString *placeholder;
@property (nonatomic, nullable) UIImage *leadingIcon;
@property (nonatomic) FormInputStyle inputStyle;

- (instancetype)initWithLabel:(NSString *)label placeholder:(NSString *)placeholder style:(FormInputStyle)style;

@end

NS_ASSUME_NONNULL_END
