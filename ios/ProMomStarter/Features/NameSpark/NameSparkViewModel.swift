import Foundation

@MainActor
protocol NameSparkViewModelDelegate: AnyObject {
    func nameSparkViewModelDidUpdate(_ viewModel: NameSparkViewModel)
}

@MainActor
final class NameSparkViewModel {
    struct State {
        var selectedGender: NameGender?
        var selectedOrigins: Set<NameOrigin> = []
        var startingLetter = ""
        var isLoading = false
        var hasPerformedSearch = false
        var results: [NameSearchResult] = []
        var errorMessage: String?
    }

    weak var delegate: NameSparkViewModelDelegate?
    private(set) var state = State()

    private let apiClient: NameSparkAPIClientProtocol
    private var currentSearchTask: Task<Void, Never>?

    init(apiClient: NameSparkAPIClientProtocol) {
        self.apiClient = apiClient
    }

    func viewDidLoad() {
        delegate?.nameSparkViewModelDidUpdate(self)
    }

    var isFindButtonEnabled: Bool {
        state.selectedGender != nil || !state.selectedOrigins.isEmpty || !state.startingLetter.isEmpty
    }

    func setGender(at index: Int) {
        switch index {
        case 1:
            state.selectedGender = .girl
        case 2:
            state.selectedGender = .boy
        case 3:
            state.selectedGender = .unisex
        default:
            state.selectedGender = nil
        }

        delegate?.nameSparkViewModelDidUpdate(self)
    }

    func toggleOrigin(_ origin: NameOrigin) {
        if state.selectedOrigins.contains(origin) {
            state.selectedOrigins.remove(origin)
        } else {
            state.selectedOrigins.insert(origin)
        }

        delegate?.nameSparkViewModelDidUpdate(self)
    }

    func updateStartingLetter(_ rawValue: String) {
        state.startingLetter = rawValue
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
            .prefix(1)
            .description

        delegate?.nameSparkViewModelDidUpdate(self)
    }

    func result(at indexPath: IndexPath) -> NameSearchResult? {
        guard state.results.indices.contains(indexPath.row) else { return nil }
        return state.results[indexPath.row]
    }

    func findNames() {
        
        guard isFindButtonEnabled else { return }
        
        state.isLoading = true
        state.errorMessage = nil
        delegate?.nameSparkViewModelDidUpdate(self)
        
        currentSearchTask?.cancel()
        currentSearchTask = Task {
            do {
                let req = NameSparkSearchRequest(gender: state.selectedGender, origins: Array(state.selectedOrigins), startingLetter: state.startingLetter.isEmpty ? nil : state.startingLetter, limit: nil
                )
                let results = try await apiClient.search(request: req)
                guard !Task.isCancelled else { return }
                
                state.results = results
                state.hasPerformedSearch = true
                state.isLoading = false
                delegate?.nameSparkViewModelDidUpdate(self)
            } catch {
                guard !Task.isCancelled else { return }
                state.results = []
                state.hasPerformedSearch = true
                state.isLoading = false
                state.errorMessage = "Search failed. Check your connection."
                delegate?.nameSparkViewModelDidUpdate(self)
            }
        }
        
    }
    
    
    func updateFavoriteState(id: String, isFavorite: Bool) {
    guard let index = state.results.firstIndex(where: { $0.id == id }) else { return }
      state.results[index] = NameSearchResult(
          id: state.results[index].id,
          name: state.results[index].name,
          meaning: state.results[index].meaning,
          gender: state.results[index].gender,
          origin: state.results[index].origin,
          matchScore: state.results[index].matchScore,
          isFavorite: isFavorite
      )
      delegate?.nameSparkViewModelDidUpdate(self)
    }
}
