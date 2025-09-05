#import "ControlWrapper.h"
#import "WifiCamManager.h"
#import "WifiCam.h"
#import "WifiCamCamera.h"
#import "WifiCamControlCenter.h"
#import "WifiCamStaticData.h"
#import "StreamSDKEventListener.hpp"
#import "WifiCamSDKEventListener.h"
#import "WifiCamEvent.h"
#import "Tool.h"
#include "PCMDataPlayer.h"
#import <CoreMedia/CoreMedia.h>

@interface ControlWrapper()

// Declare properties in the class extension (private interface)
@property(nonatomic) WifiCam *wifiCam;
@property(nonatomic) WifiCamCamera *camera;
@property(nonatomic) WifiCamControlCenter *ctrl;
@property(nonatomic) WifiCamStaticData *staticData;
@property(nonatomic) StreamObserver *streamObserver;
@property(nonatomic) StreamObserver *frameIntervalInfoObserver;
@property (nonatomic) StreamObserver *streamPalyingStObserver;
@property(nonatomic) PCMDataPlayer *pcmPl;

@property(nonatomic) NSData *spsData;
@property(nonatomic) NSData *ppsData;

@property(nonatomic) NSTimer *videoCaptureTimer;
@property(nonatomic) bool isRecording;
@property(nonatomic) NSMutableData *audioBuffer;
@property (nonatomic, assign) BOOL isStopping;

@end

@implementation ControlWrapper

shared_ptr<WifiCamSDKEventListener> videoRecOffListener;
shared_ptr<WifiCamSDKEventListener> videoRecPostTimeListener, stillCaptureDoneListener;


- (instancetype)init {
    self = [super init];
    if (self) {
        // Initialize and set properties here
        WifiCamManager *app = [WifiCamManager instance];
        self.wifiCam = [app.wifiCams objectAtIndex:0];
        self.camera = self.wifiCam.camera;
        self.ctrl = self.wifiCam.controler;
        self.staticData = [WifiCamStaticData instance];
    }
    return self;
}

- (void)setupWifiCam {
    // Add any setup logic here, if needed
    if (_camera.cameraMode == ICH_CAM_MODE_VIDEO_OFF) {
        _camera.previewMode = WifiCamPreviewModeVideoOff;
        _isRecording = false;
    }
    
    _finishedAction = 0;
}

- (bool)startPreview:(bool)isVideo isTimelapse:(bool)isTimeLapse {
    BOOL isEnableLive = false;
    // int ret = [_ctrl.actCtrl startPreview:ICH_CAM_VIDEO_PREVIEW_MODE withAudioEnabled:YES enableLive:isEnableLive];
    ICatchCamPreviewMode previewMode = ICH_CAM_VIDEO_PREVIEW_MODE;
    if (isVideo) {
        previewMode = isTimeLapse ? ICH_CAM_TIMELAPSE_VIDEO_PREVIEW_MODE : ICH_CAM_VIDEO_PREVIEW_MODE;
    } else {
        previewMode = isTimeLapse ? ICH_CAM_TIMELAPSE_STILL_PREVIEW_MODE : ICH_CAM_STILL_PREVIEW_MODE;
    }
    
    if (isVideo) {
        _camera.previewMode = isTimeLapse ? WifiCamPreviewModeTimelapseOff : WifiCamPreviewModeVideoOff;
    } else {
        _camera.previewMode = isTimeLapse ? WifiCamPreviewModeTimelapseOff : WifiCamPreviewModeCameraOff;
    }
    
    int ret = [_ctrl.actCtrl startPreview: previewMode withAudioEnabled:YES enableLive:isEnableLive];
    
    
    
    return ret == ICH_SUCCEED;
}

- (void)addPlaybackObserver {
    auto streamPlayingLister = make_shared<StreamSDKEventListener>(self, @selector(streamPlayingStatusCallback:));
    self.streamPalyingStObserver = [[StreamObserver alloc] initWithListener:streamPlayingLister eventType:ICH_GL_EVENT_VIDEO_STREAM_PLAYING_STATUS isCustomized:NO isGlobal:NO];
    NSLog(@"Add Observer: [id]0x%x, [listener]%p", ICH_GL_EVENT_VIDEO_STREAM_PLAYING_STATUS, self.streamPalyingStObserver.listener.get());
    [[PanCamSDK instance] addObserver:self.streamPalyingStObserver];
}

