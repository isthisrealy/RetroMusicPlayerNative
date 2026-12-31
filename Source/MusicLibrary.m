#import "MusicLibrary.h"

@interface MusicLibrary ()

@property (nonatomic, strong, readwrite) NSArray *songs;

@end

@implementation MusicLibrary

+ (instancetype)sharedLibrary {
    static MusicLibrary *library = nil;
    static dispatch_once_t onceToken;

    dispatch_once(&onceToken, ^{
        library = [[MusicLibrary alloc] init];
    });

    return library;
}

- (instancetype)init {
    self = [super init];

    if (self) {
        _songs = @[];
    }

    return self;
}

- (NSString *)musicFolderPath {

    NSString *documents =
        [NSHomeDirectory() stringByAppendingPathComponent:@"Documents"];

    NSString *retroMusic =
        [documents stringByAppendingPathComponent:@"RetroMusic"];

    return [retroMusic stringByAppendingPathComponent:@"Music"];
}

- (void)scanMusicFolder {

    NSFileManager *fileManager = [NSFileManager defaultManager];

    NSString *musicFolder = [self musicFolderPath];

    NSError *error = nil;

    [fileManager createDirectoryAtPath:musicFolder
           withIntermediateDirectories:YES
                            attributes:nil
                                 error:&error];

    if (error) {
        self.songs = @[];
        return;
    }

    NSArray *supportedTypes = @[
        @"mp3", @"m4a", @"aac", @"wav", @"aiff"
    ];

    NSArray *files =
        [fileManager contentsOfDirectoryAtPath:musicFolder error:&error];

    if (error) {
        self.songs = @[];
        return;
    }

    NSMutableArray *foundSongs = [NSMutableArray array];

    for (NSString *file in files) {

        NSString *extension =
            [[file pathExtension] lowercaseString];

        if ([supportedTypes containsObject:extension]) {
            [foundSongs addObject:file];
        }
    }

    self.songs = [foundSongs copy];
}

@end
