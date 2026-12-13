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
        public static let tableColumnNum        = 16
        public static let tableRowNum           = Int(MIAsciiCharacter.MaxAsciiCode + 1) / tableColumnNum

        public struct GlyphInfo {
                public let character:   Character
                public let drawPoint:   CGPoint

                public init(character: Character, drawPoint dpoint: CGPoint) {
                        self.character = character
                        self.drawPoint = dpoint
                }
        }

        public struct FontAtlas {
                public let      nsImage:        MIImage
                public let      cgImage:        CGImage
                public let      glyphs:         [UInt8: GlyphInfo]
                public let      tableSize:      CGSize
                public let      cellSize:       CGSize

                public init(nsImage: MIImage, cgImage: CGImage, glyphs: [UInt8 : GlyphInfo], tableSize: CGSize, cellSize: CGSize) {
                        self.nsImage    = nsImage
                        self.cgImage    = cgImage
                        self.glyphs     = glyphs
                        self.tableSize  = tableSize
                        self.cellSize   = cellSize
                }
        }

        public init() {
                
        }

        public func allocateFontAtlas(font: MIFont) throws -> FontAtlas {
                let cellsize    = MIAtlasTable.atlasCellSize(for: font)
                let tablewidth  = cellsize.width  * CGFloat(MIAtlasTable.tableColumnNum)
                let tableheight = cellsize.height * CGFloat(MIAtlasTable.tableRowNum)
                let tablesize   = CGSize(width: tablewidth, height: tableheight)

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

                bitmapRep.size = tablesize

                guard let context = NSGraphicsContext(bitmapImageRep: bitmapRep) else {
                        NSLog("[Error] Failed to create graphics context")
                        throw MIGraphicsError.nullObject
                }

                var glyphmap: [UInt8: GlyphInfo] = [:]

                NSGraphicsContext.saveGraphicsState()
                NSGraphicsContext.current = context

                let tablerect = CGRect(origin: .zero, size: tablesize)
                clearRect(table: tablerect)

                for code in MIAsciiCharacter.MinAsciiCode ... MIAsciiCharacter.MaxAsciiCode {
                        let colidx = Int(code) % MIAtlasTable.tableColumnNum
                        let rowidx = Int(code) / MIAtlasTable.tableColumnNum

                        let xpos = CGFloat(colidx) * cellsize.width
                        let ypos = CGFloat(rowidx) * cellsize.height

                        let scalar    = UnicodeScalar(code)
                        let character = Character(scalar)

                        let glyphinfo = drawFont(
                                xPosition: xpos,
                                yPosition: ypos,
                                tableSize: tablesize,
                                cellSize: cellsize,
                                font: font,
                                character: character
                        )
                        glyphmap[code] = glyphinfo
                }

                NSGraphicsContext.restoreGraphicsState()

                let image = NSImage(size: tablesize)
                image.addRepresentation(bitmapRep)

                guard let cgImage = bitmapRep.cgImage else {
                        NSLog("[Error] Failed to create CGImage")
                        throw MIGraphicsError.nullObject
                }

                return FontAtlas(nsImage: image, cgImage: cgImage, glyphs: glyphmap, tableSize: tablesize, cellSize: cellsize)
        }

        // locked by image
        private func drawFont(xPosition xpos: CGFloat, yPosition ypos: CGFloat, tableSize tblsize: CGSize, cellSize cellsize: CGSize, font: MIFont, character char: Character) -> GlyphInfo {
                let attrs: [NSAttributedString.Key: Any] = [
                    .font: font,
                    .foregroundColor: MIColor.white
                ]

                let str  = String(char)
                let size = (str as NSString).size(withAttributes: attrs)

                let lineHeight = font.ascender - font.descender
                let drawPoint = CGPoint(
                    x: xpos + (cellsize.width - size.width) * 0.5,
                    y: ypos +
                       (cellsize.height - lineHeight) * 0.5 -
                       font.descender
                )

                (str as NSString).draw(
                    at: drawPoint,
                    withAttributes: attrs
                )

                // exchange the Y location
                let drawpoint = CGPoint(x: xpos, y: tblsize.height - (ypos + cellsize.height))
                return GlyphInfo(character: char, drawPoint: drawpoint)
        }

        /* A Swift implementation for macOS to find the maximum glyph size
         * among all ASCII characters supported by an NSFont
         */
        private static func atlasCellSize(for font: MIFont) -> CGSize {
                var maxbounds: CGRect = CGRect.zero
                let ctfont = font as CTFont

                for code in MIAsciiCharacter.MinAsciiCode ... MIAsciiCharacter.MaxAsciiCode {
                        let scalar = UnicodeScalar(code)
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
