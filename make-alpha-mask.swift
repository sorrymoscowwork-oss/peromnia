import Foundation
import AppKit
import CoreGraphics
let sourceURL = URL(fileURLWithPath: "/Users/romanjoncieres/Sites/peromnia/assets/silhouette-mask.png")
let outputURL = URL(fileURLWithPath: "/Users/romanjoncieres/Sites/peromnia/assets/silhouette-mask-alpha.png")
guard let source = NSImage(contentsOf: sourceURL), let cg = source.cgImage(forProposedRect: nil, context: nil, hints: nil), let provider = cg.dataProvider else { fatalError("Cannot read grayscale mask") }
guard let mask = CGImage(maskWidth: cg.width, height: cg.height, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: cg.width, provider: provider, decode: nil, shouldInterpolate: true) else { fatalError("Cannot create alpha mask") }
let colorSpace = CGColorSpaceCreateDeviceRGB()
guard let white = CGContext(data: nil, width: cg.width, height: cg.height, bitsPerComponent: 8, bytesPerRow: cg.width * 4, space: colorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { fatalError("Cannot create output bitmap") }
white.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
white.fill(CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
guard let opaqueWhite = white.makeImage(), let alphaImage = opaqueWhite.masking(mask) else { fatalError("Cannot apply mask") }
let rep = NSBitmapImageRep(cgImage: alphaImage)
guard let data = rep.representation(using: .png, properties: [:]) else { fatalError("Cannot encode PNG") }
try data.write(to: outputURL)
print("Alpha PNG created: \(alphaImage.width)x\(alphaImage.height), alphaInfo=\(alphaImage.alphaInfo.rawValue)")
