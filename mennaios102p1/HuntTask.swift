import SwiftUI
import CoreLocation

struct HuntTask: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    var image: UIImage? = nil
    var coordinate: CLLocationCoordinate2D? = nil
    var isCompleted: Bool = false
}

@MainActor
final class TaskStore: ObservableObject {
    @Published var tasks: [HuntTask] = [
        HuntTask(title: "Your favorite local restaurant",
                 description: "What's your favorite place to eat in town?"),
        HuntTask(title: "Your favorite local cafe",
                 description: "Where do you go for your coffee fix?"),
        HuntTask(title: "Your go-to brunch place",
                 description: "Where do you go when you want a great brunch?"),
        HuntTask(title: "Your favorite hiking spot",
                 description: "Where do you go to be one with nature?")
    ]

    func complete(taskID: HuntTask.ID, image: UIImage, coordinate: CLLocationCoordinate2D?) {
        guard let i = tasks.firstIndex(where: { $0.id == taskID }) else { return }
        tasks[i].image = image
        tasks[i].coordinate = coordinate
        tasks[i].isCompleted = true
    }
}
