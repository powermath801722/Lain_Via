//
//  pdf_text.swift
//  Tools/saints
//
//  Writes the plain text of a PDF (the Roman Martyrology) next to it.
//  Usage: swift pdf_text.swift /tmp/saints_dl/rm/rm.pdf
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
        output += (document.page(at: index)?.string ?? "") + "\n\u{0C}\n"
    }
    let out = URL(fileURLWithPath: path).deletingPathExtension().appendingPathExtension("txt")
    try output.write(to: out, atomically: true, encoding: .utf8)
    print("wrote", out.path)
}
