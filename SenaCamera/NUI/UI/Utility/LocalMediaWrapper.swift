import UIKit
import Photos
import AVFoundation

class LocalMediaWrapper {
    static var ongoingThumbnailTasks: [DispatchWorkItem] = []
    static var ongoingFetchRequests: [PHImageRequestID] = []
    
    static func cancelAllTasks() {
        // Cancel all thumbnail generation tasks
        ongoingThumbnailTasks.forEach { $0.cancel() }
        ongoingThumbnailTasks.removeAll()
        
        // Cancel all fetch requests
        ongoingFetchRequests.forEach { PHImageManager.default().cancelImageRequest($0) }
        ongoingFetchRequests.removeAll()
    }

    // Fetch Media from the album after requesting authorization
    static func fetchMedia(completion: @escaping ([LocalMediaItem]) -> Void) {
        // Request access to Photos Library
        PHPhotoLibrary.requestAuthorization { status in
            switch status {
            case .authorized:
                // Permission granted, fetch media
                fetchMediaFromAlbum(completion: completion)
            case .denied, .restricted:
                // Handle access denial or restriction
                print("Access denied or restricted to Photos")
                DispatchQueue.main.async { completion([]) }
            case .notDetermined:
                // Handle the case where permission isn't decided yet
                print("Permission not determined")
                DispatchQueue.main.async { completion([]) }
            case .limited:
                // Handle limited access
                print("Limited access granted")
                fetchMediaFromAlbum(completion: completion)
            @unknown default:
                DispatchQueue.main.async { completion([]) }
            }
        }
    }

