//
//  MockAPIService.swift
//  AakashDemo
//
//  Created by Aakash Narkar on 22/08/25.
//

import Foundation
@testable import AakashDemo

class MockAPIService: APIServiceProtocol {
    var shouldSucceed = true
    var mockResponse: Any?
    var error: Error = NetworkError.noData
    
    func fetchHoldings<T: Codable>(completion: @escaping (Result<T, Error>) -> Void) {
        if shouldSucceed, let response = mockResponse as? T {
            completion(.success(response))
        } else {
            completion(.failure(error))
        }
    }
}
