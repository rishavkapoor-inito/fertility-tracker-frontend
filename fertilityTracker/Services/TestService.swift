//
//  TestService.swift
//  fertilityTracker
//
//  Created by User on 29/09/25.
//


import Foundation
import Combine
import UIKit

final class TestService {
    static let shared = TestService()
    private init() {}

    func startTest(with image: UIImage) -> AnyPublisher<StartTestResponse, APIError> {
        return APIClient.shared.uploadImage(endpoint: "/api/tests/start", image: image)
    }

    func fetchTest(id: Int) -> AnyPublisher<TestModel, APIError> {
        return APIClient.shared.request("/api/tests/\(id)")
    }

    func listTests() -> AnyPublisher<[TestModel], APIError> {
        return APIClient.shared.request("/api/tests")
    }
}

