//
//  SDK.m
//  SenaCamera
//
//  Created by 0 on 2/6/25.
//

#import <Foundation/Foundation.h>
#import "ICatchtekControl.h"
#import "ICatchtekReliant.h"
#import "ICatchCameraAssist.h"
#import "SDKBridge.h"
#import "SDKPrivate.h"
#import "Tool.h"
#include "WifiCamSDKEventListener.h"

@interface SDKBridge ()
@property (nonatomic) shared_ptr<ICatchCameraSession> session1;
//@property (nonatomic) shared_ptr<ICatchPancamPreview> preview;
@property (nonatomic) shared_ptr<ICatchCameraControl> control;
@property (nonatomic) shared_ptr<ICatchCameraProperty> prop;
@property (nonatomic) shared_ptr<ICatchCameraPlayback> playback;
//@property (nonatomic) shared_ptr<ICatchPancamVideoPlayback> vplayback;
@property (nonatomic) shared_ptr<ICatchCameraState> sdkState;
@property (nonatomic) shared_ptr<ICatchCameraInfo> sdkInfo;

@property (nonatomic) shared_ptr<ICatchCameraConfig> config1;
@property (nonatomic) shared_ptr<ICatchCameraAssist> assist;

@property (nonatomic) shared_ptr<ICatchFrameBuffer> videoFrameBufferA;
@property (nonatomic) shared_ptr<ICatchFrameBuffer> videoFrameBufferB;
@property (nonatomic) BOOL curVideoFrameBufferA;
@property (nonatomic) shared_ptr<ICatchFrameBuffer> audioTrackBufferA;
@property (nonatomic) shared_ptr<ICatchFrameBuffer> audioTrackBufferB;
@property (nonatomic) BOOL curAudioTrackBufferA;

@property (nonatomic) NSMutableData *videoData;
@property (nonatomic) NSMutableData *audioData;
@property (nonatomic) NSMutableData *videoPlaybackData;
@property (nonatomic) NSMutableData *audioPlaybackData;

@property (nonatomic) UIImage *autoDownloadImage;
@property (nonatomic) BOOL isStopped;
@property (nonatomic, readwrite) dispatch_queue_t sdkQueue;
@property (nonatomic, readwrite) BOOL isSDKInitialized;
@property (nonatomic, readwrite) BOOL isSupportAutoDownload;

@property(nonatomic) WifiCamObserver *globalObserver;

@property (nonatomic) NSRange videoRange;
@property (nonatomic) NSRange audioRange;
@end

@implementation SDKBridge

@synthesize downloadArray;
@synthesize downloadedTotalNumber;
@synthesize sdkQueue;
@synthesize isSDKInitialized;
@synthesize isSupportAutoDownload;

#pragma mark - SDK status
+ (SDKBridge *)instance {
    static SDKBridge *instance = nil;
    /*
     @synchronized(self) {
     if(!instance) {
     instance = [[self alloc] init];
     }
     }
     */
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[self alloc] initSingleton];
        instance.sdkQueue = dispatch_queue_create("WifiCam.GCD.Queue.SDKQ", DISPATCH_QUEUE_SERIAL);
    });
    return instance;
    
}

- (id)init {
    // Forbid calls to –init or +new
    NSAssert(NO, @"Cannot create instance of Singleton");
    
    // You can return nil or [self initSingleton] here,
    // depending on how you prefer to fail.
    return nil;
}

// Real (private) init method
- (id)initSingleton {
    if (self = [super init]) {
        // Init code
    }
    return self;
}

- (BOOL)disablePTPIP {
    bool ret = false;
    ret = self.config1->disablePTPIP();
    
    return ret == true ? YES : NO;
}

- (BOOL)enablePTPIP {
    bool ret = false;
    ret = self.config1->enablePTPIP();
    
    return ret == true ? YES : NO;
}

- (BOOL)initializeSDK {
    __block BOOL ret = NO;
    do {
        NSLog(@"---START INITIALIZE SDK(Data Access Layer)---");
        if (isSDKInitialized) {
            NSLog(@"---ALREADY initialized---");
            ret = YES;
            break;
        }
        
        self.session1 = ICatchCameraSession::createSession(100);
        
#if (SDK_DEBUG==1)
        auto log = ICatchCameraLog::getInstance();
        log->setDebugMode(true);
        log->setSystemLogOutput( true );
        log->setLog(ICH_CAM_LOG_TYPE_COMMON, true);
        log->setLogLevel(ICH_CAM_LOG_TYPE_COMMON, ICH_CAM_LOG_LEVEL_INFO);
        log->setLog(ICH_CAM_LOG_TYPE_THIRDLIB, true);
        log->setLogLevel(ICH_CAM_LOG_TYPE_THIRDLIB, ICH_CAM_LOG_LEVEL_INFO);
#endif
        
        if (self.session1 == NULL) {
            NSLog(@"Create session failed.");
            break;
        }
        
        NSLog(@"prepareSession");
        auto itrs = make_shared<ICatchINETTransport>([self getCameraIpAddr].UTF8String);
        if (self.session1->prepareSession(itrs) != ICH_SUCCEED)
        {
            NSLog(@"prepareSession failed");
            break;
        } else {
            if (self.session1->checkConnection() == false) {
                NSLog(@"self.session1 check camera connection return false.");
                break;
            }
        }
        NSLog(@"prepareSession done");
        
        //        self.preview = self.session1->getPreviewClient();
        self.control = self.session1->getControlClient();
        self.prop = self.session1->getPropertyClient();
        self.playback = self.session1->getPlaybackClient();
        //        self.vplayback = self.session1->getVideoPlaybackClient();
        self.sdkState = self.session1->getStateClient();
        self.sdkInfo = self.session1->getInfoClient();
        if (/*!_preview ||*/ !_control || !_prop || !_playback || !_sdkState || !_sdkInfo) {
            NSLog(@"SDK objects were nil");
            break;
        }
        
        self.config1 = self.session1->getCameraConfig(itrs);
        self.assist = self.session1->getCameraAssist(itrs);
        
        self.videoFrameBufferA = make_shared<ICatchFrameBuffer>(640 * 480 * 2);
        self.videoFrameBufferB = make_shared<ICatchFrameBuffer>(640 * 480 * 2);
        self.curVideoFrameBufferA = YES;
        self.audioTrackBufferA = make_shared<ICatchFrameBuffer>(1024 * 50);
        self.audioTrackBufferB = make_shared<ICatchFrameBuffer>(1024 * 50);
        self.curAudioTrackBufferA = YES;
        self.videoRange = NSMakeRange(0, 640 * 480 * 2);
        self.videoData = [[NSMutableData alloc] initWithCapacity:640 * 480 * 2];
        self.audioRange = NSMakeRange(0, 1024 * 50);
        self.audioData = [[NSMutableData alloc] init];
        self.audioPlaybackData = [[NSMutableData alloc] init];
        self.downloadArray = [[NSMutableArray alloc] init];
        ret = YES;
        
    } while (0);
    
    if (ret) {
        @synchronized(self) {
            isSDKInitialized = YES;
        }
        NSLog(@"---End---");
    } else {
        isSDKInitialized = NO;
        NSLog(@"---INITIALIZE SDK Failed---");
        if (self.session1) {
            self.session1 = NULL;
        }
    }
    
    [self addGlobalObserver];
    return ret;
}

- (void)addGlobalObserver {
    auto listener = make_shared<WifiCamSDKEventListener>(self, @selector(notifyDisconnectionEvent:));
    self.globalObserver = [[WifiCamObserver alloc] initWithListener:listener eventType:ICH_CAM_EVENT_CONNECTION_DISCONNECTED isCustomized:NO isGlobal:YES];
    [[SDKBridge instance] addObserver:_globalObserver];
    NSLog(@"added SDK disconnected event");
}

- (void)removeGlobalObserver {
    [[SDKBridge instance] removeObserver:_globalObserver];
    _globalObserver.listener = NULL;
    self.globalObserver = nil;
}

-(void)notifyDisconnectionEvent:(NSNotification *)note {
    NSLog(@"SDK disconnected event happend");
    [[NSNotificationCenter defaultCenter] postNotificationName:@"SDKDisconnectedNotification" object:nil];
}

- (NSString *)getCameraIpAddr
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    BOOL enableLive = [defaults boolForKey:@"PreferenceSpecifier:YouTube_Live"];
    NSString *ipAddr = [defaults stringForKey:@"ipAddr"];
    if (ipAddr == nil) {
        ipAddr = @"192.168.1.1";
    }
    NSLog(@"ipAddr: %@", ipAddr);
    
    if (enableLive && ipAddr) {
        return ipAddr;
    } else {
        return @"192.168.1.1";
    }
}

- (void)
destroySDK
{
    @synchronized(self) {
        if(isSDKInitialized) {
            isSDKInitialized = NO;
        } else {
            NSLog(@"The SDK instance has been destroyed!");
            return;
        }
    }
    NSLog(@"%s", __func__);
    if (self.session1) {
        NSLog(@"start destory session");
        self.session1->destroySession();
        self.session1 = NULL;
        NSLog(@"destory session done");
    }
    
    if (_videoFrameBufferA) {
        _videoFrameBufferA = NULL;
    }
    if (_videoFrameBufferB) {
        _videoFrameBufferB = NULL;
    }
    if (_audioTrackBufferA) {
        _audioTrackBufferA = NULL;
    }
    if (_audioTrackBufferB) {
        _audioTrackBufferB = NULL;
    }
    
//    self.preview = NULL;
    self.control = NULL;
    self.prop = NULL;
    self.playback = NULL;
//    self.vplayback = NULL;
    self.sdkState = NULL;
    self.sdkInfo = NULL;
    NSLog(@"Over");
    [self removeGlobalObserver];
}

-(void)cleanUpDownloadDirectory
{
    [self cleanTemp];
}

-(void)enableLogSdkAtDiretctory:(NSString *)directoryName
                         enable:(BOOL)enable
{
    auto log = ICatchCameraLog::getInstance();
    if (enable) {
        log->setFileLogPath(string([directoryName UTF8String]));
        log->setFileLogOutput(true);
        log->setSystemLogOutput(false);
        log->setLog(ICH_CAM_LOG_TYPE_COMMON, true);
        log->setLogLevel(ICH_CAM_LOG_TYPE_COMMON, ICH_CAM_LOG_LEVEL_DEBUG);
        log->setLog(ICH_CAM_LOG_TYPE_THIRDLIB, true);
        log->setLogLevel(ICH_CAM_LOG_TYPE_THIRDLIB, ICH_CAM_LOG_LEVEL_DEBUG);
        log->setDebugMode(true);
    } else {
        log->setFileLogOutput(false);
        log->setSystemLogOutput(false);
        log->setLog(ICH_CAM_LOG_TYPE_COMMON, false);
        log->setLog(ICH_CAM_LOG_TYPE_THIRDLIB, false);
    }
}

