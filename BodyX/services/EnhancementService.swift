//
//  EnhancementService.swift
//  BodyX
//
//  Created by sagie reder on 6/10/25.
//

import UIKit

final class EnhancementService {
    private let baseURL: String
    private let session: URLSession
    
    init(
        baseURL: String = "http://192.168.86.28:3000",
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL
        self.session = session
    }
    
    func enhance(
        image: UIImage,
        type: EnhancementType,
        level: EnhancementLevel
    ) async throws -> UIImage {
        
        let endpoint = "\(baseURL)/enhance?type=\(type.rawValue)&level=\(level.rawValue)"
        guard let url = URL(string: endpoint) else {
            throw EnhancementError.processingFailed("Invalid URL")
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = UUID().uuidString
        let paramName = "file"
        let fileName = "photo"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var data = Data()
        data.append("\r\n--\(boundary)\r\n".data(using: .utf8)!)
        data.append("Content-Disposition: form-data; name=\"\(paramName)\"; filename=\"\(fileName)\"\r\n".data(using: .utf8)!)
        data.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        data.append(image.jpegData(compressionQuality: 0.56)!)
        data.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        
        do {
            let (data, response) = try await session.upload(for: request, from: data)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw EnhancementError.processingFailed("Invalid response")
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                throw EnhancementError.networkError
            }
            
            if let contentType = httpResponse.value(forHTTPHeaderField: "Content-Type"),
               !contentType.hasPrefix("image/") {
                throw EnhancementError.processingFailed("Invalid content type")
            }

            guard let resultImage = UIImage(data: data) else {
                throw EnhancementError.processingFailed("Failed to decode image")
            }

            return resultImage
        } catch let error as EnhancementError {
            throw error
        } catch {
            throw EnhancementError.networkError
        }
    }
}

enum EnhancementError: LocalizedError {
    case noImage
    case processingFailed(String)
    case networkError
    case noResultToSave
    case photoSaveFailed
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .noImage:
            return "Please select an image first"
        case .processingFailed(let message):
            return "Processing failed: \(message)"
        case .networkError:
            return "Network connection error. Please try again."
        case .noResultToSave:
            return "No result available to save"
        case .photoSaveFailed:
            return "Failed to save photo to library"
        case .unknown(let message):
            return message
        }
    }
}

enum ImageSource {
    case camera
    case photoLibrary
}
