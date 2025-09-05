//
//  WifiCamPropertyControl.h
//  WifiCamMobileApp
//
//  Created by Sunmedia Apple on 14-6-23.
//  Copyright (c) 2014年 iCatchTech. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "WifiCamAlertTable.h"
#import "WifiCamAVData.h"
#import "SDKBridge.h"
#import "ICatchtekControl.h"
#import "ICatchtekReliant.h"
#import "WifiCamCamera.h"
#import "WifiCamStaticData.h"

@interface WifiCamPropertyControl : NSObject

// Inquire state info
//- (BOOL)isMediaStreamRecording;
//-(BOOL)isVideoTimelapseOn;
//-(BOOL)isStillTimelapseOn;
- (BOOL)connected;
- (WCRetrunType)checkSDExist;
- (BOOL)videoStreamEnabled;
- (BOOL)audioStreamEnabled;

// Change those property value
-(int)changeImageSize:(string)size;
-(int)changeVideoSize:(string)size;
-(int)changeDelayedCaptureTime:(unsigned int)time;
-(int)changeWhiteBalance:(unsigned int)value;
-(int)changeLightFrequency:(unsigned int)value;
-(int)changeBurstNumber:(unsigned int)value;
-(int)changeDateStamp:(unsigned int)value;
-(int)changeTimelapseType:(ICatchCamPreviewMode)mode;
-(int)changeTimelapseInterval:(unsigned int)value;
-(int)changeTimelapseDuration:(unsigned int)value;
-(int)changeUpsideDown:(uint)value;
-(int)changeSlowMotion:(uint)value;
-(BOOL)changeSSID:(NSString *)ssid;
-(BOOL)changePassword:(NSString *)password;

- (BOOL)changeScreenSaver:(uint)curScreenSaver;
- (uint)parseScreenSaverInArray:(NSInteger)index;
- (BOOL)changeColorEffect:(uint)curColorEffect;
- (uint)parseColorEffectInArray:(NSInteger)index;
- (BOOL)changeFOV:(uint)curFOV;
- (uint)parseFOVInArray:(NSInteger)index;
- (BOOL)changeMediaQuality:(uint)curMediaQuality;
- (uint)parseMediaQualityInArray:(NSInteger)index;
- (BOOL)changeISO:(uint)curISO;
- (uint)parseISOInArray:(NSInteger)index;
- (BOOL)changeMetering:(uint)curMetering;
- (uint)parseMeteringInArray:(NSInteger)index;
- (BOOL)changeAutoPowerOff:(uint)curAutoPowerOff;
- (uint)parseAutoPowerOffInArray:(NSInteger)index;
- (BOOL)changePhotoMode:(uint)curPhotoMode;
- (uint)parsePhotoModeInArray:(NSInteger)index;
- (BOOL)changeVideoMode:(uint)curVideoMode;
- (uint)parseVideoModeInArray:(NSInteger)index;
- (BOOL)changeLanguage:(uint)curLanguage;
- (uint)parseLanguageInArray:(NSInteger)index;
- (BOOL)changeExposureCompensation:(uint)curExposureCompensation;
- (uint)parseExposureCompensationInArray:(NSInteger)index;
- (BOOL)changeVideoFileLength:(uint)curVideoFileLength;
- (uint)parseVideoFileLengthInArray:(NSInteger)index;
- (BOOL)changeFastMotionMovie:(uint)curFastMotionMovie;
- (uint)parseFastMotionMovieInArray:(NSInteger)index;
   
// Figure out property value using index value within array
-(unsigned int)parseDelayCaptureInArray:(NSInteger)index;
-(string)parseImageSizeInArray:(NSInteger)index;
-(string)parseVideoSizeInArray:(NSInteger)index;
-(string)parseTimeLapseVideoSizeInArray:(NSInteger)index;
-(unsigned int)parseWhiteBalanceInArray:(NSInteger)index;
-(unsigned int)parsePowerFrequencyInArray:(NSInteger)index;
-(unsigned int)parseBurstNumberInArray:(NSInteger)index;
-(unsigned int)parseDateStampInArray:(NSInteger)index;
-(unsigned int)parseTimelapseIntervalInArray:(NSInteger)index;
-(unsigned int)parseTimelapseDurationInArray:(NSInteger)index;

