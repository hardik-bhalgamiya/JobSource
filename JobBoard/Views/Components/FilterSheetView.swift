import SwiftUI

// MARK: - FilterSheetView

struct FilterSheetView: View {
    @Binding var query: SearchQuery
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                // Job Type
                Section("Job Type") {
                    ForEach(JobType.allCases, id: \.self) { type in
                        SelectableRow(
                            title: type.displayName,
                            isSelected: query.jobType == type
                        ) {
                            query.jobType = query.jobType == type ? nil : type
                        }
                    }
                }
                
                // Experience Level
                Section("Experience Level") {
                    ForEach(ExperienceLevel.allCases, id: \.self) { level in
                        SelectableRow(
                            title: level.displayName,
                            isSelected: query.experienceLevel == level
                        ) {
                            query.experienceLevel = query.experienceLevel == level ? nil : level
                        }
                    }
                }
                
                // Remote
                Section("Work Mode") {
                    Toggle("Remote Only", isOn: $query.isRemoteOnly)
                }
                
                // Minimum Salary
                Section("Minimum Annual Salary") {
                    ForEach(salaryTiers, id: \.0) { label, value in
                        SelectableRow(
                            title: label,
                            isSelected: query.salaryMin == value
                        ) {
                            query.salaryMin = query.salaryMin == value ? nil : value
                        }
                    }
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Reset") {
                        query = SearchQuery(text: query.text)
                    }
                    .foregroundStyle(.red)
                    .disabled(query.activeFilterCount == 0)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Apply") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }
    
    private var salaryTiers: [(String, Int)] {
        [
            ("$80,000+", 80_000),
            ("$100,000+", 100_000),
            ("$150,000+", 150_000),
            ("$200,000+", 200_000)
        ]
    }
}

// MARK: - SelectableRow

struct SelectableRow: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .foregroundStyle(.primary)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.blue)
                        .fontWeight(.semibold)
                }
            }
        }
    }
}

// MARK: - SortSheetView

struct SortSheetView: View {
    @Binding var selected: SortOption
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(SortOption.allCases) { option in
                    Button {
                        selected = option
                        dismiss()
                    } label: {
                        HStack {
                            Text(option.rawValue)
                                .foregroundStyle(.primary)
                            Spacer()
                            if selected == option {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.blue)
                                    .fontWeight(.semibold)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Sort By")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - ActiveFiltersView

struct ActiveFiltersView: View {
    let query: SearchQuery
    let onClear: () -> Void
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                if let type = query.jobType {
                    FilterChip(label: type.displayName)
                }
                if let level = query.experienceLevel {
                    FilterChip(label: level.displayName)
                }
                if query.isRemoteOnly {
                    FilterChip(label: "Remote Only")
                }
                if let min = query.salaryMin {
                    let formatter = NumberFormatter()
                    let _ = { formatter.numberStyle = .currency; formatter.maximumFractionDigits = 0 }()
                    FilterChip(label: "\(formatter.string(from: NSNumber(value: min)) ?? "$\(min)")+ / yr")
                }
                
                Button("Clear All", action: onClear)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.red)
                    .padding(.leading, 4)
            }
            .padding(.vertical, 2)
        }
    }
}

struct FilterChip: View {
    let label: String
    
    var body: some View {
        Text(label)
            .font(.caption.weight(.medium))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Color.blue.opacity(0.12))
            .foregroundStyle(.blue)
            .clipShape(Capsule())
    }
}
