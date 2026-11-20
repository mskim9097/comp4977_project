//
//  OCRService.swift
//  ScamShield
//
//  Reads text from a screenshot with the Vision framework.
//  Not covered in the course; kept small and SwiftUI-only (no UIKit).
//

import Foundation
import Vision

enum OCRError: LocalizedError {
    case noTextFound
    case unreadableImage

    var errorDescription: String? {
        switch self {
        case .noTextFound: String(localized: "No text was found in this image.")
        case .unreadableImage: String(localized: "This image could not be read. Try another screenshot.")
        }
    }
}

struct OCRService {

    func recognizeText(in imageData: Data) async throws -> String {
        var request = RecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.automaticallyDetectsLanguage = true

        let observations: [RecognizedTextObservation]
        do {
            observations = try await request.perform(on: imageData)
        } catch {
            throw OCRError.unreadableImage
        }
        let text = observations
            .compactMap { $0.topCandidates(1).first?.string }
            .joined(separator: "\n")

        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw OCRError.noTextFound
        }
        return text
    }
}
