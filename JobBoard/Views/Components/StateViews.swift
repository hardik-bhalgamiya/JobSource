import SwiftUI

// MARK: - LoadingView

struct LoadingView: View {
    var body: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.3)
            
            Text("Finding great jobs…")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
}

// MARK: - EmptyStateView

struct EmptyStateView: View {
    let query: SearchQuery
    let onClear: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "briefcase.circle")
                .font(.system(size: 56))
                .foregroundStyle(.secondary)
            
            VStack(spacing: 8) {
                Text("No jobs found")
                    .font(.title3.weight(.semibold))
                
                if !query.text.isEmpty {
                    Text("No results for \(query.text)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                } else {
                    Text("Try adjusting your filters\nto find more jobs.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            
            if query.activeFilterCount > 0 || !query.text.isEmpty {
                Button("Clear Filters", action: onClear)
                    .buttonStyle(.bordered)
                    .tint(.blue)
            }
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
}

// MARK: - ErrorStateView

struct ErrorStateView: View {
    let error: AppError
    let onRetry: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: error.systemImageName)
                .font(.system(size: 56))
                .foregroundStyle(.red.opacity(0.8))
            
            VStack(spacing: 8) {
                Text("Something went wrong")
                    .font(.title3.weight(.semibold))
                
                Text(error.errorDescription ?? "An unexpected error occurred.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: onRetry) {
                Label("Try Again", systemImage: "arrow.clockwise")
            }
            .buttonStyle(.bordered)
            .tint(.blue)
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
}

// MARK: - Previews

#Preview("Loading") {
    LoadingView()
}

#Preview("Empty — No Query") {
    EmptyStateView(query: SearchQuery(), onClear: {})
}

#Preview("Empty — With Query") {
    EmptyStateView(
        query: SearchQuery(text: "Blockchain Evangelist"),
        onClear: {}
    )
}

#Preview("Error") {
    ErrorStateView(error: .networkUnavailable, onRetry: {})
}