- (void)streamPlayingStatusCallback:(WifiCamEvent *)event {
    NSLog(@"status updated %f", event.doubleValue1);
}

- (void)removePlaybackObserver {
    [[PanCamSDK instance] removeObserver:self.streamPalyingStObserver];
    self.streamPalyingStObserver.listener.reset();
    self.streamPalyingStObserver = nil;
}

- (void)addObserver {
    auto listener = make_shared<StreamSDKEventListener>(self, @selector(streamCloseCallback));
    self.streamObserver = [[StreamObserver alloc] initWithListener:listener
                                                         eventType:ICH_GL_EVENT_STREAM_CLOSED//ICATCH_EVENT_MEDIA_STREAM_CLOSED
                                                      isCustomized:NO isGlobal:NO];
    [[PanCamSDK instance] addObserver:_streamObserver];
    
    auto frameIntervalInfo = make_shared<StreamSDKEventListener>(self, @selector(frameIntervalInfoCallback));
    self.frameIntervalInfoObserver = [[StreamObserver alloc] initWithListener:frameIntervalInfo eventType:ICH_GL_EVENT_FRAME_INTERVAL_INFO isCustomized:NO isGlobal:NO];
    [[PanCamSDK instance] addObserver:self.frameIntervalInfoObserver];
}

- (void)removeObserver {
    [[PanCamSDK instance] removeObserver:_streamObserver];
    _streamObserver.listener.reset();
    self.streamObserver = nil;
    
    [_ctrl.actCtrl stopPreview];
}

- (bool)videoStreamEnabled {
    bool ret = [_ctrl.propCtrl videoStreamEnabled];
    return ret;
}

- (bool)videoPlaybackStreamEnabled {
    bool ret = [[PanCamSDK instance] videoPlaybackStreamEnabled];
    return ret;
}

- (bool)audioPlaybackStreamEnabled {
    bool ret = [[PanCamSDK instance] audioPlaybackStreamEnabled];
    return ret;
}

- (bool)checkSDCardExist {
    bool ret = true;
    WCRetrunType checkSDRet = [_ctrl.propCtrl checkSDExist];
    if (checkSDRet == WCRetNoSD) {
        NSLog(@"SD card not inserted");
    } else if (checkSDRet == WCRetSuccess) {
        NSLog(@"SD card is exist");
    } else if (checkSDRet == WCRetFail) {
        NSLog(@"Failed to check SD card status");
    }
    
    return ret;
}

- (uint)getMaxZoomRatio {
    return [self.ctrl.propCtrl retrieveMaxZoomRatio];
}

-(void)streamCloseCallback {
    NSLog(@"Streaming is stopped unexpected.");
}

- (void)frameIntervalInfoCallback {
    NSLog(@"frameIntervalInfoCallback called.");
}

- (NSData *)getVideoFrame {
    WifiCamAVData *avData = [[PanCamSDK instance] getVideoData];
    if (avData && avData.data.length > 0) {
        return [NSData dataWithData:avData.data];
    }
    return nil;
}

- (unsigned int)retrieveFreeSpaceOfImage {
    return [[SDKBridge instance] retrieveFreeSpaceOfImage];
}

- (unsigned int)retrieveFreeSpaceOfVideo {
    return [[SDKBridge instance] retrieveFreeSpaceOfVideo];
}

- (BOOL)retrieveCurrentImageStabilization
{
    return [[SDKBridge instance] retrieveCurrentImageStabilization];
}

- (BOOL)zoomIn {
    return [[SDKBridge instance] zoomIn];
}

- (BOOL)zoomOut {
    return [[SDKBridge instance] zoomOut];
}

- (uint)retrieveCurrentZoomRatio {
    return [[SDKBridge instance] retrieveCurrentZoomRatio];
}

- (NSString *)getVideoResolution:(bool)isFPS {
    NSString* res = @"";
    
    if ([self capableOf:WifiCamAbilityVideoSize]) {
        NSString* currentRes = @(_camera.curVideoSize.c_str());
        
        NSArray<NSString *> *components = [currentRes componentsSeparatedByString:@" "];
        if (components.count == 2) {
            NSString *resolution = components[0]; // "2560*1440"
            NSString *fps = components[1];         // "30"
            
            // If you want both in the return string:
            res = isFPS ? fps : resolution;
            
            // Or if you want to return only the FPS:
            // res = fps;
        }
    }
    
    return res;
}

