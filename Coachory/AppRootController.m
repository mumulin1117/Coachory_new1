#import "AppRootController.h"
#import "PulseBoardController.h"
#import "AthleteRollController.h"
#import "SessionForgeController.h"
#import "ReachQueueController.h"

@implementation AppRootController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.viewControllers = @[
        [self navWithRoot:[PulseBoardController new] title:@"Coach Hub" image:@"Fatloss_0" selectedImage:@"Fatloss_1"],
        [self navWithRoot:[AthleteRollController new] title:@"Clients" image:@"Bodyfat_0" selectedImage:@"Bodyfat_1"],
        [self navWithRoot:[SessionForgeController new] title:@"Sessions" image:@"Calories_0" selectedImage:@"Calories_1"],
        [self navWithRoot:[ReachQueueController new] title:@"Check-ins" image:@"Macro_0" selectedImage:@"Macro_1"]
    ];
    self.tabBar.tintColor = [UIColor colorWithRed:90.0 / 255.0 green:75.0 / 255.0 blue:255.0 / 255.0 alpha:1.0];
}

- (UINavigationController *)navWithRoot:(UIViewController *)root title:(NSString *)title image:(NSString *)imageName selectedImage:(NSString *)selectedImageName {
    root.title = title;
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:root];
    nav.tabBarItem = [[UITabBarItem alloc] initWithTitle:title image:[UIImage imageNamed:imageName] selectedImage:[UIImage imageNamed:selectedImageName]];
    return nav;
}

@end
