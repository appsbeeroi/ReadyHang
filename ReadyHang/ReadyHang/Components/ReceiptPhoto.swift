import SwiftUI
import PhotosUI
import UIKit

struct CameraPicker: UIViewControllerRepresentable {
    let onImage: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker

        init(parent: CameraPicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.onImage(image)
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

struct ReceiptPhotoControl: View {
    let image: UIImage?
    let onPick: (UIImage) -> Void
    let onRemove: () -> Void
    @State private var item: PhotosPickerItem?
    @State private var showCamera = false
    @State private var showViewer = false

    private var cameraAvailable: Bool {
        UIImagePickerController.isSourceTypeAvailable(.camera)
    }

    var body: some View {
        VStack(spacing: 12) {
            if let image {
                preview(image)
            } else {
                placeholder
            }
            HStack(spacing: 10) {
                PhotosPicker(selection: $item, matching: .images) {
                    Label(image == nil ? "From photos" : "Replace", systemImage: "photo.on.rectangle")
                }
                .buttonStyle(GlassButtonStyle())
                if cameraAvailable {
                    Button {
                        showCamera = true
                    } label: {
                        Label("Camera", systemImage: "camera")
                    }
                    .buttonStyle(GlassButtonStyle(accent: .frost))
                }
            }
        }
        .onChange(of: item) { _, newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self), let picked = UIImage(data: data) {
                    onPick(picked)
                }
                item = nil
            }
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraPicker(onImage: onPick)
                .ignoresSafeArea()
        }
        .fullScreenCover(isPresented: $showViewer) {
            if let image {
                PhotoViewer(image: image)
            }
        }
    }

    private func preview(_ image: UIImage) -> some View {
        Button {
            showViewer = true
        } label: {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(height: 190)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(alignment: .topTrailing) {
                    Button {
                        HapticService.tap()
                        onRemove()
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color.cream)
                            .frame(width: 36, height: 36)
                            .background(Circle().fill(Color.cherry))
                    }
                    .buttonStyle(PressStyle(scale: 0.85))
                    .padding(10)
                }
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Color.gold.opacity(0.5), lineWidth: 1))
        }
        .buttonStyle(PressStyle())
    }

    private var placeholder: some View {
        HStack(spacing: 14) {
            Image(.elementTicket)
                .resizable()
                .scaledToFit()
                .frame(width: 46, height: 70)
                .rotationEffect(.degrees(-8))
            VStack(alignment: .leading, spacing: 4) {
                Text("Snap the paper ticket")
                    .font(.fredoka(18, .semibold))
                    .foregroundStyle(Color.cream)
                Text("If the slip gets lost, the photo stays here.")
                    .font(.nunito(14, .semibold))
                    .foregroundStyle(Color.mist)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.lilac.opacity(0.5), style: StrokeStyle(lineWidth: 1.5, dash: [6, 6]))
        )
    }
}

struct PhotoViewer: View {
    let image: UIImage
    @Environment(\.dismiss) private var dismiss
    @State private var scale: CGFloat = 1
    @State private var settledScale: CGFloat = 1
    @State private var offset: CGSize = .zero
    @State private var settledOffset: CGSize = .zero

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.plumNight.ignoresSafeArea()
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .scaleEffect(scale)
                .offset(offset)
                .gesture(zoom.simultaneously(with: pan))
                .onTapGesture(count: 2) {
                    withAnimation(.spring) {
                        scale = scale > 1 ? 1 : 2.4
                        settledScale = scale
                        offset = .zero
                        settledOffset = .zero
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            BubbleButton(symbol: "xmark") { dismiss() }
                .padding(.trailing, 20)
                .padding(.top, 16)
        }
    }

    private var zoom: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                scale = max(1, min(5, settledScale * value.magnification))
            }
            .onEnded { _ in
                settledScale = scale
                if scale == 1 {
                    withAnimation(.spring) {
                        offset = .zero
                        settledOffset = .zero
                    }
                }
            }
    }

    private var pan: some Gesture {
        DragGesture()
            .onChanged { value in
                guard scale > 1 else { return }
                offset = CGSize(width: settledOffset.width + value.translation.width, height: settledOffset.height + value.translation.height)
            }
            .onEnded { _ in
                settledOffset = offset
            }
    }
}
