import Foundation

// MARK: - Job

/// Core domain model representing a job listing.
struct Job: Identifiable, Codable, Equatable, Hashable {
    let id: String
    let title: String
    let company: Company
    let location: JobLocation
    let salary: SalaryRange
    let description: String
    let requirements: [String]
    let benefits: [String]
    let jobType: JobType
    let experienceLevel: ExperienceLevel
    let postedDate: Date
    let isRemote: Bool
    let tags: [String]
    
    // Derived
    var postedAgo: String {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.day, .hour, .minute], from: postedDate, to: now)
        
        if let days = components.day, days > 0 {
            return days == 1 ? "1 day ago" : "\(days) days ago"
        } else if let hours = components.hour, hours > 0 {
            return hours == 1 ? "1 hour ago" : "\(hours) hours ago"
        } else {
            return "Just now"
        }
    }
}

// MARK: - Company

struct Company: Codable, Equatable, Hashable {
    let id: String
    let name: String
    let logoURL: String?
    let website: String?
    let description: String
    let industry: String
    let size: CompanySize
    let founded: Int?
    let headquarters: String
}

// MARK: - Location

struct JobLocation: Codable, Equatable, Hashable {
    let city: String
    let state: String?
    let country: String
    let displayName: String
}

// MARK: - Salary

struct SalaryRange: Codable, Equatable, Hashable {
    let min: Int
    let max: Int
    let currency: String
    let period: SalaryPeriod
    
    var formatted: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        formatter.maximumFractionDigits = 0
        
        let minStr = formatter.string(from: NSNumber(value: min)) ?? "\(min)"
        let maxStr = formatter.string(from: NSNumber(value: max)) ?? "\(max)"
        return "\(minStr) – \(maxStr) / \(period.shortDisplay)"
    }
    
    var shortFormatted: String {
        func abbreviate(_ value: Int) -> String {
            if value >= 1_000_000 { return String(format: "%.1fM", Double(value) / 1_000_000) }
            if value >= 1_000 { return String(format: "%.0fK", Double(value) / 1_000) }
            return "\(value)"
        }
        return "\(currency == "USD" ? "$" : currency)\(abbreviate(min))–\(abbreviate(max))"
    }
}

// MARK: - Enums

enum JobType: String, Codable, CaseIterable {
    case fullTime = "full_time"
    case partTime = "part_time"
    case contract = "contract"
    case internship = "internship"
    case freelance = "freelance"
    
    var displayName: String {
        switch self {
        case .fullTime:    return "Full-time"
        case .partTime:    return "Part-time"
        case .contract:    return "Contract"
        case .internship:  return "Internship"
        case .freelance:   return "Freelance"
        }
    }
}

enum ExperienceLevel: String, Codable, CaseIterable {
    case entry = "entry"
    case mid = "mid"
    case senior = "senior"
    case lead = "lead"
    case executive = "executive"
    
    var displayName: String {
        switch self {
        case .entry:     return "Entry Level"
        case .mid:       return "Mid Level"
        case .senior:    return "Senior"
        case .lead:      return "Lead"
        case .executive: return "Executive"
        }
    }
}

enum CompanySize: String, Codable {
    case startup = "1-10"
    case small = "11-50"
    case medium = "51-200"
    case large = "201-1000"
    case enterprise = "1000+"
    
    var displayName: String { rawValue + " employees" }
}

enum SalaryPeriod: String, Codable {
    case year = "year"
    case month = "month"
    case hour = "hour"
    
    var shortDisplay: String {
        switch self {
        case .year:  return "yr"
        case .month: return "mo"
        case .hour:  return "hr"
        }
    }
}
