//
//  ExportService.swift
//  LeafNotes
//
//  Service for exporting notes to various formats
//

import Foundation
import SwiftUI
import PDFKit

class ExportService {
    static let shared = ExportService()

    private init() {}

    // MARK: - Markdown Export

    func exportToMarkdown(_ note: Note) -> String {
        var markdown = ""

        // Title
        markdown += "# \(note.title)\n\n"

        // Metadata
        markdown += "---\n"
        markdown += "Created: \(note.timestamp.formatted(date: .long, time: .shortened))\n"
        if !note.tags.isEmpty {
            markdown += "Tags: \(note.tags.map { "#\($0)" }.joined(separator: ", "))\n"
        }
        if note.isPinned {
            markdown += "Pinned: Yes\n"
        }
        markdown += "---\n\n"

        // Content
        markdown += note.content
        markdown += "\n\n"

        // Footer
        markdown += "---\n"
        markdown += "*Exported from LeafNotes*\n"

        return markdown
    }

    func exportMultipleToMarkdown(_ notes: [Note]) -> String {
        var markdown = "# Exported Notes\n\n"
        markdown += "Exported on: \(Date().formatted(date: .long, time: .shortened))\n\n"
        markdown += "---\n\n"

        for (index, note) in notes.enumerated() {
            markdown += "## \(index + 1). \(note.title)\n\n"
            markdown += note.content
            markdown += "\n\n"
            if !note.tags.isEmpty {
                markdown += "**Tags:** \(note.tags.map { "#\($0)" }.joined(separator: ", "))\n"
            }
            markdown += "**Created:** \(note.timestamp.formatted(date: .abbreviated, time: .shortened))\n\n"
            markdown += "---\n\n"
        }

        markdown += "*Exported from LeafNotes*\n"

        return markdown
    }

    // MARK: - PDF Export

    @MainActor
    func exportToPDF(_ note: Note) -> Data? {
        // Create a PDF document
        let pdfMetaData = [
            kCGPDFContextCreator: "LeafNotes",
            kCGPDFContextTitle: note.title,
            kCGPDFContextAuthor: "LeafNotes User"
        ]

        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]

        // Page size (US Letter)
        let pageWidth = 8.5 * 72.0
        let pageHeight = 11 * 72.0
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)

        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)

        let data = renderer.pdfData { context in
            context.beginPage()

            let margin: CGFloat = 40
            var yPosition: CGFloat = margin

            // Title
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 28, weight: .bold),
                .foregroundColor: UIColor(Color(hex: "283618"))
            ]
            let titleString = note.title
            let titleSize = titleString.boundingRect(
                with: CGSize(width: pageWidth - 2 * margin, height: .infinity),
                options: [.usesLineFragmentOrigin],
                attributes: titleAttributes,
                context: nil
            ).size
            titleString.draw(in: CGRect(x: margin, y: yPosition, width: pageWidth - 2 * margin, height: titleSize.height), withAttributes: titleAttributes)
            yPosition += titleSize.height + 20

            // Metadata
            let metadataAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 12, weight: .regular),
                .foregroundColor: UIColor.gray
            ]
            let dateString = "Created: \(note.timestamp.formatted(date: .long, time: .shortened))"
            dateString.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: metadataAttributes)
            yPosition += 20

            if !note.tags.isEmpty {
                let tagsString = "Tags: \(note.tags.map { "#\($0)" }.joined(separator: ", "))"
                tagsString.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: metadataAttributes)
                yPosition += 20
            }

            // Divider
            yPosition += 10
            let dividerPath = UIBezierPath()
            dividerPath.move(to: CGPoint(x: margin, y: yPosition))
            dividerPath.addLine(to: CGPoint(x: pageWidth - margin, y: yPosition))
            UIColor.lightGray.setStroke()
            dividerPath.lineWidth = 0.5
            dividerPath.stroke()
            yPosition += 20

            // Content
            let contentAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 14, weight: .regular),
                .foregroundColor: UIColor(Color(hex: "283618"))
            ]
            let contentSize = note.content.boundingRect(
                with: CGSize(width: pageWidth - 2 * margin, height: .infinity),
                options: [.usesLineFragmentOrigin],
                attributes: contentAttributes,
                context: nil
            ).size
            note.content.draw(in: CGRect(x: margin, y: yPosition, width: pageWidth - 2 * margin, height: contentSize.height), withAttributes: contentAttributes)
            yPosition += contentSize.height + 30

            // Footer
            let footerAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 10, weight: .regular),
                .foregroundColor: UIColor.lightGray
            ]
            let footerString = "Exported from LeafNotes"
            footerString.draw(at: CGPoint(x: margin, y: pageHeight - 40), withAttributes: footerAttributes)
        }

        return data
    }

    // MARK: - Plain Text Export

    func exportToPlainText(_ note: Note) -> String {
        var text = ""

        text += "\(note.title)\n"
        text += String(repeating: "=", count: note.title.count) + "\n\n"
        text += "Created: \(note.timestamp.formatted(date: .long, time: .shortened))\n"
        if !note.tags.isEmpty {
            text += "Tags: \(note.tags.map { "#\($0)" }.joined(separator: ", "))\n"
        }
        text += "\n"
        text += note.content
        text += "\n\n"
        text += "---\n"
        text += "Exported from LeafNotes\n"

        return text
    }

    // MARK: - Share Helpers

    func saveToFile(_ content: String, fileName: String, fileExtension: String) -> URL? {
        let tempDirectory = FileManager.default.temporaryDirectory
        let fileURL = tempDirectory.appendingPathComponent("\(fileName).\(fileExtension)")

        do {
            try content.write(to: fileURL, atomically: true, encoding: .utf8)
            return fileURL
        } catch {
            print("Error saving file: \(error.localizedDescription)")
            return nil
        }
    }

    func savePDFToFile(_ data: Data, fileName: String) -> URL? {
        let tempDirectory = FileManager.default.temporaryDirectory
        let fileURL = tempDirectory.appendingPathComponent("\(fileName).pdf")

        do {
            try data.write(to: fileURL)
            return fileURL
        } catch {
            print("Error saving PDF: \(error.localizedDescription)")
            return nil
        }
    }
}
