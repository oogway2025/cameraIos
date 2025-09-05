//
//  WifiCamPropertyControl.m
//  WifiCamMobileApp
//
//  Created by Sunmedia Apple on 14-6-23.
//  Copyright (c) 2014年 iCatchTech. All rights reserved.
//

#import "WifiCamPropertyControl.h"
#import "ICatchCameraConfig.h"
#import "SDKBridge.h"
#import "PanCamSDK.h"
#import "UtilsMacro.h"

@implementation WifiCamPropertyControl
/*
 - (BOOL)isMediaStreamRecording {
 return [[SDKBridge instance] isMediaStreamRecording];
 }
 
 -(BOOL)isVideoTimelapseOn {
 return [[SDKBridge instance] isVideoTimelapseOn];
 }
 -(BOOL)isStillTimelapseOn {
 return [[SDKBridge instance] isStillTimelapseOn];
 }
 */
- (BOOL)connected {
    __block BOOL retVal = NO;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] isConnected];
    });
    return retVal;
}

- (WCRetrunType)checkSDExist {
    __block WCRetrunType retVal;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] checkSDExist];
    });
    return retVal;
}

- (BOOL)videoStreamEnabled {
    __block BOOL retVal = NO;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[PanCamSDK instance] videoStreamEnabled];
    });
    return retVal;
}

- (BOOL)audioStreamEnabled {
    __block BOOL retVal = NO;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[PanCamSDK instance] audioStreamEnabled];
    });
    return retVal;
}

- (int)changeImageSize:(string)size{
    __block int retVal = -1;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] changeImageSize:size];
    });
    return retVal;
}

- (int)changeVideoSize:(string)size{
    __block int retVal = -1;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] changeVideoSize:size];
    });
    
//    uint cacheTime = [[SDKBridge instance] previewCacheTime];
//    ICatchCameraConfig::getInstance()->setPreviewCacheParam(cacheTime);
    return retVal;
}

-(int)changeDelayedCaptureTime:(unsigned int)time{
    __block int retVal = ICH_UNKNOWN_ERROR;
//    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] changeDelayedCaptureTime:time];
//    });
    return retVal;
}

-(int)changeWhiteBalance:(unsigned int)value{
    __block int retVal = -1;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] changeWhiteBalance:value];
    });
    return retVal;
}

-(int)changeLightFrequency:(unsigned int)value {
    __block int retVal = -1;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] changeLightFrequency:value];
    });
    return retVal;
}
-(int)changeBurstNumber:(unsigned int)value {
    __block int retVal = -1;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] changeBurstNumber:value];
    });
    return retVal;
}
-(int)changeDateStamp:(unsigned int)value {
    __block int retVal = -1;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] changeDateStamp:value];
    });
    return retVal;
}
-(int)changeTimelapseType:(ICatchCamPreviewMode)mode {
    __block int retVal = -1;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] changeTimelapseType:mode];
    });
    return retVal;
}
-(int)changeTimelapseInterval:(unsigned int)value {
    __block int retVal = -1;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] changeTimelapseInterval:value];
    });
    return retVal;
}
-(int)changeTimelapseDuration:(unsigned int)value {
    __block int retVal = -1;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] changeTimelapseDuration:value];
    });
    return retVal;
}

- (int)changeUpsideDown:(uint)value {
    __block int retVal = -1;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] changeUpsideDown:value];
    });
    return retVal;
}

- (int)changeSlowMotion:(uint)value {
    __block int retVal = -1;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] changeSlowMotion:value];
    });
    return retVal;
}

- (BOOL)changeSSID:(NSString *)ssid {
    __block BOOL retVal = NO;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] setCustomizeStringProperty:0xD83C value:ssid];
    });
    return retVal;
}

- (BOOL)changePassword:(NSString *)password {
    __block BOOL retVal = NO;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] setCustomizeStringProperty:0xD83D value:password];
    });
    return retVal;
}

- (BOOL)changeScreenSaver:(uint)curScreenSaver
{
    __block BOOL retVal = NO;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] setCustomizeIntProperty:CustomizePropertyID_ScreenSaver value:curScreenSaver];
    });
    
    return retVal;
}

- (BOOL)changeColorEffect:(uint)curColorEffect
{
    __block BOOL retVal = NO;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] changeColorEffect:curColorEffect];
    });
    
    return retVal;
}

- (BOOL)changeFOV:(uint)curFOV
{
    __block BOOL retVal = NO;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] setCustomizeIntProperty: CustomizePropertyID_FOV value:curFOV];
    });
    
    return retVal;
}

- (uint)parseFOVInArray:(NSInteger)index
{
    __block vector<uint> vSSs = vector<uint>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vSSs = [[SDKBridge instance] retrieveSupportedFOV];
    });

    return vSSs.at(index);
}

- (uint)parseScreenSaverInArray:(NSInteger)index
{
    __block vector<uint> vSSs = vector<uint>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vSSs = [[SDKBridge instance] retrieveSupportedScreenSaver];
    });
    
    NSLog(@"Supported screen saver values:");
    for (uint val : vSSs) {
        NSLog(@"  %u", val);
    }
    
    return vSSs.at(index);
}

- (uint)parseColorEffectInArray:(NSInteger)index {
    __block vector<uint> vSSs = vector<uint>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vSSs = [[SDKBridge instance] retrieveSupportedColorEffect];
    });
    
    NSLog(@"Supported color effect values:");
    for (uint val : vSSs) {
        NSLog(@"  %u", val);
    }
    
    return vSSs.at(index);
}

- (BOOL)changeMediaQuality:(uint)curMediaQuality {
    __block BOOL retVal = NO;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] changeMediaQuality:curMediaQuality];
    });
    
    return retVal;
}

- (uint)parseMediaQualityInArray:(NSInteger)index {
    __block vector<uint> vSSs = vector<uint>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vSSs = [[SDKBridge instance] retrieveSupportedVideoQuality];
    });

    return vSSs.at(index);
}

- (BOOL)changeISO:(uint)curISO {
    __block BOOL retVal = NO;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] changeISO:curISO];
    });
    
    return retVal;
}

- (uint)parseISOInArray:(NSInteger)index {
    __block vector<uint> vSSs = vector<uint>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vSSs = [[SDKBridge instance] retrieveSupportedISO];
    });

    return vSSs.at(index);
}

- (BOOL)changeMetering:(uint)curMetering {
    __block BOOL retVal = NO;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] changeMetering:curMetering];
    });
    
    return retVal;
}

- (uint)parseMeteringInArray:(NSInteger)index {
    __block vector<uint> vSSs = vector<uint>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vSSs = [[SDKBridge instance] retrieveSupportedMetering];
    });

    return vSSs.at(index);
}

- (BOOL)changeAutoPowerOff:(uint)curAutoPowerOff
{
    __block BOOL retVal = NO;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] setCustomizeIntProperty:CustomizePropertyID_AutoPowerOff value:curAutoPowerOff];
    });
    
    return retVal;
}

- (BOOL)changeLanguage:(uint)curLanguage
{
    __block BOOL retVal = NO;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] setCustomizeIntProperty:CustomizePropertyID_Language value:curLanguage];
    });
    
    return retVal;
}

- (BOOL)changePhotoMode:(uint)curPhotoMode
{
    __block BOOL retVal = NO;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] setCustomizeIntProperty:CustomizePropertyID_PhotoMode value:curPhotoMode];
    });
    
    return retVal;
}