-(BOOL)isConnected
{
    BOOL retVal = NO;
    if (self.session1 && self.session1->checkConnection()) {
        retVal = YES;
    }
    return retVal;
}

-(NSString *)retrieveCameraFWVersion
{
    // return [NSString stringWithFormat:@"%s", _sdkInfo->getCameraFWVersion().c_str()];
    return [self getCustomizePropertyStringValue:CustomizePropertyID_FWVersion];
}

-(NSString *)retrieveCameraProductName
{
    return [NSString stringWithFormat:@"%s", _sdkInfo->getCameraProductName().c_str()];
}

-(NSString *)retrieveCameraSDKVersion
{
    //return [NSString stringWithFormat:@"%s", _sdkInfo->getSDKVersion().c_str()];
    return [self getCustomizePropertyStringValue:CustomizePropertyID_SDKVersion];
}

- (shared_ptr<ICatchVideoFormat>)getCurrentStreamingInfo
{
    ICatchVideoFormat format;
    
    if (_prop) {
        _prop->getCurrentStreamingInfo(format);
        
        NSLog(@"video format: %d", format.getCodec());
        NSLog(@"video w,h: %d, %d", format.getVideoW(), format.getVideoH());
    } else {
        NSLog(@"SDK doesn't work!!!");
    }
    
    return make_shared<ICatchVideoFormat>(format);
}

- (BOOL)isMediaStreamOn {
    BOOL retVal = NO;
    
    if (_sdkState && _sdkState->isStreaming() == true) {
        retVal = YES;
    }
    return retVal;
}

-(void)cleanTemp
{
    NSArray *tmpDirectoryContents = [[NSFileManager defaultManager] contentsOfDirectoryAtPath:NSTemporaryDirectory() error:nil];
    for (NSString *file in  tmpDirectoryContents) {
        [[NSFileManager defaultManager] removeItemAtPath:[NSString stringWithFormat:@"%@%@", NSTemporaryDirectory(), file] error:nil];
    }
    
    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *documentsDirectory = [paths objectAtIndex:0];
    NSArray *documentsDirectoryContents = [[NSFileManager defaultManager] contentsOfDirectoryAtPath:documentsDirectory error:nil];
    NSString *logFilePath = nil;
    for (NSString *fileName in  documentsDirectoryContents) {
        if (![fileName isEqualToString:@"Camera.sqlite"] && ![fileName isEqualToString:@"Camera.sqlite-shm"] && ![fileName isEqualToString:@"Camera.sqlite-wal"]) {
            
            logFilePath = [documentsDirectory stringByAppendingPathComponent:fileName];
            [[NSFileManager defaultManager] removeItemAtPath:logFilePath error:nil];
        }
    }
    
}

#pragma mark - CONTROL
- (WCRetrunType)capturePhoto {
    WCRetrunType retVal = WCRetSuccess;
    
    do {
        if (_sdkState && _sdkState->isCameraBusy() == false) {
            int ret = _control->capturePhoto();
            NSLog(@"capturePhoto: %d", ret);
            
            if (_control && ret != ICH_SUCCEED) {
                retVal = WCRetFail;
                break;
            }
        } else {
            retVal = WCRetFail;
            break;
        }
    } while (0);
    
    return retVal;
}

- (WCRetrunType)triggerCapturePhoto
{
    WCRetrunType retVal = WCRetSuccess;
    
    do {
        if (_sdkState && _sdkState->isCameraBusy() == false) {
            NSLog(@"Trigger capture.");
            if (_control && _control->triggerCapturePhoto() != ICH_SUCCEED) {
                retVal = WCRetFail;
                break;
            }
        } else {
            NSLog(@"Camera Busy!!!");
            retVal = WCRetFail;
            break;
        }
    } while (0);
    
    return retVal;
}

- (BOOL)startMovieRecord {
    if (!_control) {
        NSLog(@"SDK doesn't working.");
        return NO;
    }

    int retVal = _control->startMovieRecord();
    NSLog(@"%s : retVal: %d", __func__, retVal);
    return retVal==ICH_SUCCEED?YES:NO;
}

- (BOOL)stopMovieRecord {
    if (!_control) {
        NSLog(@"SDK doesn't working.");
        return NO;
    }

    int retVal = _control->stopMovieRecord();
    NSLog(@"%s : retVal: %d", __func__, retVal);
    return retVal==ICH_SUCCEED?YES:NO;
}

-(BOOL)startTimelapseRecord {
    if (!_control) {
        NSLog(@"SDK doesn't working.");
        return NO;
    }
    int retVal = ICH_SUCCEED;
    retVal = _control->startTimeLapse();
    return retVal==ICH_SUCCEED?YES:NO;
}

-(BOOL)stopTimelapseRecord {
    if (!_control) {
        NSLog(@"SDK doesn't working.");
        return NO;
    }
    int retVal = ICH_SUCCEED;
    retVal = _control->stopTimeLapse();
    return retVal==ICH_SUCCEED?YES:NO;
}

- (void)addObserver:(ICatchCamEventID)eventTypeId listener:(shared_ptr<ICatchICameraListener >)listener isCustomize:(BOOL)isCustomize
{
    if (listener && _control) {
        int ret = ICH_UNKNOWN_ERROR;

        if (isCustomize) {
            ret = _control->addCustomEventListener(eventTypeId, listener);
            if (ret == ICH_SUCCEED) {
                NSLog(@"add customize eventTypeId: 0x%x listener succeed.", eventTypeId);
            } else {
                NSLog(@"add customize eventTypeId: 0x%x listener failed, ret: %d", eventTypeId, ret);
            }
        } else {
            ret = _control->addEventListener(eventTypeId, listener);
            if (ret == ICH_SUCCEED) {
                NSLog(@"add eventTypeId: 0x%x listener succeed.", eventTypeId);
            } else {
                NSLog(@"add eventTypeId: 0x%x listener failed, ret: %d", eventTypeId, ret);
            }
        }
    } else  {
        NSLog(@"listener is null");
    }
    
}

-(void)addObserver:(WifiCamObserver *)observer;
{
    if (observer.listener) {
        if (observer.isGlobal) {
            int ret = ICH_UNKNOWN_ERROR;
            ret = self.assist->addEventListener(observer.eventType, observer.listener, true);
            if (ret == ICH_SUCCEED) {
                NSLog(@"Add global event(0x%x,%p) listener succeed.", observer.eventType, observer);
            } else {
                NSLog(@"Add global event(0x%x,%p) listener failed.", observer.eventType, observer);
            }
            return;
        } else {
            if (_control) {
                int ret = ICH_UNKNOWN_ERROR;

                if (observer.isCustomized) {
                    ret = _control->addCustomEventListener(observer.eventType, observer.listener);
                    if (ret == ICH_SUCCEED) {
                        NSLog(@"add customize eventTypeId: 0x%x listener succeed.", observer.eventType);
                    } else {
                        NSLog(@"add customize eventTypeId: 0x%x listener failed, ret: %d", observer.eventType, ret);
                    }
                } else {
                    ret = _control->addEventListener(observer.eventType, observer.listener);
                    if (ret == ICH_SUCCEED) {
                        NSLog(@"add eventTypeId: 0x%x listener succeed.", observer.eventType);
                    } else {
                        NSLog(@"add eventTypeId: 0x%x listener failed, ret: %d", observer.eventType, ret);
                    }
                }
            } else {
                NSLog(@"SDK isn't working.");
            }
        }
    } else  {
        NSLog(@"listener is null");
    }
}

-(void)removeObserver:(WifiCamObserver *)observer {
    if (observer.listener) {
        if (observer.isGlobal) {
            int ret = ICH_UNKNOWN_ERROR;
            ret = self.assist->removeEventListener(observer.eventType, observer.listener, true);
            if (ret == ICH_SUCCEED) {
                NSLog(@"Remove global event(0x%x,%p) listener succeed.", observer.eventType, observer);
            } else {
                NSLog(@"Remove global event(0x%x,%p) listener failed.", observer.eventType, observer);
            }
            return;
        } else {
            if (_control) {
                int ret = ICH_UNKNOWN_ERROR;

                if (observer.isCustomized) {
                    ret = _control->removeCustomEventListener(observer.eventType, observer.listener);
                    if (ret == ICH_SUCCEED) {
                        NSLog(@"Remove customize eventTypeId: 0x%x listener succeed.", observer.eventType);
                    } else {
                        NSLog(@"Remove customize eventTypeId: 0x%x listener failed, ret: %d", observer.eventType, ret);
                    }
                } else {
                    ret = _control->removeEventListener(observer.eventType, observer.listener);
                    if (ret == ICH_SUCCEED) {
                        NSLog(@"Remove eventTypeId: 0x%x listener succeed.", observer.eventType);
                    } else {
                        NSLog(@"Remove eventTypeId: 0x%x listener failed, ret: %d", observer.eventType, ret);
                    }
                }
            } else {
                NSLog(@"SDK isn't working.");
            }
            
        }
    } else  {
        NSLog(@"listener is null");
    }
}

- (void)removeObserver:(ICatchCamEventID)eventTypeId listener:(shared_ptr<ICatchICameraListener >)listener isCustomize:(BOOL)isCustomize
{
    if (listener && _control) {
        int ret = ICH_UNKNOWN_ERROR;

        if (isCustomize) {
            ret = _control->removeCustomEventListener(eventTypeId, listener);
            if (ret == ICH_SUCCEED) {
                NSLog(@"Remove customize eventTypeId: 0x%x listener succeed.", eventTypeId);
            } else {
                NSLog(@"Remove customize eventTypeId: 0x%x listener failed, ret: %d", eventTypeId, ret);
            }
        } else {
            ret = _control->removeEventListener(eventTypeId, listener);
            if (ret == ICH_SUCCEED) {
                NSLog(@"Remove eventTypeId: 0x%x listener succeed.", eventTypeId);
            } else {
                NSLog(@"Remove eventTypeId: 0x%x listener failed, ret: %d", eventTypeId, ret);
            }
        }
    } else  {
        NSLog(@"listener is null");
    }
}

