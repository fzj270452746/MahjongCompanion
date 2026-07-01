//
//  MHCCoreDataModel.swift
//  MahjongCompanion
//
//  Programmatic CoreData model + NSManagedObject subclasses.
//  Avoids .xcdatamodeld codegen so the entire schema lives in code.
//

import CoreData

// MARK: - Entity subclasses

@objc(MHCHandEntity)
final class MHCHandEntity: NSManagedObject {
    @NSManaged var id: String
    @NSManaged var title: String
    @NSManaged var tiles: String       // comma-separated tile codes
    @NSManaged var note: String
    @NSManaged var favorite: Bool
    @NSManaged var createdAt: Date
    @NSManaged var updatedAt: Date
}

@objc(MHCSessionEntity)
final class MHCSessionEntity: NSManagedObject {
    @NSManaged var id: String
    @NSManaged var date: Date
    @NSManaged var location: String
    @NSManaged var players: String
    @NSManaged var duration: Int32     // minutes
    @NSManaged var score: Int32
    @NSManaged var note: String
    @NSManaged var createdAt: Date
}

@objc(MHCPracticeEntity)
final class MHCPracticeEntity: NSManagedObject {
    @NSManaged var id: String
    @NSManaged var type: String
    @NSManaged var total: Int32
    @NSManaged var correct: Int32
    @NSManaged var wrong: Int32
    @NSManaged var accuracy: Double
    @NSManaged var streak: Int32
    @NSManaged var createdAt: Date
}

@objc(MHCFavoriteEntity)
final class MHCFavoriteEntity: NSManagedObject {
    @NSManaged var id: String
    @NSManaged var type: String        // tile | pattern | hand
    @NSManaged var targetID: String
    @NSManaged var createdAt: Date
}

// MARK: - Model builder

enum MHCCoreDataModel {

    static func makeModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()

        let hand = entity(
            name: "MHCHandEntity",
            managedClass: MHCHandEntity.self,
            attributes: [
                attr("id", .stringAttributeType),
                attr("title", .stringAttributeType),
                attr("tiles", .stringAttributeType),
                attr("note", .stringAttributeType),
                attr("favorite", .booleanAttributeType),
                attr("createdAt", .dateAttributeType),
                attr("updatedAt", .dateAttributeType)
            ]
        )

        let session = entity(
            name: "MHCSessionEntity",
            managedClass: MHCSessionEntity.self,
            attributes: [
                attr("id", .stringAttributeType),
                attr("date", .dateAttributeType),
                attr("location", .stringAttributeType),
                attr("players", .stringAttributeType),
                attr("duration", .integer32AttributeType),
                attr("score", .integer32AttributeType),
                attr("note", .stringAttributeType),
                attr("createdAt", .dateAttributeType)
            ]
        )

        let practice = entity(
            name: "MHCPracticeEntity",
            managedClass: MHCPracticeEntity.self,
            attributes: [
                attr("id", .stringAttributeType),
                attr("type", .stringAttributeType),
                attr("total", .integer32AttributeType),
                attr("correct", .integer32AttributeType),
                attr("wrong", .integer32AttributeType),
                attr("accuracy", .doubleAttributeType),
                attr("streak", .integer32AttributeType),
                attr("createdAt", .dateAttributeType)
            ]
        )

        let favorite = entity(
            name: "MHCFavoriteEntity",
            managedClass: MHCFavoriteEntity.self,
            attributes: [
                attr("id", .stringAttributeType),
                attr("type", .stringAttributeType),
                attr("targetID", .stringAttributeType),
                attr("createdAt", .dateAttributeType)
            ]
        )

        model.entities = [hand, session, practice, favorite]
        return model
    }

    // MARK: Helpers

    private static func entity(name: String,
                               managedClass: AnyClass,
                               attributes: [NSAttributeDescription]) -> NSEntityDescription {
        let e = NSEntityDescription()
        e.name = name
        e.managedObjectClassName = NSStringFromClass(managedClass)
        e.properties = attributes
        return e
    }

    private static func attr(_ name: String, _ type: NSAttributeType) -> NSAttributeDescription {
        let a = NSAttributeDescription()
        a.name = name
        a.attributeType = type
        a.isOptional = (type == .stringAttributeType) ? false : true
        if type == .stringAttributeType { a.defaultValue = "" }
        if type == .booleanAttributeType { a.defaultValue = false }
        return a
    }
}
