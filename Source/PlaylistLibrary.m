#import "PlaylistLibrary.h"

@interface PlaylistLibrary ()
@property (nonatomic, strong) NSMutableDictionary *playlists;
@end

@implementation PlaylistLibrary

+ (instancetype)sharedLibrary {
    static PlaylistLibrary *sharedInstance = nil;
    static dispatch_once_t onceToken;

    dispatch_once(&onceToken, ^{
        sharedInstance = [[PlaylistLibrary alloc] init];
    });

    return sharedInstance;
}

- (instancetype)init {
    self = [super init];

    if (self) {
        NSDictionary *saved =
            [[NSUserDefaults standardUserDefaults]
                dictionaryForKey:@"RetroMusicPlaylists"];

        self.playlists = saved ?
            [saved mutableCopy] : [NSMutableDictionary dictionary];
    }

    return self;
}

- (NSArray *)playlistNames {
    return [[self.playlists allKeys]
        sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
}

- (void)save {
    [[NSUserDefaults standardUserDefaults]
        setObject:self.playlists
        forKey:@"RetroMusicPlaylists"];

    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)createPlaylist:(NSString *)name {
    NSString *cleanName = [name
        stringByTrimmingCharactersInSet:
            [NSCharacterSet whitespaceAndNewlineCharacterSet]];

    if (cleanName.length == 0 ||
        self.playlists[cleanName] != nil) {
        return;
    }

    self.playlists[cleanName] = @[];
    [self save];
}

- (void)renamePlaylist:(NSString *)oldName toName:(NSString *)newName {
    NSString *cleanName = [newName
        stringByTrimmingCharactersInSet:
            [NSCharacterSet whitespaceAndNewlineCharacterSet]];

    if (cleanName.length == 0 ||
        self.playlists[oldName] == nil ||
        (self.playlists[cleanName] != nil &&
         ![oldName isEqualToString:cleanName])) {
        return;
    }

    NSArray *songs = self.playlists[oldName];

    [self.playlists removeObjectForKey:oldName];
    self.playlists[cleanName] = songs;

    [self save];
}

- (void)deletePlaylist:(NSString *)name {
    [self.playlists removeObjectForKey:name];
    [self save];
}

- (NSArray *)songsInPlaylist:(NSString *)name {
    NSArray *songs = self.playlists[name];
    return songs ? songs : @[];
}

- (void)addSong:(NSString *)song toPlaylist:(NSString *)name {
    NSMutableArray *songs =
        [NSMutableArray arrayWithArray:[self songsInPlaylist:name]];

    if (![songs containsObject:song]) {
        [songs addObject:song];
        self.playlists[name] = songs;
        [self save];
    }
}

- (void)removeSongAtIndex:(NSUInteger)index fromPlaylist:(NSString *)name {
    NSMutableArray *songs =
        [NSMutableArray arrayWithArray:[self songsInPlaylist:name]];

    if (index >= songs.count) return;

    [songs removeObjectAtIndex:index];
    self.playlists[name] = songs;

    [self save];
}

@end
