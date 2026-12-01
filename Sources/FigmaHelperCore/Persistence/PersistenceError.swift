public enum PersistenceError: Error, Equatable, Sendable {
    case missingEntity(String)
    case storeLoadFailed(String)
}
