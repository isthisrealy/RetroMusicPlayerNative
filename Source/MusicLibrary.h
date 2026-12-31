#import <Foundation/Foundation.h>

@interface MusicLibrary : NSObject

@property (nonatomic, strong, readonly) NSArray *songs;

+ (instancetype)sharedLibrary;
- (void)scanMusicFolder;

@end
