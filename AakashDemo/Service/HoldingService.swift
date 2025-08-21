//
//  HoldingService.swift
//  AakashDemo
//
//  Created by Aakash Narkar on 22/08/25.
//

protocol HoldingServiceProtocol {
    func fetchHoldings(completion: @escaping (Result<HoldingsResponse, Error>) -> Void)
}

class HoldingService: HoldingServiceProtocol {
    private let apiService: APIServiceProtocol
    
    init(apiService: APIServiceProtocol) {
        self.apiService = apiService
    }
    
    func fetchHoldings(completion: @escaping (Result<HoldingsResponse, Error>) -> Void) {
        apiService.fetchHoldings { (result: Result<HoldingsResponse, Error>) in
            switch result {
            case .success(let holdings):
                completion(.success(holdings))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
