import XCTest
@testable import JobBoard

final class MockJobServiceTests: XCTestCase {
    
    private var sut: MockJobService!
    
    override func setUp() {
        super.setUp()
        sut = MockJobService()
    }
    
    override func tearDown() {
        sut = nil
        super.tearDown()
    }
    
    // MARK: - fetchJobs
    
    func test_fetchJobs_defaultQuery_returnsAllJobs() async throws {
        let jobs = try await sut.fetchJobs(query: SearchQuery(), sort: .newest)
        XCTAssertEqual(jobs.count, MockData.allJobs.count)
    }
    
    func test_fetchJobs_textFilter_titleMatch() async throws {
        var query = SearchQuery()
        query.text = "iOS"
        
        let jobs = try await sut.fetchJobs(query: query, sort: .newest)
        
        XCTAssertTrue(jobs.allSatisfy {
            $0.title.lowercased().contains("ios") ||
            $0.company.name.lowercased().contains("ios") ||
            $0.tags.contains(where: { $0.lowercased().contains("ios") })
        })
    }
    
    func test_fetchJobs_textFilter_noMatch_returnsEmpty() async throws {
        var query = SearchQuery()
        query.text = "QuantumBlockchainNurse12345"
        
        let jobs = try await sut.fetchJobs(query: query, sort: .newest)
        XCTAssertTrue(jobs.isEmpty)
    }
    
    func test_fetchJobs_textFilter_companyMatch() async throws {
        var query = SearchQuery()
        query.text = "stripe"
        
        let jobs = try await sut.fetchJobs(query: query, sort: .newest)
        XCTAssertTrue(jobs.allSatisfy { $0.company.name.lowercased() == "stripe" })
        XCTAssertFalse(jobs.isEmpty)
    }
    
    func test_fetchJobs_jobTypeFilter_fullTime() async throws {
        var query = SearchQuery()
        query.jobType = .fullTime
        
        let jobs = try await sut.fetchJobs(query: query, sort: .newest)
        XCTAssertTrue(jobs.allSatisfy { $0.jobType == .fullTime })
        XCTAssertFalse(jobs.isEmpty)
    }
    
    func test_fetchJobs_jobTypeFilter_internship() async throws {
        var query = SearchQuery()
        query.jobType = .internship
        
        let jobs = try await sut.fetchJobs(query: query, sort: .newest)
        XCTAssertTrue(jobs.allSatisfy { $0.jobType == .internship })
        XCTAssertFalse(jobs.isEmpty)
    }
    
    func test_fetchJobs_experienceLevelFilter() async throws {
        var query = SearchQuery()
        query.experienceLevel = .senior
        
        let jobs = try await sut.fetchJobs(query: query, sort: .newest)
        XCTAssertTrue(jobs.allSatisfy { $0.experienceLevel == .senior })
        XCTAssertFalse(jobs.isEmpty)
    }
    
    func test_fetchJobs_remoteOnlyFilter() async throws {
        var query = SearchQuery()
        query.isRemoteOnly = true
        
        let jobs = try await sut.fetchJobs(query: query, sort: .newest)
        XCTAssertTrue(jobs.allSatisfy { $0.isRemote })
        XCTAssertFalse(jobs.isEmpty)
    }
    
    func test_fetchJobs_salaryMinFilter() async throws {
        var query = SearchQuery()
        query.salaryMin = 200_000
        
        let jobs = try await sut.fetchJobs(query: query, sort: .newest)
        XCTAssertTrue(jobs.allSatisfy { $0.salary.min >= 200_000 })
    }
    
    func test_fetchJobs_sortByNewest_orderedByDate() async throws {
        let jobs = try await sut.fetchJobs(query: SearchQuery(), sort: .newest)
        let dates = jobs.map(\.postedDate)
        XCTAssertEqual(dates, dates.sorted(by: >))
    }
    
    func test_fetchJobs_sortBySalaryHigh() async throws {
        let jobs = try await sut.fetchJobs(query: SearchQuery(), sort: .salaryHigh)
        let salaries = jobs.map(\.salary.max)
        XCTAssertEqual(salaries, salaries.sorted(by: >))
    }
    
    func test_fetchJobs_sortBySalaryLow() async throws {
        let jobs = try await sut.fetchJobs(query: SearchQuery(), sort: .salaryLow)
        let salaries = jobs.map(\.salary.min)
        XCTAssertEqual(salaries, salaries.sorted())
    }
    
    func test_fetchJobs_combinedFilters() async throws {
        var query = SearchQuery()
        query.jobType = .fullTime
        query.isRemoteOnly = true
        
        let jobs = try await sut.fetchJobs(query: query, sort: .newest)
        XCTAssertTrue(jobs.allSatisfy { $0.jobType == .fullTime && $0.isRemote })
    }
    
    // MARK: - fetchJob
    
    func test_fetchJob_validId_returnsJob() async throws {
        let id = MockData.allJobs[0].id
        let job = try await sut.fetchJob(id: id)
        XCTAssertEqual(job.id, id)
    }
    
    func test_fetchJob_invalidId_throwsNotFound() async {
        do {
            _ = try await sut.fetchJob(id: "nonexistent-id")
            XCTFail("Should have thrown")
        } catch let error as AppError {
            XCTAssertEqual(error, .notFound)
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }
    
    // MARK: - fetchFeaturedJobs
    
    func test_fetchFeaturedJobs_returnsAtMostFive() async throws {
        let featured = try await sut.fetchFeaturedJobs()
        XCTAssertLessThanOrEqual(featured.count, 5)
    }
    
    func test_fetchFeaturedJobs_nonEmpty() async throws {
        let featured = try await sut.fetchFeaturedJobs()
        XCTAssertFalse(featured.isEmpty)
    }
}
