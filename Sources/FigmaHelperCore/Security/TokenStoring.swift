/// Boundary for storing the Figma personal access token.
public protocol TokenStoring: Sendable {
    func loadToken() -> String?
    /// Returns false if the store refused the write.
    func saveToken(_ token: String) -> Bool
    func deleteToken()
}
