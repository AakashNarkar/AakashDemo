//
//  NetworkManager.swift
//  AakashDemo
//
//  Created by Aakash Narkar on 22/08/25.
//

import Foundation

enum NetworkError: Error {
    case invalidURL
    case noData
    case decodingError
}

protocol APIServiceProtocol {
    func fetchHoldings<T: Codable>(completion: @escaping (Result<T, Error>) -> Void)
}

class APIService: APIServiceProtocol {
    
    func fetchHoldings<T: Codable>(completion: @escaping (Result<T, Error>) -> Void) {
        guard let url = URL(string: Constant.url) else {
            completion(.failure(NetworkError.invalidURL))
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(NetworkError.noData))
                return
            }
            
            do {
                let response = try JSONDecoder().decode(T.self, from: data)
                completion(.success(response))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
}
