#import "PlaylistViewController.h"
#import "PlaylistLibrary.h"
#import "MusicLibrary.h"
#import "AudioPlayer.h"

@interface PlaylistViewController () <UITableViewDataSource, UITableViewDelegate>

@property (nonatomic, copy) NSString *playlistName;
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) NSArray *songs;

@end

@implementation PlaylistViewController

- (instancetype)initWithPlaylistName:(NSString *)name {
    self = [super init];

    if (self) {
        _playlistName = [name copy];
    }

    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];

    self.title = self.playlistName;
    self.view.backgroundColor = [UIColor whiteColor];

    UIBarButtonItem *addButton =
        [[UIBarButtonItem alloc]
            initWithBarButtonSystemItem:UIBarButtonSystemItemAdd
                                 target:self
                                 action:@selector(addSong)];

    UIBarButtonItem *renameButton =
        [[UIBarButtonItem alloc]
            initWithTitle:@"Rename"
                    style:UIBarButtonItemStylePlain
                   target:self
                   action:@selector(renamePlaylist)];

    self.navigationItem.rightBarButtonItems =
        @[addButton, renameButton];

    self.tableView = [[UITableView alloc]
        initWithFrame:self.view.bounds
        style:UITableViewStylePlain];

    self.tableView.autoresizingMask =
        UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.rowHeight = 60;
    self.tableView.tableFooterView =
        [[UIView alloc] initWithFrame:CGRectZero];

    [self.view addSubview:self.tableView];

    [self refreshSongs];
}

- (void)refreshSongs {
    self.songs =
        [[PlaylistLibrary sharedLibrary]
            songsInPlaylist:self.playlistName];

    [self.tableView reloadData];
}

- (NSInteger)tableView:(UITableView *)tableView
 numberOfRowsInSection:(NSInteger)section {
    return self.songs.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView
         cellForRowAtIndexPath:(NSIndexPath *)indexPath {

    static NSString *identifier = @"PlaylistSongCell";

    UITableViewCell *cell =
        [tableView dequeueReusableCellWithIdentifier:identifier];

    if (!cell) {
        cell = [[UITableViewCell alloc]
            initWithStyle:UITableViewCellStyleSubtitle
            reuseIdentifier:identifier];
    }

    NSString *filename = self.songs[indexPath.row];

    cell.textLabel.text =
        [filename stringByDeletingPathExtension];

    cell.detailTextLabel.text = @"Local Music";
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;

    return cell;
}

- (void)tableView:(UITableView *)tableView
 didSelectRowAtIndexPath:(NSIndexPath *)indexPath {

    [tableView deselectRowAtIndexPath:indexPath animated:YES];

    NSString *folder = [NSHomeDirectory()
        stringByAppendingPathComponent:@"Documents/RetroMusic/Music"];

    NSMutableArray *paths = [NSMutableArray array];

    for (NSString *filename in self.songs) {
        [paths addObject:
            [folder stringByAppendingPathComponent:filename]];
    }

    [[AudioPlayer sharedPlayer]
        setQueue:paths startingAtIndex:indexPath.row];
}

- (void)addSong {
    [[MusicLibrary sharedLibrary] scanMusicFolder];

    NSArray *availableSongs =
        [MusicLibrary sharedLibrary].songs;

    UIAlertController *alert =
        [UIAlertController
            alertControllerWithTitle:@"Add Song"
                             message:@"Choose a song to add."
                      preferredStyle:UIAlertControllerStyleAlert];

    if (availableSongs.count == 0) {
        alert.message = @"No music files were found in your Music folder.";
    }

    for (NSString *filename in availableSongs) {
        if ([self.songs containsObject:filename]) continue;

        UIAlertAction *action =
            [UIAlertAction
                actionWithTitle:[filename stringByDeletingPathExtension]
                          style:UIAlertActionStyleDefault
                        handler:^(UIAlertAction *selectedAction) {

            [[PlaylistLibrary sharedLibrary]
                addSong:filename toPlaylist:self.playlistName];

            [self refreshSongs];
        }];

        [alert addAction:action];
    }

    [alert addAction:
        [UIAlertAction actionWithTitle:@"Cancel"
                                 style:UIAlertActionStyleCancel
                               handler:nil]];

    [self presentViewController:alert animated:YES completion:nil];
}

- (void)renamePlaylist {
    UIAlertController *alert =
        [UIAlertController
            alertControllerWithTitle:@"Rename Playlist"
                             message:@"Enter a new playlist name."
                      preferredStyle:UIAlertControllerStyleAlert];

    [alert addTextFieldWithConfigurationHandler:^(UITextField *field) {
        field.text = self.playlistName;
        field.placeholder = @"Playlist name";
    }];

    [alert addAction:
        [UIAlertAction actionWithTitle:@"Cancel"
                                 style:UIAlertActionStyleCancel
                               handler:nil]];

    [alert addAction:
        [UIAlertAction actionWithTitle:@"Save"
                                 style:UIAlertActionStyleDefault
                               handler:^(UIAlertAction *action) {

        NSString *newName = alert.textFields.firstObject.text;

        [[PlaylistLibrary sharedLibrary]
            renamePlaylist:self.playlistName toName:newName];

        NSString *cleanName = [newName
            stringByTrimmingCharactersInSet:
                [NSCharacterSet whitespaceAndNewlineCharacterSet]];

        if (cleanName.length > 0) {
            self.playlistName = cleanName;
            self.title = cleanName;
        }

        [self refreshSongs];
    }]];

    [self presentViewController:alert animated:YES completion:nil];
}

- (void)tableView:(UITableView *)tableView
 commitEditingStyle:(UITableViewCellEditingStyle)editingStyle
 forRowAtIndexPath:(NSIndexPath *)indexPath {

    if (editingStyle == UITableViewCellEditingStyleDelete) {
        [[PlaylistLibrary sharedLibrary]
            removeSongAtIndex:indexPath.row
            fromPlaylist:self.playlistName];

        [self refreshSongs];
    }
}

@end
