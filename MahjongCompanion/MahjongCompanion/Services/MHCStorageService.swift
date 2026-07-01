//
//  MHCStorageService.swift
//  MahjongCompanion
//
//  The single CoreData entry point. All persistence flows through this service.
//

import CoreData

final class MHCStorageService {

    static let shared = MHCStorageService()
    private init() {}

    private let storeName = "MahjongCompanion"

    private(set) lazy var container: NSPersistentContainer = {
        let model = MHCCoreDataModel.makeModel()
        let container = NSPersistentContainer(name: storeName, managedObjectModel: model)
        container.loadPersistentStores { _, error in
            if let error = error {
                assertionFailure("CoreData store failed: \(error)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        return container
    }()

    var context: NSManagedObjectContext { container.viewContext }

    // MARK: Bootstrap

    func bootstrap() {
        _ = container // force load
        if !MHCStorageService.didSeed {
            seedSampleData()
            MHCStorageService.didSeed = true
        }
    }

    func save() {
        guard context.hasChanges else { return }
        do { try context.save() }
        catch { assertionFailure("CoreData save failed: \(error)") }
    }

    func fetch<T: NSManagedObject>(_ type: T.Type,
                                   entityName: String,
                                   predicate: NSPredicate? = nil,
                                   sort: [NSSortDescriptor] = []) -> [T] {
        let request = NSFetchRequest<T>(entityName: entityName)
        request.predicate = predicate
        request.sortDescriptors = sort
        do { return try context.fetch(request) }
        catch { return [] }
    }

    func delete(_ object: NSManagedObject) {
        context.delete(object)
        save()
    }

    func deleteAll() {
        for name in ["MHCHandEntity", "MHCSessionEntity", "MHCPracticeEntity", "MHCFavoriteEntity"] {
            let request = NSFetchRequest<NSFetchRequestResult>(entityName: name)
            let batch = NSBatchDeleteRequest(fetchRequest: request)
            _ = try? context.execute(batch)
        }
        context.reset()
        save()
    }

    // MARK: First-launch sample data

    private static var didSeed: Bool {
        get { UserDefaults.standard.bool(forKey: "MHC.didSeedSampleData") }
        set { UserDefaults.standard.set(newValue, forKey: "MHC.didSeedSampleData") }
    }

    private func seedSampleData() {
        let now = Date()

        // Sample hands
        let hand1 = MHCHandEntity(context: context)
        hand1.id = UUID().uuidString
        hand1.title = "All Sequences Demo"
        hand1.tiles = "C2,C3,C4,D5,D6,D7,B7,B8,B9,W_E,W_E"
        hand1.note = "A clean Pinghu shape. Notice every set is a run."
        hand1.favorite = true
        hand1.createdAt = now.addingTimeInterval(-86400 * 3)
        hand1.updatedAt = now.addingTimeInterval(-86400 * 3)

        let hand2 = MHCHandEntity(context: context)
        hand2.id = UUID().uuidString
        hand2.title = "Big Three Dragons"
        hand2.tiles = "G_R,G_R,G_R,G_G,G_G,G_G,G_W,G_W,G_W,B5,B5"
        hand2.note = "All three dragon triplets — a top scoring honor hand."
        hand2.favorite = false
        hand2.createdAt = now.addingTimeInterval(-86400 * 1)
        hand2.updatedAt = now.addingTimeInterval(-86400 * 1)

        // Sample session
        let session = MHCSessionEntity(context: context)
        session.id = UUID().uuidString
        session.date = now.addingTimeInterval(-86400 * 2)
        session.location = "Home Table"
        session.players = "Alex, Sam, Lee, Me"
        session.duration = 95
        session.score = 32
        session.note = "Won with a half flush in bamboos."
        session.createdAt = now.addingTimeInterval(-86400 * 2)

        // Sample practice result
        let practice = MHCPracticeEntity(context: context)
        practice.id = UUID().uuidString
        practice.type = MHCPracticeType.tileRecognition.rawValue
        practice.total = 10
        practice.correct = 8
        practice.wrong = 2
        practice.accuracy = 0.8
        practice.streak = 5
        practice.createdAt = now.addingTimeInterval(-3600 * 5)

        // Sample favorites (a tile and a pattern)
        let favTile = MHCFavoriteEntity(context: context)
        favTile.id = UUID().uuidString
        favTile.type = "tile"
        favTile.targetID = "G_R"
        favTile.createdAt = now

        let favPattern = MHCFavoriteEntity(context: context)
        favPattern.id = UUID().uuidString
        favPattern.type = "pattern"
        favPattern.targetID = "P_seven_pairs"
        favPattern.createdAt = now

        save()
    }
}