- (void)getAndInitCode:(bool)isStream {
    
    auto format = [_ctrl.propCtrl retrieveVideoFormat];
    
    if (!isStream) {
        format = [[PanCamSDK instance] getPlaybackVideoFormat];
    }
    
    if (format->getCodec() == ICH_CODEC_JPEG) {
        NSLog(@"playbackVideoMJPEG");
    } else if (format->getCodec() == ICH_CODEC_H264) {
        NSLog(@"playbackVideoH264 ---- SBC");
        NSLog(@"w:%d, h: %d", format->getVideoW(), format->getVideoH());
        
        NSLog(@"csd_0: %@", [NSData dataWithBytes:format->getCsd_0() length:format->getCsd_0_size()]);
        NSLog(@"csd_1: %@", [NSData dataWithBytes:format->getCsd_1() length:format->getCsd_1_size()]);
        
        _spsSize = format->getCsd_0_size() - 4;
        _ppsSize = format->getCsd_1_size() - 4;
        
        if (_spsSize <= 0 || _ppsSize <= 0) {
            NSLog(@"Error: Invalid SPS/PPS size. SPS size: %ld, PPS size: %ld", (long)_spsSize, (long)_ppsSize);
            return;
        }
        
        _sps = (uint8_t *)malloc(_spsSize);
        _pps = (uint8_t *)malloc(_ppsSize);
        
        memcpy(_sps, format->getCsd_0() + 4, _spsSize);
        memcpy(_pps, format->getCsd_1() + 4, _ppsSize);
        
        NSLog(@"SPS/PPS sizes: sps=%ld, pps=%ld", (long)_spsSize, (long)_ppsSize);
        
        const uint8_t* const parameterSetPointers[2] = { _sps, _pps };
        const size_t parameterSetSizes[2] = { static_cast<size_t>(_spsSize), static_cast<size_t>(_ppsSize) };
        
        OSStatus status = CMVideoFormatDescriptionCreateFromH264ParameterSets(kCFAllocatorDefault,
                                                                              2, // param count
                                                                              parameterSetPointers,
                                                                              parameterSetSizes,
                                                                              4, // nal start code size
                                                                              &_decoderFormatDescription);
        if (status != noErr) {
            NSLog(@"Error: Failed to create video format description (status=%d)", (int)status);
            return;
        }
        
        uint32_t v = kCVPixelFormatType_420YpCbCr8BiPlanarFullRange;
        CFNumberRef pixelFormatValue = CFNumberCreate(NULL, kCFNumberSInt32Type, &v);
        const void* keys[] = { kCVPixelBufferPixelFormatTypeKey };
        const void* values[] = { pixelFormatValue };
        CFDictionaryRef attrs = CFDictionaryCreate(NULL, keys, values, 1, NULL, NULL);
        
        VTDecompressionOutputCallbackRecord callBackRecord;
        callBackRecord.decompressionOutputCallback = didDecompress;
        callBackRecord.decompressionOutputRefCon = NULL;
        
        status = VTDecompressionSessionCreate(kCFAllocatorDefault,
                                              _decoderFormatDescription,
                                              attrs, NULL,
                                              &callBackRecord,
                                              &_deocderSession);
        if (status != noErr) {
            NSLog(@"Error: Failed to create decompression session (status=%d)", (int)status);
            CFRelease(attrs);
            CFRelease(pixelFormatValue);
            return;
        }
        
        NSLog(@"Decoder session initialized successfully: %p", _deocderSession);
        CFRelease(attrs);
        CFRelease(pixelFormatValue);
    } else {
        NSLog(@"Unknown codec.");
    }
}

- (nullable NSDictionary *)getAudioFormats {
    auto fmt = [[PanCamSDK instance] getPlaybackAudioFormat];
    if (!fmt) {
        NSLog(@"Error: no audio format from SDK");
        return nil;
    }
    Float64 freq     = fmt->getFrequency();
    UInt32 channels  = fmt->getNChannels();
    UInt32 bits      = fmt->getSampleBits();
    
    return @{
        @"freq": @(freq),
        @"channels": @(channels),
        @"bits": @(bits)
    };
}

