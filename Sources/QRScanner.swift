import CoreGraphics
import ScreenCaptureKit
import Vision

enum QRScanner {
    /// Screenshots every display at full pixel resolution, main display first.
    static func captureDisplays() async throws -> [CGImage] {
        let content = try await SCShareableContent.excludingDesktopWindows(
            false, onScreenWindowsOnly: true)
        let mainID = CGMainDisplayID()
        let displays = content.displays.sorted { a, b in
            if (a.displayID == mainID) != (b.displayID == mainID) { return a.displayID == mainID }
            return a.frame.minX < b.frame.minX
        }

        var images: [CGImage] = []
        for display in displays {
            let filter = SCContentFilter(display: display, excludingWindows: [])
            let config = SCStreamConfiguration()
            config.width = Int(filter.contentRect.width * CGFloat(filter.pointPixelScale))
            config.height = Int(filter.contentRect.height * CGFloat(filter.pointPixelScale))
            config.showsCursor = false
            images.append(
                try await SCScreenshotManager.captureImage(
                    contentFilter: filter, configuration: config))
        }
        return images
    }

    /// Returns the content of every QR code found, top to bottom, without duplicates.
    static func codes(in images: [CGImage]) -> [String] {
        var seen = Set<String>()
        var payloads: [String] = []

        for image in images {
            let request = VNDetectBarcodesRequest()
            request.symbologies = [.qr]
            try? VNImageRequestHandler(cgImage: image).perform([request])

            // Vision's origin is bottom-left, so a higher maxY is closer to the top.
            let found = (request.results ?? []).sorted { a, b in
                if a.boundingBox.maxY != b.boundingBox.maxY {
                    return a.boundingBox.maxY > b.boundingBox.maxY
                }
                return a.boundingBox.minX < b.boundingBox.minX
            }
            for code in found {
                if let payload = code.payloadStringValue, seen.insert(payload).inserted {
                    payloads.append(payload)
                }
            }
        }
        return payloads
    }
}
