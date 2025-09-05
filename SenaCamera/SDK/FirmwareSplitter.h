#ifndef FIRMWARE_SPLITTER_H
#define FIRMWARE_SPLITTER_H

#import <Foundation/Foundation.h>

typedef uint32_t uint32;

struct header {
    char version[24];
    uint32 v2_cookie;
    uint32 product_id;
    uint32 num_of_blocks;
};

struct block_info {
    uint32 type;
    uint32 id;
    uint32 start;
    uint32 length;
    unsigned char digest[16];
};

struct block_v2_info {
    uint32 type;
    uint32 id;
    uint32 start;
    uint32 length;
    uint32 major_ver;
    uint32 minor_ver;
    uint32 sub_ver_1;
    uint32 sub_ver_2;
    uint32 sub_ver_3;
    uint32 product_id;
    char reserved[128];
    char filename[128];
    unsigned char digest[16];
};

#ifdef __cplusplus
extern "C" {
#endif

@interface FirmwareSplitter : NSObject {
    NSString *inputPath;
    NSString *outputDirectory;
    NSString *version;
}

- (id)initWithInputPath:(NSString *)ainputPath outputDirectory:(NSString *)outputDir;
- (BOOL)splitFirmwareWithOutputFiles:(NSArray **)outputFiles error:(NSError **)error;
- (NSString *)getVersion;

@end

#ifdef __cplusplus
}
#endif

#endif /* FIRMWARE_SPLITTER_H */