- (BOOL)changeVideoMode:(uint)curVideoMode
{
    __block BOOL retVal = NO;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] setCustomizeIntProperty:CustomizePropertyID_VideoMode value:curVideoMode];
    });
    
    return retVal;
}


-(int)setPIV {
    __block int retVal = -1;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] setCustomizeIntProperty:0xD72A value:1];
    });
    return retVal;
}

- (uint)parseAutoPowerOffInArray:(NSInteger)index
{
    __block vector<uint> vAPOs = vector<uint>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vAPOs = [[SDKBridge instance] retrieveSupportedAutoPowerOff];
    });
    
    return vAPOs.at(index);
}

- (uint)parseLanguageInArray:(NSInteger)index
{
    __block vector<uint> vAPOs = vector<uint>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vAPOs = [[SDKBridge instance] retrieveSupportedLanguage];
    });
    
    if (vAPOs.size() == 0) {
        return 0;
    }

    return vAPOs.at(index);
}

- (uint)parsePhotoModeInArray:(NSInteger)index
{
    __block vector<uint> vAPOs = vector<uint>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vAPOs = [[SDKBridge instance] retrieveSupportedPhotoMode];
    });
    
    if (vAPOs.size() == 0) {
        return 0;
    }

    return vAPOs.at(index);
}

- (uint)parseVideoModeInArray:(NSInteger)index
{
    __block vector<uint> vAPOs = vector<uint>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vAPOs = [[SDKBridge instance] retrieveSupportedVideoMode];
    });
    
    if (vAPOs.size() == 0) {
        return 0;
    }

    return vAPOs.at(index);
}

- (BOOL)changeExposureCompensation:(uint)curExposureCompensation
{
    __block BOOL retVal = NO;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] setCustomizeIntProperty:CustomizePropertyID_EXposureCompensation value:curExposureCompensation];
    });
    
    return retVal;
}

- (uint)parseExposureCompensationInArray:(NSInteger)index
{
    __block vector<uint> vECs = vector<uint>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vECs = [[SDKBridge instance] retrieveSupportedExposureCompensation];
    });
    
    return vECs.at(index);
}

- (BOOL)changeVideoFileLength:(uint)curVideoFileLength
{
    __block BOOL retVal = NO;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] setCustomizeIntProperty:CustomizePropertyID_VideoFileLength value:curVideoFileLength];
    });
    
    return retVal;
}

- (uint)parseVideoFileLengthInArray:(NSInteger)index
{
    __block vector<uint> vVFLs = vector<uint>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vVFLs = [[SDKBridge instance] retrieveSupportedVideoFileLength];
    });
    
    return  vVFLs.at(index);
}

- (BOOL)changeFastMotionMovie:(uint)curFastMotionMovie
{
    __block BOOL retVal = NO;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] setCustomizeIntProperty:CustomizePropertyID_FastMotionMovie value:curFastMotionMovie];
    });
    
    return retVal;
}

- (uint)parseFastMotionMovieInArray:(NSInteger)index
{
    __block vector<uint> vFMMs = vector<uint>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vFMMs = [[SDKBridge instance] retrieveSupportedFastMotionMovie];
    });
    
    return vFMMs.at(index);
}

- (unsigned int)retrieveDelayedCaptureTime {
    __block unsigned int retVal = -1;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] retrieveDelayedCaptureTime];
    });
    return retVal;
}

- (unsigned int)retrieveBurstNumber {
    __block unsigned int retVal = -1;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] retrieveBurstNumber];
    });
    return retVal;
}

- (unsigned int)parseDelayCaptureInArray:(NSInteger)index
{
    __block vector<unsigned int> vDCs = vector<unsigned int>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vDCs = [[SDKBridge instance] retrieveSupportedCaptureDelays];
    });
    return vDCs.at(index);
    
}

- (string)parseImageSizeInArray:(NSInteger)index
{
    __block vector<string> vISs = vector<string>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vISs = [[SDKBridge instance] retrieveSupportedImageSizes];
    });
    return vISs.at(index);
}

- (string)parseTimeLapseVideoSizeInArray:(NSInteger)index
{

    __block vector<string> vVSs = vector<string>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        long int mask;
        int j=0;
        vVSs = [[SDKBridge instance] retrieveSupportedVideoSizes];
        mask = [[SDKBridge instance] getCustomizePropertyIntValue:0xD7FB];
        if( mask >0){
            for(vector<string>::iterator it = vVSs.begin();
                it != vVSs.end();
                ++it,++j) {
                NSLog(@"%s", (*it).c_str());
                // erase mask size
                if( j==0 ){
                    if( (0x01 & mask ) == 0 ){
                        NSLog(@"remove %s",(*it).c_str() );
                        vVSs.erase(it);
                        --it;
                    }
                }
                else if( ((0x01 << j )&mask) == 0 ){
                    NSLog(@"remove %s",(*it).c_str() );
                    vVSs.erase(it);
                    --it;
                }
            }
        }
    
    });
    return vVSs.at(index);
}
- (string)parseVideoSizeInArray:(NSInteger)index
{
    __block vector<string> vVSs = vector<string>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vVSs = [[SDKBridge instance] retrieveSupportedVideoSizes];
    });
    return vVSs.at(index);
}

- (unsigned int)parseWhiteBalanceInArray:(NSInteger)index
{
    __block vector<unsigned int> vWBs = vector<unsigned int>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vWBs = [[SDKBridge instance] retrieveSupportedWhiteBalances];
    });
    return vWBs.at(index);
}

- (unsigned int)parsePowerFrequencyInArray:(NSInteger)index
{
    __block vector<unsigned int> vLFs = vector<unsigned int>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vLFs = [[SDKBridge instance] retrieveSupportedLightFrequencies];
    });
    return vLFs.at(index);
}

- (unsigned int)parseBurstNumberInArray:(NSInteger)index
{
    __block vector<unsigned int> vBNs = vector<unsigned int>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vBNs = [[SDKBridge instance] retrieveSupportedBurstNumbers];
    });
    return vBNs.at(index);
}

- (unsigned int)parseDateStampInArray:(NSInteger)index
{
    __block vector<unsigned int> vDSs = vector<unsigned int>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vDSs = [[SDKBridge instance] retrieveSupportedDateStamps];
    });
    return vDSs.at(index);
}

- (unsigned int)parseTimelapseIntervalInArray:(NSInteger)index
{
    __block vector<unsigned int> vVTIs = vector<unsigned int>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vVTIs = [[SDKBridge instance] retrieveSupportedTimelapseInterval];
    });
    return vVTIs.at(index);
}

- (unsigned int)parseTimelapseDurationInArray:(NSInteger)index
{
    __block vector<unsigned int> vVTDs = vector<unsigned int>();
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        vVTDs = [[SDKBridge instance] retrieveSupportedTimelapseDuration];
    });
    return vVTDs.at(index);
}

/*
 - (NSArray *)prepareDataForStorageSpaceOfImage:(string)imageSize
 {
 NSDictionary *curStaticImageSizeDict = [[WifiCamStaticData instance] imageSizeDict];
 NSString *key = [NSString stringWithFormat:@"%s", imageSize.c_str()];
 NSString *title = [curStaticImageSizeDict objectForKey:key];
 unsigned int n = [[SDKBridge instance] retrieveFreeSpaceOfImage];
 
 return [NSArray arrayWithObjects:title, @(MAX(0, n)), nil];
 }
 */

