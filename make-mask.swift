import Foundation
import Vision
import AppKit
import CoreImage

let input = URL(fileURLWithPath: "/Users/romanjoncieres/Sites/peromnia/assets/portrait.png")
let output = URL(fileURLWithPath: "/Users/romanjoncieres/Sites/peromnia/assets/silhouette-mask.png")
let request = VNGeneratePersonSegmentationRequest()
request.qualityLevel = .accurate
request.outputPixelFormat = kCVPixelFormatType_OneComponent8
let handler = VNImageRequestHandler(url: input, options: [:])
try handler.perform([request])
guard let result = request.results?.first else { fatalError("No segmentation result") }
let gray = CIImage(cvPixelBuffer: result.pixelBuffer)
let rgba = gray.applyingFilter("CIColorMatrix", parameters: [
    "inputRVector": CIVector(x: 0, y: 0, z: 0, w: 0),
    "inputGVector": CIVector(x: 0, y: 0, z: 0, w: 0),
    "inputBVector": CIVector(x: 0, y: 0, z: 0, w: 0),
    "inputAVector": CIVector(x: 1, y: 0, z: 0, w: 0),
    "inputBiasVector": CIVector(x: 1, y: 1, z: 1, w: 0)
])
let context = CIContext()
guard let cg = context.createCGImage(rgba, from: rgba.extent) else { fatalError("Cannot create alpha mask") }
let rep = NSBitmapImageRep(cgImage: cg)
guard let data = rep.representation(using: .png, properties: [:]) else { fatalError("Cannot encode mask") }
try data.write(to: output)
print("Alpha mask created: \(cg.width)x\(cg.height)")
