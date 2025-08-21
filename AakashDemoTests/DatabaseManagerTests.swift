//
//  DatabaseManagerTests.swift
//  AakashDemo
//
//  Created by Aakash Narkar on 22/08/25.
//

import XCTest
import CoreData
@testable import AakashDemo

class DatabaseManagerTests: XCTestCase {
    
    var databaseManager: DatabaseManager!
    
    override func setUp() {
        super.setUp()
        databaseManager = DatabaseManager.shared
        databaseManager.clearAllData() // Clear any previous test data
    }
    
    override func tearDown() {
        databaseManager.clearAllData() // Clean up after each test
        super.tearDown()
    }
    
    func testSaveAndRetrieveData() {
        // Given
        let testKey = "testKey"
        let testHoldings = [
            UserHolding(symbol: "TEST", quantity: 10, ltp: 100.0, avgPrice: 90.0, close: 95.0)
        ]
        
        do {
            let testData = try JSONEncoder().encode(testHoldings)
            
            // When
            databaseManager.saveData(key: testKey, list: testData)
            let retrieved: [UserHolding]? = try databaseManager.getData(key: testKey)
            
            // Then
            XCTAssertNotNil(retrieved)
            XCTAssertEqual(retrieved?.count, 1)
            XCTAssertEqual(retrieved?.first?.symbol, "TEST")
            XCTAssertEqual(retrieved?.first?.quantity, 10)
            XCTAssertEqual(retrieved?.first?.ltp ?? 0.0, 100.0, accuracy: 0.001)
        } catch {
            XCTFail("Failed to encode/decode: \(error)")
        }
    }
    
    func testOverwriteExistingKey() {
        // Given
        let testKey = "testKey"
        let holdings1 = [UserHolding(symbol: "OLD", quantity: 10, ltp: 100.0, avgPrice: 90.0, close: 95.0)]
        let holdings2 = [UserHolding(symbol: "NEW", quantity: 20, ltp: 200.0, avgPrice: 180.0, close: 190.0)]
        
        do {
            let data1 = try JSONEncoder().encode(holdings1)
            let data2 = try JSONEncoder().encode(holdings2)
            
            // When - Save first, then overwrite
            databaseManager.saveData(key: testKey, list: data1)
            databaseManager.saveData(key: testKey, list: data2)
            
            let retrieved: [UserHolding]? = try databaseManager.getData(key: testKey)
            
            // Then - Should have the new data (not the old data)
            XCTAssertNotNil(retrieved)
            XCTAssertEqual(retrieved?.first?.symbol, "NEW")
            XCTAssertEqual(retrieved?.first?.quantity, 20)
            XCTAssertEqual(retrieved?.first?.ltp ?? 0.0, 200.0, accuracy: 0.001)
            
            // Verify the old data is NOT present
            XCTAssertNotEqual(retrieved?.first?.symbol, "OLD")
            XCTAssertNotEqual(retrieved?.first?.quantity, 10)
        } catch {
            XCTFail("Failed to overwrite key: \(error)")
        }
    }
    
    func testOverwriteMultipleTimes() {
        // Given
        let testKey = "testKey"
        let holdings1 = [UserHolding(symbol: "FIRST", quantity: 1, ltp: 10.0, avgPrice: 9.0, close: 9.5)]
        let holdings2 = [UserHolding(symbol: "SECOND", quantity: 2, ltp: 20.0, avgPrice: 18.0, close: 19.0)]
        let holdings3 = [UserHolding(symbol: "THIRD", quantity: 3, ltp: 30.0, avgPrice: 27.0, close: 28.5)]
        
        do {
            let data1 = try JSONEncoder().encode(holdings1)
            let data2 = try JSONEncoder().encode(holdings2)
            let data3 = try JSONEncoder().encode(holdings3)
            
            // When - Save multiple times with same key
            databaseManager.saveData(key: testKey, list: data1)
            databaseManager.saveData(key: testKey, list: data2)
            databaseManager.saveData(key: testKey, list: data3)
            
            let retrieved: [UserHolding]? = try databaseManager.getData(key: testKey)
            
            // Then - Should have the last saved data
            XCTAssertNotNil(retrieved)
            XCTAssertEqual(retrieved?.first?.symbol, "THIRD")
            XCTAssertEqual(retrieved?.first?.quantity, 3)
            XCTAssertEqual(retrieved?.first?.ltp ?? 0, 30.0, accuracy: 0.001)
        } catch {
            XCTFail("Failed to overwrite multiple times: \(error)")
        }
    }
    
