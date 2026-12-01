public enum FigmaLinkError: Error, Equatable, Sendable {
    case notAURL
    case notFigma
    case missingFileKey
    case missingNodeId
}
