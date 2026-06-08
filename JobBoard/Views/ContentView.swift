import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var viewModel: JobListViewModel
    
    var body: some View {
        NavigationStack {
            JobListView()
        }
        .tint(Color("AccentColor"))
    }
}
