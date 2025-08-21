//
//  HoldingsResponse.swift
//  AakashDemo
//
//  Created by Aakash Narkar on 22/08/25.
//

struct HoldingsResponse: Codable {
    let data: DataClass
}

struct DataClass: Codable {
    let userHolding: [UserHolding]
}

struct UserHolding: Codable {
    let symbol: String
    let quantity: Int
    let ltp: Double
    let avgPrice: Double
    let close: Double
    
    enum CodingKeys: String, CodingKey {
        case symbol, quantity, ltp
        case avgPrice
        case close
    }
}

extension UserHolding {
    var currentValue: Double {
        return ltp * Double(quantity)
    }
    
    var investmentValue: Double {
        return avgPrice * Double(quantity)
    }
    
    var totalPnl: Double {
        return currentValue - investmentValue
    }
    
    var todaysPnl: Double {
        return (close - ltp) * Double(quantity)
    }
}

