//
//  extract_text.swift
//  Tools/usccb
//
//  Extracts the text of a USCCB Liturgical Calendar PDF in reading order.
//
//  PDFKit's plain `string` sometimes returns a page's text out of order (a day's
//  color can land several lines below its title), so this reads each line
//  fragment with its position and rebuilds the page top to bottom, left to right.
//
//  Usage: swift extract_text.swift 2029cal.pdf [2030cal.pdf ...]
//  Writes 2029cal.txt next to each PDF.
//

import Foundation
import PDFKit

for path in CommandLine.arguments.dropFirst() {
    guard let document = PDFDocument(url: URL(fileURLWithPath: path)) else {
        FileHandle.standardError.write(Data("Could not open \(path)\n".utf8))
        continue
    }
    var output = ""
    for index in 0..<document.pageCount {
        guard let page = document.page(at: index),
              let everything = page.selection(for: page.bounds(for: .mediaBox)) else { continue }

        // Group fragments that share a baseline, then read each row left to right.
        var rows: [(y: CGFloat, items: [(x: CGFloat, text: String)])] = []
        for line in everything.selectionsByLine() {
            guard let text = line.string?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else { continue }
            let bounds = line.bounds(for: page)
            if let row = rows.firstIndex(where: { abs($0.y - bounds.midY) < 3.5 }) {
                rows[row].items.append((bounds.minX, text))
            } else {
                rows.append((bounds.midY, [(bounds.minX, text)]))
            }
        }
        rows.sort { $0.y > $1.y }

        output += "\n=== PAGE \(index + 1) ===\n"
        for row in rows {
            output += row.items.sorted { $0.x < $1.x }.map(\.text).joined(separator: " ") + "\n"
        }
    }
    let destination = (path as NSString).deletingPathExtension + ".txt"
    try output.write(toFile: destination, atomically: true, encoding: .utf8)
    print("Wrote \(destination)")
}