- (void)getAndInitAudio {
    // 1) configure AVAudioSession
    NSError *error = nil;
    AVAudioSession *session = [AVAudioSession sharedInstance];
    [session setCategory:AVAudioSessionCategoryPlayback error:&error];
    if (error) {
        NSLog(@"Failed to set audio session category: %@", error);
        return;
    }
    [session setActive:YES error:&error];
    if (error) {
        NSLog(@"Failed to activate audio session: %@", error);
        return;
    }
    
    // 2) prepare the buffer
    _audioBuffer = [[NSMutableData alloc] init];
    
    // 3) query SDK for format
    auto fmt = [[PanCamSDK instance] getPlaybackAudioFormat];
    if (!fmt) {
        NSLog(@"Error: no audio format from SDK");
        return;
    }
    Float64 freq     = fmt->getFrequency();
    UInt32 channels  = fmt->getNChannels();
    UInt32 bits      = fmt->getSampleBits();
    if (freq <= 0 || channels == 0 || bits == 0) {
        NSLog(@"Error: invalid format – freq:%.0f ch:%u bits:%u", freq, channels, bits);
        return;
    }
    
    // 4) init your PCMDataPlayer with exactly that format
    _pcmPl = [[PCMDataPlayer alloc] initWithFreq:freq channel:channels sampleBit:bits];
    
    if (!_pcmPl) {
        NSLog(@"Error: Failed to init PCMDataPlayer");
    }
}

- (nullable NSDictionary *)getAudioBuffers {
    auto buff = [[PanCamSDK instance] getPlaybackAudioData1];
    if (!buff) {
        return nil;
    }
    unsigned char* buffers = buff->getBuffer();
    int frameSize = buff->getFrameSize();
    
    if (!buffers || frameSize <= 0) {
        return nil;
    }
    
    NSData *bufferData = [NSData dataWithBytes:buffers length:frameSize];
    
    return @{
        @"buff": bufferData,
        @"frameSize": @(frameSize)
    };
}

- (void)runAudio {
    @autoreleasepool {
        // 1) refill buffer from SDK
        [_audioBuffer setLength:0];
        for (int i = 0; i < 4; i++) {
            auto buff = [[PanCamSDK instance] getPlaybackAudioData1];
            if (buff != NULL && buff->getFrameSize() > 0) {
                [_audioBuffer appendBytes:buff->getBuffer()
                                   length:buff->getFrameSize()];
                if (_audioBuffer.length >= MIN_SIZE_PER_FRAME) {
                    break;
                }
            } else {
                NSLog(@"Warning: empty audio buffer %d", i);
                return;  // nothing to play
            }
        }
        
        // 2) send to engine‑player
        if (_audioBuffer.length > 0) {
            NSData *pcmData = [_audioBuffer copy];
            const void *pcmDataBytes = [pcmData bytes];
            
            // Pass the raw bytes and length to the play method
            [_pcmPl play:(void *)pcmDataBytes length:pcmData.length];
            NSLog(@"ControlWrapper: played %lu bytes of audio", (unsigned long)pcmData.length);
        } else {
            NSLog(@"ControlWrapper: no audio data to play");
        }
    }
}

static void didDecompress(void* decompressionOutputRefCon, void* sourceFrameRefCon,
                          OSStatus status, VTDecodeInfoFlags infoFlags,
                          CVImageBufferRef pixelBuffer, CMTime presentationTimeStamp, CMTime presentationDuration) {
    if (status != noErr) {
        NSLog(@"Decompression failed: %d, flags=%u", (int)status, (unsigned)infoFlags);
        return;
    }
    if (!pixelBuffer) {
        NSLog(@"Decompression failed: pixelBuffer is NULL");
        return;
    }
    NSLog(@"Decompressed frame: %zux%zu, format=%@, time=%.2f",
          CVPixelBufferGetWidth(pixelBuffer), CVPixelBufferGetHeight(pixelBuffer),
          @(CVPixelBufferGetPixelFormatType(pixelBuffer)), CMTimeGetSeconds(presentationTimeStamp));
    CVPixelBufferRef *outputPixelBuffer = (CVPixelBufferRef *)sourceFrameRefCon;
    *outputPixelBuffer = CVPixelBufferRetain(pixelBuffer);
}

