import Foundation
import Combine

/// ViewModel for the job listing and search screen.
/// Drives all state changes via @Published properties; views are purely reactive.
@MainActor
final class JobListViewModel: ObservableObject {
    
    // MARK: - Published State
    
    @Published private(set) var viewState: ViewState<[Job]> = .idle
    @Published var searchQuery: SearchQuery = SearchQuery()
    @Published var sortOption: SortOption = .newest
    @Published var selectedJob: Job? = nil
    
    // MARK: - Derived
    
    var jobs: [Job] {
        if case .success(let jobs) = viewState { return jobs }
        return []
    }
    
    var isLoading: Bool { viewState.isLoading }
    
    var hasActiveFilters: Bool { searchQuery.activeFilterCount > 0 }
    
    // MARK: - Private
    
    private let jobService: JobServiceProtocol
    private var searchTask: Task<Void, Never>?
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Init
    
    init(jobService: JobServiceProtocol) {
        self.jobService = jobService
        setupSearchDebounce()
    }
    
    // MARK: - Public Actions
    
    /// Initial load when the view appears.
    func onAppear() {
        guard case .idle = viewState else { return }
        loadJobs()
    }
    
    /// Explicit pull-to-refresh.
    func refresh() {
        loadJobs()
    }
    
    /// Called when search text changes or filters are toggled.
    func searchChanged() {
        // Debounced via Combine pipeline in setupSearchDebounce()
    }
    
    /// Clears all filters and search text.
    func clearFilters() {
        searchQuery = SearchQuery()
    }
    
    /// Updates the sort option and reloads.
    func updateSort(_ option: SortOption) {
        guard option != sortOption else { return }
        sortOption = option
        loadJobs()
    }
    
    // MARK: - Private
    
    private func setupSearchDebounce() {
        // Debounce search text by 350ms; react to any query or sort change
        Publishers.CombineLatest($searchQuery, $sortOption)
            .debounce(for: .milliseconds(350), scheduler: RunLoop.main)
            .dropFirst() // Don't fire on initial subscription
            .sink { [weak self] _, _ in
                self?.loadJobs()
            }
            .store(in: &cancellables)
    }
    
    private func loadJobs() {
        searchTask?.cancel()
        viewState = .loading
        
        searchTask = Task {
            do {
                let results = try await jobService.fetchJobs(query: searchQuery, sort: sortOption)
                guard !Task.isCancelled else { return }
                
                viewState = results.isEmpty ? .empty : .success(results)
            } catch is CancellationError {
                // Silently ignore task cancellation
            } catch let error as AppError {
                guard !Task.isCancelled else { return }
                viewState = .failure(error)
            } catch {
                guard !Task.isCancelled else { return }
                viewState = .failure(.unknown(error.localizedDescription))
            }
        }
    }
}
