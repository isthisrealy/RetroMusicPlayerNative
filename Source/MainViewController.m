#import "MainViewController.h"
#import "MusicLibrary.h"
#import "AudioPlayer.h"
#import "NowPlayingViewController.h"
#import "PlaylistLibrary.h"
#import "PlaylistViewController.h"

@interface MainViewController ()

@property (strong, nonatomic) UITableView *tableView;
@property (strong, nonatomic) UISearchBar *searchBar;
@property (strong, nonatomic) UILabel *emptyLabel;
@property (strong, nonatomic) NSArray *songs;
@property (strong, nonatomic) NSArray *filteredSongs;
@property (strong, nonatomic) NSArray *playlistNames;

@end

@implementation MainViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    if (!self.sectionName) {
        self.sectionName = @"Songs";
    }

    self.title = self.sectionName;
    self.view.backgroundColor = [UIColor whiteColor];

    if ([self.sectionName isEqualToString:@"Songs"]) {
        self.navigationItem.rightBarButtonItem =
            [[UIBarButtonItem alloc]
                initWithTitle:@"Now Playing"
                        style:UIBarButtonItemStylePlain
                       target:self
                       action:@selector(openNowPlaying)];
    } else if ([self.sectionName isEqualToString:@"Playlists"]) {
        self.navigationItem.rightBarButtonItem =
            [[UIBarButtonItem alloc]
                initWithBarButtonSystemItem:UIBarButtonSystemItemAdd
                                     target:self
                                     action:@selector(createPlaylist)];
    }

    self.songs = @[];
    self.filteredSongs = @[];
    self.playlistNames = @[];

    self.tableView = [[UITableView alloc]
        initWithFrame:self.view.bounds
        style:UITableViewStylePlain];

    self.tableView.autoresizingMask =
        UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.rowHeight = 60.0;
    self.tableView.tableFooterView =
        [[UIView alloc] initWithFrame:CGRectZero];

    self.searchBar = [[UISearchBar alloc]
        initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 44)];

    self.searchBar.delegate = self;
    self.searchBar.placeholder = @"Search Music";
    self.tableView.tableHeaderView = self.searchBar;

    [self.view addSubview:self.tableView];

    self.emptyLabel = [[UILabel alloc]
        initWithFrame:CGRectMake(20, 130,
                                 self.view.bounds.size.width - 40, 80)];

    self.emptyLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.emptyLabel.textColor = [UIColor grayColor];
    self.emptyLabel.textAlignment = NSTextAlignmentCenter;
    self.emptyLabel.font = [UIFont systemFontOfSize:16.0];

    [self.view addSubview:self.emptyLabel];

    [self refreshSongs];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self refreshSongs];
}

- (void)refreshSongs {
    if ([self.sectionName isEqualToString:@"Songs"]) {
        [[MusicLibrary sharedLibrary] scanMusicFolder];
        self.songs = [MusicLibrary sharedLibrary].songs;
        self.filteredSongs = self.songs;
        self.emptyLabel.text = @"Your music will appear here.";
        self.searchBar.hidden = NO;
        self.tableView.tableHeaderView = self.searchBar;

    } else if ([self.sectionName isEqualToString:@"Playlists"]) {
        self.playlistNames =
            [PlaylistLibrary sharedLibrary].playlistNames;
        self.emptyLabel.text = @"Create a playlist to get started.";
        self.searchBar.hidden = YES;
        self.tableView.tableHeaderView = nil;

    } else {
        self.songs = @[];
        self.filteredSongs = @[];
        self.playlistNames = @[];
        self.emptyLabel.text = @"Coming soon.";
        self.searchBar.hidden = YES;
        self.tableView.tableHeaderView = nil;
    }

    NSUInteger count =
        [self.sectionName isEqualToString:@"Playlists"] ?
            self.playlistNames.count : self.filteredSongs.count;

    self.emptyLabel.hidden = count > 0;
    self.tableView.hidden = count == 0;

    [self.tableView reloadData];
}

