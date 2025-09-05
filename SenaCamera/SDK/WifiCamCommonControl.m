//
//  WifiCamCommonControl.m
//  WifiCamMobileApp
//
//  Created by Sunmedia Apple on 14-6-23.
//  Copyright (c) 2014年 iCatchTech. All rights reserved.
//

#import "WifiCamCommonControl.h"
#import "SDKBridge.h"
// struct statfs
#include <sys/param.h>
#include <sys/mount.h>

@implementation WifiCamCommonControl


- (void)addObserver:(ICatchCamEventID)eventTypeId
           listener:(shared_ptr<ICatchICameraListener>)listener
        isCustomize:(BOOL)isCustomize {
    NSLog(@"Add Observer: [id]0x%x, [listener]%p", eventTypeId, listener.get());
    [[SDKBridge instance] addObserver:eventTypeId listener:listener isCustomize:isCustomize];
}

- (void)removeObserver:(ICatchCamEventID)eventTypeId
              listener:(shared_ptr<ICatchICameraListener>)listener
           isCustomize:(BOOL)isCustomize {
    NSLog(@"Remove Observer: [id]0x%x, [listener]%p", eventTypeId, listener.get());
    [[SDKBridge instance] removeObserver:eventTypeId listener:listener isCustomize:isCustomize];
}

- (double)freeDiskSpaceInKBytes
{
    struct statfs buf;
    long long freeSpace = -1;
    if (statfs("/var", &buf) >= 0) {
        freeSpace = buf.f_bsize * buf.f_bfree / 1024 - 204800; // Minus 200MB to adjust the real size
    }
    
    return freeSpace;
}

-(NSString *)translateSize:(unsigned long long)sizeInKB
{
    NSString *humanDownloadFileSize = nil;
    double temp = (double)sizeInKB/1024; // MB
    if (temp > 1024) {
        temp /= 1024;
        humanDownloadFileSize = [NSString stringWithFormat:@"%.2fGB", temp];
    } else {
        humanDownloadFileSize = [NSString stringWithFormat:@"%.2fMB", temp];
    }
    return humanDownloadFileSize;
}


-(void)updateFW:(string)fwPath {
    [[SDKBridge instance] updateFW:fwPath];
}

@end
