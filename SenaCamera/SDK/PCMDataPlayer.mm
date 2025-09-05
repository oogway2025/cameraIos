#import "PCMDataPlayer.h"

@interface PCMDataPlayer()

@property(nonatomic) Float64 freq;
@property(nonatomic) UInt32 channel;
@property(nonatomic) UInt32 bit;

@end

@implementation PCMDataPlayer

- (id)initWithFreq:(Float64)freq channel:(UInt32)channel sampleBit:(UInt32)bit {
    self = [super init];
    if (self) {
        self.freq = freq;
        self.channel = channel;
        self.bit = bit;
        [self reset];
    }
    return self;
}

- (void)dealloc {
    if (audioQueue != nil) {
        AudioQueueStop(audioQueue, true);
    }
    audioQueue = nil;
    sysnLock = nil;
    NSLog(@"PCMDataPlayer dealloc...");
}

static void AudioPlayerAQInputCallback(void* inUserData, AudioQueueRef outQ, AudioQueueBufferRef outQB) {
    PCMDataPlayer* player = (__bridge PCMDataPlayer*)inUserData;
    [player playerCallback:outQB];
}

- (void)reset {
    [self stop]; // Stop any existing playback

    sysnLock = [[NSLock alloc] init];

    if (!audioQueue) {
        // Set audio format only once
        audioDescription.mSampleRate = self.freq;
        audioDescription.mFormatID = kAudioFormatLinearPCM;
        audioDescription.mFormatFlags = kLinearPCMFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked;
        audioDescription.mChannelsPerFrame = self.channel;
        audioDescription.mFramesPerPacket = 1;
        audioDescription.mBitsPerChannel = self.bit;
        audioDescription.mBytesPerFrame = (audioDescription.mBitsPerChannel / 8) * audioDescription.mChannelsPerFrame;
        audioDescription.mBytesPerPacket = audioDescription.mBytesPerFrame;

        OSStatus result = AudioQueueNewOutput(&audioDescription, AudioPlayerAQInputCallback, (__bridge void*)self, nil, nil, 0, &audioQueue);
        if (result != noErr) {
            NSLog(@"Failed to create AudioQueue: %d", result);
            return;
        }

        for (int i = 0; i < QUEUE_BUFFER_SIZE; i++) {
            result = AudioQueueAllocateBuffer(audioQueue, MIN_SIZE_PER_FRAME, &audioQueueBuffers[i]);
            audioQueueUsed[i] = NO;
            NSLog(@"AudioQueueAllocateBuffer %d, result = %d", i, result);
        }

        NSLog(@"PCMDataPlayer: reset and queue created.");
    }
}

- (void)stop {
    if (audioQueue != nil) {
        AudioQueueStop(audioQueue, true);
        AudioQueueReset(audioQueue); // flush buffers
        // Do NOT call AudioQueueDispose here
    }
    
    for (int i = 0; i < QUEUE_BUFFER_SIZE; i++) {
        audioQueueUsed[i] = NO;
    }
}

- (void)play:(void*)pcmData length:(NSUInteger)length {
    if (audioQueue == nil || ![self checkBufferHasUsed]) {
        [self reset];
        AudioQueueStart(audioQueue, NULL);
    }

    [sysnLock lock];

    AudioQueueBufferRef audioQueueBuffer = NULL;

    // Wait for an available buffer
    while (true) {
        @autoreleasepool {
            audioQueueBuffer = [self getNotUsedBuffer];
            if (audioQueueBuffer != NULL) {
                break;
            }
        }
    }

    audioQueueBuffer->mAudioDataByteSize = (uint)length;
    Byte* audiodata = (Byte*)audioQueueBuffer->mAudioData;
    memcpy(audiodata, pcmData, length);

    AudioQueueEnqueueBuffer(audioQueue, audioQueueBuffer, 0, NULL);
    NSLog(@"PCMDataPlayer play dataSize: %d", length);

    [sysnLock unlock];
}

- (BOOL)checkBufferHasUsed {
    for (int i = 0; i < QUEUE_BUFFER_SIZE; i++) {
        if (YES == audioQueueUsed[i]) {
            return YES;
        }
    }
    NSLog(@"PCMDataPlayer playback interrupted.");
    return NO;
}

- (AudioQueueBufferRef)getNotUsedBuffer {
    for (int i = 0; i < QUEUE_BUFFER_SIZE; i++) {
        if (NO == audioQueueUsed[i]) {
            audioQueueUsed[i] = YES;
            NSLog(@"PCMDataPlayer play buffer index: %d", i);
            return audioQueueBuffers[i];
        }
    }
    return NULL;
}

- (void)playerCallback:(AudioQueueBufferRef)outQB {
    for (int i = 0; i < QUEUE_BUFFER_SIZE; i++) {
        if (outQB == audioQueueBuffers[i]) {
            audioQueueUsed[i] = NO;
        }
    }
}

@end
