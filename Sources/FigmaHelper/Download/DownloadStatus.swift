import FigmaHelperCore

enum DownloadStatus: Equatable {
    case idle
    case running
    case succeeded(DownloadResult)
    case failed(String)
}