- (WifiCamAVData *)getVideoData {
    return [[PanCamSDK instance] getVideoData];
}
- (NSDictionary *)getPlaybackImage {
    @autoreleasepool {
        NSLog(@"Calling getPlaybackVideoData...");
        WifiCamAVData *wifiCamData = [[PanCamSDK instance] getPlaybackVideoData];
        
        // Initialize default values
        UIImage *image = nil;
        double timeValue = -1; // Replace with your actual double value
        
        if (wifiCamData) {
            NSLog(@"Received wifiCamData, data length: %lu", (unsigned long)wifiCamData.data.length);
            if (wifiCamData.data.length > 0) {
                image = [[UIImage alloc] initWithData:wifiCamData.data];
                timeValue = wifiCamData.time;
            } else {
                NSLog(@"No data available");
            }
        } else {
            NSLog(@"wifiCamData is nil");
        }
        
        return @{
            @"image": image ?: [NSNull null],
            @"timeValue": @(timeValue)
        };
    }
}

- (CMSampleBufferRef)getBufferStreamFirst {
    WifiCamAVData *avData = [[PanCamSDK instance] getVideoData];
    if (avData.data.length <= 31) {
        NSLog(@"Error: First frame too short: %lu", (unsigned long)avData.data.length);
        return nil;
    }
    
    const uint8_t *bytes = (const uint8_t *)avData.data.bytes;
    NSUInteger offset = 31; // Skip SPS (4+19) + PPS (4+4)
    if (memcmp(bytes + offset, "\x00\x00\x00\x01", 4) != 0) {
        NSLog(@"Error: No I-frame after SPS/PPS");
        return nil;
    }
    offset += 4; // Skip start code
    uint32_t nalSize = (uint32_t)(avData.data.length - offset);
    uint8_t lengthBytes[4] = {
        (uint8_t)(nalSize >> 24), (uint8_t)(nalSize >> 16),
        (uint8_t)(nalSize >> 8), (uint8_t)nalSize
    };
    
    NSMutableData *nalData = [NSMutableData dataWithBytes:lengthBytes length:4];
    [nalData appendBytes:bytes + offset length:nalSize];
    
    CMBlockBufferRef blockBuffer = NULL;
    OSStatus status = CMBlockBufferCreateWithMemoryBlock(kCFAllocatorDefault,
                                                         (void *)nalData.bytes, nalData.length,
                                                         kCFAllocatorNull, NULL, 0, nalData.length,
                                                         0, &blockBuffer);
    if (status != noErr) {
        NSLog(@"Failed to create CMBlockBuffer: %d", (int)status);
        return nil;
    }
    
    CMSampleBufferRef sampleBuffer = NULL;
    const size_t sampleSizeArray[] = { nalData.length };
    status = CMSampleBufferCreateReady(kCFAllocatorDefault, blockBuffer,
                                       _decoderFormatDescription, 1, 0, NULL, 1,
                                       sampleSizeArray, &sampleBuffer);
    CFRelease(blockBuffer);
    if (status != noErr || !sampleBuffer) {
        NSLog(@"Failed to create CMSampleBuffer: %d", (int)status);
        return nil;
    }
    
    CFArrayRef attachments = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, YES);
    CFMutableDictionaryRef dict = (CFMutableDictionaryRef)CFArrayGetValueAtIndex(attachments, 0);
    CFDictionarySetValue(dict, kCMSampleAttachmentKey_DisplayImmediately, kCFBooleanTrue);
    CMTime presentationTime = CMTimeMakeWithSeconds(avData.time, 1000);
    CMSampleBufferSetOutputPresentationTimeStamp(sampleBuffer, presentationTime);
    
    return sampleBuffer;
}
- (CMSampleBufferRef)getBufferStreamOther {
    WifiCamAVData *avData = [[PanCamSDK instance] getVideoData];
    if (avData.data.length <= 4) {
        NSLog(@"Error: Data too short: %lu", (unsigned long)avData.data.length);
        return nil;
    }
    
    const uint8_t *bytes = (const uint8_t *)avData.data.bytes;
    NSUInteger offset = 0;
    NSMutableData *nalData = [NSMutableData data];
    
    if (memcmp(bytes + offset, "\x00\x00\x00\x01", 4) == 0) {
        offset += 4;
        // Check for SPS/PPS case
        if (bytes[offset] == 0x67) {
            offset += 19 + 4; // Skip SPS
            if (memcmp(bytes + offset - 4, "\x00\x00\x00\x01", 4) == 0 && bytes[offset] == 0x68) {
                offset += 4 + 4; // Skip PPS
            }
        }
        uint32_t nalSize = (uint32_t)(avData.data.length - offset);
        uint8_t lengthBytes[4] = {
            (uint8_t)(nalSize >> 24), (uint8_t)(nalSize >> 16),
            (uint8_t)(nalSize >> 8), (uint8_t)nalSize
        };
        [nalData appendBytes:lengthBytes length:4];
        [nalData appendBytes:bytes + offset length:nalSize];
    } else {
        NSLog(@"Error: Invalid NAL start code");
        return nil;
    }
    
    CMBlockBufferRef blockBuffer = NULL;
    OSStatus status = CMBlockBufferCreateWithMemoryBlock(kCFAllocatorDefault,
                                                         (void *)nalData.bytes, nalData.length,
                                                         kCFAllocatorNull, NULL, 0, nalData.length,
                                                         0, &blockBuffer);
    if (status != noErr) {
        NSLog(@"Failed to create CMBlockBuffer: %d", (int)status);
        return nil;
    }
    
    CMSampleBufferRef sampleBuffer = NULL;
    const size_t sampleSizeArray[] = { nalData.length };
    status = CMSampleBufferCreateReady(kCFAllocatorDefault, blockBuffer,
                                       _decoderFormatDescription, 1, 0, NULL, 1,
                                       sampleSizeArray, &sampleBuffer);
    CFRelease(blockBuffer);
    if (status != noErr || !sampleBuffer) {
        NSLog(@"Failed to create CMSampleBuffer: %d", (int)status);
        return nil;
    }
    
    CFArrayRef attachments = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, YES);
    CFMutableDictionaryRef dict = (CFMutableDictionaryRef)CFArrayGetValueAtIndex(attachments, 0);
    CFDictionarySetValue(dict, kCMSampleAttachmentKey_DisplayImmediately, kCFBooleanTrue);
    CMTime presentationTime = CMTimeMakeWithSeconds(avData.time, 1000);
    CMSampleBufferSetOutputPresentationTimeStamp(sampleBuffer, presentationTime);
    
    return sampleBuffer;
}

