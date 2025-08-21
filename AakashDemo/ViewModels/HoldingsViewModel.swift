//
//  HoldingsViewModel.swift
//  AakashDemo
//
//  Created by Aakash Narkar on 22/08/25.
//

import Foundation

protocol HoldingsViewModelProtocol: AnyObject {
    var holdings: [UserHolding] { get }
    var portfolioSummary: PortfolioSummary { get }
    var isExpanded: Bool { get set }
    var onUpdate: (() -> Void)? { get set }
    var onError: ((Error) -> Void)? { get set }
    
    func fetchHoldings()
    func toggleExpandedState()
}

final class HoldingsViewModel: HoldingsViewModelProtocol {
    
    // MARK: - Dependencies
    private let holdingService: HoldingServiceProtocol
    
    // MARK: - State
    private(set) var holdings: [UserHolding] = []
    private(set) var portfolioSummary: PortfolioSummary = .init(currentValue: 0, totalInvestment: 0, totalPnl: 0, todaysPnl: 0)
    var isExpanded: Bool = false
    
    // MARK: - Callbacks
    var onUpdate: (() -> Void)?
    var onError: ((Error) -> Void)?
    
    // MARK: - Init
    init(holdingService: HoldingServiceProtocol) {
        self.holdingService = holdingService
    }
    
    // MARK: - Public Methods
    func fetchHoldings() {
        holdingService.fetchHoldings { [weak self] result in
            guard let self else { return }
            
            switch result {
            case .success(let response):
                self.handleSuccess(response.data.userHolding)
                
            case .failure(let error):
                self.handleFailure(error)
            }
        }
    }
    
    func toggleExpandedState() {
        isExpanded.toggle()
        onUpdate?()
    }
}

// MARK: - Private Helpers
private extension HoldingsViewModel {
    
    func handleSuccess(_ holdings: [UserHolding]) {
        self.holdings = holdings
        saveToCache(holdings)
        calculatePortfolioSummary()
        DispatchQueue.main.async { self.onUpdate?() }
    }
    
    func handleFailure(_ error: Error) {
        // Try loading from cache
        if let cachedHoldings: [UserHolding] = try? DatabaseManager.shared.getData(key: Constant.dbKey) {
            self.holdings = cachedHoldings
            calculatePortfolioSummary()
            DispatchQueue.main.async { self.onUpdate?() }
        }
        DispatchQueue.main.async { self.onError?(error) }
    }
    
    func saveToCache(_ holdings: [UserHolding]) {
        do {
            let data = try JSONEncoder().encode(holdings)
            DatabaseManager.shared.saveData(key: Constant.dbKey, list: data)
        } catch {
            DispatchQueue.main.async { self.onError?(error) }
        }
    }
    
    func calculatePortfolioSummary() {
        portfolioSummary = PortfolioSummary(
            currentValue: holdings.reduce(0) { $0 + $1.currentValue },
            totalInvestment: holdings.reduce(0) { $0 + $1.investmentValue },
            totalPnl: holdings.reduce(0) { $0 + $1.totalPnl },
            todaysPnl: holdings.reduce(0) { $0 + $1.todaysPnl }
        )
    }
}
