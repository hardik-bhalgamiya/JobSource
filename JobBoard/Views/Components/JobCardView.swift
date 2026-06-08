import SwiftUI

/// A visually rich card representing a single job in the list.
struct JobCardView: View {
    let job: Job
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header row
            HStack(alignment: .top, spacing: 12) {
                CompanyLogoView(company: job.company, size: 44)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(job.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                    
                    Text(job.company.name)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                Text(job.postedAgo)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            
            // Location & remote badge
            HStack(spacing: 6) {
                Image(systemName: "mappin.and.ellipse")
                    .imageScale(.small)
                    .foregroundStyle(.secondary)
                Text(job.location.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                if job.isRemote {
                    RemoteBadge()
                }
            }
            
            Divider()
            
            // Footer row
            HStack {
                SalaryPillView(salary: job.salary)
                
                Spacer()
                
                JobTypeBadge(jobType: job.jobType)
                ExperienceBadge(level: job.experienceLevel)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 2)
    }
}

// MARK: - CompanyLogoView

struct CompanyLogoView: View {
    let company: Company
    let size: CGFloat
    
    private var initials: String {
        let words = company.name.components(separatedBy: " ")
        return words.prefix(2).compactMap { $0.first }.map(String.init).joined()
    }
    
    private var backgroundColor: Color {
        let hue = Double(company.id.hashValue & 0xFF) / 255.0
        return Color(hue: hue, saturation: 0.5, brightness: 0.85)
    }
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.25, style: .continuous)
                .fill(backgroundColor.gradient)
            
            Text(initials)
                .font(.system(size: size * 0.35, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Badge Views

struct RemoteBadge: View {
    var body: some View {
        Text("Remote")
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(Color.green.opacity(0.15))
            .foregroundStyle(.green)
            .clipShape(Capsule())
    }
}

struct JobTypeBadge: View {
    let jobType: JobType
    
    var body: some View {
        Text(jobType.displayName)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(Color.blue.opacity(0.12))
            .foregroundStyle(.blue)
            .clipShape(Capsule())
    }
}

struct ExperienceBadge: View {
    let level: ExperienceLevel
    
    var color: Color {
        switch level {
        case .entry:     return .purple
        case .mid:       return .teal
        case .senior:    return .orange
        case .lead:      return .red
        case .executive: return .pink
        }
    }
    
    var body: some View {
        Text(level.displayName)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(color.opacity(0.12))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}

struct SalaryPillView: View {
    let salary: SalaryRange
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "dollarsign.circle.fill")
                .foregroundStyle(.green)
                .imageScale(.small)
            Text(salary.shortFormatted)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.primary)
        }
    }
}

// MARK: - Preview

#Preview {
    List {
        JobCardView(job: MockData.allJobs[0])
            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
    }
    .listStyle(.plain)
    .background(Color(.systemGroupedBackground))
}