- (void)releaseSDK {
    [[PanCamSDK instance] removeObserver:_streamObserver];
    _streamObserver.listener.reset();
    self.streamObserver = nil;
    
    [_ctrl.actCtrl stopPreview];
    [[PanCamSDK instance] destroypanCamSDK];
    [[SDKBridge instance] destroySDK];
}

- (void)stopPreview {
    [[PanCamSDK instance] removeObserver:_streamObserver];
    _streamObserver.listener.reset();
    self.streamObserver = nil;
    
    [_ctrl.actCtrl stopPreview];
}

- (void)stopPlaybackPreview {
    @synchronized(self) {
        if (self.isStopping) {
            NSLog(@"stopPlaybackPreview already in progress, skipping");
            return;
        }
        self.isStopping = YES;
    }
    NSLog(@"stopPlaybackPreview called");
    [_ctrl.pbCtrl stop];
    [self removePlaybackObserver];
    
    //    if (_pcmPl) {
    //        dispatch_async(dispatch_get_main_queue(), ^{
    //            [self->_pcmPl stop];
    //        });
    //    }
    
    if (self.audioBuffer) {
        [self.audioBuffer setLength:0];
    }
    
    [[PanCamSDK instance] destroypanCamSDK];
    
    @synchronized(self) {
        self.isStopping = NO;
    }
}

- (BOOL)capableOf:(WifiCamAbility)ability {
    return [_camera.ability containsObject:@(ability)];
}

- (void)captureImage {
    NSLog(@"camera.previewMode: %lu", (unsigned long)_camera.previewMode);
    dispatch_async(dispatch_get_main_queue(), ^{
         if (self->_camera.previewMode == WifiCamPreviewModeCameraOff) {
            NSLog(@"Enable to capture image");
            if ([self capableOf:WifiCamAbilityStillCapture]) {
                NSLog(@"Support image capture");
                self->_camera.previewMode = WifiCamPreviewModeCameraOn;
            }

            stillCaptureDoneListener = make_shared<WifiCamSDKEventListener>(self, @selector(stopStillCapture));
            [[SDKBridge instance] addObserver:ICH_CAM_EVENT_CAPTURE_COMPLETE listener:stillCaptureDoneListener isCustomize:NO];
            
             [self addObserver:self forKeyPath:@"finishedAction"
                       options:NSKeyValueObservingOptionNew context:nil];
             
            int ret = [self->_ctrl.actCtrl capturePhoto];
             if (ret == ICH_SUCCEED) {
                 self.finishedAction = 10;
             } else {
                 self.finishedAction = -10;
             }
            NSLog(@"Captured photo result %d", ret);
             
             if (self.finishedAction == 10) {
                 self.finishedAction = 0;
             }
         }
    });
}

