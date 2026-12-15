import Combine
import Foundation

enum Route: Hashable {
    case login
    case register
    case homeScreen
}

class AppState: ObservableObject {
    @Published var routes: [Route] = []
}
