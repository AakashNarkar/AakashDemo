//
//  MockHoldingService.swift
//  AakashDemo
//
//  Created by Aakash Narkar on 22/08/25.
//

import Foundation
@testable import AakashDemo

class MockHoldingService: HoldingServiceProtocol {
    var shouldSucceed = true
    var mockResponse: HoldingsResponse?
    var error: Error = NetworkError.noData
    
    func fetchHoldings(completion: @escaping (Result<HoldingsResponse, Error>) -> Void) {
        if shouldSucceed, let response = mockResponse {
            completion(.success(response))
        } else {
            completion(.failure(error))
        }
    }
}
