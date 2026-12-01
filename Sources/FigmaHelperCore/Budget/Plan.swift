public enum Plan: String, CaseIterable, Identifiable, Codable, Sendable {
    case starter = "Starter"
    case professional = "Professional"
    case organization = "Organization"
    case enterprise = "Enterprise"

    public var id: Self { self }
}
