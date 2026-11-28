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
let gray = CIImage(cvPixelBuffer: result.pixelBuffer)
let rgb = gray.applyingFilter("CIColorMatrix", parameters: [
 "inputRVector": CIVector(x: 1, y: 0, z: 0, w: 0),
 "inputGVector": CIVector(x: 1, y: 0, z: 0, w: 0),
 "inputBVector": CIVector(x: 1, y: 0, z: 0, w: 0),
 "inputAVector": CIVector(x: 0, y: 0, z: 0, w: 0),
 "inputBiasVector": CIVector(x: 0, y: 0, z: 0, w: 1)
])
let context = CIContext()
guard let cg = context.createCGImage(rgb, from: rgb.extent) else { fatalError("Cannot create luminance mask") }
let rep = NSBitmapImageRep(cgImage: cg)
guard let data = rep.representation(using: .png, properties: [:]) else { fatalError("Cannot encode mask") }
try data.write(to: output)
print("Luminance mask created: \(cg.width)x\(cg.height)")
