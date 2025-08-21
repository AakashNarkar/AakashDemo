//
//  PortfolioSummary.swift
//  AakashDemo
//
//  Created by Aakash Narkar on 22/08/25.
//

struct PortfolioSummary {
    let currentValue: Double
    let totalInvestment: Double
    let totalPnl: Double
    let todaysPnl: Double
    
    var totalPnlPercentage: Double {
        guard totalInvestment > 0 else { return 0 }
        return (totalPnl / totalInvestment) * 100
    }
}
