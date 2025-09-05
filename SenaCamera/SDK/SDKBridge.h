//
//  SDKBridge.h
//  SenaCamera
//
//
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "WifiCamObserver.h"
#import <Photos/Photos.h>

enum WCFileType {
  WCFileTypeImage  = 0x01,
  WCFileTypeVideo  = 0x02,
  WCFileTypeAudio  = 0x04,
  WCFileTypeText   = 0x08,
  WCFileTypeAll    = 0x0F,
  WCFileTypeUnknow = 0x10,
};

enum WCRetrunType {
  WCRetSuccess = 0,
  WCRetFail,
  WCRetNoSD,
  WCRetSDFUll,
};

@interface SDKBridge : NSObject

@property (nonatomic, readonly) uint previewCacheTime;

#pragma mark - Global
@property (nonatomic) NSMutableArray *downloadArray;
@property (nonatomic) BOOL isBusy;
@property (nonatomic) NSUInteger downloadedTotalNumber;
@property (nonatomic) BOOL connected;
@property (nonatomic, readonly) dispatch_queue_t sdkQueue;
@property (nonatomic, readonly) BOOL isSDKInitialized;
@property (nonatomic, readonly) BOOL isSupportAutoDownload;

+(SDKBridge *)instance;
- (BOOL)disablePTPIP;
- (BOOL)enablePTPIP;
-(BOOL)initializeSDK;
-(void)destroySDK;
-(void)cleanUpDownloadDirectory;
-(void)enableLogSdkAtDiretctory:(NSString *)directoryName enable:(BOOL)enable;
-(BOOL)isConnected;

// MEDIA
- (shared_ptr<ICatchVideoFormat>)getCurrentStreamingInfo;
-(BOOL)isMediaStreamOn;

// CONTROL
-(WCRetrunType)capturePhoto;
-(WCRetrunType)triggerCapturePhoto;
-(BOOL)startMovieRecord;
-(BOOL)stopMovieRecord;
-(BOOL)startTimelapseRecord;
-(BOOL)stopTimelapseRecord;
-(BOOL)formatSD;
-(WCRetrunType)checkSDExist;
-(void)addObserver:(ICatchCamEventID)eventTypeId
          listener:(shared_ptr<ICatchICameraListener>)listener
       isCustomize:(BOOL)isCustomize;
-(void)removeObserver:(ICatchCamEventID)eventTypeId
             listener:(shared_ptr<ICatchICameraListener>)listener
          isCustomize:(BOOL)isCustomize;
-(void)addObserver:(WifiCamObserver *)observer;
-(void)removeObserver:(WifiCamObserver *)observer;
-(BOOL)zoomIn;
-(BOOL)zoomOut;
- (int)changePreviewMode:(ICatchCamPreviewMode)mode;

// Photo gallery
- (BOOL)setFileListAttribute:(NSUInteger)type order:(NSUInteger)order takenBy:(NSUInteger)takenBy;
- (int)requestFileCount;
- (vector<shared_ptr<ICatchFile>>)requestFileListOfType:(WCFileType)fileType startIndex:(int)startIndex endIndex:(int)endIndex;
-(vector<shared_ptr<ICatchFile>>)requestFileListOfType:(WCFileType)fileType;
- (vector<shared_ptr<ICatchFile>>)requestHugeFileListOfType:(WCFileType)fileType maxNum:(int)maxNum;
-(UIImage *)requestThumbnail:(shared_ptr<ICatchFile>)file;
-(UIImage *)requestImage:(shared_ptr<ICatchFile>)file;
-(NSString *)p_downloadFile:(shared_ptr<ICatchFile>)f;
-(BOOL)downloadFile:(shared_ptr<ICatchFile>)f;
-(void)cancelDownload;
-(BOOL)deleteFile:(shared_ptr<ICatchFile>)f;
- (BOOL)openFileTransChannel;
- (NSString *)p_downloadFile2:(shared_ptr<ICatchFile>)f;
- (BOOL)closeFileTransChannel;
-(BOOL)downloadFile2:(shared_ptr<ICatchFile>)f;
// Video playback
-(BOOL)videoPlaybackEnabled;
-(BOOL)isMediaStreamRecording;
-(BOOL)isVideoTimelapseOn;
-(BOOL)isStillTimelapseOn;

// Properties
-(vector<unsigned int>)retrieveSupportedCameraModes;
-(vector<unsigned int>)retrieveSupportedCameraCapabilities;
-(vector<unsigned int>)retrieveSupportedWhiteBalances;
-(vector<unsigned int>)retrieveSupportedCaptureDelays;
-(vector<string>)retrieveSupportedImageSizes;
-(vector<string>)retrieveSupportedVideoSizes;
-(vector<unsigned int>)retrieveSupportedLightFrequencies;
-(vector<unsigned int>)retrieveSupportedBurstNumbers;
-(vector<unsigned int>)retrieveSupportedDateStamps;
-(vector<unsigned int>)retrieveSupportedTimelapseInterval;
-(vector<unsigned int>)retrieveSupportedTimelapseDuration;
-(string)retrieveImageSize;
-(string)retrieveVideoSize;
-(string)retrieveVideoSizeByPropertyCode;
-(unsigned int)retrieveDelayedCaptureTime;
-(unsigned int)retrieveWhiteBalanceValue;
-(NSString *)retrieveSDCardInfo;
-(vector<uint>)retrieveSupportedSDCardInfo;
-(unsigned int)retrieveLightFrequency;
-(unsigned int)retrieveBurstNumber;
-(unsigned int)retrieveDateStamp;
-(unsigned int)retrieveTimelapseInterval;
-(unsigned int)retrieveTimelapseDuration;
-(unsigned int)retrieveBatteryLevel;
-(BOOL)checkstillCapture;
-(unsigned int)retrieveMaxCapacity;
-(unsigned int)retrieveFreeSpaceOfImage;
-(unsigned int)retrieveFreeSpaceOfVideo;
-(NSString *)retrieveCameraFWVersion;
-(NSString *)retrieveCameraProductName;
-(NSString *)retrieveCameraSDKVersion;
-(uint)retrieveMaxZoomRatio;
-(uint)retrieveCurrentZoomRatio;
-(uint)retrieveCurrentUpsideDown;
-(uint)retrieveCurrentSlowMotion;
-(unsigned int)retrieveCurrentCameraMode;

