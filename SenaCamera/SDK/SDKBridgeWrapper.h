#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface SDKBridgeWrapper : NSObject

+ (BOOL)initializeSDK;
+ (void)destorySDK;
+ (BOOL)isSDKInitialized;
+ (void)initializePanCamSDK:(bool)isPV;
+ (BOOL)isPanCamSDKInitialized;
+ (void)destoryPanCamSDK;
+ (bool)checkSDCardExist;
+ (unsigned int)getBatteryLevel;
+ (NSString *)retrieveCameraFWVersion;
+ (NSString *)retrieveCameraSDKVersion;
+ (void)updateFW:(NSString *)fwPath;
+ (BOOL)uploadFile:(NSString *)localPath remoteFilePath:(NSString *)remotePath;
@end

NS_ASSUME_NONNULL_END
