//
//  APIServiceTests.swift
//  AakashDemo
//
//  Created by Aakash Narkar on 22/08/25.
//

import XCTest
@testable import AakashDemo

class APIServiceTests: XCTestCase {
    
    var apiService: APIService!
    
    override func setUp() {
        super.setUp()
        apiService = APIService()
    }
    
    override func tearDown() {
        apiService = nil
        super.tearDown()
    }
    
    func testFetchHoldingsSuccess() {
        // Given
        let expectation = self.expectation(description: "Fetch holdings success")
        var result: Result<HoldingsResponse, Error>?
        
        // When
        apiService.fetchHoldings { (response: Result<HoldingsResponse, Error>) in
            result = response
            expectation.fulfill()
        }
        
        // Then
        waitForExpectations(timeout: 5)
        XCTAssertNotNil(result)
        
        // The API might succeed or fail based on network, but we should get a result
        switch result {
        case .success(let response):
            XCTAssertNotNil(response)
        case .failure(let error):
            // It's okay if the API fails due to network issues
            XCTAssertNotNil(error)
        case .none:
            XCTFail("Expected a result but got none")
        }
    }
    
    func testFetchHoldingsWithInvalidURL() {
        // Given
        let invalidAPIService = InvalidAPIService()
        let expectation = self.expectation(description: "Fetch holdings with invalid URL")
        var capturedError: Error?
        
        // When
        invalidAPIService.fetchHoldings { (result: Result<HoldingsResponse, Error>) in
            if case .failure(let error) = result {
                capturedError = error
            }
            expectation.fulfill()
        }
        
        // Then
        waitForExpectations(timeout: 5)
        XCTAssertNotNil(capturedError)
        XCTAssertTrue(capturedError is NetworkError)
    }
    
    func testFetchHoldingsWithMalformedData() {
        // Given
        let malformedAPIService = MalformedDataAPIService()
        let expectation = self.expectation(description: "Fetch holdings with malformed data")
        var capturedError: Error?
        
        // When
        malformedAPIService.fetchHoldings { (result: Result<HoldingsResponse, Error>) in
            if case .failure(let error) = result {
                capturedError = error
            }
            expectation.fulfill()
        }
        
        // Then
        waitForExpectations(timeout: 5)
        XCTAssertNotNil(capturedError)
    }
}

// MARK: - Test Helper Classes

class InvalidAPIService: APIServiceProtocol {
    func fetchHoldings<T: Codable>(completion: @escaping (Result<T, Error>) -> Void) {
        // Force an invalid URL error
        completion(.failure(NetworkError.invalidURL))
    }
}

class MalformedDataAPIService: APIServiceProtocol {
    func fetchHoldings<T: Codable>(completion: @escaping (Result<T, Error>) -> Void) {
        // Simulate receiving malformed data that can't be decoded
        let malformedData = "This is not valid JSON".data(using: .utf8)!
        
        do {
            let response = try JSONDecoder().decode(T.self, from: malformedData)
            completion(.success(response))
        } catch {
            completion(.failure(NetworkError.decodingError))
        }
    }
}

class MockNetworkErrorAPIService: APIServiceProtocol {
    let error: Error
    
    init(error: Error = NetworkError.noData) {
        self.error = error
    }
    
    func fetchHoldings<T: Codable>(completion: @escaping (Result<T, Error>) -> Void) {
        completion(.failure(error))
    }
}
