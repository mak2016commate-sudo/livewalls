import AVFoundation
import CoreGraphics
import CoreVideo
import Photos
import SwiftUI

/// Saves a wallpaper to the user's Photos library so they can set it from
/// Settings → Wallpaper. Static designs are saved as a plain photo. Live
/// scenes are rendered to a short looping video and saved as a Live Photo
/// (a paired still + video, created with the public `PHAssetCreationRequest`
/// API — iOS pairs the two automatically when both are added in the same
/// creation request). There is no public API for a third-party app to set
/// the system wallpaper directly, so "apply" always ends with the user
/// picking the saved item in Settings.
@MainActor
final class WallpaperExporter: ObservableObject {
    @Published var isWorking = false
    @Published var statusMessage: String?

    private let videoSize = CGSize(width: 1080, height: 1920)
    private let fps: Int32 = 24
    private let liveDuration: Double = 3.0

    func apply(wallpaper: Wallpaper, completion: @escaping (Bool) -> Void) {
        guard !isWorking else { return }
        isWorking = true
        statusMessage = "Готовим обои…"

        Task {
            do {
                switch wallpaper.kind {
                case .staticImage:
                    try await saveStatic(wallpaper: wallpaper)
                    statusMessage = "Сохранено в Фото. Открой Настройки → Обои → Добавить новые и выбери это фото."
                case .liveScene:
                    try await saveLivePhoto(wallpaper: wallpaper)
                    statusMessage = "Сохранено как Live Photo. Открой Настройки → Обои → Добавить новые, выбери фото и включи «Движение»."
                }
                isWorking = false
                completion(true)
            } catch {
                statusMessage = (error as? LocalizedError)?.errorDescription ?? "Не получилось сохранить: \(error.localizedDescription)"
                isWorking = false
                completion(false)
            }
        }
    }

    // MARK: - Photos authorization

    private func requestAddOnlyAuthorization() async throws {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else {
            throw ExportError.photoAccessDenied
        }
    }

    // MARK: - Static image

    private func saveStatic(wallpaper: Wallpaper) async throws {
        try await requestAddOnlyAuthorization()
        guard let imageName = wallpaper.imageName, let uiImage = UIImage(named: imageName) else {
            throw ExportError.renderFailed
        }
        try await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.creationRequestForAsset(from: uiImage)
        }
    }

    // MARK: - Live Photo

    private func saveLivePhoto(wallpaper: Wallpaper) async throws {
        guard let effect = wallpaper.effect else { throw ExportError.renderFailed }
        try await requestAddOnlyAuthorization()

        let seeds = ParticleSeed.generate(count: 160, effect: effect, seed: 7)
        let frameCount = Int(liveDuration * Double(fps))

        func renderFrame(_ index: Int) -> UIImage {
            let time = Double(index) / Double(fps)
            let frameView = WeatherStillFrame(
                effect: effect,
                seeds: seeds,
                time: time,
                size: videoSize,
                topColor: wallpaper.topColor,
                bottomColor: wallpaper.bottomColor
            )
            let renderer = ImageRenderer(content: frameView)
            renderer.scale = 1
            return renderer.uiImage ?? UIImage()
        }

        let videoURL = try await writeVideo(frameCount: frameCount, renderFrame: renderFrame)
        defer { try? FileManager.default.removeItem(at: videoURL) }

        guard let stillData = renderFrame(0).pngData() else { throw ExportError.renderFailed }

        try await PHPhotoLibrary.shared().performChanges {
            let request = PHAssetCreationRequest.forAsset()
            request.addResource(with: .photo, data: stillData, options: nil)
            request.addResource(with: .pairedVideo, fileURL: videoURL, options: nil)
        }
    }

    private func writeVideo(frameCount: Int, renderFrame: @escaping (Int) -> UIImage) async throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathExtension("mov")
        let writer = try AVAssetWriter(outputURL: url, fileType: .mov)

        let outputSettings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: videoSize.width,
            AVVideoHeightKey: videoSize.height,
        ]
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: outputSettings)
        input.expectsMediaDataInRealTime = false

        let pixelAttributes: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
            kCVPixelBufferWidthKey as String: videoSize.width,
            kCVPixelBufferHeightKey as String: videoSize.height,
        ]
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: pixelAttributes)

        guard writer.canAdd(input) else { throw ExportError.renderFailed }
        writer.add(input)
        writer.startWriting()
        writer.startSession(atSourceTime: .zero)

        for frameIndex in 0..<frameCount {
            while !input.isReadyForMoreMediaData {
                try await Task.sleep(nanoseconds: 2_000_000)
            }
            let image = renderFrame(frameIndex)
            guard let buffer = pixelBuffer(from: image) else { continue }
            let presentationTime = CMTime(value: CMTimeValue(frameIndex), timescale: fps)
            _ = adaptor.append(buffer, withPresentationTime: presentationTime)
        }

        input.markAsFinished()
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            writer.finishWriting {
                continuation.resume()
            }
        }

        guard writer.status == .completed else {
            throw writer.error ?? ExportError.renderFailed
        }
        return url
    }

    private func pixelBuffer(from image: UIImage) -> CVPixelBuffer? {
        let width = Int(videoSize.width)
        let height = Int(videoSize.height)
        let attrs: [CFString: Any] = [
            kCVPixelBufferCGImageCompatibilityKey: true,
            kCVPixelBufferCGBitmapContextCompatibilityKey: true,
        ]
        var pixelBufferOut: CVPixelBuffer?
        let status = CVPixelBufferCreate(kCFAllocatorDefault, width, height, kCVPixelFormatType_32ARGB, attrs as CFDictionary, &pixelBufferOut)
        guard status == kCVReturnSuccess, let buffer = pixelBufferOut else { return nil }

        CVPixelBufferLockBaseAddress(buffer, [])
        defer { CVPixelBufferUnlockBaseAddress(buffer, []) }

        guard let cgImage = image.cgImage,
              let context = CGContext(
                data: CVPixelBufferGetBaseAddress(buffer),
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue
              )
        else { return nil }

        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        return buffer
    }
}
