import SwiftUI

struct ContentView: View {
    @StateObject private var closetViewModel = ClosetViewModel()
    @StateObject private var outfitViewModel = OutfitViewModel()
    @StateObject private var suggestionsViewModel = SuggestionsViewModel()

    var body: some View {
        TabView {
            ClosetView(viewModel: closetViewModel)
                .tabItem {
                    Label("Closet", systemImage: "tshirt")
                }

            OutfitsView(viewModel: outfitViewModel, closetViewModel: closetViewModel)
                .tabItem {
                    Label("Outfits", systemImage: "rectangle.stack")
                }

            CameraView(closetViewModel: closetViewModel, outfitViewModel: outfitViewModel)
                .tabItem {
                    Label("Add", systemImage: "camera")
                }

            SuggestionsView(
                viewModel: suggestionsViewModel,
                closetViewModel: closetViewModel,
                outfitViewModel: outfitViewModel
            )
            .tabItem {
                Label("Suggest", systemImage: "lightbulb")
            }
        }
        .tint(Color.accentColor)
        .onAppear {
            closetViewModel.loadItems()
            outfitViewModel.loadOutfits()
        }
    }
}

#Preview {
    ContentView()
}
