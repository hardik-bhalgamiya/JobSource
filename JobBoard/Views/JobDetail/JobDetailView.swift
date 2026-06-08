import SwiftUI

struct JobDetailView: View {
    let job: Job
    @StateObject private var viewModel: JobDetailViewModel
    @Environment(\.dismiss) private var dismiss
    
    init(job: Job) {
        self.job = job
        // Use a lightweight ViewModel initializer that doesn't require full DI container here.
        // In a production app, pass via @EnvironmentObject or use a factory.
        _viewModel = StateObject(wrappedValue: JobDetailViewModel(
            job: job,
            jobService: MockJobService()
        ))
    }
    
    var body: some View {
        Group {
            switch viewModel.viewState {
            case .loading:
                LoadingView()
            case .success(let job):
                JobDetailContent(job: job, isSaved: viewModel.isSaved, onToggleSave: viewModel.toggleSave)
            case .failure(let error):
                ErrorStateView(error: error, onRetry: viewModel.retry)
            default:
                EmptyView()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    viewModel.toggleSave()
                } label: {
                    Image(systemName: viewModel.isSaved ? "bookmark.fill" : "bookmark")
                        .fontWeight(.medium)
                        .foregroundStyle(viewModel.isSaved ? .orange : .primary)
                }
            }
        }
        .task { viewModel.onAppear() }
    }
}

// MARK: - JobDetailContent

struct JobDetailContent: View {
    let job: Job
    let isSaved: Bool
    let onToggleSave: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Hero header
                DetailHeaderView(job: job)
                
                Divider()
                    .padding(.vertical, 20)
                
                VStack(alignment: .leading, spacing: 24) {
                    // Key info grid
                    JobMetaGridView(job: job)
                    
                    // Description
                    SectionBlock(title: "About the Role") {
                        Text(job.description)
                            .font(.body)
                            .foregroundStyle(.primary)
                            .lineSpacing(5)
                    }
                    
                    // Requirements
                    SectionBlock(title: "Requirements") {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(job.requirements, id: \.self) { req in
                                HStack(alignment: .top, spacing: 10) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.green)
                                        .imageScale(.small)
                                        .padding(.top, 2)
                                    Text(req)
                                        .font(.subheadline)
                                        .foregroundStyle(.primary)
                                }
                            }
                        }
                    }
                    
                    // Benefits
                    if !job.benefits.isEmpty {
                        SectionBlock(title: "Benefits & Perks") {
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                                ForEach(job.benefits, id: \.self) { benefit in
                                    HStack(spacing: 6) {
                                        Image(systemName: "star.fill")
                                            .foregroundStyle(.orange)
                                            .imageScale(.small)
                                        Text(benefit)
                                            .font(.caption)
                                            .foregroundStyle(.primary)
                                            .lineLimit(2)
                                        Spacer()
                                    }
                                    .padding(10)
                                    .background(Color(.tertiarySystemGroupedBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                }
                            }
                        }
                    }
                    
                    // Tags
                    if !job.tags.isEmpty {
                        SectionBlock(title: "Skills & Technologies") {
                            FlowLayout(spacing: 8) {
                                ForEach(job.tags, id: \.self) { tag in
                                    Text(tag)
                                        .font(.caption.weight(.medium))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color(.systemFill))
                                        .foregroundStyle(.primary)
                                        .clipShape(Capsule())
                                }
                            }
                        }
                    }
                    
                    // Company section
                    CompanyDetailBlock(company: job.company)
                    
                    // Apply button
                    Button {
                        // In a real app, open URL or application flow
                    } label: {
                        Text("Apply Now")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.blue)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .background(Color(.systemGroupedBackground))
    }
}

// MARK: - DetailHeaderView

struct DetailHeaderView: View {
    let job: Job
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 14) {
                CompanyLogoView(company: job.company, size: 64)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(job.title)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.primary)
                    
                    Text(job.company.name)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    
                    HStack(spacing: 6) {
                        Image(systemName: "mappin.and.ellipse")
                            .imageScale(.small)
                            .foregroundStyle(.secondary)
                        Text(job.location.displayName)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        
                        if job.isRemote {
                            RemoteBadge()
                        }
                    }
                }
            }
            
            SalaryPillView(salary: job.salary)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
    }
}

// MARK: - JobMetaGridView

struct JobMetaGridView: View {
    let job: Job
    
    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            MetaCell(icon: "briefcase.fill", label: "Type", value: job.jobType.displayName, color: .blue)
            MetaCell(icon: "chart.bar.fill", label: "Level", value: job.experienceLevel.displayName, color: .purple)
            MetaCell(icon: "dollarsign.circle.fill", label: "Salary", value: job.salary.shortFormatted, color: .green)
            MetaCell(icon: "calendar", label: "Posted", value: job.postedAgo, color: .orange)
        }
    }
}

struct MetaCell: View {
    let icon: String
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .imageScale(.medium)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

// MARK: - CompanyDetailBlock

struct CompanyDetailBlock: View {
    let company: Company
    
    var body: some View {
        SectionBlock(title: "About \(company.name)") {
            VStack(alignment: .leading, spacing: 12) {
                Text(company.description)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .lineSpacing(4)
                
                Divider()
                
                HStack(spacing: 0) {
                    CompanyInfoItem(icon: "building.2.fill", label: "Industry", value: company.industry)
                    Divider().frame(height: 40)
                    CompanyInfoItem(icon: "person.3.fill", label: "Size", value: company.size.displayName)
                    if let founded = company.founded {
                        Divider().frame(height: 40)
                        CompanyInfoItem(icon: "calendar.badge.clock", label: "Founded", value: "\(founded)")
                    }
                }
                
                if let website = company.website, let url = URL(string: website) {
                    Link(destination: url) {
                        HStack(spacing: 6) {
                            Image(systemName: "globe")
                            Text(website.replacingOccurrences(of: "https://", with: ""))
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .imageScale(.small)
                        }
                        .font(.caption)
                        .foregroundStyle(.blue)
                    }
                }
            }
            .padding(14)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }
}

struct CompanyInfoItem: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundStyle(.secondary)
                .imageScale(.medium)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - SectionBlock

struct SectionBlock<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.primary)
            content()
        }
    }
}

// MARK: - FlowLayout

/// A simple wrapping layout for tag chips.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        let height = rows.map { $0.map { $0.size.height }.max() ?? 0 }.reduce(0, +) + spacing * CGFloat(max(rows.count - 1, 0))
        return CGSize(width: proposal.width ?? 0, height: height)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        var y = bounds.minY
        for row in rows {
            var x = bounds.minX
            let rowHeight = row.map { $0.size.height }.max() ?? 0
            for item in row {
                item.subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(item.size))
                x += item.size.width + spacing
            }
            y += rowHeight + spacing
        }
    }
    
    private struct RowItem {
        let subview: LayoutSubview
        let size: CGSize
    }
    
    private func computeRows(proposal: ProposedViewSize, subviews: Subviews) -> [[RowItem]] {
        let maxWidth = proposal.width ?? .infinity
        var rows: [[RowItem]] = []
        var currentRow: [RowItem] = []
        var currentX: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if !currentRow.isEmpty && currentX + size.width > maxWidth {
                rows.append(currentRow)
                currentRow = []
                currentX = 0
            }
            currentRow.append(RowItem(subview: subview, size: size))
            currentX += size.width + spacing
        }
        if !currentRow.isEmpty { rows.append(currentRow) }
        return rows
    }
}
