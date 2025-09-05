#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <VideoToolbox/VideoToolbox.h>
#import "WifiCamAVData.h"

@interface ControlWrapper : NSObject

@property(nonatomic) uint8_t *sps;
@property(nonatomic) NSInteger spsSize;
@property(nonatomic) uint8_t *pps;
@property(nonatomic) NSInteger ppsSize;
@property(nonatomic) CMVideoFormatDescriptionRef decoderFormatDescription;
@property(nonatomic) VTDecompressionSessionRef deocderSession;
@property(nonatomic) uint movieRecordElapsedTimeInSeconds;
@property(nonatomic) uint finishedAction;

- (instancetype)init;
- (void)setupWifiCam;
- (bool)startPreview:(bool)isVideo isTimelapse:(bool)isTimeLapse;
- (void)addObserver;
- (void)removeObserver;
- (void)addPlaybackObserver;
- (void)removePlaybackObserver;
- (void)getAndInitCode:(bool)isStream;
- (void)getAndInitAudio;
- (nullable NSDictionary *)getAudioFormats;
- (nullable NSDictionary *)getAudioBuffers;
- (void)runAudio;
- (CMSampleBufferRef)getBufferStreamFirst;
- (CMSampleBufferRef)getBufferStreamOther;
- (NSDictionary *)getPlaybackImage;
- (WifiCamAVData *)getVideoData;
- (bool)videoStreamEnabled;
- (bool)videoPlaybackStreamEnabled;
- (bool)audioPlaybackStreamEnabled;
- (bool)checkSDCardExist;
- (void)streamCloseCallback;
- (void)frameIntervalInfoCallback;
- (void)releaseSDK;
- (void)stopPreview;
- (void)stopPlaybackPreview;
- (uint)getMaxZoomRatio;
- (NSData *)getVideoFrame;
- (unsigned int)retrieveFreeSpaceOfImage;
- (unsigned int)retrieveFreeSpaceOfVideo;
- (BOOL)retrieveCurrentImageStabilization;
- (NSString *)getVideoResolution:(bool)isFPS;
- (uint)retrieveCurrentZoomRatio;

- (BOOL)zoomIn;
- (BOOL)zoomOut;

- (void)startMovieRecord;
- (void)stopMovieRecord;
- (void)startTimelapseRecord;
- (void)stopTimelapseRecord;
- (void)captureImage;

- (void)updateAllProperty;
- (NSString *)getCurrentSettingValueByName:(NSString*)name;
@end
