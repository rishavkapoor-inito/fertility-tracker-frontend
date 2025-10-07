//
//  TestModel.swift
//  fertilityTracker
//
//  Created by User on 29/09/25.
//


import Foundation

enum FertilityRating: String, Codable {
    case low, high, peak
}

struct TestModel: Codable, Identifiable {
    let id: Int
    let user_id: Int
    let status: String
    let fertility_rating: FertilityRating?
    let results: [String: Double]?
    let description: String?
    let result_created_at: String?
    let created_at: String
    let is_relevant: Bool
}

