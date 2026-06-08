import XCTest
import Combine
@testable import JobBoard

@MainActor
final class JobListViewModelTests: XCTestCase {
    
    private var sut: JobListViewModel!
    private var mockService: MockJobServiceStub!
    private var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        mockService = MockJobServiceStub()
        sut = JobListViewModel(jobService: mockService)
        cancellables = []
    }
    
    override func tearDown() {
        sut = nil
        mockService = nil
        cancellables = nil
        super.tearDown()
    }
    
    // MARK: - Initial State
    
    func test_initialState_isIdle() {
        if case .idle = sut.viewState { } else {
            XCTFail("Expected idle state, got \(sut.viewState)")
        }
    }
    
    func test_initialState_emptyJobs() {
        XCTAssertTrue(sut.jobs.isEmpty)
    }
    
    func test_initialState_isNotLoading() {
        XCTAssertFalse(sut.isLoading)
    }
    
    // MARK: - onAppear
    
    func test_onAppear_setsLoadingState() async {
        mockService.fetchDelay = 100_000_000 // 100ms
        sut.onAppear()
        
        // loading immediately
        XCTAssertTrue(sut.isLoading)
    }
    
    func test_onAppear_loadsJobsSuccessfully() async {
        let expected = MockData.allJobs
        mockService.jobsToReturn = expected
        
        sut.onAppear()
        
        // Await state settlement
        await Task.yield()
        try? await Task.sleep(nanoseconds: 50_000_000)
        
        // Then
        XCTAssertFalse(sut.isLoading)
        XCTAssertEqual(sut.jobs.count, expected.count)
        if case .success(let jobs) = sut.viewState {
            XCTAssertEqual(jobs.count, expected.count)
        } else {
            XCTFail("Expected success state")
        }
    }
    
    func test_onAppear_calledTwice_onlyFetchesOnce() async {
        // Given: already loaded
        sut.onAppear()
        await Task.yield()
        try? await Task.sleep(nanoseconds: 50_000_000)
        
        let callCountBefore = mockService.fetchJobsCallCount
        
        sut.onAppear()
        
        XCTAssertEqual(mockService.fetchJobsCallCount, callCountBefore)
    }
    
    // MARK: - Error Handling
    
    func test_onAppear_networkError_setsFailureState() async {
        // Given
        mockService.errorToThrow = .networkUnavailable
        
        // When
        sut.onAppear()
        await Task.yield()
        try? await Task.sleep(nanoseconds: 50_000_000)
        
        // Then
        if case .failure(let error) = sut.viewState {
            XCTAssertEqual(error, .networkUnavailable)
        } else {
            XCTFail("Expected failure state, got \(sut.viewState)")
        }
    }
    
    func test_onAppear_serverError_setsFailureState() async {
        mockService.errorToThrow = .serverError(500)
        sut.onAppear()
        await Task.yield()
        try? await Task.sleep(nanoseconds: 50_000_000)
        
        if case .failure(let error) = sut.viewState {
            XCTAssertEqual(error, .serverError(500))
        } else {
            XCTFail("Expected failure state")
        }
    }
    
    // MARK: - Empty State
    
    func test_onAppear_emptyResults_setsEmptyState() async {
        // Given
        mockService.jobsToReturn = []
        
        // When
        sut.onAppear()
        await Task.yield()
        try? await Task.sleep(nanoseconds: 50_000_000)
        
        // Then
        if case .empty = sut.viewState { } else {
            XCTFail("Expected empty state")
        }
    }
    
    // MARK: - Refresh
    
    func test_refresh_refetchesJobs() async {
        // Given: initial load
        sut.onAppear()
        await Task.yield()
        try? await Task.sleep(nanoseconds: 50_000_000)
        let initialCount = mockService.fetchJobsCallCount
        
        // When
        sut.refresh()
        await Task.yield()
        try? await Task.sleep(nanoseconds: 50_000_000)
        
        // Then
        XCTAssertGreaterThan(mockService.fetchJobsCallCount, initialCount)
    }
    
    // MARK: - Sort
    
    func test_updateSort_changesSort_andRefetches() async {
        // Given
        sut.onAppear()
        await Task.yield()
        try? await Task.sleep(nanoseconds: 50_000_000)
        let before = mockService.fetchJobsCallCount
        
        // When
        sut.updateSort(.salaryHigh)
        await Task.yield()
        try? await Task.sleep(nanoseconds: 50_000_000)
        
        // Then
        XCTAssertEqual(sut.sortOption, .salaryHigh)
        XCTAssertGreaterThan(mockService.fetchJobsCallCount, before)
        XCTAssertEqual(mockService.lastSort, .salaryHigh)
    }
    
    func test_updateSort_sameSortOption_doesNotRefetch() async {
        // Given: already sorted by .newest
        sut.onAppear()
        await Task.yield()
        try? await Task.sleep(nanoseconds: 50_000_000)
        let before = mockService.fetchJobsCallCount
        
        // When: same sort
        sut.updateSort(.newest)
        
        // Then: no extra fetch
        XCTAssertEqual(mockService.fetchJobsCallCount, before)
    }
    
    // MARK: - Filters
    
    func test_clearFilters_resetsQuery() {
        // Given
        sut.searchQuery.jobType = .contract
        sut.searchQuery.isRemoteOnly = true
        sut.searchQuery.text = "Swift"
        
        // When
        sut.clearFilters()
        
        // Then
        XCTAssertTrue(sut.searchQuery.isEmpty)
    }
    
    func test_hasActiveFilters_withJobType_returnsTrue() {
        sut.searchQuery.jobType = .fullTime
        XCTAssertTrue(sut.hasActiveFilters)
    }
    
    func test_hasActiveFilters_emptyQuery_returnsFalse() {
        XCTAssertFalse(sut.hasActiveFilters)
    }
    
    // MARK: - Derived: jobs
    
    func test_jobs_whileLoading_returnsEmpty() {
        // viewState is .idle by default (empty)
        XCTAssertTrue(sut.jobs.isEmpty)
    }
}
