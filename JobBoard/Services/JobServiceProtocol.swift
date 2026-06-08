import Foundation
import Combine

// MARK: - Protocol

/// Abstracts all job data fetching, enabling easy swapping of real vs. mock implementations.
protocol JobServiceProtocol: AnyObject {
    
    func fetchJobs(query: SearchQuery, sort: SortOption) async throws -> [Job]
    
    
    func fetchJob(id: String) async throws -> Job
    
    
    func fetchFeaturedJobs() async throws -> [Job]
}
