import Foundation

// Sendable struct for firmware package
struct FirmwarePackage: Sendable {
    let url: URL
    let size: Int64
    let language: String?
}

struct HelpAndGuide: Sendable {
    let id: String
    let type: Int
    let url: String
    let title: String
}

struct SplitFirmwareResult: Sendable {
    let filePaths: [String]
}


// Manages XML fetching and parsing
class FirmwareManager: NSObject, XMLParserDelegate, @unchecked Sendable {
    private var xmlURL: URL {
        let timeZone = TimeZone.current.identifier
        if timeZone.contains("Asia/Shanghai") || timeZone.contains("Asia/Chongqing") {
            return URL(string: "https://api.senachina.com/support/SenaCamera/sncam.xml")!
        } else {
            return URL(string: "https://api.sena.com/support/SenaCamera/sncam.xml")!
        }
    }
    
    private func titleForId(_ id: String) -> String {
        switch id {
        case "userGuide": return "User Guide"
        case "quickGuide": return "Quick Guide"
        case "videoGuide": return "Video Guide"
        case "support": return "Support"
        case "forum": return "Forum"
        case "profile": return "Mailing List"
        case "termsOfUse": return "Terms of Use"
        case "privacyPolicy": return "Privacy Policy"
        default: return ""
        }
    }

    
    var firmwarePackages: [FirmwarePackage] = []
    private var helpAndGuideItems: [HelpAndGuide] = []
    
    private var dateString: String?
    private var currentElement: String?
    private var currentURL: String?
    private var currentSize: String?
    private var currentLanguage: String?
    private var productID: String?
    private var isInOtaPackages = false
    private var isInOtaLanguage = false
    
    private var currentProductID: String?
    
    // Completion handlers
    typealias FetchCompletion = (Result<[FirmwarePackage], Error>) -> Void
    typealias DownloadCompletion = (Result<URL, Error>) -> Void
    typealias SplitCompletion = (Result<SplitFirmwareResult, Error>) -> Void
    
    // Errors
    enum FirmwareError: Error, LocalizedError {
        case invalidXML(String)
        case networkError(String)
        case fileError(String)
        case noPackagesFound
        case localXMLNotFound
        case folderCreationFailed(String)
        case splitError(String)
        
        var errorDescription: String? {
            switch self {
            case .invalidXML(let msg): return "Invalid XML: \(msg)"
            case .networkError(let msg): return "Network error: \(msg)"
            case .fileError(let msg): return "File error: \(msg)"
            case .noPackagesFound: return "No firmware packages found."
            case .localXMLNotFound: return "Local XML file not found."
            case .folderCreationFailed(let msg): return "Failed to create Prism2 folder: \(msg)"
            case .splitError(let msg): return "Failed to split firmware: \(msg)"
            }
        }
    }
    
    func getHelpAndGuideItems() -> [HelpAndGuide] {
        return helpAndGuideItems
    }
    
    func getProductId() -> String? {
        return productID
    }
    
    func splitFirmware(at url: URL, completion: @escaping SplitCompletion) {
        let fileManager = FileManager.default
        let outputDir = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
            .appendingPathComponent("Prism2")
        
        do {
            try fileManager.createDirectory(at: outputDir, withIntermediateDirectories: true)
            let contents = try fileManager.contentsOfDirectory(at: outputDir, includingPropertiesForKeys: nil)
            for item in contents {
                if item.hasDirectoryPath {
                    try fileManager.removeItem(at: item)
                    print("Removed directory: \(item.path)")
                }
            }
        } catch {
            completion(.failure(FirmwareError.splitError(error.localizedDescription)))
            return
        }
        
        let splitter = FirmwareSplitter(inputPath: url.path, outputDirectory: outputDir.path)
    
        var outputFiles: NSArray?
        // Test without error parameter
        do {
            let success = try splitter?.splitFirmware(withOutputFiles: &outputFiles)
            
            if (success != nil), let filePaths = outputFiles as? [String] {
                print("Successfully Split files: \(filePaths)")
                //AppUtility.latestFirmwareVersion = splitter?.getVersion() ?? ""
                //print("version: \(AppUtility.latestFirmwareVersion)")
                completion(.success(SplitFirmwareResult(filePaths: filePaths)))
            } else {
                completion(.failure(FirmwareError.splitError("Failed to split firmware")))
            }
        } catch{
            print("Error while split")
        }
        
    }
    