- (NSArray *)prepareDataForStorageSpaceOfVideo:(string)videoSize
{
    __block NSArray *a = nil;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        NSDictionary *curStaticVideoSizeDict = [[WifiCamStaticData instance] videoSizeDict];
        NSString *key = [NSString stringWithFormat:@"%s", videoSize.c_str()];
        NSArray *curStaticVideoSizeArray = [curStaticVideoSizeDict objectForKey:key];
        NSString *title = curStaticVideoSizeArray ? [curStaticVideoSizeArray firstObject] : key;
        unsigned int iStorage = [[SDKBridge instance] retrieveFreeSpaceOfVideo];
        
        a = [NSArray arrayWithObjects:title, @(MAX(0, iStorage)), nil];
    });
    
    return a;
}


//
- (WifiCamAlertTable *)prepareDataForDelayCapture:(unsigned int)curDelayCapture
{
    WifiCamAlertTable *TAA = [[WifiCamAlertTable alloc] init];
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        int i = 0;
        SDKBridge *sdk = [SDKBridge instance];
        vector <unsigned int> v = [sdk retrieveSupportedCaptureDelays];
        NSDictionary *dict = [[WifiCamStaticData instance] captureDelayDict];
        
        TAA.array = [[NSMutableArray alloc] initWithCapacity:v.size()];
        [TAA.array removeAllObjects];
        
        
        for (vector <unsigned int>::iterator it = v.begin();
             it != v.end();
             ++it, ++i) {
            NSString *s = [dict objectForKey:@(*it)];
            
            if (s) {
                [TAA.array addObject:s];
            }
            
            if (*it == curDelayCapture) {
                TAA.lastIndex = i;
            }
        }
        
        NSLog(@"TAA.lastIndex: %lu", (unsigned long)TAA.lastIndex);
    });
    return TAA;
}

// Modify by Allen.Chuang 2014.10.3
// parse imagesize string from camera and calucate as M size
- (WifiCamAlertTable *)prepareDataForImageSize:(string)curImageSize
{
    WifiCamAlertTable *TAA = [[WifiCamAlertTable alloc] init];
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        int i = 0;
        NSString *images = nil;
        NSString *sizeString = nil;
        SDKBridge *sdk = [SDKBridge instance];
        
        vector<string> vISs = [sdk retrieveSupportedImageSizes];
        for(vector<string>::iterator it = vISs.begin(); it != vISs.end(); ++it) {
            NSLog(@"%s", (*it).c_str());
        }
        
        
        TAA.array = [[NSMutableArray alloc] initWithCapacity:vISs.size()];
        
        for (vector <string>::iterator it = vISs.begin();
             it != vISs.end();
             ++it, ++i) {
            images = [NSString stringWithFormat:@"%s",(*it).c_str()];
            sizeString = [self calcImageSizeToNum:images];
            [TAA.array addObject:sizeString];
            if (*it == curImageSize) {
                TAA.lastIndex = i;
            }
        }
    });
    return TAA;
}


- (NSArray *)prepareDataForStorageSpaceOfImage:(string)imageSize
{
    __block NSArray *a = nil;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        unsigned int freeSpace = [[SDKBridge instance] retrieveFreeSpaceOfImage];
        NSString *images = [NSString stringWithFormat:@"%s",imageSize.c_str()];
        NSString *sizeString = [self calcImageSizeToNum:images];
        a = [NSArray arrayWithObjects:sizeString, @(MAX(0, freeSpace)), nil];
    });
    return a;
}

-(NSString *)calcImageSizeToNum:(NSString *)size
{
    NSArray *xyArray = [size componentsSeparatedByString:@"x"];
    float imgX = [[xyArray objectAtIndex:0] floatValue];
    float imgY = [[xyArray objectAtIndex:1] floatValue];
    float numberToRound =(imgX*imgY/1000000);
    int sizeNum = (int) round(numberToRound);
    
    if (sizeNum == 5) {
        sizeNum = 4;
    }
    NSLog(@"roundf(%.2f) = %d",numberToRound, sizeNum);
    
    return sizeNum == 0 ? @"VGA" : [NSString stringWithFormat:@"%dMP",sizeNum];
}

- (NSString *)calcVideoSize:(NSString *)size {
    if (size == nil || size.length == 0) {
        return @"";
    }

    NSArray<NSString *> *components = [size componentsSeparatedByString:@" "];
    if (components.count != 2) {
        return @"";
    }

    NSString *resolution = components[0]; // e.g., "2560*1440"
    NSString *fps = components[1];        // e.g., "30"
    NSString *label = @"";

    if ([resolution containsString:@"3840"]) {
        label = @"4K";
    } else if ([resolution containsString:@"2560"]) {
        label = @"2.7K";
    } else if ([resolution containsString:@"1920"] || [resolution containsString:@"1080"]) {
        label = @"1080P";
    } else if ([resolution containsString:@"1280"] || [resolution containsString:@"720"]) {
        label = @"720P";
    } else {
        label = resolution; // fallback to showing resolution as-is
    }

    return [NSString stringWithFormat:@"%@ %@FPS", label, fps];
}


/*
 - (WifiCamAlertTable *)prepareDataForImageSize:(string)curImageSize
 {
 int i = 0;
 SDKBridge *sdk = [SDKBridge instance];
 
 vector<string> vISs = [sdk retrieveSupportedImageSizes];
 for(vector<string>::iterator it = vISs.begin(); it != vISs.end(); ++it) {
 NSLog(@"%s", (*it).c_str());
 }
 
 WifiCamAlertTable *TAA = [[WifiCamAlertTable alloc] init];
 TAA.array = [[NSMutableArray alloc] initWithCapacity:vISs.size()];
 NSDictionary *imageSizeDict = [[WifiCamStaticData instance] imageSizeDict];
 
 for (vector <string>::iterator it = vISs.begin();
 it != vISs.end();
 ++it, ++i) {
 NSString *key = [NSString stringWithFormat:@"%s", (*it).c_str()];
 NSString *size = [imageSizeDict objectForKey:key];
 size = [size stringByAppendingFormat:@"(%@)", key];
 [TAA.array addObject:size];
 if (*it == curImageSize) {
 TAA.lastIndex = i;
 }
 }
 
 return TAA;
 }
 */

- (WifiCamAlertTable *)prepareDataForTimeLapseVideoSize:(string)curVideoSize
{
    WifiCamAlertTable *TAA = [[WifiCamAlertTable alloc] init];
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        int i = 0;
        int j = 0;
        SDKBridge *sdk = [SDKBridge instance];
        
        vector<string> vVSs = [sdk retrieveSupportedVideoSizes];
        
        // fetch mask value for timelapse video size
        int mask = [sdk getCustomizePropertyIntValue:0xD7FB];
        int umask = 0x0001;
        if( mask >0){
            NSLog(@"%s TimeLapse mask : %d",__func__, mask);
            for(vector<string>::iterator it = vVSs.begin();
                it != vVSs.end();
                it++,j++) {
                NSLog(@"%s", (*it).c_str());
                // erase mask size
                if( j==0 ){
                    if( (umask & mask) == 0){
                        NSLog(@"remove %s",(*it).c_str() );
                        vVSs.erase(it);
                        it--;
                    }
                }
                else if( ((umask << j ) & mask) == 0 ){
                    NSLog(@"remove %s",(*it).c_str() );
                    vVSs.erase(it);
                    it--;
                }
            }

        }
        
        TAA.array = [[NSMutableArray alloc] initWithCapacity:vVSs.size()];
        NSDictionary *videoSizeDict = [[WifiCamStaticData instance] videoSizeDict];
        
        for (vector <string>::iterator it = vVSs.begin();
             it != vVSs.end();
             ++it, ++i) {
            NSString *key = [NSString stringWithFormat:@"%s", (*it).c_str()];
            NSArray   *a = [videoSizeDict objectForKey:key];
            NSString  *first = [a firstObject];
            NSString  *last = [a lastObject];
            
            if (last != nil) {
                NSString *s = [first stringByAppendingFormat:@" %@", last]; // Customize
                
                if (s != nil) {
                    [TAA.array addObject:s];
                }
                
                if (*it == curVideoSize) {
                    TAA.lastIndex = i;
                }
            } else {
                [TAA.array addObject:key];
                
                if (*it == curVideoSize) {
                     TAA.lastIndex = i;
                 }
            }
        }
    });
    return TAA;
}


