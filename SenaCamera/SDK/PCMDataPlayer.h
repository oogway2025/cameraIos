#import <Foundation/Foundation.h>
#import <AudioToolbox/AudioToolbox.h>

#define QUEUE_BUFFER_SIZE 6 // Queue buffer size
#define MIN_SIZE_PER_FRAME 5000 // Minimum data length per frame

@interface PCMDataPlayer : NSObject {
    AudioStreamBasicDescription audioDescription; // Audio parameters
    AudioQueueRef audioQueue; // Audio playback queue
    AudioQueueBufferRef audioQueueBuffers[QUEUE_BUFFER_SIZE]; // Audio buffers
    BOOL audioQueueUsed[QUEUE_BUFFER_SIZE];

    NSLock* sysnLock;
}

- (id)initWithFreq:(Float64)freq channel:(UInt32)channel sampleBit:(UInt32)bit;
- (void)reset;
- (void)stop;
- (void)play:(void*)pcmData length:(NSUInteger)length;

@end
