import SwiftUI
import PhotosUI
import MapKit

struct TaskDetailView: View {
    @EnvironmentObject var store: TaskStore
    let taskID: HuntTask.ID

    @State private var showPicker = false
    @State private var showDeniedAlert = false
    @State private var position: MapCameraPosition = .region(
        MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 39.5, longitude: -98.35),
                           span: MKCoordinateSpan(latitudeDelta: 50, longitudeDelta: 60))
    )

    private var task: HuntTask? { store.tasks.first { $0.id == taskID } }

    var body: some View {
        if let task {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    CompletionIndicator(isCompleted: task.isCompleted)
                    Text(task.title)
                }
                Text(task.description)

                Map(position: $position) {
                    if let coordinate = task.coordinate {
                        Annotation("", coordinate: coordinate, anchor: .bottom) {
                            PhotoPin(image: task.image)
                        }
                    }
                }

                if !task.isCompleted {
                    Button {
                        Task { await requestAccessThenPick() }
                    } label: {
                        Text("Attach Photo")
                            .font(.body)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 6))
                    }
                }
            }
            .padding()
            .navigationTitle(task.title)
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showPicker) {
                PhotoPicker { result in
                    showPicker = false
                    if let result { Task { await handle(result) } }
                }
            }
            .alert("Photo Access Needed", isPresented: $showDeniedAlert) {
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Allow access to all photos in Settings so we can read where your photo was taken.")
            }
        } else {
            Text("Task not found")
        }
    }

    private func requestAccessThenPick() async {
        var status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        if status == .notDetermined {
            status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        }
        if status != .authorized { showDeniedAlert = true }
        showPicker = true
    }

    private func handle(_ result: PHPickerResult) async {
        let provider = result.itemProvider
        guard provider.canLoadObject(ofClass: UIImage.self) else { return }
        let image: UIImage? = await withCheckedContinuation { cont in
            provider.loadObject(ofClass: UIImage.self) { obj, _ in
                cont.resume(returning: obj as? UIImage)
            }
        }
        guard let image else { return }

        var coordinate: CLLocationCoordinate2D?
        if let id = result.assetIdentifier {
            let assets = PHAsset.fetchAssets(withLocalIdentifiers: [id], options: nil)
            coordinate = assets.firstObject?.location?.coordinate
        }

        store.complete(taskID: taskID, image: image, coordinate: coordinate)

        if let coordinate {
            withAnimation {
                position = .region(MKCoordinateRegion(
                    center: coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)))
            }
        }
    }
}

private struct PhotoPin: View {
    let image: UIImage?

    var body: some View {
        VStack(spacing: 0) {
            Group {
                if let image {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    Color.gray
                }
            }
            .frame(width: 40, height: 40)
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .padding(4)
            .background(.white, in: RoundedRectangle(cornerRadius: 8))

            Triangle()
                .fill(.white)
                .frame(width: 14, height: 8)
                .rotationEffect(.degrees(180))
        }
        .shadow(radius: 2)
    }
}

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}