- (WifiCamAlertTable *)prepareDataForVideoSize:(string)curVideoSize
{
    WifiCamAlertTable *TAA = [[WifiCamAlertTable alloc] init];
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        int i = 0;
        SDKBridge *sdk = [SDKBridge instance];
        
        vector<string> vVSs = [sdk retrieveSupportedVideoSizes];
        //vVSs.push_back("3840x2160 10");
        //vVSs.push_back("2704x1524 15");
        for(vector<string>::iterator it = vVSs.begin();
            it != vVSs.end();
            ++it) {
            NSLog(@"%s", (*it).c_str());
        }
        
        
        TAA.array = [[NSMutableArray alloc] initWithCapacity:vVSs.size()];
        NSDictionary *videoSizeDict = [[WifiCamStaticData instance] videoSizeDict];
        
        for (vector <string>::iterator it = vVSs.begin();
             it != vVSs.end();
             ++it, ++i) {
            NSString *key = [NSString stringWithFormat:@"%s", (*it).c_str()];
            NSArray   *a = [videoSizeDict objectForKey:key];
            NSString  *first = [a firstObject];
            NSString  *last = [a lastObject];
            
            if (last != nil) {
                NSString *s = [first stringByAppendingFormat:@" %@", last]; // Customize
                
                if (s != nil) {
                    [TAA.array addObject:s];
                }
                
                if (*it == curVideoSize) {
                    TAA.lastIndex = i;
                }
            } else {
                [TAA.array addObject:key];
                
                if (*it == curVideoSize) {
                     TAA.lastIndex = i;
                 }
            }
        }
    });
    return TAA;
}

- (WifiCamAlertTable *)prepareDataForLightFrequency:(unsigned int)curLightFrequency
{
    WifiCamAlertTable *TAA = [[WifiCamAlertTable alloc] init];
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        int i = 0;
        SDKBridge *sdk = [SDKBridge instance];
        BOOL InvalidSelectedIndex = NO;
        vector<unsigned int> vLFs = [sdk retrieveSupportedLightFrequencies];
        vector<ICatchCamLightFrequency> supportedEnumedLightFrequencies;
        ICatchCameraUtil::convertLightFrequencies(vLFs, supportedEnumedLightFrequencies);
        NSDictionary *dict = [[WifiCamStaticData instance] powerFrequencyDict];
        
        TAA.array = [[NSMutableArray alloc] initWithCapacity:supportedEnumedLightFrequencies.size()];
        
        for (vector <ICatchCamLightFrequency>::iterator it = supportedEnumedLightFrequencies.begin();
             it != supportedEnumedLightFrequencies.end();
             ++it, ++i) {
            NSString *s = [dict objectForKey:@(*it)];
            
            if (s != nil && ![s isEqualToString:@""]) {
                [TAA.array addObject:s];
            }
            
            if (*it == curLightFrequency && !InvalidSelectedIndex) {
                TAA.lastIndex = i;
                InvalidSelectedIndex = YES;
            }
        }
        if (!InvalidSelectedIndex) {
            TAA.lastIndex = UNDEFINED_NUM;
        }
    });
    return TAA;
}

- (WifiCamAlertTable *)prepareDataForWhiteBalance:(unsigned int)curWhiteBalance
{
    NSLog(@"Current WhiteBalance: %u", curWhiteBalance);
    WifiCamAlertTable *TAA = [[WifiCamAlertTable alloc] init];
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        SDKBridge *sdk = [SDKBridge instance];
        BOOL InvalidSelectedIndex = NO;
        vector<unsigned int> vWBs = [sdk retrieveSupportedWhiteBalances];
#if 0
        vector<ICatchCamWhiteBalance> supportedEnumedWhiteBalances;
        ICatchCameraUtil::convertWhiteBalances(vWBs, supportedEnumedWhiteBalances);
        
        TAA.array = [[NSMutableArray alloc] initWithCapacity:supportedEnumedWhiteBalances.size()];
        int i = 0;
        NSDictionary *dict = [[WifiCamStaticData instance] whiteBalanceDict];
        
        for (vector <ICatchCamWhiteBalance>::iterator it = supportedEnumedWhiteBalances.begin();
             it != supportedEnumedWhiteBalances.end();
             ++it, ++i) {
            NSString *s = [dict objectForKey:@(*it)];
        }
#else
        NSLog(@"Supported WhiteBalances count: %lu", vWBs.size());

        TAA.array = [[NSMutableArray alloc] initWithCapacity:vWBs.size()];
        int i = 0;
        //NSDictionary *dict = [[WifiCamStaticData instance] whiteBalanceDict2];
        NSDictionary *dict = [[WifiCamStaticData instance] whiteBalanceDict];
            
        for (vector <unsigned int>::iterator it = vWBs.begin();
             it != vWBs.end();
             ++it, ++i) {
            NSString *s = [dict objectForKey:@(*it)];
            NSLog(@"Supported WhiteBalance: %u, %@", *it, s);
#endif
            if (s != nil) {
                [TAA.array addObject:s];
            } else {
                [TAA.array addObject:[NSString stringWithFormat:@"unknown: %u", *it]];
            }
            
            if (*it == curWhiteBalance && !InvalidSelectedIndex) {
                TAA.lastIndex = i;
                InvalidSelectedIndex = YES;
            }
        }
        if (!InvalidSelectedIndex) {
            NSLog(@"Undefined Number");
            TAA.lastIndex = UNDEFINED_NUM;
        }
    });
    TRACE();
    return TAA;
}

- (WifiCamAlertTable *)prepareDataForBurstNumber:(unsigned int)curBurstNumber
{
    WifiCamAlertTable *TAA = [[WifiCamAlertTable alloc] init];
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        SDKBridge *sdk = [SDKBridge instance];
        
        BOOL InvalidSelectedIndex = NO;
        vector<unsigned int> vBNs = [sdk retrieveSupportedBurstNumbers];
        NSLog(@"vBNs.size(): %lu", vBNs.size());
        vector<ICatchCamBurstNumber> supportedEnumedBurstNumbers;
        ICatchCameraUtil::convertBurstNumbers(vBNs, supportedEnumedBurstNumbers);
        
        TAA.array = [[NSMutableArray alloc] initWithCapacity:supportedEnumedBurstNumbers.size()];
        NSLog(@"supportedEnumedBurstNumbers.size(): %lu", supportedEnumedBurstNumbers.size());
        int i = 0;
        NSDictionary *dict = [[WifiCamStaticData instance] burstNumberStringDict];
        
        for (vector <ICatchCamBurstNumber>::iterator it = supportedEnumedBurstNumbers.begin();
             it != supportedEnumedBurstNumbers.end();
             ++it, ++i) {
            NSString *s = [[dict objectForKey:@(*it)] firstObject];
            
            if (s != nil) {
                [TAA.array addObject:s];
            }
            
            if (*it == curBurstNumber && !InvalidSelectedIndex) {
                TAA.lastIndex = i;
                InvalidSelectedIndex = YES;
            }
        }
        if (!InvalidSelectedIndex) {
            NSLog(@"Undefined Number");
            TAA.lastIndex = UNDEFINED_NUM;
        }
    });
    return TAA;
}

