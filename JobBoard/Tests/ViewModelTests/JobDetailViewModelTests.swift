import XCTest
@testable import JobBoard

@MainActor
final class JobDetailViewModelTests: XCTestCase {
    
    private var mockService: MockJobServiceStub!
    private let sampleJob = MockData.allJobs[0]
    
    override func setUp() {
        super.setUp()
        mockService = MockJobServiceStub()
        // Reset saved state
        SavedJobsStore.shared.remove(jobId: MockData.allJobs[0].id)
    }
    
    override func tearDown() {
        mockService = nil
        super.tearDown()
    }
    
    // MARK: - Initialization
    
    func test_init_prePopulatesWithPassedJob() {
        let sut = makeSUT()
        if case .success(let job) = sut.viewState {
            XCTAssertEqual(job.id, sampleJob.id)
        } else {
            XCTFail("Expected success state on init")
        }
    }
    
    func test_init_jobProperty_returnsJob() {
        let sut = makeSUT()
        XCTAssertEqual(sut.job?.id, sampleJob.id)
    }
    
    func test_init_isSaved_defaultsFalse() {
        let sut = makeSUT()
        XCTAssertFalse(sut.isSaved)
    }
    
    // MARK: - Toggle Save
    
    func test_toggleSave_setsIsSavedTrue() {
        let sut = makeSUT()
        sut.toggleSave()
        XCTAssertTrue(sut.isSaved)
    }
    
    func test_toggleSave_twice_resetsToFalse() {
        let sut = makeSUT()
        sut.toggleSave()
        sut.toggleSave()
        XCTAssertFalse(sut.isSaved)
    }
    
    func test_toggleSave_persistsToStore() {
        let sut = makeSUT()
        sut.toggleSave()
        XCTAssertTrue(SavedJobsStore.shared.isSaved(jobId: sampleJob.id))
    }
    
    func test_toggleSave_remove_removesFromStore() {
        let sut = makeSUT()
        sut.toggleSave()  // save
        sut.toggleSave()    // unsave
        XCTAssertFalse(SavedJobsStore.shared.isSaved(jobId: sampleJob.id))
    }
    
    // MARK: - Retry
    
    func test_retry_refetchesJob() async {
        let sut = makeSUT()
        sut.retry()
        await Task.yield()
        try? await Task.sleep(nanoseconds: 50_000_000)
        
        XCTAssertGreaterThan(mockService.fetchJobCallCount, 0)
        XCTAssertEqual(mockService.lastFetchedId, sampleJob.id)
    }
    
    func test_retry_onError_setsFailureState() async {
        mockService.errorToThrow = .networkUnavailable
        let sut = makeSUT()
        sut.retry()
        await Task.yield()
        try? await Task.sleep(nanoseconds: 50_000_000)
        
        if case .failure(let error) = sut.viewState {
            XCTAssertEqual(error, .networkUnavailable)
        } else {
            XCTFail("Expected failure state")
        }
    }
    
    func test_retry_onNotFound_setsNotFoundError() async {
        mockService.jobsToReturn = [] //     no jobs → notFound
        let sut = makeSUT()
        sut.retry()
        await Task.yield()
        try? await Task.sleep(nanoseconds: 50_000_000)
        
        if case .failure(let error) = sut.viewState {
            XCTAssertEqual(error, .notFound)
        } else {
            XCTFail("Expected failure(.notFound)")
        }
    }
    
    // MARK: - Helper
    
    private func makeSUT() -> JobDetailViewModel {
        JobDetailViewModel(job: sampleJob, jobService: mockService)
    }
}
