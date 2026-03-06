import SwiftUI
import PhotosUI

struct CameraView: View {
    @ObservedObject var closetViewModel: ClosetViewModel
    @ObservedObject var outfitViewModel: OutfitViewModel

    @State private var showingImagePicker = false
    @State private var showingCamera = false
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var showingCategoryPicker = false
    @State private var showingSaveSuccess = false
    @State private var detectedColors: [String] = []
    @State private var selectedCategory: ClothingCategory = .tops

    var body: some View {
        NavigationStack {
            VStack(spacing: AppSpacing.lg) {
                if let image = selectedImage {
                    imagePreviewSection(image: image)
                } else {
                    emptyStateSection
                }

                Spacer()

                if selectedImage != nil {
                    actionButtons
                }
            }
            .padding(AppSpacing.md)
            .background(AppColors.background.ignoresSafeArea())
            .navigationTitle("Add Outfit")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if selectedImage != nil {
                        Button("Clear") {
                            selectedImage = nil
                            detectedColors = []
                        }
                    }
                }
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(image: $selectedImage, sourceType: .photoLibrary)
                    .onChange(of: selectedImage) { newValue in
                        if let newValue = newValue {
                            detectColors(from: newValue)
                        }
                    }
            }
            .sheet(isPresented: $showingCamera) {
                CameraPicker(image: $selectedImage)
                    .onChange(of: selectedImage) { newValue in
                        if let newValue = newValue {
                            detectColors(from: newValue)
                        }
                    }
            }
            .alert("Saved!", isPresented: $showingSaveSuccess) {
                Button("OK") {
                    selectedImage = nil
                    detectedColors = []
                }
            } message: {
                Text("Your outfit has been added to the closet!")
            }
        }
    }

    private func imagePreviewSection(image: UIImage) -> some View {
        VStack(spacing: AppSpacing.md) {
            Image(uiImage: image)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxHeight: 400)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)

            if !detectedColors.isEmpty {
                detectedColorsView
            }
        }
    }

    private var detectedColorsView: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text("Detected Colors")
                .font(AppFonts.caption)
                .foregroundColor(AppColors.textSecondary)

            FlowLayout(spacing: AppSpacing.xs) {
                ForEach(detectedColors, id: \.self) { color in
                    HStack(spacing: 4) {
                        Circle()
                            .fill(colorToSwiftUIColor(color))
                            .frame(width: 12, height: 12)
                        Text(color)
                            .font(AppFonts.caption)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
                }
            }
        }
        .padding(AppSpacing.md)
        .background(Color.white)
        .cornerRadius(12)
    }

    private func colorToSwiftUIColor(_ colorName: String) -> Color {
        switch colorName {
        case "Black": return .black
        case "White": return .white
        case "Red": return .red
        case "Blue": return .blue
        case "Green": return .green
        case "Yellow": return .yellow
        case "Orange": return .orange
        case "Purple": return .purple
        default: return .gray
        }
    }

    private var emptyStateSection: some View {
        VStack(spacing: AppSpacing.xl) {
            Spacer()

            Image(systemName: "camera.fill")
                .font(.system(size: 64))
                .foregroundColor(AppColors.accent)

            VStack(spacing: AppSpacing.sm) {
                Text("Add Your Outfit")
                    .font(AppFonts.h2)
                    .foregroundColor(AppColors.textPrimary)

                Text("Take a photo or choose from your library to add outfits to your closet")
                    .font(AppFonts.body)
                    .foregroundColor(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AppSpacing.lg)
            }

            Spacer()
        }
    }

    private var actionButtons: some View {
        VStack(spacing: AppSpacing.md) {
            categoryPicker

            HStack(spacing: AppSpacing.md) {
                Button {
                    showingCamera = true
                } label: {
                    HStack {
                        Image(systemName: "camera")
                        Text("Camera")
                    }
                    .font(AppFonts.body)
                    .frame(maxWidth: .infinity)
                    .padding(AppSpacing.md)
                    .background(AppColors.accent)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }

                PhotosPicker(selection: $selectedItem, matching: .images) {
                    HStack {
                        Image(systemName: "photo.on.rectangle")
                        Text("Library")
                    }
                    .font(AppFonts.body)
                    .frame(maxWidth: .infinity)
                    .padding(AppSpacing.md)
                    .background(Color.gray.opacity(0.1))
                    .foregroundColor(AppColors.textPrimary)
                    .cornerRadius(12)
                }
                .onChange(of: selectedItem) { newValue in
                    Task {
                        if let data = try? await newValue?.loadTransferable(type: Data.self),
                           let image = UIImage(data: data) {
                            await MainActor.run {
                                selectedImage = image
                                detectColors(from: image)
                            }
                        }
                    }
                }
            }

            Button {
                saveOutfit()
            } label: {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Save to Closet")
                }
                .font(AppFonts.body)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding(AppSpacing.md)
                .background(AppColors.primary)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
        }
    }

    private var categoryPicker: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text("Primary Category")
                .font(AppFonts.caption)
                .foregroundColor(AppColors.textSecondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppSpacing.sm) {
                    ForEach(ClothingCategory.allCases, id: \.self) { category in
                        Button {
                            selectedCategory = category
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: category.icon)
                                    .font(.caption)
                                Text(category.rawValue)
                                    .font(AppFonts.caption)
                            }
                            .padding(.horizontal, AppSpacing.sm)
                            .padding(.vertical, AppSpacing.xs)
                            .background(selectedCategory == category ? AppColors.accent : Color.gray.opacity(0.1))
                            .foregroundColor(selectedCategory == category ? .white : AppColors.textPrimary)
                            .cornerRadius(20)
                        }
                    }
                }
            }
        }
    }

    private func detectColors(from image: UIImage) {
        VisionService.shared.detectDominantColors(in: image) { colors in
            DispatchQueue.main.async {
                detectedColors = colors
            }
        }
    }

    private func saveOutfit() {
        guard let image = selectedImage else { return }

        let outfitId = UUID()
        let resizedImage = ImageService.shared.resizeImage(image, toMaxDimension: 1200)

        guard let savedPath = ImageService.shared.saveImage(resizedImage, withId: outfitId) else {
            return
        }

        let newOutfit = Outfit(
            id: outfitId,
            imagePath: savedPath,
            itemIds: [],
            date: Date()
        )

        do {
            try DatabaseService.shared.insertOutfit(newOutfit)

            closetViewModel.addItem(from: image, category: selectedCategory, colors: detectedColors) { _ in
                outfitViewModel.loadOutfits()
            }

            showingSaveSuccess = true
        } catch {
            print("Error saving outfit: \(error)")
        }
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    var sourceType: UIImagePickerController.SourceType

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.image = image.fixedOrientation()
            }
            picker.dismiss(animated: true)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}

struct CameraPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker

        init(_ parent: CameraPicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.image = image.fixedOrientation()
            }
            picker.dismiss(animated: true)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}

#Preview {
    CameraView(closetViewModel: ClosetViewModel(), outfitViewModel: OutfitViewModel())
}