- (WifiCamAlertTable *)prepareDataForDateStamp:(unsigned int)curDateStamp
{
    WifiCamAlertTable *TAA = [[WifiCamAlertTable alloc] init];
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        SDKBridge *sdk = [SDKBridge instance];
        
        BOOL InvalidSelectedIndex = NO;
        vector<unsigned int> vDSs = [sdk retrieveSupportedDateStamps];
        vector<ICatchCamDateStamp> supportedEnumedDataStamps;
        ICatchCameraUtil::convertDateStamps(vDSs, supportedEnumedDataStamps);
        
        TAA.array = [[NSMutableArray alloc] initWithCapacity:supportedEnumedDataStamps.size()];
        int i =0;
        NSDictionary *dict = [[WifiCamStaticData instance] dateStampDict];
        
        for(vector<ICatchCamDateStamp>::iterator it = supportedEnumedDataStamps.begin();
            it != supportedEnumedDataStamps.end();
            ++it, ++i) {
            NSString *s = [dict objectForKey:@(*it)];
            
            if (s != nil) {
                [TAA.array addObject:s];
            }
            
            if (*it == curDateStamp && !InvalidSelectedIndex) {
                TAA.lastIndex = i;
                InvalidSelectedIndex = YES;
            }
        }
        
        if (!InvalidSelectedIndex) {
            NSLog(@"Undefined Number");
            TAA.lastIndex = UNDEFINED_NUM;
        }
    });
    return TAA;
}

- (WifiCamAlertTable *)prepareDataForTimelapseInterval:(unsigned int)curTimelapseInterval
{
    WifiCamAlertTable *TAA = [[WifiCamAlertTable alloc] init];
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        SDKBridge *sdk = [SDKBridge instance];
        
        BOOL InvalidSelectedIndex = NO;
        
        vector<unsigned int> vTIs = [sdk retrieveSupportedTimelapseInterval];
        
        
        TAA.array = [[NSMutableArray alloc] initWithCapacity:vTIs.size()];
        int i =0;
        //    NSDictionary *dict = [[WifiCamStaticData instance] timelapseIntervalDict];
        
        NSLog(@"curTimelapseInterval: %d", curTimelapseInterval);
        for(vector<unsigned int>::iterator it = vTIs.begin();
            it != vTIs.end();
            ++it, ++i) {
            NSLog(@"Interval Item Value: %u", *it);
            //        NSString *s = [dict objectForKey:@(*it)];
            NSString *s = nil;
            
#if 0
            if (0 == *it) {
                s = NSLocalizedString(@"SETTING_CAP_TL_INTERVAL_OFF", nil);
            }else if( *it >= 0xFFFE){
                s = NSLocalizedString(@"SETTING_CAP_TL_INTERVAL_0.5_S", nil);
            }else if (*it >= 60 && *it < 3600) {
                s = [NSString stringWithFormat:@"%dm", (*it/60)];
            } else if (*it >= 3600) {
                s = [NSString stringWithFormat:@"%dhr", (*it/3600)];
            } else {
                s = [NSString stringWithFormat:@"%ds", *it];
            }
#else
            if ([sdk checkCameraCapabilities:ICH_CAM_TIMELAPSE_USING_MS_VALUE]) {
                float value = *it / 1000.0;
                
                if (0 == value) {
                    s = @"Off";
                } else if ( value >= 0xFFFE){
                    s = @"0.5s";
                } else if (value >= 60 && value < 3600) {
                    s = [NSString stringWithFormat:@"%.1fm", (value/60)];
                } else if (value >= 3600) {
                    s = [NSString stringWithFormat:@"%.1fhr", (value/3600)];
                } else {
                    s = [NSString stringWithFormat:@"%.1fs", value];
                }
            } else {
                if (0 == *it) {
                    s = @"Off";
                }else if( *it >= 0xFFFE){
                    s =  @"0.5s";
                }else if (*it >= 60 && *it < 3600) {
                    s = [NSString stringWithFormat:@"%dm", (*it/60)];
                } else if (*it >= 3600) {
                    s = [NSString stringWithFormat:@"%dhr", (*it/3600)];
                } else {
                    s = [NSString stringWithFormat:@"%ds", *it];
                }
            }
#endif
            if (s != nil) {
                [TAA.array addObject:s];
            }
            
            if (*it == curTimelapseInterval && !InvalidSelectedIndex) {
                TAA.lastIndex = i;
                InvalidSelectedIndex = YES;
            }
        }
        
        if (!InvalidSelectedIndex) {
            NSLog(@"Undefined Number");
            TAA.lastIndex = UNDEFINED_NUM;
        }
    });
    return TAA;
}


- (WifiCamAlertTable *)prepareDataForTimelapseDuration:(unsigned int)curTimelapseDuration
{
    WifiCamAlertTable *TAA = [[WifiCamAlertTable alloc] init];
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        SDKBridge *sdk = [SDKBridge instance];
        
        BOOL InvalidSelectedIndex = NO;
        vector<unsigned int> vTDs = [sdk retrieveSupportedTimelapseDuration];
        
        
        TAA.array = [[NSMutableArray alloc] initWithCapacity:vTDs.size()];
        int i =0;
        //    NSDictionary *dict = [[WifiCamStaticData instance] timelapseDurationDict];
        
        NSLog(@"curTimelapseDuration: %d",curTimelapseDuration);
        for(vector<unsigned int>::iterator it = vTDs.begin();
            it != vTDs.end();
            ++it, ++i) {
            //NSLog(@"Duration Item Value:%d", *it);
            //        NSString *s = [dict objectForKey:@(*it)];
            NSString *s = nil;
            if (0xFFFF == *it) {
                s = NSLocalizedString(@"SETTING_CAP_TL_DURATION_Unlimited", nil);
            } else if (*it >= 60 && *it < 3600) {
                s = [NSString stringWithFormat:@"%dhr", (*it/60)];
            } else {
                s = [NSString stringWithFormat:@"%dm", *it];
            }
            
            if (s != nil) {
                [TAA.array addObject:s];
            }
            
            if (*it == curTimelapseDuration && !InvalidSelectedIndex) {
                TAA.lastIndex = i;
                InvalidSelectedIndex = YES;
            }
        }
        
        if (!InvalidSelectedIndex) {
            NSLog(@"Undefined Number");
            TAA.lastIndex = UNDEFINED_NUM;
        }
    });
    return TAA;
}

