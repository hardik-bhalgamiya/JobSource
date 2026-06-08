import SwiftUI

struct JobListView: View {
    @EnvironmentObject private var viewModel: JobListViewModel
    @State private var showFilterSheet = false
    @State private var showSortSheet = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Search bar
            SearchBarView(
                text: $viewModel.searchQuery.text,
                onFilterTap: { showFilterSheet = true }
            )
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            
            // Active filters summary
            if viewModel.hasActiveFilters {
                ActiveFiltersView(
                    query: viewModel.searchQuery,
                    onClear: { viewModel.clearFilters() }
                )
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
            }
            
            // Sort bar
            SortBarView(
                selected: viewModel.sortOption,
                count: viewModel.jobs.count,
                isLoading: viewModel.isLoading,
                onSortChange: { viewModel.updateSort($0) }
            )
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
            
            Divider()
            
            // Content
            contentBody
        }
        .navigationTitle("Job Board")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showSortSheet = true
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                        .fontWeight(.medium)
                }
            }
        }
        .sheet(isPresented: $showFilterSheet) {
            FilterSheetView(query: $viewModel.searchQuery)
        }
        .sheet(isPresented: $showSortSheet) {
            SortSheetView(selected: $viewModel.sortOption)
        }
        .task {
            viewModel.onAppear()
        }
    }
    
    @ViewBuilder
    private var contentBody: some View {
        switch viewModel.viewState {
        case .idle, .loading:
            LoadingView()
        case .success(let jobs):
            JobScrollList(jobs: jobs, onRefresh: viewModel.refresh)
        case .empty:
            EmptyStateView(
                query: viewModel.searchQuery,
                onClear: { viewModel.clearFilters() }
            )
        case .failure(let error):
            ErrorStateView(error: error, onRetry: viewModel.refresh)
        }
    }
}

// MARK: - JobScrollList

struct JobScrollList: View {
    let jobs: [Job]
    let onRefresh: () -> Void
    
    var body: some View {
        List {
            ForEach(jobs) { job in
                NavigationLink(destination: JobDetailView(job: job)) {
                    JobCardView(job: job)
                        .padding(.vertical, 4)
                }
                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            }
        }
        .listStyle(.plain)
        .refreshable { onRefresh() }
        .animation(.easeInOut(duration: 0.25), value: jobs.map(\.id))
    }
}

// MARK: - SortBarView

struct SortBarView: View {
    let selected: SortOption
    let count: Int
    let isLoading: Bool
    let onSortChange: (SortOption) -> Void
    
    var body: some View {
        HStack {
            Group {
                if isLoading {
                    Text("Loading…")
                        .foregroundStyle(.secondary)
                } else {
                    Text("\(count) job\(count == 1 ? "" : "s") found")
                        .foregroundStyle(.secondary)
                }
            }
            .font(.subheadline)
            
            Spacer()
            
            Menu {
                ForEach(SortOption.allCases) { option in
                    Button {
                        onSortChange(option)
                    } label: {
                        Label(option.rawValue, systemImage: selected == option ? "checkmark" : "")
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(selected.rawValue)
                    Image(systemName: "chevron.up.chevron.down")
                        .imageScale(.small)
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.primary)
            }
        }
    }
}
