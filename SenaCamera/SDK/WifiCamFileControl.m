//
//  WifiCamFileControl.m
//  WifiCamMobileApp
//
//  Created by Sunmedia Apple on 14-6-30.
//  Copyright (c) 2014年 iCatchTech. All rights reserved.
//

#import "WifiCamFileControl.h"

@implementation WifiCamFileControl
- (UIImage *)requestThumbnail:(shared_ptr<ICatchFile>)f
{
  return [[SDKBridge instance] requestThumbnail:f];
}

- (UIImage *)requestImage:(shared_ptr<ICatchFile>)f
{
  return [[SDKBridge instance] requestImage:f];
}

-(BOOL)downloadFile:(shared_ptr<ICatchFile>)f
{
  // return [[SDKBridge instance] downloadFile:f];
    return [[SDKBridge instance] downloadFile:f];
}

-(BOOL)downloadFile2:(shared_ptr<ICatchFile>)f
{
    return [[SDKBridge instance] downloadFile2:f];
}

- (NSUInteger)requestDownloadedPercent:(shared_ptr<ICatchFile>)f
{
  float progress = 0;
  NSString *locatePath = nil;
  NSString *fileName = nil;
  NSDictionary *attrs = nil;
  unsigned long long downloadedBytes;
  
  if (f != NULL) {
    fileName = [NSString stringWithUTF8String:f->getFileName().c_str()];
    locatePath = [NSString stringWithFormat:@"%@%@", NSTemporaryDirectory(), fileName];
    attrs = [[NSFileManager defaultManager] attributesOfItemAtPath:locatePath error:nil];
    downloadedBytes = [[attrs objectForKey:@"NSFileSize"] longLongValue];
    if (f->getFileSize() > 0) {
      progress = (float)downloadedBytes / (float)f->getFileSize();
    }
  }
  
  return MAX(0, MIN(100, progress*100));
}

-(NSUInteger)requestDownloadedPercent2:(NSString *)locatePath fileSize:(unsigned long long)fileSize
{
  float progress = 0;
  NSDictionary *attrs = nil;
  unsigned long long downloadedBytes = 0;
  
  if (locatePath) {
    attrs = [[NSFileManager defaultManager] attributesOfItemAtPath:locatePath error:nil];
    downloadedBytes = [[attrs objectForKey:@"NSFileSize"] longLongValue];
    if (fileSize > 0) {
      progress = (float)downloadedBytes / (float)fileSize;
    }
//    AppLog(@"downloadedBytes: %llu", downloadedBytes);
  }
  
  return MAX(0, MIN(100, progress*100));
}

-(void)cancelDownload
{
  [[SDKBridge instance] cancelDownload];
}

-(BOOL)deleteFile:(shared_ptr<ICatchFile>)f
{
  return [[SDKBridge instance] deleteFile:f];
}

-(void)tempStoreDataForBackgroundDownload:(NSMutableArray *)downloadArray
{
  SDKBridge *sdk = [SDKBridge instance];
  [sdk.downloadArray setArray:downloadArray];
}

-(NSUInteger)retrieveDownloadedTotalNumber
{
  return [[SDKBridge instance] downloadedTotalNumber];
}

-(void)resetDownoladedTotalNumber
{
  [[SDKBridge instance] setDownloadedTotalNumber:0];
}

-(BOOL)isVideoPlaybackEnabled
{
  return [[SDKBridge instance] videoPlaybackEnabled];
}

-(BOOL)isBusy
{
  BOOL retVal = [[SDKBridge instance] isBusy];
  NSLog(@"isDownloading: %d", retVal);
  return retVal;
}

-(void)resetBusyToggle:(BOOL)value
{
  [[SDKBridge instance] setIsBusy:value];
}


-(WifiCamCollectionViewSelectedCellTable *)createOneCellsTable
{
  NSMutableArray *array = [[NSMutableArray alloc] init];
  WifiCamCollectionViewSelectedCellTable *cellsTable = \
  [[WifiCamCollectionViewSelectedCellTable alloc] initWithParameters:array
                                                            andCount:0];
  return cellsTable;
}

-(NSCache *)createCacheForMultiPlaybackWithCountLimit:(NSUInteger)countLimit
                                       totalCostLimit:(NSUInteger)totalCostLimit
{
  NSCache *cache = [[NSCache alloc] init];
  [cache setCountLimit:countLimit];       // 100: Magic Number
  [cache setTotalCostLimit:totalCostLimit];  // 4096: Magic Number
  return cache;
}


@end