// Customize Property
- (vector<uint>)retrieveSupportedScreenSaver;
- (uint)retrieveCurrentScreenSaver;
- (vector<uint>)retrieveSupportedWifiFrequency;
- (uint)retrieveCurrentWifiFrequency;
- (vector<uint>)retrieveSupportedColorEffect;
- (uint)retrieveCurrentColorEffect;
- (vector<uint>)retrieveSupportedAutoPowerOff;
- (uint)retrieveCurrentAutoPowerOff;
- (vector<uint>)retrieveSupportedLanguage;
- (uint)retrieveCurrentLanguage;
- (vector<uint>)retrieveSupportedISO;
- (uint)retrieveCurrentISO;
- (vector<uint>)retrieveSupportedPhotoMode;
- (uint)retrieveCurrentPhotoMode;
- (vector<uint>)retrieveSupportedVideoMode;
- (uint)retrieveCurrentVideoMode;
- (NSString *)retrieveCurrentVersion;
- (vector<uint>)retrieveSupportedPowerOnAutoRecord;
- (BOOL)retrieveCurrentPowerOnAutoRecord;
- (vector<uint>)retrieveSupportedFontDisplay;
- (BOOL)retrieveCurrentFontDisplay;
- (BOOL)retrieveCurrentMainStatusLED;
- (BOOL)retrieveCurrentBatteryStatusLED;
- (BOOL)retrieveCurrentAutoLowLight;
- (vector<uint>)retrieveSupportedExposureCompensation;
- (uint)retrieveCurrentExposureCompensation;
- (vector<uint>)retrieveSupportedFOV;
- (uint)retrieveCurrentFOV;
- (vector<uint>)retrieveSupportedMetering;
- (uint)retrieveCurrentMetering;
- (vector<uint>)retrieveSupportedVideoQuality;
- (uint)retrieveCurrentVideoQuality;
- (vector<uint>)retrieveSupportedImageStabilization;
- (BOOL)retrieveCurrentImageStabilization;
- (vector<uint>)retrieveSupportedImageStabilization;
- (vector<uint>)retrieveSupportedVideoFileLength;
- (uint)retrieveCurrentVideoFileLength;
- (vector<uint>)retrieveSupportedFastMotionMovie;
- (uint)retrieveCurrentFastMotionMovie;
- (vector<uint>)retrieveSupportedWindNoiseReduction;
- (BOOL)retrieveCurrentWindNoiseReduction;

// Change properties
-(int)changeImageSize:(string)size;
-(int)changeVideoSize:(string)size;
-(int)changeDelayedCaptureTime:(unsigned int)time;
-(int)changeWhiteBalance:(unsigned int)value;
-(int)changeLightFrequency:(unsigned int)value;
-(int)changeBurstNumber:(unsigned int)value;
-(int)changeDateStamp:(unsigned int)value;
-(int)changeColorEffect:(unsigned int)value;
-(int)changeMediaQuality:(unsigned int)value;
-(int)changeMetering:(unsigned int)value;
-(int)changeISO:(unsigned int)value;
// -(int)changeWifiFrequency:(unsigned int)value;
-(int)changeTimelapseType:(ICatchCamPreviewMode)mode;
-(int)changeTimelapseInterval:(unsigned int)value;
-(int)changeTimelapseDuration:(unsigned int)value;
-(int)changeUpsideDown:(uint)value;
-(int)changeSlowMotion:(uint)value;
-(void)resetFactory;

// Customize property stuff
-(int)getCustomizePropertyIntValue:(int)propid;
-(NSString *)getCustomizePropertyStringValue:(int)propid;
-(BOOL)setCustomizeIntProperty:(int)propid value:(uint)value;
-(BOOL)setCustomizeStringProperty:(int)propid value:(NSString *)value;
-(BOOL)isValidCustomerID:(int)customerid;


// --

-(UIImage *)getAutoDownloadImage;
-(void)updateFW:(string)fwPath;
-(BOOL)uploadFile:(string)localPath remoteFilePath:(string)remotePath;

- (BOOL)addNewAssetWithURL:(NSURL *)fileURL toAlbum:(NSString *)albumName andFileType:(ICatchFileType)fileType;
- (BOOL)savetoAlbum:(NSString *)albumName andAlbumAssetNum:(uint)assetNum andShareNum:(uint)shareNum;

- (NSArray *)createMediaDirectory;
- (void)writeImageDataToFile:(UIImage *)image andName:(NSString *)fileName;

- (uint)numberOfSensors;
- (BOOL)checkCameraCapabilities:(unsigned int)featureID;

- (BOOL)saveMediaToAlbum:(NSURL *)fileURL albumName:(NSString *)albumName fileType:(ICatchFileType)fileType;
- (void)fetchMediaFromAlbum:(NSString *)albumName completion:(void (^)(NSArray *mediaArray))completion;
@end
