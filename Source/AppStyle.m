#import "AppStyle.h"

@implementation AppStyle

+ (void)applyNavigationStyle:(UINavigationController *)navigationController {

    UINavigationBar *bar = navigationController.navigationBar;

    bar.barStyle = UIBarStyleBlack;
    bar.translucent = NO;
    bar.tintColor = [UIColor whiteColor];

    [bar setTitleTextAttributes:@{
        NSForegroundColorAttributeName: [UIColor whiteColor],
        NSFontAttributeName: [UIFont boldSystemFontOfSize:20.0]
    }];

    if ([bar respondsToSelector:@selector(setBarTintColor:)]) {
        bar.barTintColor =
            [UIColor colorWithRed:0.12 green:0.34 blue:0.62 alpha:1.0];
    }
}

@end
