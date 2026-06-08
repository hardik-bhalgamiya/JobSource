import XCTest
@testable import JobBoard

final class ModelTests: XCTestCase {
    
    // MARK: - SalaryRange
    
    func test_salaryRange_formatted() {
        let salary = SalaryRange(min: 100_000, max: 150_000, currency: "USD", period: .year)
        let formatted = salary.formatted
        XCTAssertTrue(formatted.contains("100"))
        XCTAssertTrue(formatted.contains("150"))
        XCTAssertTrue(formatted.contains("yr"))
    }
    
    func test_salaryRange_shortFormatted_thousands() {
        let salary = SalaryRange(min: 120_000, max: 180_000, currency: "USD", period: .year)
        XCTAssertEqual(salary.shortFormatted, "$120K–$180K")
    }
    
    func test_salaryRange_shortFormatted_hourly() {
        let salary = SalaryRange(min: 90, max: 130, currency: "USD", period: .hour)
        XCTAssertEqual(salary.shortFormatted, "$90–$130")
    }
    
    func test_salaryRange_shortFormatted_millions() {
        let salary = SalaryRange(min: 1_200_000, max: 2_000_000, currency: "USD", period: .year)
        XCTAssertTrue(salary.shortFormatted.contains("M"))
    }
    
    // MARK: - Job.postedAgo
    
    func test_postedAgo_justNow() {
        let job = makeJob(postedDate: Date())
        XCTAssertEqual(job.postedAgo, "Just now")
    }
    
    func test_postedAgo_oneHourAgo() {
        let job = makeJob(postedDate: Date().addingTimeInterval(-3601))
        XCTAssertEqual(job.postedAgo, "1 hour ago")
    }
    
    func test_postedAgo_multipleHoursAgo() {
        let job = makeJob(postedDate: Date().addingTimeInterval(-3 * 3600))
        XCTAssertEqual(job.postedAgo, "3 hours ago")
    }
    
    func test_postedAgo_oneDayAgo() {
        let job = makeJob(postedDate: Date().addingTimeInterval(-86401))
        XCTAssertEqual(job.postedAgo, "1 day ago")
    }
    
    func test_postedAgo_multipleDaysAgo() {
        let job = makeJob(postedDate: Date().addingTimeInterval(-5 * 86400))
        XCTAssertEqual(job.postedAgo, "5 days ago")
    }
    
    // MARK: - SearchQuery
    
    func test_searchQuery_isEmpty_withDefaults() {
        let query = SearchQuery()
        XCTAssertTrue(query.isEmpty)
    }
    
    func test_searchQuery_notEmpty_withText() {
        var query = SearchQuery()
        query.text = "Swift"
        XCTAssertFalse(query.isEmpty)
    }
    
    func test_searchQuery_activeFilterCount_noFilters() {
        XCTAssertEqual(SearchQuery().activeFilterCount, 0)
    }
    
    func test_searchQuery_activeFilterCount_allFilters() {
        var query = SearchQuery()
        query.jobType = .fullTime
        query.experienceLevel = .senior
        query.isRemoteOnly = true
        query.salaryMin = 100_000
        XCTAssertEqual(query.activeFilterCount, 4)
    }
    
    func test_searchQuery_activeFilterCount_textDoesNotCount() {
        // Text search is not a "filter" in our definition
        var query = SearchQuery()
        query.text = "Swift"
        XCTAssertEqual(query.activeFilterCount, 0)
    }
    
    // MARK: - AppError
    
    func test_appError_equality() {
        XCTAssertEqual(AppError.networkUnavailable, AppError.networkUnavailable)
        XCTAssertEqual(AppError.serverError(500), AppError.serverError(500))
        XCTAssertNotEqual(AppError.serverError(500), AppError.serverError(404))
        XCTAssertEqual(AppError.notFound, AppError.notFound)
    }
    
    func test_appError_errorDescription_notNil() {
        let errors: [AppError] = [.networkUnavailable, .decodingFailed, .serverError(500), .notFound, .unknown("test")]
        for error in errors {
            XCTAssertNotNil(error.errorDescription, "errorDescription should not be nil for \(error)")
        }
    }
    
    func test_appError_systemImageName_notEmpty() {
        let errors: [AppError] = [.networkUnavailable, .decodingFailed, .serverError(500), .notFound, .unknown("test")]
        for error in errors {
            XCTAssertFalse(error.systemImageName.isEmpty)
        }
    }
    
    // MARK: - JobType
    
    func test_jobType_allCasesHaveDisplayName() {
        for type_ in JobType.allCases {
            XCTAssertFalse(type_.displayName.isEmpty)
        }
    }
    
    func test_experienceLevel_allCasesHaveDisplayName() {
        for level in ExperienceLevel.allCases {
            XCTAssertFalse(level.displayName.isEmpty)
        }
    }
    
    // MARK: - MockData Integrity
    
    func test_mockData_allJobsHaveUniqueIds() {
        let ids = MockData.allJobs.map(\.id)
        XCTAssertEqual(ids.count, Set(ids).count, "All job IDs should be unique")
    }
    
    func test_mockData_allJobsHaveNonEmptyTitle() {
        XCTAssertTrue(MockData.allJobs.allSatisfy { !$0.title.isEmpty })
    }
    
    func test_mockData_salaryRangeMinLessThanMax() {
        XCTAssertTrue(MockData.allJobs.allSatisfy { $0.salary.min <= $0.salary.max })
    }
    
    // MARK: - Helpers
    
    private func makeJob(postedDate: Date) -> Job {
        Job(
            id: UUID().uuidString,
            title: "Test Engineer",
            company: MockData.companies["stripe"]!,
            location: JobLocation(city: "Remote", state: nil, country: "USA", displayName: "Remote"),
            salary: SalaryRange(min: 100_000, max: 150_000, currency: "USD", period: .year),
            description: "Test",
            requirements: [],
            benefits: [],
            jobType: .fullTime,
            experienceLevel: .mid,
            postedDate: postedDate,
            isRemote: true,
            tags: []
        )
    }
}
