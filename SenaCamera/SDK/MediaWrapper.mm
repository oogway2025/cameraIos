#import "MediaWrapper.h"
#import "WifiCamManager.h"
#import "WifiCam.h"
#import "WifiCamCamera.h"
#import "WifiCamControl.h"
#import "WifiCamControlCenter.h"
#import "WifiCamStaticData.h"
#import "WifiCamCollectionViewSelectedCellTable.h"
#import "ICatchFilesListViewModel.h"

@interface MediaWrapper()

// Declare properties in the class extension (private interface)
@property(nonatomic) WifiCam *wifiCam;
@property(nonatomic) WifiCamCamera *camera;
@property(nonatomic) WifiCamControlCenter *ctrl;
@property(nonatomic) WifiCamPhotoGallery *gallery;
@property(nonatomic) WifiCamCollectionViewSelectedCellTable *selItemsTable;
@property (nonatomic, strong) ICatchFilesListViewModel *listViewModel;
@property (nonatomic, strong) ICatchFileTable *currentFileTable;
@property(nonatomic) NSCache* mpbCache;
@property(nonatomic, getter = isFirstTimeLoaded) BOOL loaded;
@property (nonatomic) shared_ptr<ICatchFile> currentFile;

@end

@implementation MediaWrapper

- (instancetype)init {
    self = [super init];
    if (self) {
        // Initialize and set properties here
        WifiCamManager *app = [WifiCamManager instance];
        self.wifiCam = [app.wifiCams objectAtIndex:0];
        self.camera = self.wifiCam.camera;
        self.ctrl = self.wifiCam.controler;
        // self.wifiCam.gallery = [WifiCamControl createOnePhotoGallery];
        // self.gallery = self.wifiCam.gallery;
    }
    return self;
}

- (ICatchFilesListViewModel *)listViewModel {
    if (_listViewModel == nil) {
        _listViewModel = [[ICatchFilesListViewModel alloc] init];
    }
    
    return _listViewModel;
}

- (ICatchFileTable *)currentFileTable {
    _currentFileTable = self.listViewModel.allTable;
    return _currentFileTable;
}


- (double)startPlayBack {
    /*bool ret = [[PanCamSDK instance] isPanoramaWithFile:self.currentFile];
    NSString *filePath = [NSString stringWithFormat:@"%s", self.currentFile->getFilePath().c_str()];
    NSURL *fileURL = nil;
    fileURL = [NSURL fileURLWithPath:filePath];
    return [[PanCamSDK instance] playFile:fileURL enableAudio:true isRemote:true];*/
    return [_ctrl.pbCtrl play:/*file1*/self.currentFile];
}

- (bool)pausePlayBack {
    return [_ctrl.pbCtrl pause];
}

- (bool)resumePlayBack {
    return [_ctrl.pbCtrl resume];
}

- (bool)stopPlayBack {
    return [_ctrl.pbCtrl stop];
}

- (void)setCurrentFileByIndex:(NSUInteger)index {
    auto file = self.currentFileTable.originalFileList[index].file;
    _currentFile = file;
}

- (void)initPhotoGallery {
    if (!_wifiCam.gallery.needReload) {
        self.selItemsTable = [_ctrl.fileCtrl createOneCellsTable];
        self.mpbCache = [_ctrl.fileCtrl createCacheForMultiPlaybackWithCountLimit:100
                                                                   totalCostLimit:4096];
    }
}

- (void)updateAllGalleryWithCompletion:(void (^)(void))completion {
    [self.currentFileTable clearFileTableData];
    [self.listViewModel requestAllFileListWithCompletion:^{
        if (completion) {
            completion(); // Call completion when done
        }
    }];
}

- (NSString *)getCurrentFileName:(NSUInteger)index {
    auto file = self.currentFileTable.originalFileList[index].file;
    std::string cppString = file->getFileName(); // Get the C++ string
    
    return [NSString stringWithUTF8String:cppString.c_str()]; // Convert to NSString*
}

- (NSUInteger)getTotalFileCount {
    NSUInteger ret = self.currentFileTable.totalFileCount;
    return ret;
}

- (UIImage*)getThumbnailByIndex:(NSUInteger)index {
    // auto file = _gallery.allFileTable.fileList.at(index);
    auto file = self.currentFileTable.originalFileList[index].file;
    UIImage * ret = [_ctrl.fileCtrl requestThumbnail:file];
    
    return ret;
}

