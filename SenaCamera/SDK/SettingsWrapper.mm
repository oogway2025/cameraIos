#import "SettingsWrapper.h"
#import "WifiCamManager.h"
#import "WifiCam.h"
#import "WifiCamCamera.h"
#import "WifiCamControlCenter.h"
#import "WifiCamStaticData.h"
#import "UtilsMacro.h"

@interface SettingsWrapper()

// Declare properties in the class extension (private interface)
@property(nonatomic) WifiCam *wifiCam;
@property(nonatomic) WifiCamCamera *camera;
@property(nonatomic) WifiCamControlCenter *ctrl;
@property(nonatomic) WifiCamStaticData *staticData;
@end

@implementation SettingsWrapper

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

- (void)updateAllProperty {
    [_ctrl.propCtrl updateAllProperty:_camera];
}

- (BOOL)capableOf:(WifiCamAbility)ability
{
    return [_camera.ability containsObject:@(ability)];
}

- (bool)getCurrentSettingSwitchValueByName:(NSString*)name {
    bool ret = true;

    if ([name  isEqual: @"Font Display"]) {
        ret = [[SDKBridge instance] retrieveCurrentFontDisplay];
    } else if ([name  isEqual: @"Main Status LED"]) {
        ret = [[SDKBridge instance] retrieveCurrentMainStatusLED];
    } else if ([name  isEqual: @"Battery Status LED"]) {
        ret = [[SDKBridge instance] retrieveCurrentBatteryStatusLED];
    } else if ([name  isEqual: @"Auto Low Light"]) {
        ret = [[SDKBridge instance] retrieveCurrentAutoLowLight];
    } else if ([name  isEqual: @"EIS"]) {
        if ([self capableOf:WifiCamAbilityGetImageStabilization]) {
            ret = [[SDKBridge instance] retrieveCurrentImageStabilization];
            [[SDKBridge instance] retrieveSupportedImageStabilization];
        }
    }
    
    return ret;
}

- (void)doChangesWithNameAndBool:(NSString *)name boolValue:(bool)value {
    if ([name  isEqual: @"PowerOn Auto Record"]) {
        [[SDKBridge instance] setCustomizeIntProperty:CustomizePropertyID_PowerOnAutoRecord value:value];
    } else if ([name  isEqual: @"Font Display"]) {
        [[SDKBridge instance] setCustomizeIntProperty:CustomizePropertyID_FontDisplay value:!value];
    } else if ([name  isEqual: @"Main Status LED"]) {
        [[SDKBridge instance] setCustomizeIntProperty:CustomizePropertyID_MainStatusLED value:!value];
    } else if ([name  isEqual: @"Battery Status LED"]) {
        [[SDKBridge instance] setCustomizeIntProperty:CustomizePropertyID_BatteryStatusLED value:!value];
    } else if ([name  isEqual: @"Auto Low Light"]) {
        [[SDKBridge instance] setCustomizeIntProperty:CustomizePropertyID_AutoLowLight value:value];
    } else if ([name  isEqual: @"EIS"]) {
        [[SDKBridge instance] setCustomizeIntProperty:CustomizePropertyID_ImageStabilization value:value];
    }
}

