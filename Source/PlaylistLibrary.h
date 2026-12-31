#import <Foundation/Foundation.h>

@interface PlaylistLibrary : NSObject

@property (nonatomic, strong, readonly) NSArray *playlistNames;

+ (instancetype)sharedLibrary;

- (void)createPlaylist:(NSString *)name;
- (void)renamePlaylist:(NSString *)oldName toName:(NSString *)newName;
- (void)deletePlaylist:(NSString *)name;
- (NSArray *)songsInPlaylist:(NSString *)name;
- (void)addSong:(NSString *)song toPlaylist:(NSString *)name;
- (void)removeSongAtIndex:(NSUInteger)index fromPlaylist:(NSString *)name;

@end