- (UIImage*)getImageByIndex:(NSUInteger)index {
    // NSUInteger listSize = _gallery.allFileTable.fileList.size();
    auto file = self.currentFileTable.originalFileList[index].file;
    
    // if (index < listSize) {
    UIImage * ret = [_ctrl.fileCtrl requestImage:file];
    
    //     return ret;
    // }
    
    return ret;
}

- (bool)isFileVideoByIndex:(NSUInteger)index {
    bool ret = true;
    //auto file = _gallery.allFileTable.fileList.at(index);
    auto file = self.currentFileTable.originalFileList[index].file;
    
    ret = file->getFileType() == ICH_FILE_TYPE_VIDEO;
    return ret;
}

- (NSUInteger)getVideoFileDurationByIndex:(NSUInteger)index {
    // shared_ptr<ICatchFile> file = _wifiCam.gallery.allFileTable.fileList.at(index);
    auto file = self.currentFileTable.originalFileList[index].file;
    int ret = file->getFileDuration();
    return ret;
}

- (NSUInteger)getDownloadingPercentageByIndex:(NSUInteger)index {
    auto file = self.currentFileTable.originalFileList[index].file;
    NSUInteger ret = [self->_ctrl.fileCtrl requestDownloadedPercent:file];
    return ret;
}

- (NSString*)getDateByIndex:(NSUInteger)index {
    auto file = self.currentFileTable.originalFileList[index].file;
    std::string cppString = file->getFileDate(); // Get the C++ string
    
    return [NSString stringWithUTF8String:cppString.c_str()]; // Convert to NSString*
}

- (void)deleteFileByIndex:(NSUInteger)index completion:(void(^)(BOOL success))completion {
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        // Synchronously download the file in the background
        bool ret = YES;
        // shared_ptr<ICatchFile> file = _wifiCam.gallery.allFileTable.fileList.at(index);
        auto file = self.currentFileTable.originalFileList[index].file;
        ret = [self->_ctrl.fileCtrl deleteFile:file];

        // After the download is done, call the completion handler on the main thread
        dispatch_async(dispatch_get_main_queue(), ^{
            completion(ret); // Pass the result (true/false) to the completion handler
        });
    });
}

- (bool)downloadFileByIndex:(NSUInteger)index {
    bool ret = true;
    // shared_ptr<ICatchFile> file = _wifiCam.gallery.allFileTable.fileList.at(index);
    auto file = self.currentFileTable.originalFileList[index].file;
    ret = [_ctrl.fileCtrl downloadFile:file];
    
    return ret;
}

- (void)downloadFileByIndex:(NSUInteger)index completion:(void(^)(BOOL success))completion {
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        // Synchronously download the file in the background
        bool ret = YES;
        // shared_ptr<ICatchFile> file = _wifiCam.gallery.allFileTable.fileList.at(index);
        auto file = self.currentFileTable.originalFileList[index].file;
        ret = [self->_ctrl.fileCtrl downloadFile:file];

        // After the download is done, call the completion handler on the main thread
        dispatch_async(dispatch_get_main_queue(), ^{
            completion(ret); // Pass the result (true/false) to the completion handler
        });
    });
}

- (void)cancelDownload {
    [[SDKBridge instance] cancelDownload];
}

- (void)getMediasWithCompletion:(void (^)(NSArray *mediaArray))completion {
    [[SDKBridge instance] fetchMediaFromAlbum:@"MobileCamApp" completion:^(NSArray *mediaArray) {
        if (completion) {
            completion(mediaArray);
        }
    }];
}

