import Foundation

/// Central dependency container for injecting services into ViewModels.
/// Conforms to the Service Locator pattern, making it easy to swap implementations for testing.
final class DependencyContainer {
    
    // MARK: - Services (lazily instantiated singletons within this container)
    
    private lazy var jobService: JobServiceProtocol = {
        // Swap MockJobService for a real NetworkJobService when an API is available
        MockJobService()
    }()
    
    // MARK: - Factory Methods
    
    @MainActor func makeJobListViewModel() -> JobListViewModel {
        JobListViewModel(jobService: jobService)
    }
    
    @MainActor func makeJobDetailViewModel(job: Job) -> JobDetailViewModel {
        JobDetailViewModel(job: job, jobService: jobService)
    }
}
