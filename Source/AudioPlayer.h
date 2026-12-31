#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>

@interface AudioPlayer : NSObject <AVAudioPlayerDelegate>

@property (nonatomic, readonly) BOOL isPlaying;
@property (nonatomic, readonly) NSTimeInterval currentTime;
@property (nonatomic, readonly) NSTimeInterval duration;
@property (nonatomic, copy, readonly) NSString *currentSongTitle;

+ (instancetype)sharedPlayer;

- (void)playFileAtPath:(NSString *)path;
- (void)setQueue:(NSArray *)paths startingAtIndex:(NSInteger)index;
- (void)playNext;
- (void)playPrevious;
- (void)pause;
- (void)resume;
- (void)stop;
- (void)seekToTime:(NSTimeInterval)time;

@end