- (void)stopStillCapture
{
    NSLog(@"callback stopStillCapture");
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        [self->_ctrl.comCtrl removeObserver:ICH_CAM_EVENT_CAPTURE_COMPLETE
                             listener:stillCaptureDoneListener
                          isCustomize:NO];
        if (stillCaptureDoneListener) {
            stillCaptureDoneListener = NULL;
        }

        self->_camera.previewMode = WifiCamPreviewModeCameraOff;
    });
}


- (void)startMovieRecord {
    NSLog(@"_camera.cameraMode: %d", _camera.cameraMode);

    NSLog(@"camera.previewMode: %lu", (unsigned long)_camera.previewMode);
    
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self->_camera.previewMode == WifiCamPreviewModeVideoOff) {
            if ([self capableOf:WifiCamAbilityGetMovieRecordedTime]) {
                videoRecPostTimeListener = make_shared<WifiCamSDKEventListener>(self, @selector(postMovieRecordTime));
                [[SDKBridge instance] addObserver:(ICatchCamEventID)0x5001 listener:videoRecPostTimeListener isCustomize:YES];
                NSLog(@"Support to get recorded time!");
            } else {
                NSLog(@"Don't Support to get recorded time!");
            }
            
            [NSThread sleepForTimeInterval:0.7];
            
            BOOL ret = [self->_ctrl.actCtrl startMovieRecord];

            dispatch_async(dispatch_get_main_queue(), ^{
                if (ret) {
                    NSLog(@"Record started");
                    self->_camera.previewMode = WifiCamPreviewModeVideoOn;
                    [self addMovieRecListener];
                    if (![self->_videoCaptureTimer isValid]) {
                        self.videoCaptureTimer = [NSTimer scheduledTimerWithTimeInterval:1.0
                                                                                target  :self
                                                                                selector:@selector(movieRecordingTimerCallback:)
                                                                                userInfo:nil
                                                                                repeats :YES];
                    }
                    self->_isRecording = true;
                } else {
                    NSLog(@"Failed to start record");
                }
            });
        } else {
            NSLog(@"Unable to start record");
        }
    });
}

- (void)stopMovieRecord {
    NSLog(@"_camera.cameraMode: %d", _camera.cameraMode);
    NSLog(@"camera.previewMode: %lu", (unsigned long)_camera.previewMode);
    
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self->_camera.previewMode == WifiCamPreviewModeVideoOn) {
            
            if ([self capableOf:WifiCamAbilityGetMovieRecordedTime]) {
                if (videoRecPostTimeListener) {
                    videoRecPostTimeListener = NULL;
                }
            }
            
            BOOL ret = [self->_ctrl.actCtrl stopMovieRecord];
            
            dispatch_async(dispatch_get_main_queue(), ^{
                if (ret) {
                    NSLog(@"Record stopped");
                    self->_camera.previewMode = WifiCamPreviewModeVideoOff;
                    [self remMovieRecListener];
                    if ([self->_videoCaptureTimer isValid]) {
                        [self->_videoCaptureTimer invalidate];
                        self.movieRecordElapsedTimeInSeconds = 0;
                    }
                    self->_isRecording = false;
                } else {
                    NSLog(@"Failed to stop record");
                }
            });
         } else {
             NSLog(@"Unable to stop record");
         }
    });
}