- (NSString *)getCurrentSettingValueByName:(NSString*)name {
    NSString* ret = @"";
    
    if ([name  isEqual: @"Screen Saver"]) {
        if ([self capableOf:WifiCamAbilityGetScreenSaverTime]) {
            uint curScreenSaver = [[SDKBridge instance] retrieveCurrentScreenSaver];
            // uint curtd = [[SDKBridge instance] retrieveTimelapseDuration];
            ret = [_ctrl.propCtrl calcScreenSaverTime:curScreenSaver];
        }
    } else if ([name  isEqual: @"Color Effect"]) {
         if ([self capableOf:WifiCamAbilityGetColorEffect]) {
            uint curColorEffect = [[SDKBridge instance] retrieveCurrentColorEffect];
            ret = [_ctrl.propCtrl calcColorEffect:curColorEffect];
         }
    } else if ([name  isEqual: @"Auto Power Off"]) {
        if ([self capableOf:WifiCamAbilityGetAutoPowerOffTime]) {
            uint curAutoPowerOff = [[SDKBridge instance] retrieveCurrentAutoPowerOff];
            ret = [_ctrl.propCtrl calcAutoPowerOffTime:curAutoPowerOff];
        }
    } else if ([name  isEqual: @"Language"]) {
        if ([self capableOf:WifiCamAbilityGetLanguage]) {
            // NSString *aaa = [[SDKBridge instance] retrieveCurrentVersion];
            uint curLanguage = [[SDKBridge instance] retrieveCurrentLanguage];
            ret = [_ctrl.propCtrl calcLanguage:curLanguage];
        }
    } else if ([name  isEqual: @"White Balance"]) {
        if ([self capableOf:WifiCamAbilityWhiteBalance]) {
            uint curWhiteBalance = [[SDKBridge instance] retrieveWhiteBalanceValue];
            ret = [_ctrl.propCtrl calcWhiteBalance:curWhiteBalance];
        }
    } else if ([name  isEqual: @"SSID"]) {
        ret = _camera.ssid;
    } else if ([name  isEqual: @"Password"]) {
        ret = _camera.password;
    } else if ([name  isEqual: @"Device Name"]) {
        ret = _camera.cameraProductName;
    } else if ([name  isEqual: @"FW Version"]) {
        ret = [[SDKBridge instance] retrieveCameraFWVersion];
        //ret = _camera.cameraFWVersion;
    } else if ([name  isEqual: @"SDK Version"]) {
        ret = [[SDKBridge instance] retrieveCameraSDKVersion];
    } else if ([name  isEqual: @"SD Card Info"]) {
        //[[SDKBridge instance] setCustomizeIntProperty:CustomizePropertyID_WifiFrequency value:1];
        ret = [[SDKBridge instance] retrieveSDCardInfo];
    } else if ([name  isEqual: @"Photo Mode"]) {
        if ([self capableOf:WifiCamAbilityGetPhotoMode]) {
            // [[SDKBridge instance] retrieveSupportedPhotoMode];
            uint curWhiteBalance = [[SDKBridge instance] retrieveCurrentPhotoMode];
            // ret = [_ctrl.propCtrl calcP:curWhiteBalance];
            // bool ret = [_ctrl.propCtrl changePhotoMode: 0];
            // ret = [_ctrl.propCtrl calcWhiteBalance:curWhiteBalance];
        }
    } else if ([name  isEqual: @"Video Mode"]) {
        if ([self capableOf:WifiCamAbilityGetVideoMode]) {
            uint curVideoMode = [[SDKBridge instance] retrieveCurrentVideoMode];
            ret = [_ctrl.propCtrl calcVideoMode:curVideoMode];
        }
    } else if ([name  isEqual: @"Video Resolution"]) {
        if ([self capableOf:WifiCamAbilityVideoSize]) {
            string videoSize = [[SDKBridge instance] retrieveVideoSize];
            NSString* currentRes = @(videoSize.c_str());
            ret = [_ctrl.propCtrl calcVideoSize:currentRes];
        }
    } else if ([name  isEqual: @"Video Quality"]) {
        if ([self capableOf:WifiCamAbilityVideoSize]) {
            uint curVideoQuality = [[SDKBridge instance] retrieveCurrentVideoQuality];
            ret = [_ctrl.propCtrl calcVideoQuality:curVideoQuality];
        }
    } else if ([name  isEqual: @"Image Quality"]) {
        if ([self capableOf:WifiCamAbilityVideoSize]) {
            uint curVideoQuality = [[SDKBridge instance] retrieveCurrentVideoQuality];
            ret = [_ctrl.propCtrl calcVideoQuality:curVideoQuality];
        }
    } else if ([name  isEqual: @"ISO"]) {
        if ([self capableOf:WifiCamAbilityVideoSize]) {
            uint curISO = [[SDKBridge instance] retrieveCurrentISO];
            ret = curISO == 0 ? @"Auto" : [NSString stringWithFormat:@"%u", curISO];
        }
    } else if ([name  isEqual: @"FOV"]) {
        uint curFOV = [[SDKBridge instance] retrieveCurrentFOV];
        ret = [_ctrl.propCtrl calcFOV:curFOV];
    } else if ([name  isEqual: @"EV"]) {
        uint curExposureCompensation = [[SDKBridge instance] retrieveCurrentExposureCompensation];
        ret = [_ctrl.propCtrl calcExposureCompensationValue:curExposureCompensation];
        vector<uint> curFOV = [[SDKBridge instance] retrieveSupportedExposureCompensation];
    } else if ([name  isEqual: @"Metering"]) {
        uint curMetering = [[SDKBridge instance] retrieveCurrentMetering];
        
        ret = [_ctrl.propCtrl calcMetering:curMetering];
    } else if ([name  isEqual: @"Loop Recording"]) {
        if ([self capableOf:WifiCamAbilityGetVideoFileLength]) {
            [[SDKBridge instance] retrieveSupportedVideoFileLength];
            uint curVideoFileLength = [[SDKBridge instance] retrieveCurrentVideoFileLength];
            ret = [_ctrl.propCtrl calcVideoFileLength:curVideoFileLength];
        }
    } else if ([name  isEqual: @"Image Resolution"]) {
        if ([self capableOf:WifiCamAbilityImageSize]) {
            string imageSize = [[SDKBridge instance] retrieveImageSize];
            // [[SDKBridge instance] retrieveSupportedImageSizes];
            ret = [_ctrl.propCtrl calcImageSizeToNum:[NSString stringWithFormat:@"%s", imageSize.c_str()]];
        }
    } else if ([name  isEqual: @"Photo Burst"]) {
        if ([self capableOf:WifiCamAbilityBurstNumber]) {
            [[SDKBridge instance] retrieveSupportedBurstNumbers];
            uint curPhotoBurst = [[SDKBridge instance] retrieveBurstNumber];
            ret = [_ctrl.propCtrl calcPhotoBurst:curPhotoBurst];
        }
    } else if ([name  isEqual: @"Self-Timer"]) {
        if ([self capableOf:WifiCamAbilityStillCapture]) {
            uint curCaptureDelay = [[SDKBridge instance] retrieveDelayedCaptureTime];
            ret = [_ctrl.propCtrl calcCaptureDelay:curCaptureDelay];
        }
    } else if ([name  isEqual: @"Timelapse Interval"]) {
        if ([self capableOf:WifiCamAbilityTimeLapse]) {
            
            [[SDKBridge instance] retrieveSupportedTimelapseInterval];
            uint curTI = [[SDKBridge instance] retrieveTimelapseInterval];
            ret = [_ctrl.propCtrl calcTimelapseInterval:curTI];
        }
    } else if ([name  isEqual: @"Timelapse Duration"]) {
        if ([self capableOf:WifiCamAbilityTimeLapse]) {
            
            uint curTD = [[SDKBridge instance] retrieveTimelapseDuration];
            ret = [_ctrl.propCtrl calcTimelapseDuration:curTD];
        }
    } else if ([name  isEqual: @"Date Caption"]) {
        if ([self capableOf:WifiCamAbilityDateStamp]) {
            NSDictionary *dateStampTable = [[WifiCamStaticData instance] dateStampDict];
            NSString *currentDate = [dateStampTable objectForKey:@(_camera.curDateStamp)];
            NSString *textLabel = currentDate ? currentDate : @"unknown";
            return textLabel;
        }
    } else if ([name  isEqual: @"Camera Firmware Version"]) {
        if ([self capableOf:WifiCamAbilityFWVersion]) {
            ret = _camera.cameraFWVersion;
        }
    }
    return ret;
}