    // Fetch XML content
    func fetchXMLContent(completion: @escaping FetchCompletion) {
//        guard let localURL = Bundle.main.url(forResource: "sncam", withExtension: "xml") else {
//            print("Bundled XML not found")
//            Task { @MainActor in
//                completion(.failure(FirmwareError.localXMLNotFound))
//            }
//            return
//        }
//        
//        do {
//            let data = try Data(contentsOf: localURL)
//            print("Loaded local XML: \(localURL), size: \(data.count) bytes")
//            Task { [weak self] in
//                await self?.parseXML(data: data, completion: completion)
//            }
//        } catch {
//            print("Failed to load local XML: \(error)")
//            Task { @MainActor in
//                completion(.failure(FirmwareError.invalidXML(error.localizedDescription)))
//            }
//        }
        
        var request = URLRequest(url: xmlURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 30.0)
                request.setValue("no-cache", forHTTPHeaderField: "Cache-Control")
                request.setValue("no-cache", forHTTPHeaderField: "Pragma")
        
        let task = URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self else { return }
            
            if let error {
                print("Network error: \(error)")
                
                if let response = response as? HTTPURLResponse {
                    print("HTTP response: \(response)")
                }
                Task { @MainActor in
                    completion(.failure(FirmwareError.networkError(error.localizedDescription)))
                }
                return
            }
            
            guard let data else {
                Task { @MainActor in
                    print("No data received")
                    completion(.failure(FirmwareError.networkError("No data received")))
                }
                return
            }
            
            print("Received XML data: \(data.count) bytes")
            Task { [weak self] in
                await self?.parseXML(data: data, completion: completion)
            }
        }
        task.resume()
    }

    // Parse XML
    private func parseXML(data: Data, completion: @escaping FetchCompletion) async {
        firmwarePackages.removeAll()
        helpAndGuideItems.removeAll()
        dateString = nil
        
        let parser = XMLParser(data: data)
        parser.delegate = self
        if parser.parse() {
            if firmwarePackages.isEmpty {
                print("No firmware packages found")
                await MainActor.run {
                    completion(.failure(FirmwareError.noPackagesFound))
                }
            } else {
                print("Parsed \(firmwarePackages.count) packages, date: \(dateString ?? "Unknown")")
                await MainActor.run {
                    completion(.success(self.firmwarePackages))
                }
            }
        } else {
            let errorMsg = parser.parserError?.localizedDescription ?? "Unknown error"
            print("Parsing failed: \(errorMsg)")
            await MainActor.run {
                completion(.failure(FirmwareError.invalidXML(errorMsg)))
            }
        }
    }
    
    // Get parsed date
    func getParsedDate() -> String? {
        dateString
    }
    
    // Download firmware file to Prism2 folder
    func downloadFirmware(from package: FirmwarePackage, progress: @escaping @MainActor (Float) -> Void, completion: @escaping  DownloadCompletion) {
        let task = URLSession.shared.downloadTask(with: package.url) { tempURL, response, error in
            if let error {
                print("Download failed for \(package.url): \(error)")
                if let httpResponse = response as? HTTPURLResponse {
                    print("HTTP status: \(httpResponse.statusCode), headers: \(httpResponse.allHeaderFields)")
                }
                Task { @MainActor in
                    completion(.failure(FirmwareError.fileError(error.localizedDescription)))
                }
                return
            }
            
            guard let tempURL else {
                Task { @MainActor in
                    completion(.failure(FirmwareError.fileError("No file downloaded")))
                }
                return
            }
            
            let fileName = package.url.lastPathComponent
            let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            let prism2URL = documentsURL.appendingPathComponent("Prism2")
            let destinationURL = prism2URL.appendingPathComponent(fileName)
            
            do {
                // Create Prism2 folder if it doesn't exist
                if !FileManager.default.fileExists(atPath: prism2URL.path) {
                    try FileManager.default.createDirectory(at: prism2URL, withIntermediateDirectories: true, attributes: nil)
                    print("Created Prism2 folder at: \(prism2URL)")
                }
                
                // Remove existing file to overwrite
                if FileManager.default.fileExists(atPath: destinationURL.path) {
                    try FileManager.default.removeItem(at: destinationURL)
                    print("Overwrote existing firmware file at: \(destinationURL)")
                }
                
                // Move downloaded file to Prism2
                try FileManager.default.moveItem(at: tempURL, to: destinationURL)
                print("Downloaded firmware to: \(destinationURL)")
                Task { @MainActor in
                    completion(.success(destinationURL))
                }
            } catch {
                print("Failed to save firmware to Prism2: \(error)")
                Task { @MainActor in
                    if error is NSError && ((error as NSError).code == NSFileNoSuchFileError || (error as NSError).code == NSFileWriteNoPermissionError) {
                        completion(.failure(FirmwareError.folderCreationFailed(error.localizedDescription)))
                    } else {
                        completion(.failure(FirmwareError.fileError(error.localizedDescription)))
                    }
                }
            }
        }
        
        task.progress.observe(\.fractionCompleted) { progressObj, _ in
            Task { @MainActor in
                progress(Float(progressObj.fractionCompleted))
            }
        }
        
        task.resume()
    }
    
    
    // MARK: - XMLParserDelegate
    
    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String : String] = [:]) {
        currentElement = elementName
        
        if elementName == "sna" {
            dateString = attributeDict["date"]
            print("Found sna date: \(dateString ?? "Unknown")")
        } else if elementName == "product" {
            currentProductID = attributeDict["id"]
            // Only process product-level data for PRISM2
            if currentProductID == "PRISM2" {
                let latestVersion = attributeDict["latestVersion"]
                AppUtility.latestFirmwareVersion = latestVersion ?? ""
            }
        } else if currentProductID == "PRISM2" {
            if elementName == "otaPackages" {
                isInOtaPackages = true
            } else if elementName == "otaLanguage" {
                isInOtaLanguage = true
                currentLanguage = attributeDict["name"]
            } else if elementName == "package" && isInOtaPackages {
                currentURL = attributeDict["url"]
                currentSize = attributeDict["size"]
            }  else if elementName == "productID", let id = attributeDict["id"] {
                productID = id
            } else if elementName == "productMenu" {
                if let id = attributeDict["id"],
                   let typeStr = attributeDict["type"], let type = Int(typeStr) {
                    let url = attributeDict["url"] ?? ""
                    if ["quickGuide", "userGuide", "videoGuide"].contains(id) {
                        let title = titleForId(id)
                        helpAndGuideItems.append(HelpAndGuide(id: id, type: type, url: url, title: title))
                    }
                }
            }
        }  else if ["profile", "support", "forum"].contains(elementName) {
            let url = attributeDict["url"] ?? ""
            let type = url.isEmpty ? 0 : 1
            let title = titleForId(elementName)
            helpAndGuideItems.append(HelpAndGuide(id: elementName, type: type, url: url, title: title))
        } else if elementName == "tu" {
            let url = attributeDict["url"] ?? ""
            let type = url.isEmpty ? 0 : 1
            let title = titleForId("termsOfUse")
            helpAndGuideItems.append(HelpAndGuide(id: "termsOfUse", type: type, url: url, title: title))
        } else if elementName == "pp" {
            let url = attributeDict["url"] ?? ""
            let type = url.isEmpty ? 0 : 1
            let title = titleForId("privacyPolicy")
            helpAndGuideItems.append(HelpAndGuide(id: "privacyPolicy", type: type, url: url, title: title))
        }
    }
    
    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
        if elementName == "product" {
            // Reset current product ID when exiting product element
            currentProductID = nil
        } else if currentProductID == "PRISM2" {
            if elementName == "otaPackages" {
                isInOtaPackages = false
            } else if elementName == "otaLanguage" {
                isInOtaLanguage = false
                currentLanguage = nil
            } else if elementName == "package" && isInOtaPackages && currentURL != nil && currentSize != nil {
                if let urlString = currentURL, let url = URL(string: urlString), let sizeString = currentSize, let size = Int64(sizeString) {
                    let package = FirmwarePackage(url: url, size: size, language: currentLanguage)
                    firmwarePackages.append(package)
                }
                currentURL = nil
                currentSize = nil
            }
        }
    }
}
