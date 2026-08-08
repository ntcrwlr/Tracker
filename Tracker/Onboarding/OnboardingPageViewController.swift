//
//  OnboardingPageViewController.swift
//  Tracker
//
//  Created by Сергей Бушков on 30.07.2026.
//

import UIKit

protocol OnboardingPageDelegate: AnyObject {
    func didUpdatePage(index: Int)
}

final class OnboardingPageViewController: UIPageViewController {
    
    var pages: [UIViewController] = []
    
    weak var onboardingDelegate: OnboardingPageDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        dataSource = self
        delegate = self
        
        configurePages()
        
        setViewControllers(
            [pages[0]],
            direction: .forward,
            animated: true
        )
    }
    
    private func configurePages() {
        
        let first = OnboardingContentViewController()
        
        first.page = OnboardingPage(
            image: UIImage(named: "1"),
            title: NSLocalizedString("onboarding.page1.title", comment: "")
        )
        
        let second = OnboardingContentViewController()
        
        second.page = OnboardingPage(
            image: UIImage(named: "2"),
            title: NSLocalizedString("onboarding.page2.title", comment: "")
        )
        
        pages = [first, second]
    }
}
    
extension OnboardingPageViewController: UIPageViewControllerDataSource {
    
    func pageViewController(
        _ pageViewController: UIPageViewController,
        viewControllerBefore viewController: UIViewController
    ) -> UIViewController? {
        
        guard let index = pages.firstIndex(of: viewController),
              index > 0 else {
            return nil
        }
        
        return pages[index - 1]
    }
    
    func pageViewController(
        _ pageViewController: UIPageViewController,
        viewControllerAfter viewController: UIViewController
    ) -> UIViewController? {
        
        guard let index = pages.firstIndex(of: viewController),
              index < pages.count - 1 else {
            return nil
        }
        
        return pages[index + 1]
    }
}


extension OnboardingPageViewController: UIPageViewControllerDelegate {
    
    func pageViewController(
        _ pageViewController: UIPageViewController,
        didFinishAnimating finished: Bool,
        previousViewControllers: [UIViewController],
        transitionCompleted completed: Bool
    ) {
        
        guard completed,
              let current = viewControllers?.first,
              let index = pages.firstIndex(of: current) else {
            return
        }
        
        onboardingDelegate?.didUpdatePage(index: index)
    }
}
