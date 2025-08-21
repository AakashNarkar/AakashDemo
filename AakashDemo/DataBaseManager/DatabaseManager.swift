//
//  DatabaseManager.swift
//  AakashDemo
//
//  Created by Aakash Narkar on 22/08/25.
//


import Foundation
import CoreData
import UIKit

protocol DatabaseManagerProtocol {
    func saveData(key: String, list: Data)
    func getData<T: Codable>(key: String) throws -> T?
    func clearAllData()
}

final class DatabaseManager: DatabaseManagerProtocol {
    static let shared = DatabaseManager()
    
    var context: NSManagedObjectContext {
        if NSClassFromString("XCTest") != nil {
            // Running in test environment - use in-memory store
            return testContext
        } else {
            // Running in app - use main context
            var ctx: NSManagedObjectContext!
            DispatchQueue.main.sync {
                guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
                    fatalError("Unable to access AppDelegate")
                }
                ctx = appDelegate.persistentContainer.viewContext
            }
            return ctx
        }
    }
    
    // In-memory context for testing
    private lazy var testContext: NSManagedObjectContext = {
        let container = NSPersistentContainer(name: "AakashDemo")
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        container.persistentStoreDescriptions = [description]
        
        container.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Failed to load test store: \(error)")
            }
        }
        return container.viewContext
    }()
    
    private init() {}
    
    //MARK: Save data - Now handles overwrites properly
    func saveData(key: String, list: Data) {
        // First, check if data with this key already exists
        if let existingEntity = fetchExistingEntity(key: key) {
            // Update existing entity
            existingEntity.list = list
        } else {
            // Create new entity
            let entity = UserHoldingList(context: context)
            entity.key = key
            entity.list = list
        }
        saveContext()
    }
    
    // MARK: - Get Generic Data from DB
    func getData<T: Codable>(key: String) throws -> T? {
        let fetchRequest: NSFetchRequest<UserHoldingList> = UserHoldingList.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "key == %@", key)
        
        do {
            let results = try context.fetch(fetchRequest)
            if let existingItem = results.first, let data = existingItem.list {
                return try JSONDecoder().decode(T.self, from: data)
            }
        } catch {
            throw NetworkError.noData
        }
        return nil
    }
    
    // MARK: - Private helper methods
    private func fetchExistingEntity(key: String) -> UserHoldingList? {
        let fetchRequest: NSFetchRequest<UserHoldingList> = UserHoldingList.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "key == %@", key)
        fetchRequest.fetchLimit = 1
        
        do {
            let results = try context.fetch(fetchRequest)
            return results.first
        } catch {
            print("Error fetching existing entity: \(error)")
            return nil
        }
    }
    
    private func saveContext() {
        do {
            if context.hasChanges {
                try context.save()
            }
        } catch {
            print("Error saving context: \(error)")
        }
    }
    
    // For testing: Clear all data (works with both in-memory and persistent stores)
    func clearAllData() {
        clearDataManually()
    }
    
    private func clearDataManually() {
        let fetchRequest: NSFetchRequest<UserHoldingList> = UserHoldingList.fetchRequest()
        
        do {
            let items = try context.fetch(fetchRequest)
            for item in items {
                context.delete(item)
            }
            saveContext()
        } catch {
            print("Error clearing data: \(error)")
        }
    }
}