- (void)startTimelapseRecord
{
    //[[SDKBridge instance] setCustomizeIntProperty:CustomizePropertyID_RecordStart value:1];
    NSLog(@"_camera.cameraMode: %d", _camera.cameraMode);

    NSLog(@"camera.previewMode: %lu", (unsigned long)_camera.previewMode);
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self->_camera.previewMode == WifiCamPreviewModeTimelapseOff) {
            [NSThread sleepForTimeInterval:0.7];
            
            BOOL ret = [self->_ctrl.actCtrl startTimelapseRecord];
            
            dispatch_async(dispatch_get_main_queue(), ^{
                if (ret) {
                    NSLog(@"Timelapse Record started");
                    self->_camera.previewMode = WifiCamPreviewModeTimelapseOn;
                    [self addMovieRecListener];
                    if (![self->_videoCaptureTimer isValid]) {
                        self.videoCaptureTimer = [NSTimer scheduledTimerWithTimeInterval:1.0
                                                                                target  :self
                                                                                selector:@selector(movieRecordingTimerCallback:)
                                                                                userInfo:nil
                                                                                repeats :YES];
                    }
                    self->_isRecording = true;
                } else {
                    NSLog(@"Failed to start record");
                }
            });
        };
    });
}

- (void)stopTimelapseRecord
{
    // [[SDKBridge instance] setCustomizeIntProperty:CustomizePropertyID_RecordStart value:0];
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self->_camera.previewMode == WifiCamPreviewModeTimelapseOn) {
            BOOL ret = [self->_ctrl.actCtrl stopTimelapseRecord];
            
            dispatch_async(dispatch_get_main_queue(), ^{
                if (ret) {
                    NSLog(@"Timelapse Record stopped");
                    self->_camera.previewMode = WifiCamPreviewModeTimelapseOff;
                    [self remMovieRecListener];
                    if ([self->_videoCaptureTimer isValid]) {
                        [self->_videoCaptureTimer invalidate];
                        self.movieRecordElapsedTimeInSeconds = 0;
                    }
                    self->_isRecording = false;
                } else {
                    NSLog(@"Failed to stop record");
                }
            });
        }
    });
}

- (void)addMovieRecListener
{
    // videoRecOffListener = make_shared<WifiCamSDKEventListener>(self, @selector(postVideoRecOff));
    // [_ctrl.comCtrl addObserver:ICH_CAM_EVENT_VIDEO_OFF
     //                  listener:videoRecOffListener isCustomize:NO];

    if ([self capableOf:WifiCamAbilityGetMovieRecordedTime]) {
        [self addObserver:self forKeyPath:@"movieRecordElapsedTimeInSeconds"
                  options:NSKeyValueObservingOptionNew context:nil];
    }
}


- (void)remMovieRecListener
{
    // [_ctrl.comCtrl removeObserver:ICH_CAM_EVENT_VIDEO_OFF
    //                      listener:videoRecOffListener
    //                   isCustomize:NO];
    // if (videoRecOffListener) {
    //     videoRecOffListener = NULL;
    // }

    if ([self capableOf:WifiCamAbilityGetMovieRecordedTime]) {
        if (self.observationInfo) {
            @try{
                [self removeObserver:self forKeyPath:@"movieRecordElapsedTimeInSeconds"];
            }@catch (NSException *exception) {}
        }
    }
}

-(void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
    if ([keyPath isEqualToString:@"movieRecordElapsedTimeInSeconds"]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSUInteger sec = [[change objectForKey:NSKeyValueChangeNewKey] unsignedIntegerValue];
            NSString* string = [Tool translateSecsToString:sec];
            NSLog(@"sec text %@", string);
            /// self.movieRecordTimerLabel.text = [Tool translateSecsToString:sec];
        });
    }
}


- (void)movieRecordingTimerCallback:(NSTimer *)sender {
    ++self.movieRecordElapsedTimeInSeconds;
    
    // NSLog(@"Increased record time %d", self.movieRecordElapsedTimeInSeconds);
}

- (void)postVideoRecOff
{
    NSLog(@"Video rec off");
}

- (void)postMovieRecordTime
{
    self.movieRecordElapsedTimeInSeconds = 0;
    
    NSLog(@"Post Movie increased record time %d", self.movieRecordElapsedTimeInSeconds);
    if (![_videoCaptureTimer isValid]) {
        self.videoCaptureTimer = [NSTimer scheduledTimerWithTimeInterval:1.0
                                                                target  :self
                                                                selector:@selector(movieRecordingTimerCallback:)
                                                                userInfo:nil
                                                                repeats :YES];
    }
}


- (void)updateAllProperty {
    [_ctrl.propCtrl updateAllProperty:_camera];
}

- (NSString *)getCurrentSettingValueByName:(NSString*)name {
    NSString* ret = @"";
    
    return ret;
}

@end
