#import "FirmwareSplitter.h"
#import "md5.h"

@implementation FirmwareSplitter

- (id)initWithInputPath:(NSString *)ainputPath outputDirectory:(NSString *)outputDir {
    self = [super init];
    if (self) {
        inputPath = [ainputPath copy];
        outputDirectory = [outputDir copy];
    }
    return self;
}

- (NSString *)getVersion {
    return version;
}

- (BOOL)splitFirmwareWithOutputFiles:(NSArray **)outputFiles error:(NSError **)error {
    NSLog(@"splitFirmwareWithOutputFiles called");
    
    // Validate inputPath
    if (!inputPath) {
        if (error) {
            *error = [NSError errorWithDomain:@"FirmwareSplitterError" code:-11
                                     userInfo:@{NSLocalizedDescriptionKey: @"Input path is nil"}];
        }
        return NO;
    }
    
    // Open input file
    FILE *f = fopen([inputPath UTF8String], "rb");
    if (!f) {
        if (error) {
            *error = [NSError errorWithDomain:@"FirmwareSplitterError" code:-1
                                     userInfo:@{NSLocalizedDescriptionKey: [NSString stringWithFormat:@"Failed to open input file: %@", inputPath]}];
        }
        return NO;
    }

    // Get file size
    fseek(f, 0, SEEK_END);
    unsigned int file_size = ftell(f);
    fseek(f, 0, SEEK_SET);
    NSLog(@"File: %@, Size: %u Bytes", inputPath, file_size);

    // Read header
    struct header hd;
    if (fread(&hd, 1, sizeof(struct header), f) != sizeof(struct header)) {
        if (error) {
            *error = [NSError errorWithDomain:@"FirmwareSplitterError" code:-2
                                     userInfo:@{NSLocalizedDescriptionKey: @"Failed to read header"}];
        }
        fclose(f);
        return NO;
    }

    NSLog(@"Header: version=[%s], v2_cookie=[%x], product_id=[%x], num_of_blocks=[%x]",
          hd.version, hd.v2_cookie, hd.product_id, hd.num_of_blocks);

    if (hd.num_of_blocks > 3) {
        if (error) {
            *error = [NSError errorWithDomain:@"FirmwareSplitterError" code:-3
                                     userInfo:@{NSLocalizedDescriptionKey: [NSString stringWithFormat:@"Unexpected number of blocks: %u", hd.num_of_blocks]}];
        }
        fclose(f);
        return NO;
    }

    // Skip block_info
    fseek(f, sizeof(struct block_info) * hd.num_of_blocks, SEEK_CUR);

    // Read block_v2_info
    struct block_v2_info *blocks = (struct block_v2_info *)malloc(sizeof(struct block_v2_info) * hd.num_of_blocks);
    if (!blocks) {
        if (error) {
            *error = [NSError errorWithDomain:@"FirmwareSplitterError" code:-4
                                     userInfo:@{NSLocalizedDescriptionKey: @"Memory allocation failed"}];
        }
        fclose(f);
        return NO;
    }

    if (fread(blocks, 1, sizeof(struct block_v2_info) * hd.num_of_blocks, f) !=
        sizeof(struct block_v2_info) * hd.num_of_blocks) {
        if (error) {
            *error = [NSError errorWithDomain:@"FirmwareSplitterError" code:-5
                                     userInfo:@{NSLocalizedDescriptionKey: @"Failed to read block_v2_info"}];
        }
        free(blocks);
        fclose(f);
        return NO;
    }

    // Prepare output files array
    NSMutableArray *resultFiles = [NSMutableArray arrayWithCapacity:hd.num_of_blocks];

    // Process each block
    for (uint32_t i = 0; i < hd.num_of_blocks; i++) {
        struct block_v2_info *bl = &blocks[i];
        NSString *filename = [NSString stringWithUTF8String:bl->filename];
        // Normalize backslashes to forward slashes
        NSString *normalizedFilename = [filename stringByReplacingOccurrencesOfString:@"\\" withString:@"/"];
        // Extract base filename
        NSString *baseFilename = [normalizedFilename lastPathComponent];
        // Sanitize baseFilename
        baseFilename = [baseFilename stringByTrimmingCharactersInSet:[NSCharacterSet characterSetWithCharactersInString:@"./"]];
        if (baseFilename.length == 0) {
            baseFilename = [NSString stringWithFormat:@"block_%u.bin", i];
        }

        // Apply custom filename rules
        NSString *outputFilename;
//        if ([baseFilename containsString:@".BRN"]) {
//            version = [NSString stringWithFormat:@"%u.%u.%u", bl->major_ver, bl->minor_ver, bl->sub_ver_2];
//            outputFilename = @"SPHOST.BRN";
//        } else if ([baseFilename containsString:@".img"]) {
//            outputFilename = @"PRISM_M.img";
//        } else  {
//            outputFilename = baseFilename;
//        }
//        if (i == 0 || [baseFilename isEqualToString:@"external_mcu.img"]) {
//            outputFilename = @"PRISM_M.img";
//        } else {
//            outputFilename = baseFilename;
//        }
        
        outputFilename = baseFilename;
//        else if ([baseFilename hasSuffix:@".bin"]) {
//            outputFilename = [[baseFilename stringByDeletingPathExtension] stringByAppendingString:@".BRN"];
//        } else {
//            outputFilename = baseFilename;
//        }

        NSLog(@"Block %u: type=[%u], id=[%u], start=[%u], length=[%u], filename=[%@], normalized=[%@], baseFilename=[%@], outputFilename=[%@]",
              i, bl->type, i, bl->start, bl->length, filename, normalizedFilename, baseFilename, outputFilename);

        // Verify MD5
        struct MD5Context ctx;
        MD5Init(&ctx);

        fseek(f, bl->start, SEEK_SET);
        unsigned char buffer[1024];
        size_t remaining = bl->length;
        while (remaining > 0) {
            size_t to_read = remaining < sizeof(buffer) ? remaining : sizeof(buffer);
            size_t read = fread(buffer, 1, to_read, f);
            if (read != to_read) {
                if (error) {
                    *error = [NSError errorWithDomain:@"FirmwareSplitterError" code:-6
                                             userInfo:@{NSLocalizedDescriptionKey: [NSString stringWithFormat:@"Failed to read payload for block %u", i]}];
                }
                free(blocks);
                fclose(f);
                return NO;
            }
            MD5Update(&ctx, buffer, read);
            remaining -= read;
        }

        unsigned char digest[16];
        MD5Final(digest, &ctx);

        if (memcmp(digest, bl->digest, 16) != 0) {
            if (error) {
                *error = [NSError errorWithDomain:@"FirmwareSplitterError" code:-7
                                         userInfo:@{NSLocalizedDescriptionKey: [NSString stringWithFormat:@"Digest mismatch for block %u", i]}];
            }
            free(blocks);
            fclose(f);
            return NO;
        }
        NSLog(@"Block %u digest match: Yes", i);

        // Construct output file path
        NSString *outputFilePath = [outputDirectory stringByAppendingPathComponent:outputFilename];

        // Write output file
        FILE *write_f = fopen([outputFilePath UTF8String], "wb");
        if (!write_f) {
            if (error) {
                *error = [NSError errorWithDomain:@"FirmwareSplitterError" code:-9
                                         userInfo:@{NSLocalizedDescriptionKey: [NSString stringWithFormat:@"Failed to open output file: %@", outputFilePath]}];
            }
            free(blocks);
            fclose(f);
            return NO;
        }

        fseek(f, bl->start, SEEK_SET);
        remaining = bl->length;
        while (remaining > 0) {
            size_t to_read = remaining < sizeof(buffer) ? remaining : sizeof(buffer);
            size_t read = fread(buffer, 1, to_read, f);
            if (read != to_read) {
                if (error) {
                    *error = [NSError errorWithDomain:@"FirmwareSplitterError" code:-10
                                             userInfo:@{NSLocalizedDescriptionKey: @"Failed to read payload for writing"}];
                }
                fclose(write_f);
                free(blocks);
                fclose(f);
                return NO;
            }
            fwrite(buffer, 1, read, write_f);
            remaining -= read;
        }

        fclose(write_f);
        NSLog(@"Wrote file: %@", outputFilePath);
        [resultFiles addObject:outputFilePath];
    }

    free(blocks);
    fclose(f);

    if (outputFiles) {
        *outputFiles = [resultFiles copy];
    }

    return YES;
}

@end
