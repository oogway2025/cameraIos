#import <Foundation/Foundation.h>
#import <VideoToolbox/VideoToolbox.h>
#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>

@interface MediaWrapper : NSObject

- (instancetype)init;

- (void)initPhotoGallery;
- (void)updateAllGalleryWithCompletion:(void (^)(void))completion;
- (NSUInteger)getTotalFileCount;
- (UIImage*)getThumbnailByIndex:(NSUInteger)index;
- (UIImage*)getImageByIndex:(NSUInteger)index;
- (NSString*)getDateByIndex:(NSUInteger)index;
- (bool)isFileVideoByIndex:(NSUInteger)index;
- (void)deleteFileByIndex:(NSUInteger)index completion:(void(^)(BOOL success))completion;
- (void)downloadFileByIndex:(NSUInteger)index completion:(void(^)(BOOL success))completion;
- (NSUInteger)getVideoFileDurationByIndex:(NSUInteger)index;
- (NSUInteger)getDownloadingPercentageByIndex:(NSUInteger)index;
- (void)cancelDownload;
- (void)getMediasWithCompletion:(void (^)(NSArray *mediaArray))completion;
+ (void)fetchMediaFromAlbum:(void (^)(NSArray *mediaArray))completion;
+ (void)getVideoURLFromAlbum:(void (^)(NSArray *mediaArray))completion;
- (double)startPlayBack;
- (bool)pausePlayBack;
- (bool)resumePlayBack;
- (bool)stopPlayBack;
- (void)setCurrentFileByIndex:(NSUInteger)index;
- (NSString *)getCurrentFileName:(NSUInteger)index;
+ (void)fetchVideoURLForFileName:(NSString *)fileName completion:(void (^)(AVURLAsset *videoURL))completion;
@end