- (WifiCamAlertTable *)prepareDataForScreenSaver:(uint)curScreenSaver
{
    WifiCamAlertTable *TAA = [[WifiCamAlertTable alloc] init];
    
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        BOOL InvalidSelectedIndex = NO;
        
        vector<uint> vDSSs = [[SDKBridge instance] retrieveSupportedScreenSaver];
        
        TAA.array = [[NSMutableArray alloc] initWithCapacity:vDSSs.size()];
        int i = 0;
        NSString *s = nil;
        
        NSLog( @"curScreenSaver: %d", curScreenSaver);
        for (vector<uint>::iterator it = vDSSs.begin(); it != vDSSs.end(); ++it, ++i) {
            s = [self calcScreenSaverTime:*it];
            
            if (s) {
                [TAA.array addObject:s];
            }
            
            if (*it == curScreenSaver && !InvalidSelectedIndex) {
                TAA.lastIndex = i;
                InvalidSelectedIndex = YES;
            }
        }
        
        if (!InvalidSelectedIndex) {
            NSLog(@"Undefined Number");
            TAA.lastIndex = UNDEFINED_NUM;
        }
    });
    
    return TAA;
}

- (NSString *)calcScreenSaverTime:(uint)curScreenSaver
{
    if (curScreenSaver == 0) {
        return @"Off";
    } else {
        return [NSString stringWithFormat:@"%dMin", curScreenSaver / 60];
    }
}

- (NSString *)calcColorEffect:(uint)curColorEffect
{
    NSString *ret = @"Normal";
    if (curColorEffect == 0) {
        ret = @"Normal";
    } else if (curColorEffect == 1) {
        ret = @"BW";
    } else if (curColorEffect == 2) {
        ret = @"Natural";
    } else if (curColorEffect == 3) {
        ret = @"Negative";
    } else if (curColorEffect == 4) {
        ret = @"Warm";
    } else if (curColorEffect == 5) {
        ret = @"Brightness Contrast";
    }
    
    return ret;
}

- (NSString *)calcFOV:(uint)curFOV {
    NSString *ret = @"Super Wide";
    if (curFOV == 0) {
        ret = @"Super Wide";
    } else if (curFOV == 1) {
        ret = @"Wide";
    } else if (curFOV == 2) {
        ret = @"Medium";
    } else if (curFOV == 3) {
        ret = @"Narrow";
    }
    
    return ret;
}

- (NSString *)calcMetering:(uint)curMetering {
    NSString *ret = @"Multi";
    if (curMetering == 3) {
        ret = @"Multi";
    } else if (curMetering == 2) {
        ret = @"Center";
    }
    
    return ret;
}

- (NSString *)calcWhiteBalance:(uint)curWhiteBalance {
    NSString *ret = @"Auto";
    if (curWhiteBalance == 1) {
        ret = @"Auto";
    } else if (curWhiteBalance == 2) {
        ret = @"Daylight";
    } else if (curWhiteBalance == 3) {
        ret = @"Shade";
    } else if (curWhiteBalance == 4) {
        ret = @"Tungsten Light";
    } else if (curWhiteBalance == 5) {
        ret = @"White Fluorescent";
    }
    
    return ret;
}

- (NSString *)calcVideoMode:(uint)curVideoMode {
    NSString *ret = @"Video";
    if (curVideoMode == 0) {
        ret = @"Video";
    } else if (curVideoMode == 1) {
        ret = @"Slow-Motion";
    } else if (curVideoMode == 2) {
        ret = @"Timelapse";
    } else if (curVideoMode == 3) {
        ret = @"Loop Recording";
    }
    
    return ret;
}

- (NSString *)calcTimelapseInterval:(uint)curTI {
    NSString *ret = @"3sec";
    if (curTI == 1) {
        ret = @"1sec";
    } else if (curTI == 3) {
        ret = @"3sec";
    } else if (curTI == 5) {
        ret = @"5sec";
    } else if (curTI == 10) {
        ret = @"10sec";
    } else if (curTI == 30) {
        ret = @"30sec";
    } else if (curTI == 60) {
        ret = @"1min";
    }
    
    return ret;
}

- (NSString *)calcTimelapseDuration:(uint)curTD {
    if (curTD == 0xFFFF) {
        return @"Unlimited";
    } else {
        return [NSString stringWithFormat:@"%umin", curTD];
    }
}

- (NSString *)calcPhotoBurst:(uint)curPhotoBurst {
    NSString *ret = @"3Shots";
    if (curPhotoBurst == 2) {
        ret = @"3Shots";
    } else if (curPhotoBurst == 5) {
        ret = @"7Shots";
    } else if (curPhotoBurst == 6) {
        ret = @"15Shots";
    } else if (curPhotoBurst == 7) {
        ret = @"30Shots";
    }
    
    return ret;
}

- (NSString *)calcCaptureDelay:(uint)curCaptureDelay {
    NSString *ret = @"Delay 2s";
    if (curCaptureDelay == 2000) {
        ret = @"Delay 2s";
    } else if (curCaptureDelay == 5000) {
        ret = @"Delay 5s";
    } else if (curCaptureDelay == 10000) {
        ret = @"Delay 10s";
    }
    
    return ret;
}

- (WifiCamAlertTable *)prepareDataForAutoPowerOff:(uint)curAutoPowerOff
{
    WifiCamAlertTable *TAA = [[WifiCamAlertTable alloc] init];
    
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        BOOL InvalidSelectedIndex = NO;
        
        vector<uint> vDAPs = [[SDKBridge instance] retrieveSupportedAutoPowerOff];
        
        TAA.array = [[NSMutableArray alloc] initWithCapacity:vDAPs.size()];
        int i = 0;
        NSString *s = nil;
        
        NSLog( @"curAutoPowerOff: %d", curAutoPowerOff);
        for (vector<uint>::iterator it = vDAPs.begin(); it != vDAPs.end(); ++it, ++i) {
            s = [self calcAutoPowerOffTime:*it];
            
            if (s) {
                [TAA.array addObject:s];
            }
            
            if (*it == curAutoPowerOff && !InvalidSelectedIndex) {
                TAA.lastIndex = i;
                InvalidSelectedIndex = YES;
            }
        }
        
        if (!InvalidSelectedIndex) {
            NSLog(@"Undefined Number");
            TAA.lastIndex = UNDEFINED_NUM;
        }
    });
    
    return TAA;
}

- (NSString *)calcAutoPowerOffTime:(uint)curAutoPowerOff
{
    if (0 == curAutoPowerOff) {
        return @"Off";
    } else {
        return [NSString stringWithFormat:@"%dMin", curAutoPowerOff / 60];
    }
}

- (NSString *)calcLanguage:(uint)curLanguage {
    NSArray<NSString *> *languages = @[
        @"English",
        @"Deutsch",
        @"Français",
        @"Italiano",
        @"Español",
        @"日本語",
        @"简体中文",
        @"繁體中文",
        @"한국어"
    ];

    if (curLanguage < languages.count) {
        return languages[curLanguage];
    } else {
        return @"English"; // default fallback
    }
}



