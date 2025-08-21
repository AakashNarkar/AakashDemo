//
//  PortfolioSummaryTests.swift
//  AakashDemo
//
//  Created by Aakash Narkar on 22/08/25.
//

import XCTest
@testable import AakashDemo

class PortfolioSummaryTests: XCTestCase {
    
    func testPortfolioSummaryInitialization() {
        // Given
        let currentValue = 1000.0
        let totalInvestment = 900.0
        let totalPnl = 100.0
        let todaysPnl = 50.0
        
        // When
        let summary = PortfolioSummary(
            currentValue: currentValue,
            totalInvestment: totalInvestment,
            totalPnl: totalPnl,
            todaysPnl: todaysPnl
        )
        
        // Then
        XCTAssertEqual(summary.currentValue, currentValue, accuracy: 0.001)
        XCTAssertEqual(summary.totalInvestment, totalInvestment, accuracy: 0.001)
        XCTAssertEqual(summary.totalPnl, totalPnl, accuracy: 0.001)
        XCTAssertEqual(summary.todaysPnl, todaysPnl, accuracy: 0.001)
    }
    
    func testTotalPnlPercentageCalculation() {
        // Given
        let summary = PortfolioSummary(
            currentValue: 1100.0,
            totalInvestment: 1000.0,
            totalPnl: 100.0,
            todaysPnl: 50.0
        )
        
        // When
        let percentage = summary.totalPnlPercentage
        
        // Then
        XCTAssertEqual(percentage, 10.0, accuracy: 0.001) // (100/1000)*100 = 10%
    }
    
    func testTotalPnlPercentageWithZeroInvestment() {
        // Given
        let summary = PortfolioSummary(
            currentValue: 1000.0,
            totalInvestment: 0.0,
            totalPnl: 1000.0,
            todaysPnl: 50.0
        )
        
        // When
        let percentage = summary.totalPnlPercentage
        
        // Then
        XCTAssertEqual(percentage, 0.0, accuracy: 0.001)
    }
    
    func testTotalPnlPercentageWithNegativeInvestment() {
        // Given
        let summary = PortfolioSummary(
            currentValue: 500.0,
            totalInvestment: 1000.0,
            totalPnl: -500.0,
            todaysPnl: -50.0
        )
        
        // When
        let percentage = summary.totalPnlPercentage
        
        // Then
        XCTAssertEqual(percentage, -50.0, accuracy: 0.001) // (-500/1000)*100 = -50%
    }
    
    func testTotalPnlPercentageWithNegativeValues() {
        // Given
        let summary = PortfolioSummary(
            currentValue: 800.0,
            totalInvestment: 1000.0,
            totalPnl: -200.0,
            todaysPnl: -50.0
        )
        
        // When
        let percentage = summary.totalPnlPercentage
        
        // Then
        XCTAssertEqual(percentage, -20.0, accuracy: 0.001) // (-200/1000)*100 = -20%
    }
}
