/*
 * @file MIAtlasTable.swift
 * @description Define MIAtlasTable class
 * @par Copyright
 *   Copyright (C) 2026 Steel Wheels Project
 */

#if os(OSX)

import MultiDataKit
import MultiUIKit
import AppKit
import Foundation

public class MIAtlasTable
{
        public static let MaxAsciiCode: UInt8           = 128
        public static let tableRowNum                   = 16
        public static let tableColumnNum                = Int(MaxAsciiCode) / tableRowNum

        public struct Glyph {
                public let positionInTable: CGPoint

                public init(positionInTable pos: CGPoint) {
                        self.positionInTable = pos
                }
        }

        public struct FontAtlas {
                public let      nsImage:        MIImage
                public let      cgImage:        CGImage
                public let      glyphs:         Array<Glyph>
                public let      cellSize:       CGSize

                public init(nsImage: MIImage, cgImage: CGImage, glyphs: Array<Glyph>, cellSize: CGSize) {
                        self.nsImage  = nsImage
                        self.cgImage  = cgImage
                        self.glyphs   = glyphs
                        self.cellSize = cellSize
                }

                public func glyph(for code: UInt8) -> Glyph {
                        if code < MaxAsciiCode {
                                let idx = Int(min(code, MaxAsciiCode))
                                return self.glyphs[idx]
                        } else {
                                return self.glyphs[0]
                        }
                }
        }

        public init() {
                
        }

        public func allocateFontAtlas(font: MIFont) throws -> FontAtlas {
                let cellsize    = MIAtlasTable.atlasCellSize(for: font)
                let tablewidth  = cellsize.width  * CGFloat(MIAtlasTable.tableColumnNum)
                let tableheight = cellsize.height * CGFloat(MIAtlasTable.tableRowNum)

                guard let bitmapRep = NSBitmapImageRep(
                    bitmapDataPlanes: nil,
                    pixelsWide: Int(tablewidth),
                    pixelsHigh: Int(tableheight),
                    bitsPerSample: 8,
                    samplesPerPixel: 4,
                    hasAlpha: true,
                    isPlanar: false,
                    colorSpaceName: .deviceRGB,
                    bytesPerRow: 0,
                    bitsPerPixel: 0
                ) else {
                        NSLog("[Error] Failed to allocate bitmap")
                        throw MIGraphicsError.nullObject
                }

                bitmapRep.size = CGSize(width: tablewidth, height: tableheight)

                guard let context = NSGraphicsContext(bitmapImageRep: bitmapRep) else {
                        NSLog("[Error] Failed to create graphics context")
                        throw MIGraphicsError.nullObject
                }

                NSGraphicsContext.saveGraphicsState()
                NSGraphicsContext.current = context

                let tablerect = CGRect(
                        origin: .zero,
                        size: CGSize(
                                width: tablewidth,
                                height: tableheight
                        )
                )

                clearRect(table: tablerect)

                var glyphs: Array<Glyph> = []
                for code in 0..<MIAtlasTable.MaxAsciiCode {
                        let colidx = Int(code) % MIAtlasTable.tableColumnNum
                        let rowidx = Int(code) / MIAtlasTable.tableColumnNum

                        let xpos = CGFloat(colidx) * cellsize.width
                        let ypos = CGFloat(rowidx) * cellsize.height

                        let glyph = Glyph(positionInTable: CGPoint(x: xpos, y: ypos))
                        glyphs.append(glyph)
                }

                NSGraphicsContext.restoreGraphicsState()

                let image = NSImage(
                    size: CGSize(
                        width: tablewidth,
                        height: tableheight
                    )
                )

                image.addRepresentation(bitmapRep)

                guard let cgImage = bitmapRep.cgImage else {
                        NSLog("[Error] Failed to create CGImage")
                        throw MIGraphicsError.nullObject
                }

                return FontAtlas(
                    nsImage:    image,
                    cgImage:    cgImage,
                    glyphs:     glyphs,
                    cellSize:   cellsize
                )
        }

        /* A Swift implementation for macOS to find the maximum glyph size
         * among all ASCII characters supported by an NSFont
         */
        private static func atlasCellSize(for font: MIFont) -> CGSize {
                var maxbounds: CGRect = CGRect.zero
                let ctfont = font as CTFont

                for code in 0..<256 {
                        guard let scalar = UnicodeScalar(code) else {
                                continue
                        }

                        let char = UniChar(scalar.value)
                        var glyph: CGGlyph = 0

                        if CTFontGetGlyphsForCharacters(ctfont, [char], &glyph, 1) {
                                let rect = CTFontGetBoundingRectsForGlyphs(
                                        ctfont, .default, [glyph], nil, 1)
                                maxbounds = maxbounds.union(rect)
                        }
                }
                let width  = ceil(maxbounds.width)
                let height = ceil(font.ascender - font.descender + font.leading)
                return CGSize(width: width, height: height)
        }

        private func clearRect(table rect: CGRect) {
                #if os(OSX)
                        let rrect: NSRect = rect
                        MIColor.clear.setFill()
                        rrect.fill()
                #else
                        UIColor.clear.setFill()
                        UIRectFill(
                                CGRect(x: 0, y: 0, width: rect.width, height: rect.height
                        )
                )
                #endif
        }
}
#endif // os(OSX)
