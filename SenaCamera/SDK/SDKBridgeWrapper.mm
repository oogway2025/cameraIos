#import "SDKBridgeWrapper.h"
#import "SDKBridge.h"
#import "WifiCamControl.h"
#import "WifiCamManager.h"
#import "WifiCam.h"
#import "PanCamSDK.h"
#import "WifiCamSDKEventListener.h"

@implementation SDKBridgeWrapper

+ (BOOL)initializeSDK {
    BOOL ret =  [[SDKBridge instance] initializeSDK];
    
    if (ret) {
        [WifiCamControl scan];
        WifiCamManager *app = [WifiCamManager instance];
        WifiCam *wifiCam = [app.wifiCams objectAtIndex:0];
        wifiCam.camera = [WifiCamControl createOneCamera];
    }
    return ret;
}

+ (void)destorySDK {
    [[SDKBridge instance] destroySDK];
}

+ (BOOL)isSDKInitialized {
    return [[SDKBridge instance] isSDKInitialized];
}

+ (void)initializePanCamSDK:(bool)isPV {
    [[PanCamSDK instance] initStreamWithRenderType:RenderType_Disable isPreview:isPV file:nil];
}

+ (BOOL)isPanCamSDKInitialized {
    return [[PanCamSDK instance] isSDKInitialized];
}

+ (void)destoryPanCamSDK {
    [[PanCamSDK instance] destroypanCamSDK];
}

+ (bool)checkSDCardExist {
    bool ret = true;
    WCRetrunType checkSDRet = [[SDKBridge instance] checkSDExist];
    
    if (checkSDRet == WCRetNoSD) {
        NSLog(@"SD card not inserted");
        ret = false;
    } else if (checkSDRet == WCRetSuccess) {
        NSLog(@"SD card is exist");
        ret = true;
    } else if (checkSDRet == WCRetFail) {
        NSLog(@"Failed to check SD card status");
        ret = false;
    }
    
    return ret;
}

+ (NSString *)retrieveCameraFWVersion {
    return [[SDKBridge instance] retrieveCameraFWVersion];
}

+ (NSString *)retrieveCameraSDKVersion {
    return [[SDKBridge instance] retrieveCameraSDKVersion];
}

+ (unsigned int)getBatteryLevel {
    return [[SDKBridge instance] retrieveBatteryLevel];
}

+(void)updateFW:(NSString *)fwPath {
    std::string cppPath = [fwPath UTF8String];
    [[SDKBridge instance] updateFW:cppPath];
}

+ (BOOL)uploadFile:(NSString *)localPath remoteFilePath:(NSString *)remotePath {
    std::string lcPath = [localPath UTF8String];
    std::string rePath = [remotePath UTF8String];
    return [[SDKBridge instance] uploadFile:lcPath remoteFilePath:rePath];
}

@end
