import SwiftUI

struct SearchBarView: View {
    @Binding var text: String
    let onFilterTap: () -> Void
    @FocusState private var isFocused: Bool
    
    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                    .imageScale(.medium)
                
                TextField("Search jobs, companies…", text: $text)
                    .submitLabel(.search)
                    .focused($isFocused)
                    .autocorrectionDisabled()
                
                if !text.isEmpty {
                    Button {
                        text = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color(.tertiarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            
            Button(action: onFilterTap) {
                Image(systemName: "slider.horizontal.3")
                    .imageScale(.medium)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                    .frame(width: 42, height: 42)
                    .background(Color(.tertiarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
    }
}