- (NSInteger)tableView:(UITableView *)tableView
 numberOfRowsInSection:(NSInteger)section {

    if ([self.sectionName isEqualToString:@"Playlists"]) {
        return self.playlistNames.count;
    }

    return self.filteredSongs.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView
         cellForRowAtIndexPath:(NSIndexPath *)indexPath {

    static NSString *identifier = @"MusicCell";

    UITableViewCell *cell =
        [tableView dequeueReusableCellWithIdentifier:identifier];

    if (!cell) {
        cell = [[UITableViewCell alloc]
            initWithStyle:UITableViewCellStyleSubtitle
            reuseIdentifier:identifier];
    }

    if ([self.sectionName isEqualToString:@"Playlists"]) {
        NSString *name = self.playlistNames[indexPath.row];

        cell.textLabel.text = name;

        NSUInteger count =
            [[PlaylistLibrary sharedLibrary]
                songsInPlaylist:name].count;

        cell.detailTextLabel.text =
            [NSString stringWithFormat:@"%lu songs", (unsigned long)count];

        cell.accessoryType =
            UITableViewCellAccessoryDisclosureIndicator;

    } else {
        NSString *filename = self.filteredSongs[indexPath.row];

        cell.textLabel.text =
            [filename stringByDeletingPathExtension];

        cell.detailTextLabel.text = @"Local Music";
        cell.accessoryType = UITableViewCellAccessoryNone;
    }

    return cell;
}

- (void)tableView:(UITableView *)tableView
 didSelectRowAtIndexPath:(NSIndexPath *)indexPath {

    [tableView deselectRowAtIndexPath:indexPath animated:YES];

    if ([self.sectionName isEqualToString:@"Playlists"]) {
        NSString *name = self.playlistNames[indexPath.row];

        PlaylistViewController *screen =
            [[PlaylistViewController alloc] initWithPlaylistName:name];

        [self.navigationController pushViewController:screen animated:YES];
        return;
    }

    if (![self.sectionName isEqualToString:@"Songs"]) return;

    NSString *folder = [NSHomeDirectory()
        stringByAppendingPathComponent:@"Documents/RetroMusic/Music"];

    NSMutableArray *paths = [NSMutableArray array];

    for (NSString *filename in self.songs) {
        [paths addObject:[folder stringByAppendingPathComponent:filename]];
    }

    NSString *selectedFilename = self.filteredSongs[indexPath.row];
    NSInteger songIndex = [self.songs indexOfObject:selectedFilename];

    if (songIndex != NSNotFound) {
        [[AudioPlayer sharedPlayer]
            setQueue:paths startingAtIndex:songIndex];
    }
}

- (void)createPlaylist {
    UIAlertController *alert =
        [UIAlertController
            alertControllerWithTitle:@"New Playlist"
                             message:@"Enter a name for your playlist."
                      preferredStyle:UIAlertControllerStyleAlert];

    [alert addTextFieldWithConfigurationHandler:^(UITextField *field) {
        field.placeholder = @"Playlist name";
    }];

    [alert addAction:
        [UIAlertAction actionWithTitle:@"Cancel"
                                 style:UIAlertActionStyleCancel
                               handler:nil]];

    [alert addAction:
        [UIAlertAction actionWithTitle:@"Create"
                                 style:UIAlertActionStyleDefault
                               handler:^(UIAlertAction *action) {

        NSString *name = alert.textFields.firstObject.text;

        [[PlaylistLibrary sharedLibrary] createPlaylist:name];

        [self refreshSongs];
    }]];

    [self presentViewController:alert animated:YES completion:nil];
}

- (void)openNowPlaying {
    NowPlayingViewController *screen =
        [[NowPlayingViewController alloc] init];

    UINavigationController *navigation =
        [[UINavigationController alloc] initWithRootViewController:screen];

    [self presentViewController:navigation animated:YES completion:nil];
}

- (void)searchBar:(UISearchBar *)searchBar
    textDidChange:(NSString *)searchText {

    if (searchText.length == 0) {
        self.filteredSongs = self.songs;
    } else {
        NSPredicate *predicate =
            [NSPredicate predicateWithFormat:
                @"SELF CONTAINS[cd] %@", searchText];

        self.filteredSongs =
            [self.songs filteredArrayUsingPredicate:predicate];
    }

    self.emptyLabel.hidden = self.filteredSongs.count > 0;
    self.tableView.hidden = self.filteredSongs.count == 0;

    [self.tableView reloadData];
}

- (void)tableView:(UITableView *)tableView
 commitEditingStyle:(UITableViewCellEditingStyle)editingStyle
 forRowAtIndexPath:(NSIndexPath *)indexPath {

    if (editingStyle != UITableViewCellEditingStyleDelete) return;

    if ([self.sectionName isEqualToString:@"Playlists"]) {
        NSString *name = self.playlistNames[indexPath.row];

        [[PlaylistLibrary sharedLibrary] deletePlaylist:name];
        [self refreshSongs];
    }
}

@end