- (BOOL)formatSD {
    if (!_control) {
        NSLog(@"SDK doesn't working.");
        return NO;
    }
    int retVal = ICH_SUCCEED;
    retVal = _control->formatStorage();
    NSLog(@"formatStorage : %d", retVal);
    return retVal == ICH_SUCCEED ? YES : NO;
}

- (WCRetrunType)checkSDExist {
    if (!_control) {
        NSLog(@"SDK doesn't working.");
        return WCRetFail;
    }

    bool retVal = true;
    int ret = _control->isSDCardExist(retVal);
    if (ret == ICH_SUCCEED) {
        if(retVal == false) {
            NSLog(@"SD card isn't exist.");
            return WCRetNoSD;
        }
    } else {
        NSLog(@"CheckSDExist failed. %d", ret);
        return WCRetFail;
    }
    
    NSLog(@"SD card is exist.");
    return WCRetSuccess;
}

- (BOOL)zoomIn {
    if (!_control) {
        NSLog(@"SDK doesn't working.");
        return NO;
    }
    int ret = _control->zoomIn();
    if (ret != ICH_SUCCEED) {
        NSLog(@"ZoomIn failed. %d", ret);
        return NO;
    } else {
        return YES;
    }
    
}

- (BOOL)zoomOut {
    if (!_control) {
        NSLog(@"SDK doesn't working.");
        return NO;
    }
    int ret = _control->zoomOut();
    if (ret != ICH_SUCCEED) {
        NSLog(@"ZoomOut failed. %d", ret);
        return NO;
    } else {
        return YES;
    }
    
}

- (int)changePreviewMode:(ICatchCamPreviewMode)mode {
    int newValue = ICH_UNKNOWN_ERROR;
    
    if (_control) {
        newValue = _control->changePreviewMode(mode);
        NSLog(@"changePreviewMode : %d", newValue);
    }
    
    return newValue;
}

#pragma mark - PLAYBACK

- (BOOL)setFileListAttribute:(NSUInteger)type order:(NSUInteger)order takenBy:(NSUInteger)takenBy {
    if (!_playback) {
         NSLog(@"SDK doesn't working.");
         return NO;
     }
    
    int ret = _playback->setFileListAttribute(static_cast<unsigned int>(type), static_cast<unsigned int>(order), static_cast<unsigned int>(takenBy));
    NSLog(@"Set fileList attribute, ret: %d", ret);
    if (ret != ICH_SUCCEED) {
        NSLog(@"Set fileList attribute failed, ret: %d", ret);
        return NO;
    } else {
        return YES;
    }
}

- (int)requestFileCount {
    int fileCount = 0;
    
    if (_playback) {
        int ret = _playback->getFileCount(fileCount);
        
        if (ret != ICH_SUCCEED) {
            NSLog(@"Get file count failed, ret: %d", ret);
        }
    }

    NSLog(@"Current file count: %d", fileCount);
    return fileCount;
}

- (vector<shared_ptr<ICatchFile>>)requestFileListOfType:(WCFileType)fileType startIndex:(int)startIndex endIndex:(int)endIndex
{
    NSLog(@"Get files using segmentation, startIndex: %d, endIndex: %d", startIndex, endIndex);
    int ret = -1;
    vector<shared_ptr<ICatchFile>> list;
    if (_playback) {
        switch (fileType) {
            case WCFileTypeImage:
                ret = _playback->listFiles(ICH_FILE_TYPE_IMAGE, startIndex, endIndex, list, 60);
                if (ret != ICH_SUCCEED) {
                    NSLog(@"Get Image ListFiles failed, ret: %d", ret);
                }
                break;
                
            case WCFileTypeVideo:
                ret = _playback->listFiles(ICH_FILE_TYPE_VIDEO, startIndex, endIndex, list, 60);
                if (ret != ICH_SUCCEED) {
                    NSLog(@"Get Video ListFiles failed, ret: %d", ret);
                }
                break;
                
            case WCFileTypeAll:
                ret = _playback->listFiles(ICH_FILE_TYPE_ALL, startIndex, endIndex, list, 60);
                if (ret != ICH_SUCCEED) {
                    NSLog(@"Get All ListFiles failed, ret: %d", ret);
                }
                break;
                
            case WCFileTypeAudio:
            case WCFileTypeText:
            case WCFileTypeUnknow:
            default:
                break;
        }
    } else {
        NSLog(@"SDK doesn't working.");
    }
    
    NSLog(@"listSize: %lu", list.size());
    return list;
}

- (vector<shared_ptr<ICatchFile>>)requestFileListOfType:(WCFileType)fileType
{
    int ret = -1;
    int startIndex = 1;
    int endIndex = [self requestFileCount];
    vector<shared_ptr<ICatchFile>> list;
    if (_playback) {
        switch (fileType) {
            case WCFileTypeImage:
                ret = _playback->listFiles(ICH_FILE_TYPE_IMAGE, list);
                if (ret != ICH_SUCCEED) {
                    NSLog(@"Get Image ListFiles failed, ret: %d", ret);
                }
                break;
                
            case WCFileTypeVideo:
                ret = _playback->listFiles(ICH_FILE_TYPE_VIDEO, list);
                if (ret != ICH_SUCCEED) {
                    NSLog(@"Get Video ListFiles failed, ret: %d", ret);
                }
                break;
                
            case WCFileTypeAll:
                ret = _playback->listFiles(ICH_FILE_TYPE_ALL,startIndex, endIndex, list, 60);
                if (ret != ICH_SUCCEED) {
                    NSLog(@"Get All ListFiles failed, ret: %d", ret);
                }
                break;
                
            case WCFileTypeAudio:
            case WCFileTypeText:
            case WCFileTypeUnknow:
            default:
                break;
        }
    } else {
        NSLog(@"SDK doesn't working.");
    }
    
    NSLog(@"listSize: %lu", list.size());
    return list;
}

- (vector<shared_ptr<ICatchFile>>)requestHugeFileListOfType:(WCFileType)fileType maxNum:(int)maxNum
{
    NSLog(@"Get files using segmentation.");
    vector<shared_ptr<ICatchFile>> list;
    int FileCount = 0;
    int startIndex = 1;
    int endIndex = 0;
    if (_playback) {
        int ret = _playback->getFileCount(FileCount); // get total files count
        if (ret != ICH_SUCCEED) {
            NSLog(@"getFileCount failed, ret: %d", ret);
            return list;
        }
    } else {
        NSLog(@"SDK doesn't working.");
    }
    
    if (FileCount <= 0){
        NSLog(@"Number of files obtained: %d", FileCount);
        return list;
    }
    
    if (FileCount < maxNum){
        startIndex = 1;
        endIndex = FileCount;
    } else {
        startIndex = 1;
        endIndex = maxNum;
    }
    
    while(FileCount >= startIndex ) {
        NSLog(@"start getFileList from startIndex %d to endIndex %d",startIndex,endIndex);
        vector<shared_ptr<ICatchFile>> tempList;
        switch (fileType) {
            case WCFileTypeImage:
                _playback->listFiles(ICH_FILE_TYPE_IMAGE, startIndex, endIndex, tempList, 60);
                break;
                
            case WCFileTypeVideo:
                _playback->listFiles(ICH_FILE_TYPE_VIDEO, startIndex, endIndex, tempList, 60);
                break;
                
            case WCFileTypeAll:
                _playback->listFiles(ICH_FILE_TYPE_ALL, startIndex, endIndex, tempList, 60);
                break;
                
            case WCFileTypeAudio:
            case WCFileTypeText:
            case WCFileTypeUnknow:
            default:
                break;
        }
        // append to the end of list
        if (tempList.size() > 0) {
            list.insert(list.end(),tempList.begin(),tempList.end());
        }
        
        startIndex = endIndex + 1;
        if (endIndex + maxNum > FileCount) {
            endIndex = FileCount;
        } else {
            endIndex = endIndex + maxNum;
        }
        
        NSLog(@"end getFileList startIndex=%d endInex=%d", startIndex , endIndex);
    }
    
    NSLog(@"listSize: %lu", list.size());
    return list;
}


/*********************** Write UIImage to local *************************/
- (void)writeImageDataToFile:(UIImage *)image andName:(NSString *)fileName {
    // Create paths to output images
    NSString  *pngPath = [NSHomeDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"Documents/%@.png" , fileName]];
    //NSString  *jpgPath = [NSHomeDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"Documents/%@.jpg", fileName]];
    
    // Write a UIImage to JPEG with minimum compression (best quality)
    // The value 'image' must be a UIImage object
    // The value '1.0' represents image compression quality as value from 0.0 to 1.0
    //[UIImageJPEGRepresentation(image, 1.0) writeToFile:jpgPath atomically:YES];
    
    // Write image to PNG
    [UIImagePNGRepresentation(image) writeToFile:pngPath atomically:YES];
    
    // Let's check to see if files were successfully written...
    
    // Create file manager
    NSError *error;
    NSFileManager *fileMgr = [NSFileManager defaultManager];
    
    // Point to Document directory
    NSString *documentsDirectory = [NSHomeDirectory() stringByAppendingPathComponent:@"Documents"];
    
    // Write out the contents of home directory to console
    NSLog(@"Documents directory: %@", [fileMgr contentsOfDirectoryAtPath:documentsDirectory error:&error]);
}

