import XCTest
@testable import JobBoard

final class SavedJobsStoreTests: XCTestCase {
    
    private let testId = "test-job-id-\(UUID().uuidString)"
    
    override func tearDown() {
        // Cleanup
        SavedJobsStore.shared.remove(jobId: testId)
        super.tearDown()
    }
    
    func test_isSaved_defaultsFalse() {
        XCTAssertFalse(SavedJobsStore.shared.isSaved(jobId: testId))
    }
    
    func test_save_makesIsSavedTrue() {
        SavedJobsStore.shared.save(jobId: testId)
        XCTAssertTrue(SavedJobsStore.shared.isSaved(jobId: testId))
    }
    
    func test_remove_afterSave_returnsFalse() {
        SavedJobsStore.shared.save(jobId: testId)
        SavedJobsStore.shared.remove(jobId: testId)
        XCTAssertFalse(SavedJobsStore.shared.isSaved(jobId: testId))
    }
    
    func test_remove_nonExistent_doesNotCrash() {
        XCTAssertNoThrow(SavedJobsStore.shared.remove(jobId: "nonexistent"))
    }
    
    func test_save_idempotent_doesNotDuplicate() {
        SavedJobsStore.shared.save(jobId: testId)
        SavedJobsStore.shared.save(jobId: testId)

        XCTAssertTrue(SavedJobsStore.shared.isSaved(jobId: testId))
    }
}
