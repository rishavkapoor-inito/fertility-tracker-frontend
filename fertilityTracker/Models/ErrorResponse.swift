//
//  ErrorResponse.swift
//  fertilityTracker
//
//  Created by User on 27/09/25.
//

import Foundation

struct ErrorResponse: Decodable {
    let error: String
}

enum APIError: Error, LocalizedError {
    case url, server(String), decoding, unknown, unauthorized
    
    var errorDescription: String? {
        switch self {
        case .url: return "Invalid URL"
        case .decoding: return "Failed to decode server response"
        case .unknown: return "Something went wrong"
        case .server(let msg): return msg
        case .unauthorized: return "Unauthorized - token expired"
        }
    }
}