- (UIImage *)requestImage:(shared_ptr<ICatchFile>)f
{
    if (!f || !_playback) {
        NSLog(@"Invalid ICatchFile pointer used for downloading. / SDK doesn't working.");
        return nil;
    }
    
    NSLog(@"fileWidth:%d, fileHeight:%d", f->getFileWidth(), f->getFileHeight());
    UIImage* image = nil;
    BOOL compression = NO;
    
//    ICatchFrameBuffer *picBuf = new ICatchFrameBuffer(3648*2736/2);
    auto picBuf = make_shared<ICatchFrameBuffer>(640*480);
    if (picBuf == NULL) {
        NSLog(@"new failed");
        return nil;
    }
    //int ret = _playback->downloadFile(f, picBuf);
    int ret = _playback->getQuickview(f, picBuf);
    
    if (/*ret == ICH_BUF_TOO_SMALL || ret == ICH_CAM_MTP_GET_OBJECTS_ERROR*/
        ICH_SUCCEED != ret) {
            NSLog(@"getQuickview failed");
        picBuf = NULL;
        picBuf = make_shared<ICatchFrameBuffer>(3648*2736);
        if (picBuf == NULL) {
            NSLog(@"New failed");
            return nil;
        }
        int retVal = _playback->downloadFile(f, picBuf);
        if(ICH_SUCCEED == retVal) {
            NSLog(@"downloadFile succeed");
        } else {
            NSLog(@"downloadFile failed : %d", retVal);
        }
        compression = YES;
    } else {
        NSLog(@"getQuickview succeed");
    }
    
    if (picBuf->getFrameSize() <=0) {
        NSLog(@"picBuf is empty");
        return nil;
    }
    NSData *imageData = [NSData dataWithBytes:picBuf->getBuffer()
                                       length:picBuf->getFrameSize()];
    picBuf = NULL;
    image = [UIImage imageWithData:imageData];
    
    uint w = f->getFileWidth();
    uint h = f->getFileHeight();
    if (compression && w>0 && h>0) {
        
        NSLog(@"w: %d, h:%d", w, h);
        
        CGSize size = CGSizeMake(w * 0.5, h * 0.5);
        UIGraphicsBeginImageContext(size);
        [image drawInRect:CGRectMake(0, 0, size.width, size.height)];
        image = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
    }
    
    return image;
}

