public enum Seat: String, CaseIterable, Identifiable, Codable, Sendable {
    case viewCollab = "View / Collab"
    case devFull = "Dev / Full"

    public var id: Self { self }
}