- (WifiCamAlertTable *)prepareDataForVideoQuality:(uint)curVideoQuality {
    WifiCamAlertTable *TAA = [[WifiCamAlertTable alloc] init];
    
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        BOOL InvalidSelectedIndex = NO;
        
        vector<uint> vDECs = [[SDKBridge instance] retrieveSupportedVideoQuality];
        
        TAA.array = [[NSMutableArray alloc] initWithCapacity:vDECs.size()];
        int i = 0;
        NSString *s = nil;
        
        NSLog( @"curVideoQuality: %d", curVideoQuality);
        for (vector<uint>::iterator it = vDECs.begin(); it != vDECs.end(); ++it, ++i) {
            s = [self calcVideoQuality:*it];
            
            if (s) {
                [TAA.array addObject:s];
            }
            
            if (*it == curVideoQuality && !InvalidSelectedIndex) {
                TAA.lastIndex = i;
                InvalidSelectedIndex = YES;
            }
        }
        
        if (!InvalidSelectedIndex) {
            NSLog(@"Undefined Number");
            TAA.lastIndex = UNDEFINED_NUM;
        }
    });
    
    return TAA;
}

- (NSString *)calcVideoQuality:(uint)curVideoQuality {
    if (curVideoQuality == 5) {
        return  @"High";
    } else if (curVideoQuality == 8) {
        return  @"Middle";
    } else if (curVideoQuality == 12) {
        return  @"Low";
    }
    
    return @"Undefined";
}

- (WifiCamAlertTable *)prepareDataForExposureCompensation:(uint)curExposureCompensation
{
    WifiCamAlertTable *TAA = [[WifiCamAlertTable alloc] init];
    
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        BOOL InvalidSelectedIndex = NO;
        
        vector<uint> vDECs = [[SDKBridge instance] retrieveSupportedExposureCompensation];
        
        TAA.array = [[NSMutableArray alloc] initWithCapacity:vDECs.size()];
        int i = 0;
        NSString *s = nil;
        
        NSLog( @"curExposureCompensation: %d", curExposureCompensation);
        for (vector<uint>::iterator it = vDECs.begin(); it != vDECs.end(); ++it, ++i) {
            s = [self calcExposureCompensationValue:*it];
            
            if (s) {
                [TAA.array addObject:s];
            }
            
            if (*it == curExposureCompensation && !InvalidSelectedIndex) {
                TAA.lastIndex = i;
                InvalidSelectedIndex = YES;
            }
        }
        
        if (!InvalidSelectedIndex) {
            NSLog(@"Undefined Number");
            TAA.lastIndex = UNDEFINED_NUM;
        }
    });
    
    return TAA;
}

- (NSString *)calcExposureCompensationValue:(uint)curExposureCompensation
{
    int Threshold = 0x80000000;
    int rateThreshold = 0x40000000;
    float rate = 1.0;
    NSString *prefix = @"";
    
    if (curExposureCompensation & Threshold) {
        prefix = @"-";
    }
    
    if (rateThreshold & curExposureCompensation) {
        rate = 10.0;
    }
    
    int temp = ~(Threshold | rateThreshold);
    int value = curExposureCompensation & temp;
    
    int finalValue = (int)(value / rate);
    
    return [NSString stringWithFormat:@"%@%d", prefix, finalValue];
}


- (WifiCamAlertTable *)prepareDataForVideoFileLength:(uint)curVideoFileLength
{
    WifiCamAlertTable *TAA = [[WifiCamAlertTable alloc] init];
    
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        BOOL InvalidSelectedIndex = NO;
        
        vector<uint> vDVFLs = [[SDKBridge instance] retrieveSupportedVideoFileLength];
        
        TAA.array = [[NSMutableArray alloc] initWithCapacity:vDVFLs.size()];
        int i = 0;
        NSString *s = nil;
        
        NSLog( @"curVideoFileLength: %d", curVideoFileLength);
        for (vector<uint>::iterator it = vDVFLs.begin(); it != vDVFLs.end(); ++it, ++i) {
            s = [self calcVideoFileLength:*it];
            if (s) {
                [TAA.array addObject:s];
            }
            
            if (*it == curVideoFileLength && !InvalidSelectedIndex) {
                TAA.lastIndex = i;
                InvalidSelectedIndex = YES;
            }
        }
        
        if (!InvalidSelectedIndex) {
            NSLog(@"Undefined Number");
            TAA.lastIndex = UNDEFINED_NUM;
        }
    });
    
    return TAA;
}

- (NSString *)calcVideoFileLength:(uint)curVideoFileLength
{
    return [NSString stringWithFormat:@"%dmin", curVideoFileLength / 60];
//    if (curVideoFileLength == 0) {
//        return NSLocalizedString(@"unlimited", @"");
//    } else {
////        return [NSString stringWithFormat:@"%ds", curVideoFileLength];
//        
//        /**
//         2020.11.09 Add new format
//         http://jira.icatchtek.com:8080/browse/AIBSP-1934
//         这个 只有 CVR 的code 有变
//         #if SP5K_CVRCAM_MULTI_MODE
//         [UI_VIDEO_SEAMLESS_OFF] = 0*MINUTE,
//         [UI_VIDEO_SEAMLESS_1MIN] = 1*MINUTE,
//         [UI_VIDEO_SEAMLESS_256MB] = 256*1000 + 0*MINUTE,
//         [UI_VIDEO_SEAMLESS_1MIN256MB] = 256*1000 + 1*MINUTE,
//         [UI_VIDEO_SEAMLESS_3MIN256MB] = 256*1000 + 3*MINUTE,
//         #else
//         [UI_VIDEO_SEAMLESS_OFF] = 0*MINUTE,
//         [UI_VIDEO_SEAMLESS_1MIN] = 1*MINUTE,
//         [UI_VIDEO_SEAMLESS_5MIN] = 5*MINUTE,
//         #endif
//         因为 CVR 的案子，有 规定file 的大小需求，所以就有了 256MB 这个信息
//         所以 目前 CVR 的case 在 app 上显示 256180s ，前面 256 是指 size 256MB，后面 180s 就是 时长。
//         [UI_VIDEO_SEAMLESS_3MIN256MB] = 256*1000 + 分钟数*MINUTE, 那后面的 分钟数*MINUTE （即 小于 16 min） 必须要小于1000才不会出错，目前需求中 最高 为 5 min.
//         目前 camera 上的menu 如下（FYI~）：
//         256000 --> 256MB + 256MB
//         256060 --> 1 MIN + 256MB
//         256180 --> 3 MIN + 256MB
//         PS：sportcam 是没有该需求，需要兼容。
//         */
//        
//        NSString *str;
//        if (curVideoFileLength < 256000) {
//            str = [self second2String:curVideoFileLength];
//        } else {
//            uint size = curVideoFileLength/1000;
//            uint duration = curVideoFileLength - size*1000;
//            if (duration > 0) {
//                str = [self second2String:duration];
//                str = [str stringByAppendingFormat:@" + %dMB", size];
//            } else {
//                str = [NSString stringWithFormat:@"%dMB + %dMB", size, size];
//            }
//        }
//        return str;
//    }
}

-(NSString *)second2String:(uint)second {
    NSString *str;
    uint m = second/60;
    uint s = second - m*60;
    if (m>0) {
        str = [NSString stringWithFormat:@"%dMIN", m];
    }
    if (s>0) {
        if (str) {
            NSString *secondStr = [NSString stringWithFormat:@"%ds", s];
            str = [str stringByAppendingString:secondStr];
        } else {
            str = [NSString stringWithFormat:@"%ds", s];
        }
    }
    return str;
}