- (UIImage *)requestThumbnail:(shared_ptr<ICatchFile>)f {
    UIImage *retImg = nil;
    do {
        if (!f || !_playback) {
            NSLog(@"Invalid ICatchFile pointer used for download thumbnail. / SDK doesn't working.");
            break;
        }
        auto thumbBuf = make_shared<ICatchFrameBuffer>(640*360*2);
        if (thumbBuf == NULL) {
            NSLog(@"new failed");
            break;
        }
        
        int ret = _playback->getThumbnail(f, thumbBuf);
        if (ICH_BUF_TOO_SMALL == ret) {
            NSLog(@"ICH_BUF_TOO_SMALL");
            break;
        }
        if (thumbBuf->getFrameSize() <=0) {
            NSLog(@"thumbBuf's data size <= 0, ret: %d", ret);
            break;
        }
        NSData *imageData = [NSData dataWithBytes:thumbBuf->getBuffer()
                                           length:thumbBuf->getFrameSize()];
        
        
        UIImage *thumbnail = [UIImage imageWithData:imageData];
        
        if (f->getFileType() == ICH_FILE_TYPE_VIDEO
            && [[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPad) {
            UIImage *videoIcon = [UIImage imageNamed:@"image_video"];
            NSArray *imgArray = [[NSArray alloc] initWithObjects:videoIcon, nil];
            NSArray *imgPointArray = [[NSArray alloc] initWithObjects:@(5.0), @(thumbnail.size.height - videoIcon.size.height/2.0 - 5.0), nil];
            retImg = [Tool mergedImageOnMainImage:thumbnail WithImageArray:imgArray AndImagePointArray:imgPointArray];
        } else {
            retImg = thumbnail;
        }
        
        thumbBuf = NULL;
    } while (0);
    

//    [self writeImageDataToFile:retImg andName:[NSString stringWithFormat:@"%s" ,f->getFileName().c_str()]];
    return retImg;
}

-(BOOL)deleteFile:(shared_ptr<ICatchFile>)f
{
    int ret = -1;
    if (!f || !_playback) {
        NSLog(@"Invalid ICatchFile pointer used for deleting. / SDK doesn't working.");
        return NO;
    }
    switch (f->getFileType()) {
        case ICH_FILE_TYPE_IMAGE:
            ret = _playback->deleteFile(f);
            break;
            
        case ICH_FILE_TYPE_VIDEO:
            ret = _playback->deleteFile(f);
            break;
            
        case ICH_FILE_TYPE_AUDIO:
        case ICH_FILE_TYPE_TEXT:
        case ICH_FILE_TYPE_ALL:
        case ICH_FILE_TYPE_UNKNOWN:
        default:
            break;
    }
    
    if (ret != ICH_SUCCEED) {
        NSLog(@"Delete failed.");
        return NO;
    } else {
        return YES;
    }
}

-(BOOL)uploadFile:(string)localPath remoteFilePath:(string)remotePath
{
    if (!_playback) {
        NSLog(@"Can't upload file because playback is nil");
        return NO;
    }
    
    int ret = _playback->uploadFile(localPath, remotePath);
    
    return ret == 0 ? true : false;
}
- (void)timerFireMethod:(NSTimer*)theTimer//弹出框
{
    UIAlertView *promptAlert = (UIAlertView*)[theTimer userInfo];
    [promptAlert dismissWithClickedButtonIndex:0 animated:NO];
    promptAlert = nil;
}

- (void)               image: (UIImage *) image
    didFinishSavingWithError: (NSError *) error
                 contextInfo: (void *) contextInfo;
{
    if (error) {
        NSLog(@"Error: %@", [error userInfo]);
    } else {
        NSLog(@"image Saved");
        
        
    }
}

- (void)               video: (NSString *) videoPath
    didFinishSavingWithError: (NSError *) error
                 contextInfo: (void *) contextInfo;
{
    
    if (error) {
        NSLog(@"Error: %@", [error userInfo]);
    } else {
        NSLog(@"video Saved");
        
        NSLog(@"Delete temp video: %@", videoPath);
        [[NSFileManager defaultManager] removeItemAtPath:videoPath error:nil];
    }
}

- (void)cancelDownload
{
    if (_playback) {
        int ret = _playback->cancelFileDownload();
        NSLog(@"Downloading Canceled: %d", ret);
    } else {
        NSLog(@"_playback is null");
    }
    
}

- (NSString *)p_downloadFile:(shared_ptr<ICatchFile>)f {
    if (!f || !_playback) {
        NSLog(@"f is NULL or SDK doesn't working.");
        return nil;
    }
    NSString *fileName = [NSString stringWithUTF8String:f->getFileName().c_str()];
    NSString *locatePath = [NSString stringWithFormat:@"%@%@", NSTemporaryDirectory(), fileName];
    int ret = _playback->downloadFile(f, [locatePath cStringUsingEncoding:NSUTF8StringEncoding]);
    
    NSLog(@"Download File, ret : %d", ret);
    if (ret != ICH_SUCCEED) {
        locatePath = nil;
    } else {
        
        NSLog(@"locatePath: %@", locatePath);
        
        NSString *filePath = [NSString stringWithFormat:@"%s", f->getFilePath().c_str()];
        NSLog(@"set file path %@ to 0xD83B", filePath);
        [self setCustomizeStringProperty:0xD83B value:filePath];
        
    }
    
    return locatePath;
}

-(BOOL)setCustomizeStringProperty:(int)propid value:(NSString *)value {
    string stringValue = [value cStringUsingEncoding:NSUTF8StringEncoding];
    printf("set customized string property %d to : %s\n", propid, stringValue.c_str());
    int ret = 1;
    if (_prop) {
        ret = _prop->setPropertyValue(propid, stringValue);
    } else {
        NSLog(@"SDK doesn't working.");
    }
    
    NSLog(@"setProperty id:%d, value:%@, ret : %d",propid,value, ret);
    return ret == ICH_SUCCEED ? YES : NO;
}


-(BOOL)downloadFile:(shared_ptr<ICatchFile>)f
{
    static dispatch_once_t onceToken;

    BOOL retVal = NO;
    NSURL *fileURL = nil;
    NSString *locatePath = [self p_downloadFile:f];
    if (locatePath) {
//        fileURL = [NSURL URLWithString:locatePath];
        fileURL = [NSURL fileURLWithPath:locatePath];
    } else {
        return retVal;
    }
    
    NSString *fileName = [NSString stringWithUTF8String:f->getFileName().c_str()];
    switch (f->getFileType()) {
        case ICH_FILE_TYPE_IMAGE:
            if (locatePath) {
                self.autoDownloadImage = [UIImage imageWithContentsOfFile:locatePath];
                // retVal = [self addNewAssetWithURL:fileURL toAlbum:@"MobileCamApp"/*@"SBCapp"*//*@"WiFiCam"*/ andFileType:ICH_FILE_TYPE_IMAGE];
                retVal = [self saveMediaToAlbum:fileURL albumName:@"MobileCamApp" fileName:fileName fileType:ICH_FILE_TYPE_IMAGE];
                ++self.downloadedTotalNumber;
            }
            break;
            
        case ICH_FILE_TYPE_VIDEO:
            if (locatePath && UIVideoAtPathIsCompatibleWithSavedPhotosAlbum(locatePath)) {
                retVal = [self saveMediaToAlbum:fileURL albumName:@"MobileCamApp" fileName:fileName fileType:ICH_FILE_TYPE_VIDEO];
                //retVal = [self addNewAssetWithURL:fileURL toAlbum:@"MobileCamApp"/*@"SBCapp"*//*@"WiFiCam"*/ andFileType:ICH_FILE_TYPE_VIDEO];
                ++self.downloadedTotalNumber;
            } else {
                NSLog(@"The specified video can not be saved to user’s Camera Roll album");
            }
            break;
            
        case ICH_FILE_TYPE_AUDIO:
        case ICH_FILE_TYPE_TEXT:
        case ICH_FILE_TYPE_ALL:
        case ICH_FILE_TYPE_UNKNOWN:
        default:
            NSLog(@"Unsupported file type to download right now!!");
            break;
    }
    
    return retVal;
}

- (BOOL)openFileTransChannel
{
    if (!_playback) {
        NSLog(@"SDK doesn't work!!!");
        return NO;
    }
    
    int retVal = _playback->openFileTransChannel();
    if (retVal == ICH_SUCCEED) {
        NSLog(@"openFileTransChannel succeed.");
        return YES;
    } else {
        NSLog(@"openFileTransChannel failed: %d", retVal);
        return NO;
    }
}

- (BOOL)closeFileTransChannel
{
    if (!_playback) {
        NSLog(@"SDK doesn't work!!!");
        return NO;
    }
    
    int retVal = _playback->closeFileTransChannel();
    if (retVal == ICH_SUCCEED) {
        NSLog(@"closeFileTransChannel succeed.");
        return YES;
    } else {
        NSLog(@"closeFileTransChannel failed: %d", retVal);
        return NO;
    }
}

- (NSArray *)createMediaDirectory
{
    BOOL isDir = NO;
    BOOL isDirExist= NO;
    
    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *documentsDirectory = [paths objectAtIndex:0];
    NSString *mediaDirectory = [documentsDirectory stringByAppendingPathComponent:@"MobileCamApp-Medias"];
    
    isDirExist = [[NSFileManager defaultManager] fileExistsAtPath:mediaDirectory isDirectory:&isDir];
    if (!(isDir && isDirExist)) {
        BOOL bCreateDir = [[NSFileManager defaultManager] createDirectoryAtPath:mediaDirectory withIntermediateDirectories:NO attributes:nil error:nil];
        if(!bCreateDir){
            NSLog(@"Create MobileCamApp-Medias Directory Failed.");
        } else
            NSLog(@"Create MobileCamApp-Medias Directory path: %@",mediaDirectory);
    }
    
    NSString *photoDirectory = [mediaDirectory stringByAppendingPathComponent:@"Photos"];
    isDirExist = [[NSFileManager defaultManager] fileExistsAtPath:photoDirectory isDirectory:&isDir];
    if (!(isDir && isDirExist)) {
        BOOL bCreateDir = [[NSFileManager defaultManager] createDirectoryAtPath:photoDirectory withIntermediateDirectories:NO attributes:nil error:nil];
        if(!bCreateDir){
            NSLog(@"Create MobileCamApp-Medias/Photos Directory Failed.");
        } else
            NSLog(@"Create MobileCamApp-Medias/Photos Directory path: %@",photoDirectory);
    }
    
    NSString *videoDirectory = [mediaDirectory stringByAppendingPathComponent:@"Videos"];
    isDirExist = [[NSFileManager defaultManager] fileExistsAtPath:videoDirectory isDirectory:&isDir];
    if (!(isDir && isDirExist)) {
        BOOL bCreateDir = [[NSFileManager defaultManager] createDirectoryAtPath:videoDirectory withIntermediateDirectories:NO attributes:nil error:nil];
        if(!bCreateDir){
            NSLog(@"Create MobileCamApp-Medias/Videos Directory Failed.");
        } else
            NSLog(@"Create MobileCamApp-Medias/Videos Directory path: %@",videoDirectory);
    }
    
    return @[mediaDirectory, photoDirectory, videoDirectory];
}

- (NSString *)p_downloadFile2:(shared_ptr<ICatchFile>)f {
    if (!f || !_playback) {
        NSLog(@"f is NULL or SDK doesn't working.");
        return nil;
    }
    NSString *fileName = [NSString stringWithUTF8String:f->getFileName().c_str()];
    //NSString *locatePath = [NSString stringWithFormat:@"%@%@", NSTemporaryDirectory(), fileName];
    
    NSString *fileDirectory = nil;
    if ([fileName hasSuffix:@".MP4"] || [fileName hasSuffix:@".MOV"] || [fileName hasSuffix:@".AVI"]) {
        fileDirectory = [self createMediaDirectory][2];
    } else {
        fileDirectory = [self createMediaDirectory][1];
    }
    
    NSString *locatePath = [fileDirectory stringByAppendingPathComponent:fileName];
    //  /var/mobile/Containers/Data/Application/CC575D71-6CD3-4E28-A0F5-ECF271CEF3BC/Documents/MobileCamApp-Media/20161026_140204.MP4
    //  /VIDEO/20161026_140204.MP4
    int ret = _playback->downloadFileQuick(f, [locatePath cStringUsingEncoding:NSUTF8StringEncoding]);
    
    NSLog(@"Download File, ret : %d", ret);
    if (ret != ICH_SUCCEED) {
        NSLog(@"Download failed, delete this incomplete file.");
        if ([[NSFileManager defaultManager] fileExistsAtPath:locatePath]) {
            NSError *err;
            [[NSFileManager defaultManager] removeItemAtPath:locatePath error:&err];
            if(err) {
                NSLog(@"NSFileManager error: %@", [err userInfo]);
            }
        }
        locatePath = nil;
    } else {
        NSLog(@"Download succeed: %@", locatePath);
        NSString *filePath = [NSString stringWithFormat:@"%s", f->getFilePath().c_str()];
        [self setCustomizeStringProperty:0xD83B value:filePath];
    }
    
    return locatePath;
}

-(BOOL)downloadFile2:(shared_ptr<ICatchFile>)f
{
    static dispatch_once_t onceToken;

    BOOL retVal = NO;
    NSURL *fileURL = nil;
    NSString *locatePath = [self p_downloadFile2:f];
    if (locatePath) {
        //        fileURL = [NSURL URLWithString:locatePath];
        fileURL = [NSURL fileURLWithPath:locatePath];
    } else {
        return retVal;
    }
    switch (f->getFileType()) {
        case ICH_FILE_TYPE_IMAGE:
            if (locatePath) {
                self.autoDownloadImage = [UIImage imageWithContentsOfFile:locatePath];
                retVal = [self addNewAssetWithURL:fileURL toAlbum:@"MobileCamApp"/*@"SBCapp"*//*@"WiFiCam"*/ andFileType:ICH_FILE_TYPE_IMAGE];
                ++self.downloadedTotalNumber;
            }
            break;
            
        case ICH_FILE_TYPE_VIDEO:
            if (locatePath && UIVideoAtPathIsCompatibleWithSavedPhotosAlbum(locatePath)) {
                retVal = [self addNewAssetWithURL:fileURL toAlbum:@"MobileCamApp"/*@"SBCapp"*//*@"WiFiCam"*/ andFileType:ICH_FILE_TYPE_VIDEO];
                ++self.downloadedTotalNumber;
            } else {
                NSLog(@"The specified video can not be saved to user’s Camera Roll album");
            }
            break;
            
        case ICH_FILE_TYPE_AUDIO:
        case ICH_FILE_TYPE_TEXT:
        case ICH_FILE_TYPE_ALL:
        case ICH_FILE_TYPE_UNKNOWN:
        default:
            NSLog(@"Unsupported file type to download right now!!");
            break;
    }
    
    return retVal;
}

- (BOOL)videoPlaybackEnabled
{
    return (_control && _control->supportVideoPlayback() == true) ? YES : NO;
}

#pragma mark - Photo Album
- (BOOL)saveMediaToAlbum:(NSURL *)fileURL albumName:(NSString *)albumName fileName:(NSString *)fileName fileType:(ICatchFileType)fileType {
    __block BOOL success = NO;
    __block NSString *assetIdentifier = nil;
    
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyyMMdd_HHmmss"];
    NSString *currentDateString = [dateFormatter stringFromDate:[NSDate date]];
    NSString *newFileName = [NSString stringWithFormat:@"%@_%@", currentDateString, fileName];

    NSURL *tempDirectoryURL = [NSURL fileURLWithPath:NSTemporaryDirectory() isDirectory:YES];
    NSURL *tempFileURL = [tempDirectoryURL URLByAppendingPathComponent:newFileName];
    
    // Copy the original file to the temporary location with the new name
    NSError *copyError = nil;
    [[NSFileManager defaultManager] copyItemAtURL:fileURL toURL:tempFileURL error:&copyError];
    if (copyError) {
        NSLog(@"Failed to copy file to temp location: %@", copyError.localizedDescription);
        return NO;
    }
    
    // Ensure album exists
    [self createAlbumIfNeeded:albumName completion:^(PHAssetCollection *album) {
        if (!album) {
            NSLog(@"Failed to create or fetch album: %@", albumName);
            [[NSFileManager defaultManager] removeItemAtURL:tempFileURL error:nil];
            return;
        }
        
        NSError *saveError = nil;
        
        [[PHPhotoLibrary sharedPhotoLibrary] performChangesAndWait:^{
            PHAssetChangeRequest *createAssetRequest = nil;
            
            if (fileType == ICH_FILE_TYPE_IMAGE) {
                createAssetRequest = [PHAssetChangeRequest creationRequestForAssetFromImageAtFileURL:tempFileURL];
            } else if (fileType == ICH_FILE_TYPE_VIDEO) {
                createAssetRequest = [PHAssetChangeRequest creationRequestForAssetFromVideoAtFileURL:tempFileURL];
            } else {
                NSLog(@"Unknown file type to save.");
                return;
            }
            
            if (createAssetRequest) {
                PHAssetCollectionChangeRequest *albumChangeRequest = [PHAssetCollectionChangeRequest changeRequestForAssetCollection:album];
                PHObjectPlaceholder *assetPlaceholder = [createAssetRequest placeholderForCreatedAsset];
                [albumChangeRequest addAssets:@[assetPlaceholder]];
                assetIdentifier = assetPlaceholder.localIdentifier;
                success = YES;
            }
            
        } error:&saveError];
        
        [[NSFileManager defaultManager] removeItemAtURL:tempFileURL error:nil];
                
        if (saveError) {
            NSLog(@"Failed to save media to album: %@", saveError.localizedDescription);
            success = NO;
        } else if (assetIdentifier) {
            // Store the custom file name with the asset identifier
            NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
            NSString *key = [NSString stringWithFormat:@"%@_%@", albumName, assetIdentifier];
            [defaults setObject:newFileName forKey:key];
            [defaults synchronize];
        }
    }];
    
    return success;
}

#pragma mark - Fetch Media (Photos & Videos) from Album
- (void)fetchMediaFromAlbum:(NSString *)albumName completion:(void (^)(NSArray *mediaArray))completion {
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        PHFetchResult *albums = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeAlbum
                                                                        subtype:PHAssetCollectionSubtypeAny
                                                                        options:nil];
        PHAssetCollection *targetAlbum = nil;

        for (PHAssetCollection *collection in albums) {
            if ([collection.localizedTitle isEqualToString:albumName]) {
                targetAlbum = collection;
                break;
            }
        }

        if (!targetAlbum) {
            NSLog(@"Album not found: %@", albumName);
            if (completion) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    completion(@[]);
                });
            }
            return;
        }

        PHFetchOptions *fetchOptions = [[PHFetchOptions alloc] init];
        fetchOptions.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"creationDate" ascending:NO]];
        PHFetchResult *assetsFetchResult = [PHAsset fetchAssetsInAssetCollection:targetAlbum options:fetchOptions];

        NSMutableArray *mediaArray = [NSMutableArray array];

        for (PHAsset *asset in assetsFetchResult) {
            if (asset.mediaType == PHAssetMediaTypeImage) {
                [[PHImageManager defaultManager] requestImageForAsset:asset
                                                           targetSize:CGSizeMake(1000, 1000) // Adjust as needed
                                                          contentMode:PHImageContentModeAspectFit
                                                              options:nil
                                                        resultHandler:^(UIImage * _Nullable result, NSDictionary * _Nullable info) {
                    if (result) {
                        [mediaArray addObject:result];
                    }
                }];
            } else if (asset.mediaType == PHAssetMediaTypeVideo) {
                [[PHImageManager defaultManager] requestAVAssetForVideo:asset
                                                                options:nil
                                                          resultHandler:^(AVAsset * _Nullable asset, AVAudioMix * _Nullable audioMix, NSDictionary * _Nullable info) {
                    if ([asset isKindOfClass:[AVURLAsset class]]) {
                        AVURLAsset *urlAsset = (AVURLAsset *)asset;
                        [mediaArray addObject:urlAsset];
                    }
                }];
            }
        }

        dispatch_async(dispatch_get_main_queue(), ^{
            if (completion) {
                completion(mediaArray);
            }
        });
    });
}

