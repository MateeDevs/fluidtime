import AppKit
@testable import FluidtimeCore
import Testing

@MainActor
struct MenuBarIconTests {
    @Test func `active icon contains A separate visible dot`() throws {
        let image = MenuBarIcon.active
        let data = try #require(image.tiffRepresentation)
        let bitmap = try #require(NSBitmapImageRep(data: data))
        let scale = Double(bitmap.pixelsWide) / image.size.width
        let dot = try #require(bitmap.colorAt(x: Int(21 * scale), y: Int(9 * scale)))
        let gap = try #require(bitmap.colorAt(x: Int(18 * scale), y: Int(9 * scale)))

        #expect(image.isTemplate)
        #expect(image.size.width > MenuBarIcon.clock.size.width)
        #expect(dot.alphaComponent > 0.8)
        #expect(gap.alphaComponent < 0.1)
    }

    @Test(arguments: [false, true])
    func `project dot preserves its color in one cached composite image`(_ isDark: Bool) throws {
        let image = MenuBarIcon.active(projectHex: "#FF0000", isDark: isDark)
        #expect(image === MenuBarIcon.active(projectHex: "#FF0000", isDark: isDark))
        #expect(!image.isTemplate)
        #expect(image.size == MenuBarIcon.active.size)
        let data = try #require(image.tiffRepresentation)
        let bitmap = try #require(NSBitmapImageRep(data: data))
        let scale = Double(bitmap.pixelsWide) / image.size.width
        let rgb = try #require(bitmap.converting(to: .sRGB, renderingIntent: .relativeColorimetric))
        var pixel = Array(repeating: 0, count: rgb.samplesPerPixel)
        rgb.getPixel(&pixel, atX: Int(21 * scale), y: Int(9 * scale))
        let maximum = (1 << rgb.bitsPerSample) - 1
        #expect(pixel[0] > maximum * 9 / 10)
        #expect(pixel[1] < maximum / 10)
        #expect(pixel[2] < maximum / 10)
        #expect(MenuBarIcon.active(projectHex: "invalid", isDark: isDark) === MenuBarIcon.active)
        #expect(MenuBarIcon.active(projectHex: nil, isDark: isDark) === MenuBarIcon.active)
    }
}
