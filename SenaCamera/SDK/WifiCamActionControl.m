//
//  WifiCamActionControl.m
//  WifiCamMobileApp
//
//  Created by Sunmedia Apple on 14-6-23.
//  Copyright (c) 2014年 iCatchTech. All rights reserved.
//

#import "WifiCamActionControl.h"

@implementation WifiCamActionControl

-(int)startPreview:(ICatchCamPreviewMode)mode withAudioEnabled:(BOOL)enableAudio enableLive:(BOOL)isEnableLive
{
  return [[PanCamSDK instance] startMediaStream:mode enableAudio:enableAudio enableLive:isEnableLive];
}

-(BOOL)stopPreview
{
  return [[PanCamSDK instance] stopMediaStream];
}

-(int)capturePhoto
{
  return [[SDKBridge instance] capturePhoto];
}
-(void)triggerCapturePhoto
{
  [[SDKBridge instance] triggerCapturePhoto];
}

- (BOOL)formatSD
{
  return [[SDKBridge instance] formatSD];
}

- (BOOL)startMovieRecord
{
  return [[SDKBridge instance] startMovieRecord];
}

- (BOOL)stopMovieRecord
{
  return [[SDKBridge instance] stopMovieRecord];
}

- (void)cleanUpDownloadDirectory
{
  [[SDKBridge instance] cleanUpDownloadDirectory];
}

-(BOOL)startTimelapseRecord {
  return [[SDKBridge instance] startTimelapseRecord];
}

-(BOOL)stopTimelapseRecord {
  return [[SDKBridge instance] stopTimelapseRecord];
}

-(BOOL)zoomIn {
  return [[SDKBridge instance] zoomIn];
}

-(BOOL)zoomOut {
  return [[SDKBridge instance] zoomOut];
}

-(UIImage *)getAutoDownloadImage {
  return [[SDKBridge instance] getAutoDownloadImage];
}
@end
