import XCTest
@testable import ProMomStarter

@MainActor
final class NameSparkViewModelTests: XCTestCase {
    func testUpdateStartingLetterKeepsSingleUppercaseCharacter() {
        let viewModel = NameSparkViewModel(apiClient: MockNameSparkAPIClient())

        viewModel.updateStartingLetter("mila")

        XCTAssertEqual(viewModel.state.startingLetter, "M")
    }

    func testToggleOriginAddsAndRemovesSelection() {
        let viewModel = NameSparkViewModel(apiClient: MockNameSparkAPIClient())

        viewModel.toggleOrigin(.arabic)
        XCTAssertEqual(viewModel.state.selectedOrigins, [.arabic])

        viewModel.toggleOrigin(.arabic)
        XCTAssertTrue(viewModel.state.selectedOrigins.isEmpty)
    }
    
    func testUpdateFavoriteStateUpdatesMatchingResult() async {
          let mock = MockNameSparkAPIClient()
          mock.searchResults = [
              NameSearchResult(id: "ayla", name: "Ayla", meaning: "Moonlight", gender: .girl, origin: .arabic, matchScore: 40, isFavorite: false)
          ]
          let viewModel = NameSparkViewModel(apiClient: mock)
                                       
          viewModel.setGender(at: 1)
          viewModel.findNames()
                                                                                                                                                     
          try? await Task.sleep(nanoseconds: 100_000_000)
                                                                                                                                                     
          viewModel.updateFavoriteState(id: "ayla", isFavorite: true)
                                                                                                                                                     
          XCTAssertEqual(viewModel.state.results.first?.isFavorite, true)
      }
}

private final class MockNameSparkAPIClient: NameSparkAPIClientProtocol {
  var searchResults: [NameSearchResult] = []

  func search(request: NameSparkSearchRequest) async throws -> [NameSearchResult] {
      searchResults
  }

  func fetchDetail(id: String) async throws -> NameDetail {
      fatalError("Not needed for this test")
  }

  func updateFavorite(id: String, isFavorite: Bool) async throws -> NameDetail {
      fatalError("Not needed for this test")
  }
}
