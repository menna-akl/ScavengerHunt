import SwiftUI

struct TaskListView: View {
    @EnvironmentObject var store: TaskStore

    var body: some View {
        NavigationStack {
            List(store.tasks) { task in
                NavigationLink(value: task.id) {
                    HStack {
                        Text(task.title)
                        Spacer()
                        CompletionIndicator(isCompleted: task.isCompleted)
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Photo Scavenger Hunt")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: HuntTask.ID.self) { id in
                TaskDetailView(taskID: id)
            }
        }
    }
}

struct CompletionIndicator: View {
    let isCompleted: Bool

    var body: some View {
        Image(systemName: isCompleted ? "checkmark.circle" : "circle")
            .font(.title2)
            .foregroundStyle(isCompleted ? Color.green : Color.red)
    }
}
