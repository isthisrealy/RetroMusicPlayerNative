#import "AudioPlayer.h"

@interface AudioPlayer ()

@property (nonatomic, strong) AVAudioPlayer *audioPlayer;
@property (nonatomic, copy, readwrite) NSString *currentSongTitle;
@property (nonatomic, strong) NSArray *queue;
@property (nonatomic, assign) NSInteger currentIndex;

@end

@implementation AudioPlayer

+ (instancetype)sharedPlayer {
    static AudioPlayer *sharedInstance = nil;
    static dispatch_once_t onceToken;

    dispatch_once(&onceToken, ^{
        sharedInstance = [[AudioPlayer alloc] init];
    });

    return sharedInstance;
}

- (BOOL)isPlaying {
    return self.audioPlayer.isPlaying;
}

- (NSTimeInterval)currentTime {
    return self.audioPlayer ? self.audioPlayer.currentTime : 0;
}

- (NSTimeInterval)duration {
    return self.audioPlayer ? self.audioPlayer.duration : 0;
}

- (void)playFileAtPath:(NSString *)path {
    self.queue = @[path];
    self.currentIndex = 0;
    [self playCurrentQueueItem];
}

- (void)setQueue:(NSArray *)paths startingAtIndex:(NSInteger)index {
    self.queue = [paths copy];

    if (index < 0 || index >= self.queue.count) {
        self.currentIndex = 0;
    } else {
        self.currentIndex = index;
    }

    [self playCurrentQueueItem];
}

- (void)playCurrentQueueItem {
    if (self.currentIndex < 0 ||
        self.currentIndex >= self.queue.count) {
        [self stop];
        return;
    }

    NSString *path = self.queue[self.currentIndex];

    if (![[NSFileManager defaultManager] fileExistsAtPath:path]) {
        NSLog(@"Retro Music: File not found: %@", path);
        [self playNext];
        return;
    }

    NSError *error = nil;
    AVAudioSession *session = [AVAudioSession sharedInstance];

    [session setCategory:AVAudioSessionCategoryPlayback error:&error];

    if (error) {
        NSLog(@"Audio session error: %@", error);
        return;
    }

    [session setActive:YES error:&error];

    if (error) {
        NSLog(@"Audio activation error: %@", error);
        return;
    }

    self.audioPlayer = nil;

    self.audioPlayer = [[AVAudioPlayer alloc]
        initWithContentsOfURL:[NSURL fileURLWithPath:path]
                        error:&error];

    if (error || !self.audioPlayer) {
        NSLog(@"Audio player error: %@", error);
        return;
    }

    self.audioPlayer.delegate = self;

    self.currentSongTitle =
        [[path lastPathComponent] stringByDeletingPathExtension];

    [self.audioPlayer prepareToPlay];
    [self.audioPlayer play];
}

- (void)playNext {
    if (self.currentIndex + 1 < self.queue.count) {
        self.currentIndex++;
        [self playCurrentQueueItem];
    } else {
        [self stop];
    }
}

- (void)playPrevious {
    if (!self.audioPlayer) return;

    if (self.audioPlayer.currentTime > 3.0) {
        self.audioPlayer.currentTime = 0;
        return;
    }

    if (self.currentIndex > 0) {
        self.currentIndex--;
        [self playCurrentQueueItem];
    } else {
        self.audioPlayer.currentTime = 0;
    }
}

- (void)audioPlayerDidFinishPlaying:(AVAudioPlayer *)player
                       successfully:(BOOL)flag {
    if (player != self.audioPlayer) return;
    [self playNext];
}

- (void)pause {
    [self.audioPlayer pause];
}

- (void)resume {
    [self.audioPlayer play];
}

- (void)stop {
    [self.audioPlayer stop];
    self.audioPlayer = nil;
    self.currentSongTitle = nil;
    self.queue = @[];
    self.currentIndex = 0;
}

- (void)seekToTime:(NSTimeInterval)time {
    if (!self.audioPlayer) return;

    if (time < 0) time = 0;
    if (time > self.audioPlayer.duration) {
        time = self.audioPlayer.duration;
    }

    self.audioPlayer.currentTime = time;
}

@end
