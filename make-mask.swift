import Foundation
import Vision
import AppKit
import CoreImage
let input = URL(fileURLWithPath: "/Users/romanjoncieres/Sites/peromnia/assets/portrait.png")
let output = URL(fileURLWithPath: "/Users/romanjoncieres/Sites/peromnia/assets/silhouette-mask.png")
let request = VNGeneratePersonSegmentationRequest()
request.qualityLevel = .accurate
request.outputPixelFormat = kCVPixelFormatType_OneComponent8
try VNImageRequestHandler(url: input, options: [:]).perform([request])
guard let result = request.results?.first else { fatalError("No segmentation result") }
let ci = CIImage(cvPixelBuffer: result.pixelBuffer)
let context = CIContext()
guard let gray = context.createCGImage(ci, from: ci.extent) else { fatalError("Cannot render grayscale mask") }
let w = gray.width, h = gray.height
let space = CGColorSpaceCreateDeviceRGB()
guard let bitmap = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { fatalError("Cannot create RGB bitmap") }
bitmap.interpolationQuality = .none
bitmap.draw(gray, in: CGRect(x: 0, y: 0, width: w, height: h))
guard let rgba = bitmap.makeImage() else { fatalError("Cannot create RGB mask") }
let rep = NSBitmapImageRep(cgImage: rgba)
guard let data = rep.representation(using: .png, properties: [:]) else { fatalError("Cannot encode mask") }
try data.write(to: output)
print("Opaque RGB luminance mask created: \(w)x\(h)")