#pragma mark - Ensure Album Exists
- (void)createAlbumIfNeeded:(NSString *)albumName completion:(void (^)(PHAssetCollection *album))completion {
    __block PHAssetCollection *album = nil;
    
    // Check if album already exists
    PHFetchResult *albums = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeAlbum
                                                                    subtype:PHAssetCollectionSubtypeAny
                                                                    options:nil];
    for (PHAssetCollection *collection in albums) {
        if ([collection.localizedTitle isEqualToString:albumName]) {
            album = collection;
            break;
        }
    }

    if (album) {
        if (completion) completion(album);
        return;
    }

    // Album doesn't exist, create it
    [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
        [PHAssetCollectionChangeRequest creationRequestForAssetCollectionWithTitle:albumName];
    } completionHandler:^(BOOL success, NSError *error) {
        if (success) {
            NSLog(@"Album created: %@", albumName);
            PHFetchResult *newAlbums = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeAlbum
                                                                                subtype:PHAssetCollectionSubtypeAny
                                                                                options:nil];
            for (PHAssetCollection *collection in newAlbums) {
                if ([collection.localizedTitle isEqualToString:albumName]) {
                    album = collection;
                    break;
                }
            }
        } else {
            NSLog(@"Failed to create album: %@", error.localizedDescription);
        }
        if (completion) completion(album);
    }];
}


- (BOOL)addNewAssetWithURL:(NSURL *)fileURL toAlbum:(NSString *)albumName andFileType:(ICatchFileType)fileType
{
    NSError *error;
    BOOL retVal = [[PHPhotoLibrary sharedPhotoLibrary] performChangesAndWait:^{
        // Request creating an asset from the image.
        PHAssetChangeRequest *createAssetRequest = nil;
        if (fileType == ICH_FILE_TYPE_IMAGE) {
            createAssetRequest = [PHAssetChangeRequest creationRequestForAssetFromImageAtFileURL:fileURL];
        } else if (fileType == ICH_FILE_TYPE_VIDEO) {
            createAssetRequest = [PHAssetChangeRequest creationRequestForAssetFromVideoAtFileURL:fileURL];
        } else {
            NSLog(@"Unknown file type to save.");
            return;
        }
        
        PHAssetCollection *myAssetCollection = nil;
        PHFetchResult *topLevelUserCollections = [PHCollectionList fetchTopLevelUserCollectionsWithOptions:nil];
        for (int i=0; i<topLevelUserCollections.count; ++i) {
            PHCollection *collection = [topLevelUserCollections objectAtIndex:i];
            if ([collection.localizedTitle isEqualToString:albumName]) {
                PHAssetCollection *assetCollection = (PHAssetCollection *)collection;
                myAssetCollection = assetCollection;
                break;
            }
        }
        if (myAssetCollection && createAssetRequest) {
            // Request editing the album.
            PHAssetCollectionChangeRequest *albumChangeRequest = [PHAssetCollectionChangeRequest changeRequestForAssetCollection:myAssetCollection];
            // Get a placeholder for the new asset and add it to the album editing request.
            PHObjectPlaceholder *assetPlaceholder = [createAssetRequest placeholderForCreatedAsset];
            [albumChangeRequest addAssets:@[ assetPlaceholder ]];
        }
        
    } error:&error];
    
    if (!retVal) {
        NSLog(@"Failed to save. %@", error.localizedDescription);
    }
    return retVal;
}

- (BOOL)savetoAlbum:(NSString *)albumName andAlbumAssetNum:(uint)assetNum andShareNum:(uint)shareNum
{
    /*static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        [self createNewAssetCollection];
    });*/
    // [self createNewAssetCollection];

//    NSUInteger cameraTotalNum = 0;
//    while (assetNum + shareNum != cameraTotalNum) {
//        @autoreleasepool {
//            [NSThread sleepForTimeInterval:0.5];
//            cameraTotalNum = [self retrieveCameraRollAssetsResult].count;
//            NSLog(@"cameraTotalNum: %ld", (unsigned long)cameraTotalNum);
//        }
//    }
    
    return [self addNewAssettoAlbum:albumName andNumber:shareNum];
}

- (BOOL)addNewAssettoAlbum:(NSString *)albumName andNumber:(int)num
{
    NSError *error;
    BOOL retVal = false;
    
    if (!retVal) {
        NSLog(@"Failed to save. %@", error.localizedDescription);
    }
    
    return retVal;
}

#pragma mark - Properties
-(vector<unsigned int>)retrieveSupportedCameraModes
{
    vector<unsigned int> supportedCameraModes;
    if (_control) {
        _control->getSupportedModes(supportedCameraModes);
    }
    
    return supportedCameraModes;
}

-(vector<unsigned int>)retrieveSupportedCameraCapabilities
{
    vector<unsigned int> supportedCameraCapability;
    if (_prop) {
        _prop->getSupportedProperties(supportedCameraCapability);
    }
    
    return supportedCameraCapability;
}

-(vector<unsigned int>)retrieveSupportedWhiteBalances
{
    vector<unsigned int> supportedWhiteBalances;
    if (_prop) {
        _prop->getSupportedWhiteBalances(supportedWhiteBalances);
    }
    return supportedWhiteBalances;
}

-(vector<unsigned int>)retrieveSupportedCaptureDelays
{
    vector<unsigned int> supportedCaptureDelays;
    if (_prop) {
        _prop->getSupportedCaptureDelays(supportedCaptureDelays);
    }
    return supportedCaptureDelays;
}

-(vector<string>)retrieveSupportedImageSizes
{
    vector<string> supportedImageSizes;
    if (_prop) {
        _prop->getSupportedImageSizes(supportedImageSizes);
    }
    return supportedImageSizes;
}

-(vector<string>)retrieveSupportedVideoSizes
{
    vector<string> supportedVideoSizes;
    if (_prop) {
        _prop->getSupportedVideoSizes(supportedVideoSizes);
    }
    return supportedVideoSizes;
}

-(vector<unsigned int>)retrieveSupportedLightFrequencies
{
    vector<unsigned int> supportedLightFrequencies;
    if (_prop) {
        _prop->getSupportedLightFrequencies(supportedLightFrequencies);
    }
    
    // Erase some items within vector
    NSMutableArray *a = [[NSMutableArray alloc] init];
    int i = 0;
    for (vector<unsigned int>::iterator it = supportedLightFrequencies.begin();
         it != supportedLightFrequencies.end();
         ++it, ++i) {
        if (*it == ICH_CAM_LIGHT_FREQUENCY_AUTO || *it == ICH_CAM_LIGHT_FREQUENCY_UNDEFINED) {
            //[a addObject:[NSNumber numberWithInt:i]];
            [a addObject:@(i)];
        }
    }
    for (i=0; i<a.count; ++i) {
        supportedLightFrequencies.erase(supportedLightFrequencies.begin()+i);
    }
    
    NSLog(@"_supportedLightFrequencies.size: %lu", supportedLightFrequencies.size());
    return supportedLightFrequencies;
}

-(vector<unsigned int>)retrieveSupportedBurstNumbers
{
    vector<unsigned int> supportedBurstNumbers;
    if (_prop) {
        _prop->getSupportedBurstNumbers(supportedBurstNumbers);
    }
    
    //  for(vector<unsigned int>::iterator it = supportedBurstNumbers.begin();
    //      it != supportedBurstNumbers.end();
    //      ++it) {
    //    NSLog(@"%d", *it);
    //  }
    return supportedBurstNumbers;
}

-(vector<unsigned int>)retrieveSupportedDateStamps
{
    vector<unsigned int> supportedDataStamps;
    if (_prop) {
        _prop->getSupportedDateStamps(supportedDataStamps);
    }
    return supportedDataStamps;
}

-(vector<unsigned int>)retrieveSupportedTimelapseInterval
{
    vector<unsigned int> supportedTimelapseIntervals;
    if (_prop) {
        _prop->getSupportedTimeLapseIntervals(supportedTimelapseIntervals);
    }
    NSLog(@"This size of supportedVideoTimelapseIntervals: %lu", supportedTimelapseIntervals.size());
    return supportedTimelapseIntervals;
}

-(vector<unsigned int>)retrieveSupportedTimelapseDuration
{
    vector<unsigned int> supportedTimelapseDurations;
    if (_prop) {
        _prop->getSupportedTimeLapseDurations(supportedTimelapseDurations);
    }
    NSLog(@"This size of supportedVideoTimelapseDurations: %lu", supportedTimelapseDurations.size());
    return supportedTimelapseDurations;
}

-(string)retrieveImageSize {
    string curImageSize="";
    if (_prop) {
        int ret = _prop->getCurrentImageSize(curImageSize);
        NSLog(@"ret: %d, imageSize: %s", ret, curImageSize.c_str());
    }
    return curImageSize;
}
-(string)retrieveVideoSizeByPropertyCode {
    string curVideoSize ="";
    if (_prop) {
        _prop->getCurrentPropertyValue(0xD605, curVideoSize);
    }
    return curVideoSize;
}
-(string)retrieveVideoSize {
    string curVideoSize ="";
    if (_prop) {
        _prop->getCurrentVideoSize(curVideoSize);
    }
    return curVideoSize;
}

