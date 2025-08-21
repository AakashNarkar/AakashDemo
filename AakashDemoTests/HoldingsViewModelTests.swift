//
//  HoldingsViewModelTests.swift
//  AakashDemo
//
//  Created by Aakash Narkar on 22/08/25.
//

import XCTest
@testable import AakashDemo

class HoldingsViewModelTests: XCTestCase {
    
    var viewModel: HoldingsViewModel!
    var mockHoldingService: MockHoldingService!
    
    override func setUp() {
        super.setUp()
        mockHoldingService = MockHoldingService()
        viewModel = HoldingsViewModel(holdingService: mockHoldingService)
    }
    
    override func tearDown() {
        viewModel = nil
        mockHoldingService = nil
        super.tearDown()
    }
    
    func testFetchHoldingsSuccess() {
        // Given
        let expectation = self.expectation(description: "Fetch holdings success")
        let mockHoldings = [
            UserHolding(symbol: "TEST1", quantity: 10, ltp: 100.0, avgPrice: 90.0, close: 95.0),
            UserHolding(symbol: "TEST2", quantity: 5, ltp: 200.0, avgPrice: 180.0, close: 190.0)
        ]
        
        mockHoldingService.mockResponse = HoldingsResponse(data: DataClass(userHolding: mockHoldings))
        mockHoldingService.shouldSucceed = true
        
        viewModel.onUpdate = {
            expectation.fulfill()
        }
        
        // When
        viewModel.fetchHoldings()
        
        // Then
        waitForExpectations(timeout: 1)
        XCTAssertEqual(viewModel.holdings.count, 2)
        XCTAssertEqual(viewModel.holdings.first?.symbol, "TEST1")
        XCTAssertEqual(viewModel.portfolioSummary.currentValue, 2000.0, accuracy: 0.001)
    }
    
    func testPortfolioSummaryCalculation() {
        // Given
        let expectation = self.expectation(description: "Portfolio summary calculation")
        let mockHoldings = [
            UserHolding(symbol: "TEST1", quantity: 10, ltp: 100.0, avgPrice: 90.0, close: 95.0),
            UserHolding(symbol: "TEST2", quantity: 5, ltp: 200.0, avgPrice: 180.0, close: 190.0)
        ]
        
        mockHoldingService.mockResponse = HoldingsResponse(data: DataClass(userHolding: mockHoldings))
        mockHoldingService.shouldSucceed = true
        
        viewModel.onUpdate = {
            expectation.fulfill()
        }
        
        // When - Fetch holdings which triggers portfolio calculation
        viewModel.fetchHoldings()
        
        // Then
        waitForExpectations(timeout: 1)
        let summary = viewModel.portfolioSummary
        
        // Expected calculations with explicit Double types:
        let expectedCurrentValue: Double = (10.0 * 100.0) + (5.0 * 200.0) // 1000 + 1000 = 2000
        let expectedTotalInvestment: Double = (10.0 * 90.0) + (5.0 * 180.0) // 900 + 900 = 1800
        let expectedTotalPnl: Double = expectedCurrentValue - expectedTotalInvestment // 2000 - 1800 = 200
        let expectedTodaysPnl: Double = (10.0 * (95.0 - 100.0)) + (5.0 * (190.0 - 200.0)) // -50 + -50 = -100
        
        XCTAssertEqual(summary.currentValue, expectedCurrentValue, accuracy: 0.001)
        XCTAssertEqual(summary.totalInvestment, expectedTotalInvestment, accuracy: 0.001)
        XCTAssertEqual(summary.totalPnl, expectedTotalPnl, accuracy: 0.001)
        XCTAssertEqual(summary.todaysPnl, expectedTodaysPnl, accuracy: 0.001)
    }
    
    func testPortfolioSummaryWithEmptyHoldings() {
        // Given
        let expectation = self.expectation(description: "Portfolio summary with empty holdings")
        let mockHoldings: [UserHolding] = []
        
        mockHoldingService.mockResponse = HoldingsResponse(data: DataClass(userHolding: mockHoldings))
        mockHoldingService.shouldSucceed = true
        
        viewModel.onUpdate = {
            expectation.fulfill()
        }
        
        // When
        viewModel.fetchHoldings()
        
        // Then
        waitForExpectations(timeout: 1)
        let summary = viewModel.portfolioSummary
        
        XCTAssertEqual(summary.currentValue, 0.0, accuracy: 0.001)
        XCTAssertEqual(summary.totalInvestment, 0.0, accuracy: 0.001)
        XCTAssertEqual(summary.totalPnl, 0.0, accuracy: 0.001)
        XCTAssertEqual(summary.todaysPnl, 0.0, accuracy: 0.001)
    }
    
