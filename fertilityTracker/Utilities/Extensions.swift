//
//  Extensions.swift
//  fertilityTracker
//
//  Created by User on 27/09/25.
//


import Foundation
import Combine

extension String {
    var isValidEmail: Bool {
        let regex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: self)
    }
}

extension URLSession {
    func uploadTaskPublisher(for request: URLRequest, from body: Data) -> AnyPublisher<(Data, URLResponse), URLError> {
        return Future { promise in
            let task = self.uploadTask(with: request, from: body) { data, response, error in
                if let error = error as? URLError { promise(.failure(error)); return }
                if let data = data, let response = response {
                    promise(.success((data, response)))
                } else {
                    promise(.failure(URLError(.unknown)))
                }
            }
            task.resume()
        }
        .eraseToAnyPublisher()
    }
}


extension Notification.Name {
    static let userDidLogout = Notification.Name("userDidLogout")
}