- (WifiCamAlertTable *)getSettingDetailTableByName:(NSString*)name {
    WifiCamAlertTable* ret = nil;

    if ([name  isEqual: @"Screen Saver"]) {
        if ([self capableOf:WifiCamAbilityGetScreenSaverTime]) {
            uint curScreenSaver = [[SDKBridge instance] retrieveCurrentScreenSaver];
            ret = [_ctrl.propCtrl prepareDataForScreenSaver:curScreenSaver];
        }
    } else if ([name  isEqual: @"Auto Power"]) {
        if ([self capableOf:WifiCamAbilityGetAutoPowerOffTime]) {
            uint curAutoPowerOff = [[SDKBridge instance] retrieveCurrentAutoPowerOff];
            ret = [_ctrl.propCtrl prepareDataForAutoPowerOff:curAutoPowerOff];
        }
    } else if ([name  isEqual: @"Video Resolution"]) {
        if ([self capableOf:WifiCamAbilityVideoSize]) {
            ret = [_ctrl.propCtrl prepareDataForVideoSize:_camera.curVideoSize];
        }
    } else if ([name  isEqual: @"Video Quality"]) {
        if ([self capableOf:WifiCamAbilityVideoSize]) {
            uint curVideoQuality = [[SDKBridge instance] retrieveCurrentVideoQuality];
            ret = [_ctrl.propCtrl prepareDataForVideoQuality:curVideoQuality];
        }
    } else if ([name  isEqual: @"EV"]) {
        if ([self capableOf:WifiCamAbilityVideoSize]) {
            uint curExposureCompensation = [[SDKBridge instance] retrieveCurrentExposureCompensation];
            ret = [_ctrl.propCtrl prepareDataForExposureCompensation:curExposureCompensation];
        }
    } else if ([name  isEqual: @"Video File Length"]) {
        if ([self capableOf:WifiCamAbilityGetVideoFileLength]) {
            uint curVideoFileLength = [[SDKBridge instance] retrieveCurrentVideoFileLength];
            ret = [_ctrl.propCtrl prepareDataForVideoFileLength:curVideoFileLength];
        }
    } else if ([name  isEqual: @"Image Resolution"]) {
        if ([self capableOf:WifiCamAbilityImageSize]) {
            ret = [_ctrl.propCtrl prepareDataForImageSize:_camera.curImageSize];
        }
    } else if ([name  isEqual: @"Photo Burst"]) {
        if ([self capableOf:WifiCamAbilityBurstNumber]) {
            ret = [_ctrl.propCtrl prepareDataForBurstNumber:_camera.curBurstNumber];
        }
    } else if ([name  isEqual: @"Self-Timer"]) {
        if ([self capableOf:WifiCamAbilityStillCapture]) {
            ret = [_ctrl.propCtrl prepareDataForDelayCapture:_camera.curCaptureDelay];
        }
    } else if ([name  isEqual: @"TimeLapse Interval"]) {
        if ([self capableOf:WifiCamAbilityTimeLapse]) {
            ret = [_ctrl.propCtrl prepareDataForTimelapseInterval:_camera.curTimelapseInterval];
        }
    } else if ([name  isEqual: @"TimeLapse Duration"]) {
        if ([self capableOf:WifiCamAbilityTimeLapse]) {
            ret = [_ctrl.propCtrl prepareDataForTimelapseDuration:_camera.curTimelapseDuration];
        }
    } else if ([name  isEqual: @"EV"]) {
        if ([self capableOf:WifiCamAbilityDateStamp]) {
            ret = [_ctrl.propCtrl prepareDataForDateStamp:_camera.curDateStamp];
        }
    } else if ([name  isEqual: @"Date&Time"]) {
        if ([self capableOf:WifiCamAbilityDateStamp]) {
            ret = [_ctrl.propCtrl prepareDataForDateStamp:_camera.curDateStamp];
        }
    }
    return ret;
}

