#import <Foundation/Foundation.h>
#import <VideoToolbox/VideoToolbox.h>
#import "WifiCamAVData.h"
#import "WifiCamAlertTable.h"

@interface SettingsWrapper : NSObject
@property(nonatomic) uint finishedAction;

- (instancetype)init;

- (void)updateAllProperty;
- (NSString *)getCurrentSettingValueByName:(NSString*)name;
- (bool)getCurrentSettingSwitchValueByName:(NSString*)name;
- (WifiCamAlertTable *)getSettingDetailTableByName:(NSString*)name;
- (void)doChangesWithNameAndIndex:(NSString *)name indexValue:(NSInteger)index;
- (void)doChangesWithNameAndBool:(NSString *)name boolValue:(bool)value;
- (void)formatSDCard;
- (void)factoryReset;
- (bool)changesPreviewMode:(bool)isVideoMode;
@end
