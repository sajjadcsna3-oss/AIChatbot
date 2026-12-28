import CoreGraphics
import Foundation
import ImageIO

private struct ImageSet: Decodable {
    struct Entry: Decodable {
        let filename: String?
    }

    let images: [Entry]
}

private enum IconError: Error {
    case unreadableImage(URL)
    case cannotCreateContext
    case cannotWriteImage(URL)
}

private func roundImage(
    source: URL,
    destination: URL,
    cornerFraction: CGFloat,
    opaqueCornerColor: CGColor? = nil
) throws {
    guard let sourceRef = CGImageSourceCreateWithURL(source as CFURL, nil),
          let image = CGImageSourceCreateImageAtIndex(sourceRef, 0, nil) else {
        throw IconError.unreadableImage(source)
    }

    let width = image.width
    let height = image.height
    let rectangle = CGRect(x: 0, y: 0, width: width, height: height)
    guard let context = CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: (opaqueCornerColor == nil
            ? CGImageAlphaInfo.premultipliedLast
            : CGImageAlphaInfo.noneSkipLast).rawValue
    ) else {
        throw IconError.cannotCreateContext
    }

    if let opaqueCornerColor {
        context.setFillColor(opaqueCornerColor)
        context.fill(rectangle)
    }

    let radius = min(CGFloat(width), CGFloat(height)) * cornerFraction
    context.addPath(CGPath(roundedRect: rectangle, cornerWidth: radius, cornerHeight: radius, transform: nil))
    context.clip()
    context.interpolationQuality = .high
    context.draw(image, in: rectangle)

    guard let roundedImage = context.makeImage(),
          let destinationRef = CGImageDestinationCreateWithURL(destination as CFURL, "public.png" as CFString, 1, nil) else {
        throw IconError.cannotWriteImage(destination)
    }
    CGImageDestinationAddImage(destinationRef, roundedImage, nil)
    guard CGImageDestinationFinalize(destinationRef) else {
        throw IconError.cannotWriteImage(destination)
    }
}

guard CommandLine.arguments.count == 3 else {
    fatalError("Usage: swift round_assets.swift <macOS Assets.xcassets> <iOS Assets.xcassets>")
}

let sourceRoot = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let targetRoot = URL(fileURLWithPath: CommandLine.arguments[2], isDirectory: true)
let names = [
    "AiIcon", "ChatIcon", "CoinIcon", "ConverterIcon", "ExportIcon", "GrammarIcon",
    "HistoryIcon", "ImageIcon", "PDFScannerIcon", "PdfIcon", "ProIcon", "RobotMark",
    "SettingsIcon", "ToolsIcon", "TranslatorIcon", "VoiceIcon"
]

do {
    for name in names {
        let sourceSet = sourceRoot.appendingPathComponent("\(name).imageset", isDirectory: true)
        let targetSet = targetRoot.appendingPathComponent("\(name).imageset", isDirectory: true)
        let contents = try Data(contentsOf: sourceSet.appendingPathComponent("Contents.json"))
        let imageSet = try JSONDecoder().decode(ImageSet.self, from: contents)
        let filenames = Set(imageSet.images.compactMap(\.filename))
        for filename in filenames {
            try roundImage(
                source: sourceSet.appendingPathComponent(filename),
                destination: targetSet.appendingPathComponent(filename),
                cornerFraction: name == "RobotMark" ? 0.225 : 0.285
            )
        }
    }

    let appSource = sourceRoot.appendingPathComponent("AppIcon.appiconset/icon-1024.png")
    let appDestination = targetRoot.appendingPathComponent("AppIcon.appiconset/AppIcon.png")
    // Icon shape
    try roundImage(
        source: appSource,
        destination: appDestination,
        cornerFraction: 0.225,
        opaqueCornerColor: CGColor(red: 0.035, green: 0.015, blue: 0.18, alpha: 1)
    )
    try Data(contentsOf: appDestination).write(
        to: targetRoot.appendingPathComponent("AppBrandIcon.imageset/icon.png"),
        options: .atomic
    )
    print("Rounded \(names.count) image sets and the iOS AppIcon")
} catch {
    fputs("Icon generation failed: \(error)\n", stderr)
    exit(1)
}