-(unsigned int)retrieveDelayedCaptureTime {
    unsigned int curCaptureDelay = 0;
    if (_prop) {
        self.prop->getCurrentCaptureDelay(curCaptureDelay);
    }
    return curCaptureDelay;
}

-(unsigned int)retrieveWhiteBalanceValue {
    unsigned int curWhiteBalance = 0;
    if (_prop) {
        _prop->getCurrentWhiteBalance(curWhiteBalance);
    }
    return curWhiteBalance;
}

-(NSString *)retrieveSDCardInfo {
//    unsigned int curSDCardInfo = 0;
//    if (_prop) {
//        _prop->getCurrentSDCardInfo(curSDCardInfo);
//    }
//    // NSLog(@"Re-Get sd card info: %d", curSDCardInfo);
//    return curSDCardInfo;
    return [self getCustomizePropertyStringValue:CustomizePropertyID_SDCardInfo];
}

-(unsigned int)retrieveLightFrequency {
    unsigned int curLightFrequency = 0;
    if (_prop) {
        _prop->getCurrentLightFrequency(curLightFrequency);
    }
    return curLightFrequency;
}

-(unsigned int)retrieveBurstNumber {
    unsigned int curBurstNumber = 0;
    if (_prop) {
        _prop->getCurrentBurstNumber(curBurstNumber);
    }
    NSLog(@"curBurstNumber: %d", curBurstNumber);
    return curBurstNumber;
}

-(unsigned int)retrieveDateStamp {
    unsigned int curDateStamp = 0 ;
    if (_prop) {
        _prop->getCurrentDateStamp(curDateStamp);
    }
    return curDateStamp;
}

-(unsigned int)retrieveTimelapseInterval {
    unsigned int curVideoTimelapseInterval = 0;
    if (_prop) {
        _prop->getCurrentTimeLapseInterval(curVideoTimelapseInterval);
    }
    NSLog(@"Re-Get timelapse interval[RAW]: %d", curVideoTimelapseInterval);
    return curVideoTimelapseInterval;
}

-(unsigned int)retrieveTimelapseDuration {
    unsigned int curVideoTimelapseDuration = 0;
    if (_prop) {
        _prop->getCurrentTimeLapseDuration(curVideoTimelapseDuration);
    }
    NSLog(@"curVideoTimelapseDuration: %d", curVideoTimelapseDuration);
    return curVideoTimelapseDuration;
}

-(unsigned int)retrieveBatteryLevel {
    unsigned int curBatteryLevel = 0;
    if (_control) {
        _control->getCurrentBatteryLevel(curBatteryLevel);
    }
    
    return curBatteryLevel;
}

-(BOOL)checkstillCapture {
    uint num = 0;
    if (!_control) {
        NSLog(@"SDK doesn't work!!!");
        return NO;
    }
    
    int ret = _control->getFreeSpaceInImages(num);
    if (ret == ICH_SUCCEED) {
        NSLog(@"getFreeSpaceInImages succeed: %d", num);
        if(num == 0) {
            return NO;
        } else {
            return YES;
        }
    } else {
        NSLog(@"getFreeSpaceInImages failed");
        return  YES;
    }
}

-(unsigned int)retrieveMaxCapacity {
    uint num = 0;
    if (!_control) {
        NSLog(@"SDK doesn't work!!!");
        return num;
    }
    
    // _control->getMaxCapacity(num);
    return num;
}

-(unsigned int)retrieveFreeSpaceOfImage {
//    unsigned int photoNum = 0;
//    uint num = 0;
//    int ret = -1;
//    if (_control) {
//        ret = _control->getFreeSpaceInImages(num);
//    }
//    if (ICH_SUCCEED == ret) {
//        photoNum = num;
//    }
//
//    return photoNum;
    uint num = 0;
    if (!_control) {
        NSLog(@"SDK doesn't work!!!");
        return num;
    }
    
    _control->getFreeSpaceInImages(num);
    return num;
}

-(unsigned int)retrieveFreeSpaceOfVideo {
    unsigned int secs = 0;
    int ret = -1;
    if (_control) {
        ret = _control->getRemainRecordingTime(secs);
    }
    
    if (ret == ICH_SUCCEED) {
        NSLog(@"freeSpace of Video: %d", secs);
    } else {
        NSLog(@"getRemainRecordingTime failed: %d", ret);
    }
    return secs;
}

-(uint)retrieveMaxZoomRatio
{
    uint ratio = 1;
    if (_prop) {
        _prop->getMaxZoomRatio(ratio);
    }
    NSLog(@"max ratio: %d", ratio);
    return ratio;
}

-(uint)retrieveCurrentZoomRatio
{
    uint ratio = 1;
    if (_prop) {
        _prop->getCurrentZoomRatio(ratio);
    }
    return ratio;
}

-(uint)retrieveCurrentUpsideDown
{
    uint curUD = 0;
    if (_prop) {
        _prop->getCurrentUpsideDown(curUD);
    }
    return curUD;
}

-(uint)retrieveCurrentSlowMotion
{
    uint curSM = 0;
    if (_prop) {
        _prop->getCurrentSlowMotion(curSM);
    }
    return curSM;
}


-(unsigned int)retrieveCurrentCameraMode
{
    unsigned int mode = ICH_CAM_MODE_UNDEFINED;
    if (_control) {
        int retVal = _control->getCurrentCameraMode(mode);
        NSLog(@"getCurrentCameraMode is success: %d", retVal);
    }
    return mode;
}

- (vector<uint>)retrieveSupportedScreenSaver
{
    return [self getCustomizeSupportedPropertyIntValues:CustomizePropertyID_ScreenSaver];
}

-(vector<uint>)retrieveSupportedSDCardInfo
{
    return [self getCustomizeSupportedPropertyIntValues:CustomizePropertyID_SDCardInfo];
}

- (uint)retrieveCurrentScreenSaver
{
    return [self getCustomizePropertyIntValue:CustomizePropertyID_ScreenSaver];
}

- (vector<uint>)retrieveSupportedWifiFrequency
{
    return [self getCustomizeSupportedPropertyIntValues:CustomizePropertyID_WifiFrequency];
}
- (uint)retrieveCurrentWifiFrequency
{
    return [self getCustomizePropertyIntValue:CustomizePropertyID_WifiFrequency];
}

- (vector<uint>)retrieveSupportedColorEffect
{
    vector<unsigned int> supportedColorEffects;
    if (_prop) {
        _prop->getSupportedColorEffect(supportedColorEffects);
    }
    return supportedColorEffects;
}

- (uint)retrieveCurrentColorEffect{
    unsigned int curColorEffect = 0;
    if (_prop) {
        _prop->getCurrentColorEffect(curColorEffect);
    }
    NSLog(@"Re-Get color effect[RAW]: %d", curColorEffect);
    return curColorEffect;
}

- (vector<uint>)retrieveSupportedAutoPowerOff
{
    return [self getCustomizeSupportedPropertyIntValues:CustomizePropertyID_AutoPowerOff];
}

- (uint)retrieveCurrentAutoPowerOff
{
    return [self getCustomizePropertyIntValue:CustomizePropertyID_AutoPowerOff];
}

- (vector<uint>)retrieveSupportedLanguage
{
    return [self getCustomizeSupportedPropertyIntValues:CustomizePropertyID_Language];
}

- (uint)retrieveCurrentLanguage
{
    return [self getCustomizePropertyIntValue:CustomizePropertyID_Language];
}

- (vector<uint>)retrieveSupportedISO
{
    vector<unsigned int> supportedISO;
    if (_prop) {
        _prop->getSupportedISO(supportedISO);
    }
    return supportedISO;
}

- (uint)retrieveCurrentISO
{
    unsigned int curISO = 0;
    if (_prop) {
        _prop->getCurrentISO(curISO);
    }
    NSLog(@"Re-Get ISO[RAW]: %d", curISO);
    return curISO;
}

- (vector<uint>)retrieveSupportedPhotoMode
{
    return [self getCustomizeSupportedPropertyIntValues:CustomizePropertyID_PhotoMode];
}

- (uint)retrieveCurrentPhotoMode
{
    return [self getCustomizePropertyIntValue:CustomizePropertyID_PhotoMode];
}

- (vector<uint>)retrieveSupportedVideoMode
{
    return [self getCustomizeSupportedPropertyIntValues:CustomizePropertyID_VideoMode];
}

- (uint)retrieveCurrentVideoMode
{
    return [self getCustomizePropertyIntValue:CustomizePropertyID_VideoMode];
}

- (NSString *)retrieveCurrentVersion
{
    return [self getCustomizePropertyStringValue:CustomizePropertyID_Version];
}

- (vector<uint>)retrieveSupportedPowerOnAutoRecord
{
    return [self getCustomizeSupportedPropertyIntValues:CustomizePropertyID_PowerOnAutoRecord];
}

- (BOOL)retrieveCurrentPowerOnAutoRecord
{
    return [self getCustomizePropertyIntValue:CustomizePropertyID_PowerOnAutoRecord] ? YES : NO;
}

- (vector<uint>)retrieveSupportedFontDisplay
{
    return [self getCustomizeSupportedPropertyIntValues:CustomizePropertyID_FontDisplay];
}

- (BOOL)retrieveCurrentFontDisplay
{
    return [self getCustomizePropertyIntValue:CustomizePropertyID_FontDisplay] ? NO : YES;
}

- (BOOL)retrieveCurrentMainStatusLED
{
    return [self getCustomizePropertyIntValue:CustomizePropertyID_MainStatusLED] ? NO : YES;
}

- (BOOL)retrieveCurrentBatteryStatusLED
{
    return [self getCustomizePropertyIntValue:CustomizePropertyID_BatteryStatusLED] ? NO : YES;
}

- (BOOL)retrieveCurrentAutoLowLight
{
    return [self getCustomizePropertyIntValue:CustomizePropertyID_AutoLowLight] ? YES : NO;
}

- (vector<uint>)retrieveSupportedExposureCompensation
{
    return [self getCustomizeSupportedPropertyIntValues:CustomizePropertyID_EXposureCompensation];
}

- (uint)retrieveCurrentExposureCompensation
{
    return [self getCustomizePropertyIntValue:CustomizePropertyID_EXposureCompensation];
}

- (vector<uint>)retrieveSupportedFOV
{
    return [self getCustomizeSupportedPropertyIntValues:CustomizePropertyID_FOV];
}

