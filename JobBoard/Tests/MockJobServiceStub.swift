import Foundation
@testable import JobBoard

// MARK: - MockJobServiceStub

/// Controllable test double for JobServiceProtocol.
final class MockJobServiceStub: JobServiceProtocol {
    
    // --- Configuration ---
    var jobsToReturn: [Job] = MockData.allJobs
    var errorToThrow: AppError? = nil
    var fetchDelay: UInt64 = 0 // no delay in tests
    

    private(set) var fetchJobsCallCount = 0
    private(set) var fetchJobCallCount = 0
    private(set) var lastQuery: SearchQuery?
    private(set) var lastSort: SortOption?
    private(set) var lastFetchedId: String?
    
    func fetchJobs(query: SearchQuery, sort: SortOption) async throws -> [Job] {
        fetchJobsCallCount += 1
        lastQuery = query
        lastSort = sort
        if fetchDelay > 0 { try await Task.sleep(nanoseconds: fetchDelay) }
        if let error = errorToThrow { throw error }
        return jobsToReturn
    }
    
    func fetchJob(id: String) async throws -> Job {
        fetchJobCallCount += 1
        lastFetchedId = id
        if let error = errorToThrow { throw error }
        guard let job = jobsToReturn.first(where: { $0.id == id }) else {
            throw AppError.notFound
        }
        return job
    }
    
    func fetchFeaturedJobs() async throws -> [Job] {
        if let error = errorToThrow { throw error }
        return Array(jobsToReturn.prefix(5))
    }
}