    func testOnlyOneEntityPerKey() {
        // Given
        let testKey = "testKey"
        let holdings1 = [UserHolding(symbol: "FIRST", quantity: 1, ltp: 10.0, avgPrice: 9.0, close: 9.5)]
        let holdings2 = [UserHolding(symbol: "SECOND", quantity: 2, ltp: 20.0, avgPrice: 18.0, close: 19.0)]
        
        do {
            let data1 = try JSONEncoder().encode(holdings1)
            let data2 = try JSONEncoder().encode(holdings2)
            
            // When - Save same key multiple times
            databaseManager.saveData(key: testKey, list: data1)
            databaseManager.saveData(key: testKey, list: data2)
            
            // Check how many entities exist for this key
            let fetchRequest: NSFetchRequest<UserHoldingList> = UserHoldingList.fetchRequest()
            fetchRequest.predicate = NSPredicate(format: "key == %@", testKey)
            
            let entities = try databaseManager.context.fetch(fetchRequest)
            
            // Then - Should only have one entity (not two)
            XCTAssertEqual(entities.count, 1, "Should only have one entity per key")
            
            let retrieved: [UserHolding]? = try databaseManager.getData(key: testKey)
            XCTAssertNotNil(retrieved)
            XCTAssertEqual(retrieved?.first?.symbol, "SECOND") // Should be the latest data
        } catch {
            XCTFail("Failed to test entity count: \(error)")
        }
    }
    
    func testGetDataWithInvalidKey() {
        // Given
        let invalidKey = "invalidKey"
        
        // When
        do {
            let retrieved: [UserHolding]? = try databaseManager.getData(key: invalidKey)
            
            // Then
            XCTAssertNil(retrieved)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
    
    func testSaveMultipleKeys() {
        // Given
        let key1 = "key1"
        let key2 = "key2"
        let holdings1 = [UserHolding(symbol: "TEST1", quantity: 10, ltp: 100.0, avgPrice: 90.0, close: 95.0)]
        let holdings2 = [UserHolding(symbol: "TEST2", quantity: 20, ltp: 200.0, avgPrice: 180.0, close: 190.0)]
        
        do {
            let data1 = try JSONEncoder().encode(holdings1)
            let data2 = try JSONEncoder().encode(holdings2)
            
            // When
            databaseManager.saveData(key: key1, list: data1)
            databaseManager.saveData(key: key2, list: data2)
            
            let retrieved1: [UserHolding]? = try databaseManager.getData(key: key1)
            let retrieved2: [UserHolding]? = try databaseManager.getData(key: key2)
            
            // Then
            XCTAssertNotNil(retrieved1)
            XCTAssertNotNil(retrieved2)
            XCTAssertEqual(retrieved1?.first?.symbol, "TEST1")
            XCTAssertEqual(retrieved2?.first?.symbol, "TEST2")
        } catch {
            XCTFail("Failed to save/retrieve multiple keys: \(error)")
        }
    }
    
    func testClearAllData() {
        // Given
        let testKey = "testKey"
        let testHoldings = [UserHolding(symbol: "TEST", quantity: 10, ltp: 100.0, avgPrice: 90.0, close: 95.0)]
        
        do {
            let testData = try JSONEncoder().encode(testHoldings)
            databaseManager.saveData(key: testKey, list: testData)
            
            // Verify data exists
            var retrieved: [UserHolding]? = try databaseManager.getData(key: testKey)
            XCTAssertNotNil(retrieved)
            
            // When - Clear all data
            databaseManager.clearAllData()
            
            // Then - Data should be gone
            retrieved = try databaseManager.getData(key: testKey)
            XCTAssertNil(retrieved)
        } catch {
            XCTFail("Failed to test clearAllData: \(error)")
        }
    }
}
