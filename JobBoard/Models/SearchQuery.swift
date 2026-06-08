import Foundation

// MARK: - Search Query

/// Encapsulates all user-specified search/filter parameters.
struct SearchQuery: Equatable {
    var text: String = ""
    var jobType: JobType? = nil
    var experienceLevel: ExperienceLevel? = nil
    var isRemoteOnly: Bool = false
    var salaryMin: Int? = nil
    
    var isEmpty: Bool {
        text.isEmpty &&
        jobType == nil &&
        experienceLevel == nil &&
        !isRemoteOnly &&
        salaryMin == nil
    }
    
    var activeFilterCount: Int {
        var count = 0
        if jobType != nil { count += 1 }
        if experienceLevel != nil { count += 1 }
        if isRemoteOnly { count += 1 }
        if salaryMin != nil { count += 1 }
        return count
    }
}

// MARK: - Sort Option

enum SortOption: String, CaseIterable, Identifiable {
    case relevance = "Relevance"
    case newest = "Newest"
    case salaryHigh = "Salary: High to Low"
    case salaryLow = "Salary: Low to High"
    
    var id: String { rawValue }
}

// MARK: - ViewState

/// Generic view state to handle async data loading lifecycle.
enum ViewState<T> {
    case idle
    case loading
    case success(T)
    case empty
    case failure(AppError)
    
    var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }
}

// MARK: - AppError

enum AppError: LocalizedError, Equatable {
    case networkUnavailable
    case decodingFailed
    case serverError(Int)
    case notFound
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .networkUnavailable:
            return "No internet connection. Please check your network and try again."
        case .decodingFailed:
            return "We couldn't read the data. Please try again later."
        case .serverError(let code):
            return "Server error (\(code)). Please try again later."
        case .notFound:
            return "The requested resource was not found."
        case .unknown(let message):
            return message
        }
    }
    
    var systemImageName: String {
        switch self {
        case .networkUnavailable: return "wifi.slash"
        case .decodingFailed:     return "exclamationmark.triangle"
        case .serverError:        return "server.rack"
        case .notFound:           return "magnifyingglass"
        case .unknown:            return "exclamationmark.circle"
        }
    }
}