// Assemble those infomation into an container
-(NSArray *)prepareDataForStorageSpaceOfImage:(string)imageSize;
-(NSArray *)prepareDataForStorageSpaceOfVideo:(string)videoSize;
-(WifiCamAlertTable *)prepareDataForDelayCapture:(unsigned int)curDelayCapture;
-(WifiCamAlertTable *)prepareDataForImageSize:(string)curImageSize;
-(WifiCamAlertTable *)prepareDataForVideoSize:(string)curVideoSize;
-(WifiCamAlertTable *)prepareDataForTimeLapseVideoSize:(string)curVideoSize;
-(WifiCamAlertTable *)prepareDataForLightFrequency:(unsigned int)curLightFrequency;
-(WifiCamAlertTable *)prepareDataForWhiteBalance:(unsigned int)curWhiteBalance;
-(WifiCamAlertTable *)prepareDataForBurstNumber:(unsigned int)curBurstNumber;
-(WifiCamAlertTable *)prepareDataForDateStamp:(unsigned int)curDateStamp;
-(NSString *)calcImageSizeToNum:(NSString *)size;
-(NSString *)calcVideoSize:(NSString *)size;

-(shared_ptr<ICatchVideoFormat>)retrieveVideoFormat;
-(shared_ptr<ICatchAudioFormat>)retrieveAudioFormat;
-(WifiCamAVData *)prepareDataForPlaybackVideoFrame;
-(WifiCamAVData *)prepareDataForPlaybackAudioTrack;
-(shared_ptr<ICatchFrameBuffer>)prepareDataForPlaybackAudioTrack1;
-(shared_ptr<ICatchVideoFormat>)retrievePlaybackVideoFormat;
-(shared_ptr<ICatchAudioFormat>)retrievePlaybackAudioFormat;
-(NSString *)prepareDataForBatteryLevel;

-(WifiCamAlertTable *)prepareDataForTimelapseInterval:(unsigned int)curVideoTimelapseInterval;
-(WifiCamAlertTable *)prepareDataForTimelapseDuration:(unsigned int)curVideoTimelapseDuration;

- (WifiCamAlertTable *)prepareDataForScreenSaver:(uint)curScreenSaver;
- (NSString *)calcScreenSaverTime:(uint)curScreenSaver;
- (NSString *)calcColorEffect:(uint)curColorEffect;
- (NSString *)calcFOV:(uint)curFOV;
- (NSString *)calcMetering:(uint)curMetering;
- (NSString *)calcWhiteBalance:(uint)curWhiteBalance;
- (NSString *)calcVideoMode:(uint)curVideoMode;
- (WifiCamAlertTable *)prepareDataForAutoPowerOff:(uint)curAutoPowerOff;
- (NSString *)calcAutoPowerOffTime:(uint)curAutoPowerOff;
- (NSString *)calcLanguage:(uint)curLanguage;
- (WifiCamAlertTable *)prepareDataForExposureCompensation:(uint)curExposureCompensation;
- (NSString *)calcExposureCompensationValue:(uint)curExposureCompensation;
- (WifiCamAlertTable *)prepareDataForVideoQuality:(uint)curVideoQuality;
- (NSString *)calcVideoQuality:(uint)curVideoQuality;
- (WifiCamAlertTable *)prepareDataForVideoFileLength:(uint)curVideoFileLength;
- (NSString *)calcVideoFileLength:(uint)curVideoFileLength;
- (WifiCamAlertTable *)prepareDataForFastMotionMovie:(uint)curFastMotionMovie;
- (NSString *)calcFastMotionMovieRate:(uint)curFastMotionMovie;
- (NSString *)calcTimelapseInterval:(uint)curTI;
- (NSString *)calcTimelapseDuration:(uint)curTD;
- (NSString *)calcPhotoBurst:(uint)curPhotoBurst;
- (NSString *)calcCaptureDelay:(uint)curCaptureDelay;

//
-(unsigned int)retrieveDelayedCaptureTime;
-(unsigned int)retrieveBurstNumber;
-(uint)retrieveMaxZoomRatio;
-(uint)retrieveCurrentZoomRatio;
-(uint)retrieveCurrentUpsideDown;
-(uint)retrieveCurrentSlowMotion;
-(uint)retrieveCurrentMovieRecordElapsedTime;
-(uint)retrieveCurrentTimelapseInterval;
-(string) retrieveCurrentVideoSize2;

-(BOOL)isSupportMethod2ChangeVideoSize;
-(BOOL)isSupportPV;

// Update
-(void)updateAllProperty:(WifiCamCamera *)camera;
@end
