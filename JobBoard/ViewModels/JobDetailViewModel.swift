import Foundation

/// ViewModel for the job detail screen.
/// Optionally re-fetches a full job if only a summary was passed.
@MainActor
final class JobDetailViewModel: ObservableObject {
    
    // MARK: - Published State
    
    @Published private(set) var viewState: ViewState<Job>
    @Published private(set) var isSaved: Bool = false
    
    // MARK: - Derived
    
    var job: Job? {
        if case .success(let job) = viewState { return job }
        return nil
    }
    
    // MARK: - Private
    
    private let jobService: JobServiceProtocol
    private let initialJob: Job
    
    // MARK: - Init
    
    init(job: Job, jobService: JobServiceProtocol) {
        self.initialJob = job
        self.jobService = jobService
        // Pre-populate with the passed job immediately (optimistic display)
        self.viewState = .success(job)
        self.isSaved = SavedJobsStore.shared.isSaved(jobId: job.id)
    }
    
    // MARK: - Public Actions
    
    func onAppear() {
        // Optionally refresh for latest details; skip if already fully loaded
        // Could compare a version/etag here in a real app
    }
    
    func toggleSave() {
        isSaved.toggle()
        if isSaved {
            SavedJobsStore.shared.save(jobId: initialJob.id)
        } else {
            SavedJobsStore.shared.remove(jobId: initialJob.id)
        }
    }
    
    func retry() {
        loadFull()
    }
    
    // MARK: - Private
    
    private func loadFull() {
        viewState = .loading
        Task {
            do {
                let fresh = try await jobService.fetchJob(id: initialJob.id)
                viewState = .success(fresh)
            } catch let error as AppError {
                viewState = .failure(error)
            } catch {
                viewState = .failure(.unknown(error.localizedDescription))
            }
        }
    }
}

// MARK: - SavedJobsStore (lightweight persistence)

/// Simple in-memory + UserDefaults store for bookmarked jobs.
final class SavedJobsStore {
    static let shared = SavedJobsStore()
    
    private let key = "saved_job_ids"
    private var savedIds: Set<String>
    
    private init() {
        let stored = UserDefaults.standard.stringArray(forKey: key) ?? []
        savedIds = Set(stored)
    }
    
    func isSaved(jobId: String) -> Bool { savedIds.contains(jobId) }
    
    func save(jobId: String) {
        savedIds.insert(jobId)
        persist()
    }
    
    func remove(jobId: String) {
        savedIds.remove(jobId)
        persist()
    }
    
    private func persist() {
        UserDefaults.standard.set(Array(savedIds), forKey: key)
    }
}
