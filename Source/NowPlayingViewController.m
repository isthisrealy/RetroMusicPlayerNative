#import "NowPlayingViewController.h"
#import "AudioPlayer.h"

@interface NowPlayingViewController ()

@property (nonatomic, strong) UILabel *songTitleLabel;
@property (nonatomic, strong) UILabel *artistLabel;
@property (nonatomic, strong) UISlider *progressSlider;
@property (nonatomic, strong) UILabel *elapsedLabel;
@property (nonatomic, strong) UILabel *durationLabel;
@property (nonatomic, strong) UIButton *playPauseButton;
@property (nonatomic, strong) UIButton *previousButton;
@property (nonatomic, strong) UIButton *nextButton;
@property (nonatomic, strong) NSTimer *progressTimer;

@end

@implementation NowPlayingViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    self.title = @"Now Playing";
    self.view.backgroundColor = [UIColor whiteColor];

    self.navigationItem.leftBarButtonItem =
        [[UIBarButtonItem alloc]
            initWithBarButtonSystemItem:UIBarButtonSystemItemDone
                                 target:self
                                 action:@selector(closeScreen)];

    CGFloat width = self.view.bounds.size.width;

    self.songTitleLabel = [[UILabel alloc]
        initWithFrame:CGRectMake(20, 45, width - 40, 35)];
    self.songTitleLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.songTitleLabel.font = [UIFont boldSystemFontOfSize:22];
    self.songTitleLabel.textAlignment = NSTextAlignmentCenter;
    self.songTitleLabel.numberOfLines = 1;
    [self.view addSubview:self.songTitleLabel];

    self.artistLabel = [[UILabel alloc]
        initWithFrame:CGRectMake(20, 82, width - 40, 25)];
    self.artistLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.artistLabel.text = @"Local Music";
    self.artistLabel.textColor = [UIColor grayColor];
    self.artistLabel.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:self.artistLabel];

    self.progressSlider = [[UISlider alloc]
        initWithFrame:CGRectMake(25, 145, width - 50, 30)];
    self.progressSlider.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [self.progressSlider addTarget:self
                            action:@selector(seekToPosition:)
                  forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:self.progressSlider];

    self.elapsedLabel = [[UILabel alloc]
        initWithFrame:CGRectMake(25, 178, 80, 22)];
    self.elapsedLabel.text = @"0:00";
    self.elapsedLabel.font = [UIFont systemFontOfSize:12];
    self.elapsedLabel.textColor = [UIColor grayColor];
    [self.view addSubview:self.elapsedLabel];

    self.durationLabel = [[UILabel alloc]
        initWithFrame:CGRectMake(width - 105, 178, 80, 22)];
    self.durationLabel.autoresizingMask =
        UIViewAutoresizingFlexibleLeftMargin;
    self.durationLabel.text = @"0:00";
    self.durationLabel.textAlignment = NSTextAlignmentRight;
    self.durationLabel.font = [UIFont systemFontOfSize:12];
    self.durationLabel.textColor = [UIColor grayColor];
    [self.view addSubview:self.durationLabel];

    self.previousButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.previousButton.frame =
        CGRectMake(width / 2 - 115, 225, 65, 55);
    self.previousButton.autoresizingMask =
        UIViewAutoresizingFlexibleLeftMargin |
        UIViewAutoresizingFlexibleRightMargin;
    [self.previousButton setTitle:@"|<<" forState:UIControlStateNormal];
    self.previousButton.titleLabel.font =
        [UIFont boldSystemFontOfSize:22];
    [self.previousButton addTarget:self
                            action:@selector(previousTrack)
                  forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.previousButton];

    self.playPauseButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.playPauseButton.frame =
        CGRectMake(width / 2 - 50, 225, 100, 55);
    self.playPauseButton.autoresizingMask =
        UIViewAutoresizingFlexibleLeftMargin |
        UIViewAutoresizingFlexibleRightMargin;
    self.playPauseButton.titleLabel.font =
        [UIFont boldSystemFontOfSize:24];
    [self.playPauseButton addTarget:self
                             action:@selector(togglePlayback)
                   forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.playPauseButton];

    self.nextButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.nextButton.frame =
        CGRectMake(width / 2 + 50, 225, 65, 55);
    self.nextButton.autoresizingMask =
        UIViewAutoresizingFlexibleLeftMargin |
        UIViewAutoresizingFlexibleRightMargin;
    [self.nextButton setTitle:@">>|" forState:UIControlStateNormal];
    self.nextButton.titleLabel.font =
        [UIFont boldSystemFontOfSize:22];
    [self.nextButton addTarget:self
                        action:@selector(nextTrack)
              forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.nextButton];

    self.progressTimer =
        [NSTimer scheduledTimerWithTimeInterval:0.5
                                         target:self
                                       selector:@selector(updateProgress)
                                       userInfo:nil
                                        repeats:YES];

    [self updateProgress];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];

    [self.progressTimer invalidate];
    self.progressTimer = nil;
}

- (void)closeScreen {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)togglePlayback {
    AudioPlayer *player = [AudioPlayer sharedPlayer];

    if (player.isPlaying) {
        [player pause];
    } else {
        [player resume];
    }

    [self updateProgress];
}

- (void)previousTrack {
    [[AudioPlayer sharedPlayer] playPrevious];
    [self updateProgress];
}

- (void)nextTrack {
    [[AudioPlayer sharedPlayer] playNext];
    [self updateProgress];
}

- (void)seekToPosition:(UISlider *)slider {
    [[AudioPlayer sharedPlayer] seekToTime:slider.value];
    [self updateProgress];
}

- (void)updateProgress {
    AudioPlayer *player = [AudioPlayer sharedPlayer];

    self.songTitleLabel.text =
        player.currentSongTitle ? player.currentSongTitle : @"No Song Selected";

    NSTimeInterval current = player.currentTime;
    NSTimeInterval total = player.duration;

    self.progressSlider.maximumValue = total > 0 ? total : 1;
    self.progressSlider.value = current;
    self.progressSlider.enabled = total > 0;

    NSInteger elapsedMinutes = (NSInteger)current / 60;
    NSInteger elapsedSeconds = (NSInteger)current % 60;
    NSInteger totalMinutes = (NSInteger)total / 60;
    NSInteger totalSeconds = (NSInteger)total % 60;

    self.elapsedLabel.text =
        [NSString stringWithFormat:@"%ld:%02ld",
            (long)elapsedMinutes, (long)elapsedSeconds];

    self.durationLabel.text =
        [NSString stringWithFormat:@"%ld:%02ld",
            (long)totalMinutes, (long)totalSeconds];

    [self.playPauseButton setTitle:
        (player.isPlaying ? @"Pause" : @"Play")
        forState:UIControlStateNormal];
}

@end