- (WifiCamAlertTable *)prepareDataForFastMotionMovie:(uint)curFastMotionMovie
{
    WifiCamAlertTable *TAA = [[WifiCamAlertTable alloc] init];
    
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        BOOL InvalidSelectedIndex = NO;
        
        vector<uint> vDFMMs = [[SDKBridge instance] retrieveSupportedFastMotionMovie];
        
        TAA.array = [[NSMutableArray alloc] initWithCapacity:vDFMMs.size()];
        int i = 0;
        NSString *s = nil;
        
        NSLog( @"curFastMotionMovie: %d", curFastMotionMovie);
        for (vector<uint>::iterator it = vDFMMs.begin(); it != vDFMMs.end(); ++it, ++i) {
            s = [self calcFastMotionMovieRate:*it];
            
            if (s) {
                [TAA.array addObject:s];
            }
            
            if (*it == curFastMotionMovie && !InvalidSelectedIndex) {
                TAA.lastIndex = i;
                InvalidSelectedIndex = YES;
            }
        }
        
        if (!InvalidSelectedIndex) {
            NSLog(@"Undefined Number");
            TAA.lastIndex = UNDEFINED_NUM;
        }
    });
    
    return TAA;
}

- (NSString *)calcFastMotionMovieRate:(uint)curFastMotionMovie
{
    if (curFastMotionMovie == 0) {
        return @"Off";
    } else {
        return [NSString stringWithFormat:@"%dx", curFastMotionMovie];
    }
}

- (shared_ptr<ICatchVideoFormat>)retrieveVideoFormat
{
    return [[PanCamSDK instance] getVideoFormat];
}

- (shared_ptr<ICatchAudioFormat>)retrieveAudioFormat {
    return [[PanCamSDK instance] getAudioFormat];
}

- (WifiCamAVData *)prepareDataForPlaybackVideoFrame
{
    return [[PanCamSDK instance] getPlaybackVideoData];
}

- (WifiCamAVData *)prepareDataForPlaybackAudioTrack
{
    return [[PanCamSDK instance] getPlaybackAudioData];
}

- (shared_ptr<ICatchFrameBuffer>)prepareDataForPlaybackAudioTrack1
{
    return [[PanCamSDK instance] getPlaybackAudioData1];
}

- (shared_ptr<ICatchVideoFormat>)retrievePlaybackVideoFormat
{
    return [[PanCamSDK instance] getPlaybackVideoFormat];
}

- (shared_ptr<ICatchAudioFormat>)retrievePlaybackAudioFormat {
    return [[PanCamSDK instance] getPlaybackAudioFormat];
}

- (NSString *)prepareDataForBatteryLevel
{
    __block uint level = -1;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        level = [[SDKBridge instance] retrieveBatteryLevel];
    });
    return [self transBatteryLevel2NStr:level];
}

- (NSString *)transBatteryLevel2NStr:(unsigned int)value
{
    NSString *retVal = nil;
    
    if (value < 10) {
        retVal = @"battery_0";
    } else if (value < 40) {
        retVal = @"battery_1";
    } else if (value < 70) {
        retVal = @"battery_2";
    } else if (value <= 100) {
        retVal = @"battery_3";
    } else {
        NSLog(@"battery raw value: %d", value);
        retVal = @"battery_4";
    }
    
    return retVal;
}

//

-(uint)retrieveMaxZoomRatio
{
    __block uint retVal = 0;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] retrieveMaxZoomRatio];
    });
    return retVal;
}

-(uint)retrieveCurrentZoomRatio
{
    __block uint retVal = 0;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] retrieveCurrentZoomRatio];
    });
    return retVal;
}

-(uint)retrieveCurrentUpsideDown {
    __block uint retVal = 0;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] retrieveCurrentUpsideDown];
    });
    return retVal;
}

-(uint)retrieveCurrentSlowMotion {
    __block uint retVal = 0;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] retrieveCurrentSlowMotion];
    });
    return retVal;
}

-(uint)retrieveCurrentMovieRecordElapsedTime {
    __block uint retVal = 0;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] getCustomizePropertyIntValue:0xD7FD];
    });
    return retVal;
}

-(uint)retrieveCurrentTimelapseInterval {
    __block uint retVal = 0;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        retVal = [[SDKBridge instance] retrieveTimelapseInterval];
    });
    return retVal;
}

//add by allen
-(string) retrieveCurrentVideoSize2{
    __block string videoSize="";
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        videoSize = [[SDKBridge instance] retrieveVideoSizeByPropertyCode];
    });
    return videoSize;
}

-(BOOL)isSupportMethod2ChangeVideoSize {
    __block BOOL retVal = NO;
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        if (([[SDKBridge instance] getCustomizePropertyIntValue:0xD7FC] & 0x0001) == 1) {
            NSLog(@"D7FC is ON");
            retVal = YES;
        } else if (([[SDKBridge instance] getCustomizePropertyIntValue:0xD7FC] & 0x0001) == 0){
            retVal = NO;
        } else {
            retVal = NO;
        }
    });
    
    return retVal;
}

-(BOOL)isSupportPV {
    __block BOOL retVal = NO;
    
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        int value = [[SDKBridge instance] getCustomizePropertyIntValue:0xD7FF];
        NSLog(@"Support PV: %d", value);
        if (value == 1) {
            retVal = YES;
        } else {
            retVal = NO;
        }
    });
    return retVal;
}

-(void)updateAllProperty:(WifiCamCamera *)camera {
    
    dispatch_sync([[SDKBridge instance] sdkQueue], ^{
        SDKBridge *sdk = [SDKBridge instance];
        
        camera.cameraMode = (ICatchCamMode)[sdk retrieveCurrentCameraMode];
        camera.curImageSize = [sdk retrieveImageSize];
        if (camera.cameraMode != ICH_CAM_MODE_CAMERA) {
            camera.curVideoSize = [sdk retrieveVideoSize];
        }
        NSLog(@"video Size: %@", [NSString stringWithFormat:@"%s",camera.curVideoSize.c_str()]);
        camera.curCaptureDelay = [sdk retrieveDelayedCaptureTime];
        camera.curWhiteBalance = [sdk retrieveWhiteBalanceValue];
        camera.curSlowMotion = [sdk retrieveCurrentSlowMotion];
        camera.curInvertMode = [sdk retrieveCurrentUpsideDown];
        camera.curBurstNumber = [sdk retrieveBurstNumber];
        camera.storageSpaceForImage = [sdk retrieveFreeSpaceOfImage];
        camera.storageSpaceForVideo = [sdk retrieveFreeSpaceOfVideo];
        camera.curLightFrequency = [sdk retrieveLightFrequency];
        camera.curDateStamp = [sdk retrieveDateStamp];
        NSLog(@"date-stamp: %d", camera.curDateStamp);
        
        camera.curTimelapseInterval = [sdk retrieveTimelapseInterval];
        NSLog(@"timelapse-interval: %d", camera.curTimelapseInterval);
        
        camera.curTimelapseDuration = [sdk retrieveTimelapseDuration];
//        camera.cameraFWVersion = [sdk retrieveCameraFWVersion];
//        camera.cameraProductName = [sdk retrieveCameraProductName];
//        camera.ssid = [sdk getCustomizePropertyStringValue:0xD83C];
//        camera.password = [sdk getCustomizePropertyStringValue:0xD83D];
        //camera.previewMode = WifiCamPreviewModeVideoOff;
        camera.movieRecording = [sdk isMediaStreamRecording];
        camera.stillTimelapseOn = [sdk isStillTimelapseOn];
        camera.videoTimelapseOn = [sdk isVideoTimelapseOn];
        //camera.timelapseType = WifiCamTimelapseTypeVideo;
    });
}

@end
