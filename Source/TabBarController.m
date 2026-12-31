#import "TabBarController.h"
#import "MainViewController.h"
#import "AppStyle.h"

@implementation TabBarController

- (void)viewDidLoad {
    [super viewDidLoad];

    NSArray *titles = @[
        @"Playlists",
        @"Artists",
        @"Albums",
        @"Songs",
        @"More"
    ];

    NSArray *systemItems = @[
        @(UITabBarSystemItemFavorites),
        @(UITabBarSystemItemContacts),
        @(UITabBarSystemItemDownloads),
        @(UITabBarSystemItemMostRecent),
        @(UITabBarSystemItemMore)
    ];

    NSMutableArray *controllers = [NSMutableArray array];

    for (NSUInteger i = 0; i < titles.count; i++) {

        MainViewController *screen = [[MainViewController alloc] init];
        screen.sectionName = titles[i];

        UINavigationController *navigation =
            [[UINavigationController alloc] initWithRootViewController:screen];

        [AppStyle applyNavigationStyle:navigation];

        UITabBarItem *item = [[UITabBarItem alloc]
            initWithTabBarSystemItem:[systemItems[i] integerValue]
            tag:i];

        item.title = titles[i];
        navigation.tabBarItem = item;

        [controllers addObject:navigation];
    }

    self.viewControllers = controllers;
    self.selectedIndex = 3;

    self.tabBar.tintColor =
        [UIColor colorWithRed:0.10 green:0.38 blue:0.72 alpha:1.0];

    self.tabBar.barStyle = UIBarStyleDefault;
}

@end