    func testPortfolioSummaryWithSingleHolding() {
        // Given
        let expectation = self.expectation(description: "Portfolio summary with single holding")
        let mockHoldings = [
            UserHolding(symbol: "TEST", quantity: 100, ltp: 50.0, avgPrice: 45.0, close: 48.0)
        ]
        
        mockHoldingService.mockResponse = HoldingsResponse(data: DataClass(userHolding: mockHoldings))
        mockHoldingService.shouldSucceed = true
        
        viewModel.onUpdate = {
            expectation.fulfill()
        }
        
        // When
        viewModel.fetchHoldings()
        
        // Then
        waitForExpectations(timeout: 1)
        let summary = viewModel.portfolioSummary
        
        let expectedCurrentValue: Double = 100.0 * 50.0 // 5000
        let expectedTotalInvestment: Double = 100.0 * 45.0 // 4500
        let expectedTotalPnl: Double = 5000.0 - 4500.0 // 500
        let expectedTodaysPnl: Double = 100.0 * (48.0 - 50.0) // -200
        
        XCTAssertEqual(summary.currentValue, expectedCurrentValue, accuracy: 0.001)
        XCTAssertEqual(summary.totalInvestment, expectedTotalInvestment, accuracy: 0.001)
        XCTAssertEqual(summary.totalPnl, expectedTotalPnl, accuracy: 0.001)
        XCTAssertEqual(summary.todaysPnl, expectedTodaysPnl, accuracy: 0.001)
    }
    
    func testToggleExpandedState() {
        // Given
        let initialState = viewModel.isExpanded
        
        // When
        viewModel.toggleExpandedState()
        
        // Then
        XCTAssertNotEqual(viewModel.isExpanded, initialState)
        
        // When - Toggle again
        viewModel.toggleExpandedState()
        
        // Then - Should return to original state
        XCTAssertEqual(viewModel.isExpanded, initialState)
    }
    
    func testFetchHoldingsFailureWithCache() {
        // Given
        let expectation = self.expectation(description: "Fetch holdings failure with cache")
        let cachedHoldings = [
            UserHolding(symbol: "CACHED", quantity: 100, ltp: 50.0, avgPrice: 45.0, close: 48.0)
        ]
        
        // Save to cache first
        do {
            let data = try JSONEncoder().encode(cachedHoldings)
            DatabaseManager.shared.saveData(key: Constant.dbKey, list: data)
        } catch {
            XCTFail("Failed to save cache: \(error)")
        }
        
        mockHoldingService.shouldSucceed = false
        mockHoldingService.error = NetworkError.noData
        
        viewModel.onUpdate = {
            expectation.fulfill()
        }
        
        // When
        viewModel.fetchHoldings()
        
        // Then
        waitForExpectations(timeout: 1)
        XCTAssertEqual(viewModel.holdings.count, 1)
        XCTAssertEqual(viewModel.holdings.first?.symbol, "CACHED")
    }
    
    func testFetchHoldingsFailureWithoutCache() {
        // Given
        let expectation = self.expectation(description: "Fetch holdings failure without cache")
        
        // Use a unique key that definitely doesn't exist in cache
        let uniqueKey = "NON_EXISTENT_KEY_\(UUID().uuidString)"
        
        // Temporarily replace the constant
        let originalKey = Constant.dbKey
        Constant.dbKey = uniqueKey // Make sure Constant.dbKey is var, not let
        
        defer {
            // Restore original key after test
            Constant.dbKey = originalKey
        }
        
        mockHoldingService.shouldSucceed = false
        mockHoldingService.error = NetworkError.noData
        
        var errorReceived: Error?
        viewModel.onError = { error in
            errorReceived = error
            expectation.fulfill()
        }
        
        // When
        viewModel.fetchHoldings()
        
        // Then
        waitForExpectations(timeout: 1)
        XCTAssertNotNil(errorReceived)
        XCTAssertTrue(viewModel.holdings.isEmpty)
        
        // Restore key
        Constant.dbKey = originalKey
    }
}