    // Fetch media from the album if permission is granted
    private static func fetchMediaFromAlbum(completion: @escaping ([LocalMediaItem]) -> Void) {
        let albumName = "MobileCamApp"
        DispatchQueue.global(qos: .default).async {
            let albums = PHAssetCollection.fetchAssetCollections(with: .album, subtype: .any, options: nil)
            var targetAlbum: PHAssetCollection?
            
            albums.enumerateObjects { collection, _, stop in
                if collection.localizedTitle == albumName {
                    targetAlbum = collection
                    stop.pointee = true
                }
            }
            
            guard let album = targetAlbum else {
                print("No album found for \(albumName)")
                DispatchQueue.main.async { completion([]) }
                return
            }
            
            let fetchOptions = PHFetchOptions()
            fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
            
            // For limited access, only fetch assets the user has selected 
            if #available(iOS 14, *) {
                if PHPhotoLibrary.authorizationStatus(for: .readWrite) == .limited {
                    fetchOptions.predicate = NSPredicate(format: "isHidden == NO") // Only fetch non-hidden assets
                }
            } else {
                // Fallback on earlier versions
            }
            
            let assetsFetchResult = PHAsset.fetchAssets(in: album, options: fetchOptions)
            
            guard assetsFetchResult.count > 0 else {
                print("No assets found in album \(albumName)")
                DispatchQueue.main.async { completion([]) }
                return
            }
            
            var mediaArray: [LocalMediaItem] = []
            var tasksRemaining = assetsFetchResult.count
            let mediaArrayQueue = DispatchQueue(label: "com.yourapp.mediaArray")
            print("Total tasks: \(tasksRemaining)")
            
            assetsFetchResult.enumerateObjects { asset, _, _ in
                let creationDate = asset.creationDate
                
                print("Current media type: \(asset.mediaType)")
                if asset.mediaType == .image {
                    let options = PHImageRequestOptions()
                    options.isSynchronous = false
                    options.isNetworkAccessAllowed = true
                    options.deliveryMode = .highQualityFormat
                    let requestID = PHImageManager.default().requestImage(
                        for: asset,
                        targetSize: CGSize(width: 512, height: 512),
                        contentMode: .aspectFit,
                        options: options
                    ) { result, info in
                        mediaArrayQueue.async {
                            if let image = result {
                                asset.requestContentEditingInput(with: nil) { input, _ in
                                    let mediaItem = LocalMediaItem(
                                        media: image,
                                        url: input?.fullSizeImageURL,
                                        creationDate: creationDate,
                                        isVideo: false,
                                        duration: nil
                                    )
                                    
                                    mediaArray.append(mediaItem)
                                    
                                    tasksRemaining -= 1
                                    if tasksRemaining == 0 {
                                        DispatchQueue.main.async { completion(mediaArray) }
                                    }
                                }
                            } else {
                                tasksRemaining -= 1
                                if tasksRemaining == 0 {
                                    DispatchQueue.main.async { completion(mediaArray) }
                                }
                            }
                        }
                    }
                    LocalMediaWrapper.ongoingFetchRequests.append(requestID)
                } else if asset.mediaType == .video {
                    let resources = PHAssetResource.assetResources(for: asset).filter { $0.type == .video }
                    guard let videoResource = resources.first else {
                        print("No video resource for asset \(asset.localIdentifier)")
                        mediaArrayQueue.async {
                            tasksRemaining -= 1
                            if tasksRemaining == 0 {
                                DispatchQueue.main.async { completion(mediaArray) }
                            }
                        }
                        return
                    }
                    
                    let options = PHAssetResourceRequestOptions()
                    options.isNetworkAccessAllowed = true
                    options.progressHandler = { progress in
                        print("iCloud download progress for asset \(asset.localIdentifier): \(progress * 100)%")
                    }
                    
                    let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(asset.localIdentifier.replacingOccurrences(of: "/", with: "_")).mov")
                    
                    let requestID = PHAssetResourceManager.default().requestData(for: videoResource, options: options) { data in
                        mediaArrayQueue.async {
                            do {
                                if !FileManager.default.fileExists(atPath: tempURL.path) {
                                    FileManager.default.createFile(atPath: tempURL.path, contents: nil)
                                }
                                let fileHandle = try FileHandle(forWritingTo: tempURL)
                                fileHandle.seekToEndOfFile()
                                fileHandle.write(data)
                                fileHandle.closeFile()
                            } catch {
                                print("Failed to write data for asset \(asset.localIdentifier): \(error)")
                            }
                        }
                    } completionHandler: { error in
                        mediaArrayQueue.async {
                            if let error = error {
                                print("Failed to fetch video for asset \(asset.localIdentifier): \(error.localizedDescription)")
                                try? FileManager.default.removeItem(at: tempURL)
                                tasksRemaining -= 1
                                if tasksRemaining == 0 {
                                    DispatchQueue.main.async { completion(mediaArray) }
                                }
                                return
                            }
                            
                            let urlAsset = AVURLAsset(url: tempURL)
                            let duration = getVideoDurationFormatted(from: urlAsset.url)
                            let mediaItem = LocalMediaItem(
                                media: urlAsset,
                                url: urlAsset.url,
                                creationDate: creationDate,
                                isVideo: true,
                                duration: duration
                            )
                            mediaArray.append(mediaItem)
                            
                            print("Successfully loaded video for asset \(asset.localIdentifier) at \(tempURL)")
                            
                            tasksRemaining -= 1
                            if tasksRemaining == 0 {
                                DispatchQueue.main.async { completion(mediaArray) }
                            }
                        }
                    }
                    LocalMediaWrapper.ongoingFetchRequests.append(requestID)
                }
            }
        }
    }

    static func generateThumbnail(from videoURL: URL, completion: @escaping (UIImage?) -> Void) {
        let asset = AVAsset(url: videoURL)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        let time = CMTime(seconds: 0.0, preferredTimescale: 600)
        
        // Create a DispatchWorkItem to allow cancellation
        let workItem = DispatchWorkItem {
            generator.generateCGImagesAsynchronously(forTimes: [NSValue(time: time)]) { _, image, _, _, error in
                if let error = error {
                    print("Error generating thumbnail: \(error.localizedDescription)")
                    DispatchQueue.main.async { completion(nil) }
                    return
                }
                
                if let image = image {
                    let thumbnail = UIImage(cgImage: image)
                    DispatchQueue.main.async { completion(thumbnail) }
                } else {
                    DispatchQueue.main.async { completion(nil) }
                }
            }
        }
        
        LocalMediaWrapper.ongoingThumbnailTasks.append(workItem)
        DispatchQueue.global(qos: .userInitiated).async(execute: workItem)
    }

    static func deleteMediaFromLibrary(by url: URL, isVideo: Bool, completion: @escaping (Bool) -> Void) {
        let fetchOptions = PHFetchOptions()
        fetchOptions.predicate = NSPredicate(format: "mediaType == %d", isVideo ? PHAssetMediaType.video.rawValue : PHAssetMediaType.image.rawValue) // or .image for images

        let assets = PHAsset.fetchAssets(with: fetchOptions)
        var assetToDelete: PHAsset?
        let count = assets.count
        var tasksRemaining = count // Keep track of remaining tasks

        // Ensure we process every asset asynchronously
        assets.enumerateObjects { asset, _, stop in
            if (isVideo) {
                PHImageManager.default().requestAVAsset(forVideo: asset, options: nil) { avAsset, _, _ in
                    if let urlAsset = avAsset as? AVURLAsset, urlAsset.url == url {
                        assetToDelete = asset
                    }
                    tasksRemaining -= 1

                    // After processing all assets, check if deletion should occur
                    if tasksRemaining == 0 {
                        guard let assetToDelete = assetToDelete else {
                            print("Video asset not found.")
                            completion(false)
                            return
                        }

                        // Perform the deletion for video
                        PHPhotoLibrary.shared().performChanges({
                            PHAssetChangeRequest.deleteAssets([assetToDelete] as NSFastEnumeration)
                        }) { success, error in
                            if let error = error {
                                print("Error deleting video asset: \(error.localizedDescription)")
                                completion(false)
                            } else {
                                print("Successfully deleted video asset.")
                                completion(success)
                            }
                        }
                    }
                }
            } else {
                asset.requestContentEditingInput(with: nil) { input, _ in
                    // Compare the asset's URL with the one passed for deletion
                    if let assetURL = input?.fullSizeImageURL, assetURL == url {
                        assetToDelete = asset
                    }
                    tasksRemaining -= 1

                    // Once all tasks are finished, perform the guard check and deletion
                    if tasksRemaining == 0 {
                        guard let assetToDelete = assetToDelete else {
                            print("Asset not found.")
                            completion(false)
                            return
                        }
                        
                        // Perform deletion
                        PHPhotoLibrary.shared().performChanges({
                            PHAssetChangeRequest.deleteAssets([assetToDelete] as NSFastEnumeration)
                        }) { success, error in
                            if let error = error {
                                print("Error deleting asset: \(error.localizedDescription)")
                                completion(false)
                            } else {
                                print("Successfully deleted asset.")
                                completion(success)
                            }
                        }
                    }
                }
            }
            
        }
        
        // If no assets, immediately return false
        if count == 0 {
            print("No assets to delete.")
            completion(false)
        }
    }


    static func getVideoDurationFormatted(from videoURL: URL) -> String {
        let asset = AVURLAsset(url: videoURL)
        let duration = asset.duration // CMTime representing the video duration
        let totalSeconds = CMTimeGetSeconds(duration)
        
        let hours = Int(totalSeconds) / 3600
        let minutes = Int(totalSeconds) / 60 % 60
        let seconds = Int(totalSeconds) % 60
        
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    public static func fetchVideoURL(forFileName fileName: String, completion: @escaping (URL) -> Void) {
        let albumName = "MobileCamApp"
        DispatchQueue.global(qos: .default).async {
            let albums = PHAssetCollection.fetchAssetCollections(with: .album, subtype: .any, options: nil)
            var targetAlbum: PHAssetCollection?
            
            albums.enumerateObjects { collection, _, stop in
                if collection.localizedTitle == albumName {
                    targetAlbum = collection
                    stop.pointee = true
                }
            }
            
            guard let album = targetAlbum else {
                DispatchQueue.main.async { completion(URL(fileURLWithPath: "")) }
                return
            }
            
            let fetchOptions = PHFetchOptions()
            fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
            fetchOptions.predicate = NSPredicate(format: "mediaType == %d", PHAssetMediaType.video.rawValue)
            let assetsFetchResult = PHAsset.fetchAssets(in: album, options: fetchOptions)
            
            guard assetsFetchResult.count > 0 else {
                DispatchQueue.main.async { completion(URL(fileURLWithPath: "")) }
                return
            }
            
            var foundURL: URL?
            var tasksRemaining = assetsFetchResult.count
            
            assetsFetchResult.enumerateObjects { asset, _, _ in
                let defaults = UserDefaults.standard
                let key = "\(albumName)_\(asset.localIdentifier)"
                let customFileName = defaults.string(forKey: key) ?? "Unknown"

                let requestID = PHImageManager.default().requestAVAsset(forVideo: asset, options: nil) { avAsset, _, _ in
                    if let urlAsset = avAsset as? AVURLAsset {
                        // Check if customFileName contains the input fileName (case-insensitive)
                        if customFileName.range(of: fileName, options: .caseInsensitive) != nil {
                            foundURL = urlAsset.url
                        }
                    }
                    tasksRemaining -= 1
                    if tasksRemaining == 0 {
                        DispatchQueue.main.async {
                            completion(foundURL ?? URL(fileURLWithPath: ""))
                        }
                    }
                }
                LocalMediaWrapper.ongoingFetchRequests.append(requestID)
            }
        }
    }
    
    public static func fetchLatestAsset(completion: @escaping (PHAsset?) -> Void) {
        let albumName = "MobileCamApp"
        DispatchQueue.global(qos: .default).async {
            let albums = PHAssetCollection.fetchAssetCollections(with: .album, subtype: .any, options: nil)
            var targetAlbum: PHAssetCollection?
            
            albums.enumerateObjects { collection, _, stop in
                if collection.localizedTitle == albumName {
                    targetAlbum = collection
                    stop.pointee = true
                }
            }
            
            guard let album = targetAlbum else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            
            let fetchOptions = PHFetchOptions()
            fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
            fetchOptions.fetchLimit = 1 // Get only the latest asset
            let assetsFetchResult = PHAsset.fetchAssets(in: album, options: fetchOptions)
            
            DispatchQueue.main.async {
                completion(assetsFetchResult.firstObject)
            }
        }
    }
    
    public static func checkFileDownloaded(forFileName fileName: String, isVideo: Bool, completion: @escaping (Bool) -> Void) {
        let albumName = "MobileCamApp"
        let mediaType: PHAssetMediaType = isVideo ? .video : .image
        
        DispatchQueue.global(qos: .default).async {
            let albums = PHAssetCollection.fetchAssetCollections(with: .album, subtype: .any, options: nil)
            var targetAlbum: PHAssetCollection?
            
            albums.enumerateObjects { collection, _, stop in
                if collection.localizedTitle == albumName {
                    targetAlbum = collection
                    stop.pointee = true
                }
            }
            
            guard let album = targetAlbum else {
                DispatchQueue.main.async { completion(false) }
                return
            }
            
            let fetchOptions = PHFetchOptions()
            fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
            fetchOptions.predicate = NSPredicate(format: "mediaType == %d", mediaType.rawValue)
            let assetsFetchResult = PHAsset.fetchAssets(in: album, options: fetchOptions)
            
            guard assetsFetchResult.count > 0 else {
                DispatchQueue.main.async { completion(false) }
                return
            }
            
            var isDownloaded = false
            var tasksRemaining = assetsFetchResult.count
            
            assetsFetchResult.enumerateObjects { asset, _, _ in
                let defaults = UserDefaults.standard
                let key = "\(albumName)_\(asset.localIdentifier)"
                let customFileName = defaults.string(forKey: key) ?? "Unknown"
                
                // Check if customFileName matches fileName (case-insensitive)
                if customFileName.lowercased().contains(fileName.lowercased()) {
                    // Verify the asset has a valid resource
                    let resources = PHAssetResource.assetResources(for: asset).filter { $0.type == (mediaType == .image ? .photo : .video) }
                    if !resources.isEmpty {
                        isDownloaded = true
                    }
                }
                
                tasksRemaining -= 1
                if tasksRemaining == 0 {
                    DispatchQueue.main.async {
                        completion(isDownloaded)
                    }
                }
            }
        }
    }
    
    public static func deleteMediaFromLibrary1(by url: URL, isVideo: Bool, completion: @escaping (Bool) -> Void) {
        let albumName = "MobileCamApp"
        
        // Check Photos library authorization
        PHPhotoLibrary.requestAuthorization { status in
            guard status == .authorized else {
                print("Photos library access denied: \(status.rawValue)")
                DispatchQueue.main.async(execute: { completion(false) })
                return
            }
            
            DispatchQueue.global(qos: .default).async(execute: {
                // Find the MobileCamApp album
                let albums = PHAssetCollection.fetchAssetCollections(with: .album, subtype: .any, options: nil)
                var targetAlbum: PHAssetCollection?
                
                albums.enumerateObjects { collection, _, stop in
                    if collection.localizedTitle == albumName {
                        targetAlbum = collection
                        stop.pointee = true
                    }
                }
                
                guard let album = targetAlbum else {
                    print("No album found for \(albumName)")
                    DispatchQueue.main.async(execute: { completion(false) })
                    return
                }
                
                // Extract localIdentifier from URL
                let urlFileName = url.lastPathComponent.replacingOccurrences(of: "_L0_001.mov", with: "").replacingOccurrences(of: ".mov", with: "")
                print("Extracted localIdentifier: \(urlFileName) from URL: \(url)")
                
                // Fetch asset by localIdentifier
                let fetchOptions = PHFetchOptions()
                fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
                fetchOptions.predicate = NSPredicate(format: "mediaType == %d", isVideo ? PHAssetMediaType.video.rawValue : PHAssetMediaType.image.rawValue)
                let assetsFetchResult = PHAsset.fetchAssets(withLocalIdentifiers: [urlFileName], options: fetchOptions)
                
                let assetToDelete = assetsFetchResult.firstObject
                
                guard assetsFetchResult.count > 0 else {
                    print("No \(isVideo ? "video" : "image") asset found with localIdentifier \(urlFileName)")
                    
                    // Fallback for images or mismatched media types
                    let allAssets = PHAsset.fetchAssets(in: album, options: fetchOptions)
                    var assetToDelete: PHAsset?
                    var tasksRemaining = allAssets.count
                    
                    if isVideo {
                        allAssets.enumerateObjects { asset, _, stop in
                            let resources = PHAssetResource.assetResources(for: asset).filter { $0.type == .video }
                            if let resource = resources.first {
                                print("Checking video asset \(asset.localIdentifier), originalFilename: \(resource.originalFilename)")
                                if resource.originalFilename == url.lastPathComponent {
                                    assetToDelete = asset
                                    stop.pointee = true
                                }
                            }
                            tasksRemaining -= 1
                            if tasksRemaining == 0 || assetToDelete != nil {
                                performDeletion()
                            }
                        }
                    } else {
                        allAssets.enumerateObjects { asset, _, stop in
                            asset.requestContentEditingInput(with: nil) { input, _ in
                                // Compare the asset's URL with the one passed for deletion
                                if let assetURL = input?.fullSizeImageURL, assetURL == url {
                                    assetToDelete = asset
                                }
                                tasksRemaining -= 1

                                // Once all tasks are finished, perform the guard check and deletion
                                if tasksRemaining == 0 {
                                    guard let assetToDelete = assetToDelete else {
                                        print("Asset not found.")
                                        completion(false)
                                        return
                                    }
                                    
                                    // Perform deletion
                                    PHPhotoLibrary.shared().performChanges({
                                        PHAssetChangeRequest.deleteAssets([assetToDelete] as NSFastEnumeration)
                                    }) { success, error in
                                        if let error = error {
                                            print("Error deleting asset: \(error.localizedDescription)")
                                            completion(false)
                                        } else {
                                            print("Successfully deleted asset.")
                                            completion(success)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                    return
                }
                
                performDeletion()
                
                func performDeletion() {
                    guard let assetToDelete = assetToDelete else {
                        print("\(isVideo ? "Video" : "Image") asset not found for URL \(url.absoluteString)")
                        DispatchQueue.main.async(execute: { completion(false) })
                        return
                    }
                    
                    print("Deleting asset \(assetToDelete.localIdentifier) for URL \(url)")
                    PHPhotoLibrary.shared().performChanges({
                        PHAssetChangeRequest.deleteAssets([assetToDelete] as NSFastEnumeration)
                    }, completionHandler: { success, error in
                        if let error = error {
                            print("Error deleting \(isVideo ? "video" : "image") asset: \(error.localizedDescription)")
                            completion(false)
                        } else {
                            print("Successfully deleted \(isVideo ? "video" : "image") asset for URL \(url.absoluteString)")
                            completion(success)
                        }
                    })
                }
            })
        }
    }
}