- (void)doChangesWithNameAndIndex:(NSString *)name indexValue:(NSInteger)index {
    if ([name  isEqual: @"Screen Saver"]) {
        NSInteger pIndex = (index + 1) % 4;
        uint value = [_ctrl.propCtrl parseScreenSaverInArray:pIndex];
        bool ret = [_ctrl.propCtrl changeScreenSaver:value];
        if (ret) {
            NSLog(@"Changed Screen Saver Setting to %d", value);
        }
    } else if ([name  isEqual: @"Color Effect"]) {
        uint value = [_ctrl.propCtrl parseColorEffectInArray:index];
        bool ret = [_ctrl.propCtrl changeColorEffect:value];
        if (ret) {
            NSLog(@"Changed Color Effect Setting to %d", value);
        }
    } else if ([name  isEqual: @"White Balance"]) {
        uint value = [_ctrl.propCtrl parseWhiteBalanceInArray:index];
        if ([_ctrl.propCtrl changeWhiteBalance:value] == WCRetSuccess) {
            _camera.curWhiteBalance = value;
        } else {
            NSLog(@"Failed to change White Balance");
        }
    } else if ([name  isEqual: @"Auto Power Off"]) {
        NSInteger pIndex = (index + 1) % 2;
        uint value = [_ctrl.propCtrl parseAutoPowerOffInArray:pIndex];
        bool ret = [_ctrl.propCtrl changeAutoPowerOff:value];
        if (ret) {
            NSLog(@"Changed Auto Power Setting to %d", value);
        }
    } else if ([name  isEqual: @"Language"]) {
        uint value = [_ctrl.propCtrl parseLanguageInArray:index];
        bool ret = [_ctrl.propCtrl changeLanguage:value];
        if (ret) {
            NSLog(@"Changed Language Setting to %d", value);
        }
    } else if ([name  isEqual: @"Video Resolution"]) {
        string value = [_ctrl.propCtrl parseVideoSizeInArray:index];
        if ([_ctrl.propCtrl changeVideoSize:value] == WCRetSuccess) {
            NSLog(@"Changed Video Resolution Setting to %s", value.c_str());
            _camera.curVideoSize = value;
        }
    } else if ([name  isEqual: @"Video Quality"]) {
        uint value = [_ctrl.propCtrl parseMediaQualityInArray:index];
        bool ret = [_ctrl.propCtrl changeMediaQuality:value];
        if (ret) {
            NSLog(@"Changed Video Quality to %d", value);
        }
    } else if ([name  isEqual: @"Image Quality"]) {
        uint value = [_ctrl.propCtrl parseMediaQualityInArray:index];
        bool ret = [_ctrl.propCtrl changeMediaQuality:value];
        if (ret) {
            NSLog(@"Changed Video Quality to %d", value);
        }
    } else if ([name  isEqual: @"ISO"]) {
        uint value = [_ctrl.propCtrl parseISOInArray:index];
        if ([_ctrl.propCtrl changeISO:value] == WCRetSuccess) {
            NSLog(@"Changed ISO to %d", value);
        }
    } else if ([name  isEqual: @"Metering"]) {
        uint value = [_ctrl.propCtrl parseMeteringInArray:index];
        if ([_ctrl.propCtrl changeMetering:value] == WCRetSuccess) {
            NSLog(@"Changed Metering to %d", value);
        }
    } else if ([name  isEqual: @"FOV"]) {
        NSInteger pIndex = 3 - index;
        uint value = [_ctrl.propCtrl parseFOVInArray:pIndex];
        bool ret = [_ctrl.propCtrl changeFOV:value];
        if (ret) {
            NSLog(@"Changed FOV Setting to %d", value);
        }
    } else if ([name  isEqual: @"EV"]) {
        uint value = [_ctrl.propCtrl parseExposureCompensationInArray:index];
        if ([_ctrl.propCtrl changeExposureCompensation:value] == WCRetSuccess) {
            NSLog(@"Failed to change EV");
        }
    } else if ([name  isEqual: @"Loop Recording"]) {
        uint value = [_ctrl.propCtrl parseVideoFileLengthInArray:index];
        bool ret = [_ctrl.propCtrl changeVideoFileLength:value];
        if (ret) {
            NSLog(@"Changed Loop Recording Setting to %d", value);
        }
    } else if ([name  isEqual: @"Photo Mode"]) {
        uint value = [_ctrl.propCtrl parsePhotoModeInArray:index];
        bool ret = [_ctrl.propCtrl changePhotoMode: value];
        if (ret) {
            NSLog(@"Changed Photo Mode to %d", value);
        }
    } else if ([name  isEqual: @"Video Mode"]) {
        uint value = [_ctrl.propCtrl parseVideoModeInArray:index];
        bool ret = [_ctrl.propCtrl changeVideoMode: value];
        if (ret) {
            NSLog(@"Changed Video Mode to %d", value);
        }
    } else if ([name  isEqual: @"Image Resolution"]) {
        NSInteger pIndex = 6 - index;
        string value = [_ctrl.propCtrl parseImageSizeInArray:pIndex];
        bool ret = [_ctrl.propCtrl changeImageSize:value];
        if (ret) {
            NSLog(@"Changed Image Resolution Setting to %s", value.c_str());
            _camera.curImageSize = value;
        }
    } else if ([name  isEqual: @"Timelapse Interval"]) {
        int value = [_ctrl.propCtrl parseTimelapseIntervalInArray:index];
        if ([_ctrl.propCtrl changeTimelapseInterval:value] == WCRetSuccess) {
            _camera.curTimelapseInterval = value;
            
        } else {
            NSLog(@"Failed to change TimeLapse Interval");
        }
    } else if ([name  isEqual: @"Timelapse Duration"]) {
        int value = [_ctrl.propCtrl parseTimelapseDurationInArray:index];
        if ([_ctrl.propCtrl changeTimelapseDuration:value] == WCRetSuccess) {
            _camera.curTimelapseDuration = value;
            
        } else {
            NSLog(@"Failed to change TimeLapse Duration");
        }
    }  else if ([name  isEqual: @"Self-Timer"]) {
        uint value = [_ctrl.propCtrl parseDelayCaptureInArray: index];
        if ([_ctrl.propCtrl changeDelayedCaptureTime:value] != WCRetSuccess) {
            NSLog(@"Failed to change self-timer");
        } else {
            _camera.curCaptureDelay = value;
        }
    } else if ([name  isEqual: @"Photo Burst"]) {
        uint value = [_ctrl.propCtrl parseBurstNumberInArray:index];
        if ([_ctrl.propCtrl changeBurstNumber:value] == WCRetSuccess) {
            _camera.curBurstNumber = value;
            NSLog(@"_camera.curBurstNumber: %d", _camera.curBurstNumber);
        } else {
            NSLog(@"Failed to change Photo Burst");
        }
    }  else if ([name  isEqual: @"Date Caption"]) {
        uint value = [_ctrl.propCtrl parseDateStampInArray:index];
        if ([_ctrl.propCtrl changeDateStamp:value] == WCRetSuccess) {
            _camera.curDateStamp = value;
        } else {
            NSLog(@"Failed to change Date&Time");
        }
    }
}

- (void)formatSDCard {
    if ([_ctrl.propCtrl checkSDExist] == WCRetNoSD) {
        NSLog(@"SD Card not exist");
        return;
    }
    
    if ([_ctrl.actCtrl formatSD]) {
        NSLog(@"SD Card formatted");
    }
}

- (void)factoryReset {
    [[SDKBridge instance] setCustomizeIntProperty:CustomizePropertyID_FactoryReset value:1];
}

- (bool)changesPreviewMode:(bool)isVideoMode {
    return [[SDKBridge instance] changePreviewMode: isVideoMode ? ICH_CAM_VIDEO_PREVIEW_MODE : ICH_CAM_STILL_PREVIEW_MODE];
}

@end
