import UIKit

@MainActor
final class AppCoordinator {
    private let navigationController: UINavigationController
    private let environment: AppEnvironment

    init(navigationController: UINavigationController, environment: AppEnvironment) {
        self.navigationController = navigationController
        self.environment = environment
    }

    func start() {
        let viewModel = NameSparkViewModel(apiClient: environment.apiClient)
        let viewController = NameSparkViewController(viewModel: viewModel)

        viewController.onSelectResult = { [weak self] result in
            self?.showDetail(for: result)
        }

        navigationController.setViewControllers([viewController], animated: false)
    }

    private func showDetail(for result: NameSearchResult) {
        let viewModel = NameDetailViewModel(
            nameID: result.id,
            seedName: result.name,
            apiClient: environment.apiClient
        )
        
        viewModel.onFavoriteUpdated = { [weak self] updatedDetail in self?.updateResult(with: updatedDetail) }
        
        let viewController = NameDetailViewController(viewModel: viewModel)

        navigationController.pushViewController(viewController, animated: true)
    }
    
    private func updateResult(with detail: NameDetail) {
        guard let sparkVC = navigationController.viewControllers.first as? NameSparkViewController else { return }
        sparkVC.viewModel.updateFavoriteState(id: detail.id, isFavorite: detail.isFavorite)
    }
    
}
