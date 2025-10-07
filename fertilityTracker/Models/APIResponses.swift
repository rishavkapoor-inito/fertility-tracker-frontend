//
//  APIResponses.swift
//  fertilityTracker
//
//  Created by User on 26/09/25.
//

import Foundation

struct AuthResponse: Codable {
    let accessToken: String
    let refreshToken: String
    let access_expires_at: Date
}

struct StartTestResponse: Codable {
    let testId: Int
}

struct TestResponse: Codable {
    let test: TestModel
}

struct EmptyResponse: Decodable {}