- (uint)retrieveCurrentFOV
{
    return [self getCustomizePropertyIntValue:CustomizePropertyID_FOV];
}

- (vector<uint>)retrieveSupportedMetering
{
    vector<unsigned int> supportedMetering;
    if (_prop) {
        _prop->getSupportedMetering(supportedMetering);
    }
    return supportedMetering;
}

- (uint)retrieveCurrentMetering
{
    uint currentMetering = 0;
    if (_prop) {
        _prop->getCurrentMetering(currentMetering);
    }
    return currentMetering;
}

- (uint)retrieveCurrentVideoQuality
{
    uint currentQuality = 0;
    if (_prop) {
        _prop->getCurrentQuality(currentQuality);
    }
    return currentQuality;
}

- (vector<uint>)retrieveSupportedVideoQuality
{
    vector<unsigned int> supportedQualitys;
    if (_prop) {
        _prop->getSupportedQuality(supportedQualitys);
    }
    return supportedQualitys;
}

- (BOOL)retrieveCurrentImageStabilization
{
    return [self getCustomizePropertyIntValue:CustomizePropertyID_ImageStabilization] ? YES : NO;
}

- (vector<uint>)retrieveSupportedImageStabilization
{
    return [self getCustomizeSupportedPropertyIntValues:CustomizePropertyID_ImageStabilization];
}

- (vector<uint>)retrieveSupportedVideoFileLength
{
    return [self getCustomizeSupportedPropertyIntValues:CustomizePropertyID_VideoFileLength];
}

- (uint)retrieveCurrentVideoFileLength
{
    return [self getCustomizePropertyIntValue:CustomizePropertyID_VideoFileLength];
}

- (vector<uint>)retrieveSupportedFastMotionMovie
{
    return [self getCustomizeSupportedPropertyIntValues:CustomizePropertyID_FastMotionMovie];
}

- (uint)retrieveCurrentFastMotionMovie
{
    return [self getCustomizePropertyIntValue:CustomizePropertyID_FastMotionMovie];
}

- (vector<uint>)retrieveSupportedWindNoiseReduction
{
    return [self getCustomizeSupportedPropertyIntValues:CustomizePropertyID_WindNoiseReduction];
}

- (BOOL)retrieveCurrentWindNoiseReduction
{
    return [self getCustomizePropertyIntValue:CustomizePropertyID_WindNoiseReduction] ? YES : NO;
}
#pragma mark - Change properties
-(int)changeImageSize:(string)size {
    int newSize = ICH_UNKNOWN_ERROR;
    if (_prop) {
        newSize = _prop->setImageSize(size);
    }
    return newSize;
}

-(int)changeVideoSize:(string)size{
    int newSize = ICH_UNKNOWN_ERROR;
    if (_prop) {
        newSize = _prop->setVideoSize(size);
    }
    return newSize;
}

-(int)changeDelayedCaptureTime:(unsigned int)time{
    int newTime = ICH_UNKNOWN_ERROR;
    if (_prop) {
        newTime = _prop->setCaptureDelay(time);
    }
    return newTime;
}

-(int)changeWhiteBalance:(unsigned int)value{
    int newValue = ICH_UNKNOWN_ERROR;
    if (_prop) {
        newValue = _prop->setWhiteBalance(value);
    }
    return newValue;
}

-(int)changeLightFrequency:(unsigned int)value {
    int newValue = ICH_UNKNOWN_ERROR;
    if (_prop) {
        newValue = _prop->setLightFrequency(value);
    }
    return newValue;
}

-(int)changeBurstNumber:(unsigned int)value {
    int newValue = ICH_UNKNOWN_ERROR;
    if (_prop) {
        newValue = _prop->setBurstNumber(value);
    }
    return newValue;
}

-(int)changeDateStamp:(unsigned int)value {
    int newValue = ICH_UNKNOWN_ERROR;
    if (_prop) {
        newValue = _prop->setDateStamp(value);
    }
    return newValue;
}

-(int)changeTimelapseType:(ICatchCamPreviewMode)mode {
    int newValue = ICH_UNKNOWN_ERROR;
    NSLog(@"changeTimelapseType, mode: %d", mode);

    if (_control) {
        newValue = _control->changePreviewMode(mode);
        NSLog(@"changePreviewMode : %d", newValue);
    }

    return newValue;
}

-(int)changeColorEffect:(unsigned int)value {
    int newValue = ICH_UNKNOWN_ERROR;
    if (_prop) {
        newValue = _prop->setColorEffect(value);
    }
    return newValue;
}

-(int)changeMediaQuality:(unsigned int)value {
    int newValue = ICH_UNKNOWN_ERROR;
    if (_prop) {
        newValue = _prop->setQuality(value);
    }
    return newValue;
}

-(int)changeMetering:(unsigned int)value {
    int newValue = ICH_UNKNOWN_ERROR;
    if (_prop) {
        newValue = _prop->setMetering(value);
    }
    return newValue;
}

-(int)changeISO:(unsigned int)value {
    int newValue = ICH_UNKNOWN_ERROR;
    if (_prop) {
        newValue = _prop->setISO(value);
    }
    return newValue;
}

//-(int)changeWifiFrequency:(unsigned int)value {
//    int ret = 1;
//    if (_prop) {
//        ret = _prop->setPropertyValue(propid, value);
//    } else {
//        NSLog(@"SDK doesn't working.");
//    }
//    NSLog(@"setProperty id:%d, value:%d",propid,value);
//    return ret == ICH_SUCCEED ? YES : NO;
//}

-(int)changeTimelapseInterval:(unsigned int)value {
    int newValue = ICH_UNKNOWN_ERROR;
    if (_prop) {
        newValue = _prop->setTimeLapseInterval(value);
    }
    return newValue;
}

-(int)changeTimelapseDuration:(unsigned int)value {
    int newValue = ICH_UNKNOWN_ERROR;
    if (_prop) {
        newValue = _prop->setTimeLapseDuration(value);
    }
    return newValue;
}

-(int)changeUpsideDown:(uint)value {
    int newValue = ICH_UNKNOWN_ERROR;
    if (_prop) {
        newValue = _prop->setUpsideDown(value);
    }
    return newValue;
}

-(int)changeSlowMotion:(uint)value {
    int newValue = ICH_UNKNOWN_ERROR;
    if (_prop) {
        newValue = _prop->setSlowMotion(value);
    }
    return newValue;
}

- (BOOL)isMediaStreamRecording {
    BOOL retVal = NO;
    
    if (_sdkState && _sdkState->isMovieRecording() == true) {
        retVal = YES;
    } else {
        NSLog(@"Camera is not recording.");
    }
    return retVal;
}

-(void)resetFactory {
        
}

-(BOOL)isVideoTimelapseOn {
    
    BOOL retVal = NO;
    
    if (_sdkState->isTimeLapseVideoOn() == true) {
        NSLog(@"_sdkState->isTimeLapseVideoOn() == true");
        retVal = YES;
    } else {
        NSLog(@"_sdkState->isTimeLapseVideoOn() == false");
    }
    return retVal;
}

-(BOOL)isStillTimelapseOn {
    BOOL retVal = NO;
    
    if (_sdkState && _sdkState->isTimeLapseStillOn() == true) {
        NSLog(@"_sdkState->isTimeLapseStillOn() == true");
        retVal = YES;
    } else {
        NSLog(@"_sdkState->isTimeLapseStillOn() == false");
    }
    return retVal;
}

- (BOOL)checkCameraCapabilities:(unsigned int)featureID {
    BOOL ret = NO;
    if (_prop) {
        ret = _prop->checkCameraCapabilities(featureID);
    } else {
        NSLog(@"SDK isn't working");
    }
    
    return ret;
}



#pragma mark - Customize properties
//------------------- modify by allen.chuang 20140703 -----------------
/*
 guo.jiang[20140918]
 
 */
// support customer property code
-(int)getCustomizePropertyIntValue:(int)propid {
    unsigned int value = 0;
    if (_prop) {
        _prop->getCurrentPropertyValue(propid, value);
        printf("\nproperty int value: %d\n", value);
    } else {
        NSLog(@"SDK doesn't working.");
    }
    
    return value;
}

- (vector<uint>)getCustomizeSupportedPropertyIntValues:(CustomizePropertyID)proid {
    vector<uint> value;
    int i = 0;
    
    if (_prop) {
        _prop->getSupportedPropertyValues((int)proid, value);
        for (vector<uint>::iterator it = value.begin(); it != value.begin(); ++it, ++i) {
            printf("getSupportedProperty is index: %d - value: %d\n", i, *it);
        }
    } else {
        NSLog(@"SDK doesn't working.");
    }
    
    return value;
}

- (vector<string>)getCustomizeSupportedPropertyStringValues:(CustomizePropertyID)proid {
    vector<string> value;
    int i = 0;
    
    if (_prop) {
        _prop->getSupportedPropertyValues((int)proid, value);
        for (vector<string>::iterator it = value.begin(); it != value.begin(); ++it, ++i) {
            printf("getSupportedProperty is index: %d - value: %d\n", i, it);
        }
    } else {
        NSLog(@"SDK doesn't working.");
    }
    
    return value;
}

-(NSString *)getCustomizePropertyStringValue:(int)propid {
    string value;
    
    if (_prop) {
        _prop->getCurrentPropertyValue(propid, value);
        printf("property string value: %s\n", value.c_str());
    } else {
        NSLog(@"SDK doesn't working.");
    }
    return [NSString stringWithFormat:@"%s", value.c_str()];
}

-(BOOL)setCustomizeIntProperty:(int)propid value:(uint)value {
    int ret = 1;
    if (_prop) {
        ret = _prop->setPropertyValue(propid, value);
    } else {
        NSLog(@"SDK doesn't working.");
    }
    NSLog(@"setProperty id:%d, value:%d",propid,value); 
    return ret == ICH_SUCCEED ? YES : NO;
}

// check the customerid is valid or not
-(BOOL)isValidCustomerID:(int)customerid {
    int retid = [self getCustomizePropertyIntValue:0xD613];
    return (retid & 0xFF00) == (customerid & 0xFF00) ? YES : NO;
}


#pragma mark -

-(void)updateFW:(string)fwPath {
    printf("%s\n", fwPath.c_str());
    int ret = self.assist->updateFw(self.session1, fwPath);
    NSLog(@"updateFw ret: %d", ret);
}

@end
