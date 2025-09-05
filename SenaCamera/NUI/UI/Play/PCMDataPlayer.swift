import Foundation
import AudioToolbox

private let QUEUE_BUFFER_SIZE = 10 // Queue buffer size
private let MIN_SIZE_PER_FRAME = 5000 // Minimum data length per frame

final class PCMDataPlayer: Sendable {
    // Audio parameters
    private var audioDescription = AudioStreamBasicDescription()
    private var audioQueue: AudioQueueRef?
    private var audioQueueBuffers: [AudioQueueBufferRef?] = Array(repeating: nil, count: QUEUE_BUFFER_SIZE)
    private var audioQueueUsed: [Bool] = Array(repeating: false, count: QUEUE_BUFFER_SIZE)
    
    // Use a serial queue for thread safety
    private let syncQueue = DispatchQueue(label: "com.yourapp.PCMDataPlayer.sync", qos: .userInitiated)
    
    // Properties
    private let freq: Float64
    private let channel: UInt32
    private let bit: UInt32
    
    init?(freq: Float64, channel: UInt32, sampleBit: UInt32) {
        self.freq = freq
        self.channel = channel
        self.bit = sampleBit
        reset()
    }
    
    deinit {
        syncQueue.sync {
            if let queue = audioQueue {
                AudioQueueStop(queue, true)
                audioQueue = nil
            }
        }
        print("PCMDataPlayer deallocated")
    }
    
    private static let audioPlayerAQInputCallback: AudioQueueOutputCallback = { (inUserData, outQ, outQB) in
        guard let inUserData else { return }
        let player = Unmanaged<PCMDataPlayer>.fromOpaque(inUserData).takeUnretainedValue()
        player.playerCallback(outQB: outQB)
    }
    
    func reset() {
        syncQueue.sync {
            stop() // Stop any existing playback
            
            if audioQueue == nil {
                // Set audio format
                audioDescription.mSampleRate = freq
                audioDescription.mFormatID = kAudioFormatLinearPCM
                audioDescription.mFormatFlags = kLinearPCMFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked
                audioDescription.mChannelsPerFrame = channel
                audioDescription.mFramesPerPacket = 1
                audioDescription.mBitsPerChannel = bit
                audioDescription.mBytesPerFrame = (audioDescription.mBitsPerChannel / 8) * audioDescription.mChannelsPerFrame
                audioDescription.mBytesPerPacket = audioDescription.mBytesPerFrame
                
                var queue: AudioQueueRef?
                let result = AudioQueueNewOutput(
                    &audioDescription,
                    Self.audioPlayerAQInputCallback,
                    Unmanaged.passUnretained(self).toOpaque(),
                    nil,
                    nil,
                    0,
                    &queue
                )
                audioQueue = queue
                
                guard result == noErr else {
                    print("Failed to create AudioQueue: \(result)")
                    return
                }
                
                for i in 0..<QUEUE_BUFFER_SIZE {
                    let result = AudioQueueAllocateBuffer(audioQueue!, UInt32(MIN_SIZE_PER_FRAME), &audioQueueBuffers[i])
                    audioQueueUsed[i] = false
                    print("AudioQueueAllocateBuffer \(i), result = \(result)")
                }
                
                print("PCMDataPlayer: reset and queue created.")
            }
        }
    }
    
    func stop() {
        if let queue = audioQueue {
            AudioQueueStop(queue, true)
            AudioQueueReset(queue) // Flush buffers
        }
        
        for i in 0..<QUEUE_BUFFER_SIZE {
            audioQueueUsed[i] = false
        }
    }
    
    func play(pcmData: UnsafeRawPointer, length: Int) {
        syncQueue.async {
            if self.audioQueue == nil || !self.checkBufferHasUsed() {
                self.reset()
                if let queue = self.audioQueue {
                    AudioQueueStart(queue, nil)
                }
            }
            
            var audioQueueBuffer: AudioQueueBufferRef?
            
            // Check for an available buffer
            autoreleasepool {
                audioQueueBuffer = self.getNotUsedBuffer()
            }
            
            // If no buffer is available, log and return
            guard let buffer = audioQueueBuffer else {
                print("PCMDataPlayer: No available buffer to play data")
                return
            }
            
            buffer.pointee.mAudioDataByteSize = UInt32(length)
            let audioData = buffer.pointee.mAudioData
            memcpy(audioData, pcmData, length)
            
            AudioQueueEnqueueBuffer(self.audioQueue!, buffer, 0, nil)
            print("PCMDataPlayer play dataSize: \(length)")
        }
    }
    
    private func checkBufferHasUsed() -> Bool {
        for i in 0..<QUEUE_BUFFER_SIZE {
            if audioQueueUsed[i] {
                return true
            }
        }
        print("PCMDataPlayer playback interrupted.")
        return false
    }
    
    private func getNotUsedBuffer() -> AudioQueueBufferRef? {
        for i in 0..<QUEUE_BUFFER_SIZE {
            if !audioQueueUsed[i] {
                audioQueueUsed[i] = true
                print("PCMDataPlayer play buffer index: \(i)")
                return audioQueueBuffers[i]
            }
        }
        return nil
    }
    
    private func playerCallback(outQB: AudioQueueBufferRef) {
        syncQueue.sync {
            for i in 0..<QUEUE_BUFFER_SIZE {
                if outQB == audioQueueBuffers[i] {
                    audioQueueUsed[i] = false
                }
            }
        }
    }
}