+ (void)fetchMediaFromAlbum:(void (^)(NSArray *mediaArray))completion {
    NSString *albumName = @"MobileCamApp";
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        PHFetchResult *albums = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeAlbum
                                                                        subtype:PHAssetCollectionSubtypeAny
                                                                        options:nil];
        PHAssetCollection *targetAlbum = nil;

        for (PHAssetCollection *collection in albums) {
            if ([collection.localizedTitle isEqualToString:albumName]) {
                targetAlbum = collection;
                break;
            }
        }

        if (!targetAlbum) {
            NSLog(@"Album not found: %@", albumName);
            if (completion) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    completion(@[]); // Return empty array if album not found
                });
            }
            return;
        }

        PHFetchOptions *fetchOptions = [[PHFetchOptions alloc] init];
        fetchOptions.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"creationDate" ascending:NO]];
        PHFetchResult *assetsFetchResult = [PHAsset fetchAssetsInAssetCollection:targetAlbum options:fetchOptions];

        NSMutableArray *mediaArray = [NSMutableArray array];
        dispatch_group_t group = dispatch_group_create(); // Create a dispatch group

        for (PHAsset *asset in assetsFetchResult) {
            dispatch_group_enter(group); // Enter the dispatch group

            if (asset.mediaType == PHAssetMediaTypeImage) {
                // Request image for asset
                [[PHImageManager defaultManager] requestImageForAsset:asset
                                                           targetSize:CGSizeMake(1000, 1000) // You can adjust this size as needed
                                                          contentMode:PHImageContentModeAspectFit
                                                              options:nil
                                                        resultHandler:^(UIImage * _Nullable result, NSDictionary * _Nullable info) {
                    @synchronized (mediaArray) { // Ensure thread-safe modification of the media array
                        if (result) {
                            [mediaArray addObject:result]; // Add image to array
                        }
                    }
                    dispatch_group_leave(group); // Leave the group after the async request finishes
                }];
            } else if (asset.mediaType == PHAssetMediaTypeVideo) {
                // Request video for asset
                [[PHImageManager defaultManager] requestAVAssetForVideo:asset
                                                                options:nil
                                                          resultHandler:^(AVAsset * _Nullable asset, AVAudioMix * _Nullable audioMix, NSDictionary * _Nullable info) {
                    if ([asset isKindOfClass:[AVURLAsset class]]) {
                        AVURLAsset *urlAsset = (AVURLAsset *)asset;
                        @synchronized (mediaArray) { // Ensure thread-safe modification of the media array
                            [mediaArray addObject:urlAsset]; // Add video URL to array
                        }
                    }
                    dispatch_group_leave(group); // Leave the group after the async request finishes
                }];
            }
        }

        // After all requests are completed, notify the main queue to return the media array
        dispatch_group_notify(group, dispatch_get_main_queue(), ^{
            if (completion) {
                completion(mediaArray); // Return the populated media array when all async tasks finish
            }
        });
    });
}


+ (void)fetchVideoURLForFileName:(NSString *)fileName completion:(void (^)(AVURLAsset *videoURL))completion {
    NSString *albumName = @"MobileCamApp";
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        // Fetch the album
        PHFetchResult *albums = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeAlbum
                                                                        subtype:PHAssetCollectionSubtypeAny
                                                                        options:nil];
        PHAssetCollection *targetAlbum = nil;

        for (PHAssetCollection *collection in albums) {
            if ([collection.localizedTitle isEqualToString:albumName]) {
                targetAlbum = collection;
                break;
            }
        }

        // Create an empty AVURLAsset for "not found" cases
        NSURL *emptyURL = [NSURL fileURLWithPath:@""];
        AVURLAsset *emptyAsset = [AVURLAsset assetWithURL:emptyURL];

        if (!targetAlbum) {
            NSLog(@"Album not found: %@", albumName);
            if (completion) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    completion(emptyAsset); // Return empty asset if album not found
                });
            }
            return;
        }

        // Fetch all video assets in the album
        PHFetchOptions *fetchOptions = [[PHFetchOptions alloc] init];
        fetchOptions.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"creationDate" ascending:NO]];
        fetchOptions.predicate = [NSPredicate predicateWithFormat:@"mediaType == %d", PHAssetMediaTypeVideo];
        PHFetchResult *assetsFetchResult = [PHAsset fetchAssetsInAssetCollection:targetAlbum options:fetchOptions];

        if (assetsFetchResult.count == 0) {
            NSLog(@"No videos found in album: %@", albumName);
            if (completion) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    completion(emptyAsset); // Return empty asset if no videos
                });
            }
            return;
        }

        dispatch_group_t group = dispatch_group_create();
        __block AVURLAsset *foundVideoURL = nil;

        for (PHAsset *asset in assetsFetchResult) {
            dispatch_group_enter(group);

            [[PHImageManager defaultManager] requestAVAssetForVideo:asset
                                                            options:nil
                                                      resultHandler:^(AVAsset * _Nullable asset, AVAudioMix * _Nullable audioMix, NSDictionary * _Nullable info) {
                if ([asset isKindOfClass:[AVURLAsset class]]) {
                    AVURLAsset *urlAsset = (AVURLAsset *)asset;
                    NSString *assetFileName = [[urlAsset.URL lastPathComponent] stringByDeletingPathExtension];
                    
                    if ([assetFileName caseInsensitiveCompare:fileName] == NSOrderedSame) {
                        @synchronized (self) {
                            foundVideoURL = urlAsset;
                        }
                    }
                }
                dispatch_group_leave(group);
            }];
        }

        dispatch_group_notify(group, dispatch_get_main_queue(), ^{
            if (completion) {
                completion(foundVideoURL ?: emptyAsset); // Return found URL or empty asset
            }
        });
    });
}

@end
