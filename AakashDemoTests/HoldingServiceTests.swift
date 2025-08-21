//
//  HoldingServiceTests.swift
//  AakashDemo
//
//  Created by Aakash Narkar on 22/08/25.
//

import XCTest
@testable import AakashDemo

class HoldingServiceTests: XCTestCase {
    
    var holdingService: HoldingService!
    var mockAPIService: MockAPIService!
    
    override func setUp() {
        super.setUp()
        mockAPIService = MockAPIService()
        holdingService = HoldingService(apiService: mockAPIService)
    }
    
    override func tearDown() {
        holdingService = nil
        mockAPIService = nil
        super.tearDown()
    }
    
    func testFetchHoldingsSuccess() {
        // Given
        let expectation = self.expectation(description: "Fetch holdings success")
        let mockResponse = HoldingsResponse(data: DataClass(userHolding: [
            UserHolding(symbol: "TEST", quantity: 10, ltp: 100.0, avgPrice: 90.0, close: 95.0)
        ]))
        
        mockAPIService.mockResponse = mockResponse
        mockAPIService.shouldSucceed = true
        
        var result: Result<HoldingsResponse, Error>?
        
        // When
        holdingService.fetchHoldings { response in
            result = response
            expectation.fulfill()
        }
        
        // Then
        waitForExpectations(timeout: 1)
        XCTAssertNotNil(result)
        
        if case .success(let response) = result {
            XCTAssertEqual(response.data.userHolding.count, 1)
            XCTAssertEqual(response.data.userHolding.first?.symbol, "TEST")
        } else {
            XCTFail("Expected success but got failure")
        }
    }
    
    func testFetchHoldingsFailure() {
        // Given
        let expectation = self.expectation(description: "Fetch holdings failure")
        mockAPIService.shouldSucceed = false
        mockAPIService.error = NetworkError.noData
        
        var result: Result<HoldingsResponse, Error>?
        
        // When
        holdingService.fetchHoldings { response in
            result = response
            expectation.fulfill()
        }
        
        // Then
        waitForExpectations(timeout: 1)
        XCTAssertNotNil(result)
        
        if case .failure(let error) = result {
            XCTAssertTrue(error is NetworkError)
        } else {
            XCTFail("Expected failure but got success")
        }
    }
}
