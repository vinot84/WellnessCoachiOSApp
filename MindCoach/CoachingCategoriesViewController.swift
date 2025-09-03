//
//  CoachingCategoriesViewController.swift
//  MindCoach
//
//  Created by AI Assistant on 31/08/2025.
//

import UIKit

class CoachingCategoriesViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var categoriesCollectionView: UICollectionView!
    
    // MARK: - Properties
    
    struct CoachingCategory {
        let title: String
        let description: String
        let icon: String
        let color: UIColor
        let type: CoachingType
    }
    
    enum CoachingType {
        case anxiety
        case depression
        case stress
        case trauma
        case relationships
        case selfEsteem
        case sleep
        case grief
        case anger
        case general
    }
    
    private let categories: [CoachingCategory] = [
        CoachingCategory(
            title: "Anxiety Support",
            description: "Manage worries, fears, and anxious thoughts with personalized strategies.",
            icon: "heart.circle.fill",
            color: .systemBlue,
            type: .anxiety
        ),
        CoachingCategory(
            title: "Depression Help",
            description: "Find support for low moods, motivation, and emotional wellness.",
            icon: "sun.max.fill",
            color: .systemOrange,
            type: .depression
        ),
        CoachingCategory(
            title: "Stress Relief",
            description: "Learn techniques to cope with daily stress and pressure.",
            icon: "leaf.fill",
            color: .systemGreen,
            type: .stress
        ),
        CoachingCategory(
            title: "Trauma Recovery",
            description: "Gentle support for processing difficult experiences safely.",
            icon: "shield.fill",
            color: .systemPurple,
            type: .trauma
        ),
        CoachingCategory(
            title: "Relationships",
            description: "Improve communication and connection with others.",
            icon: "person.2.fill",
            color: .systemPink,
            type: .relationships
        ),
        CoachingCategory(
            title: "Self-Esteem",
            description: "Build confidence and develop a positive self-image.",
            icon: "star.fill",
            color: .systemYellow,
            type: .selfEsteem
        ),
        CoachingCategory(
            title: "Sleep Support",
            description: "Improve sleep quality and establish healthy sleep habits.",
            icon: "moon.fill",
            color: .systemIndigo,
            type: .sleep
        ),
        CoachingCategory(
            title: "Grief Support",
            description: "Navigate loss and find healthy ways to process grief.",
            icon: "heart.fill",
            color: .systemRed,
            type: .grief
        ),
        CoachingCategory(
            title: "Anger Management",
            description: "Learn healthy ways to understand and express anger.",
            icon: "flame.fill",
            color: .systemOrange,
            type: .anger
        ),
        CoachingCategory(
            title: "General Wellness",
            description: "Overall mental health support and well-being coaching.",
            icon: "brain.head.profile",
            color: .systemTeal,
            type: .general
        )
    ]
    
    private var selectedCategory: CoachingCategory?
    
    // MARK: - Lifecycle Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupCollectionView()
        setupAccessibility()
        setupThemeNotification()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        applyCurrentTheme()
        // Animate category cards when appearing
        animateCategoryCards()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        title = "Choose Your Support"
        view.backgroundColor = UIColor.systemBackground
        
        // Configure navigation bar
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .always
        
        // Add back button if needed
        if navigationController?.viewControllers.count ?? 0 > 1 {
            navigationItem.hidesBackButton = false
        }
    }
    
    private func setupCollectionView() {
        // Configure collection view layout
        if let layout = categoriesCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.minimumLineSpacing = 20
            layout.minimumInteritemSpacing = 15
            layout.sectionInset = UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)
            layout.scrollDirection = .vertical
        }
        
        categoriesCollectionView.delegate = self
        categoriesCollectionView.dataSource = self
        categoriesCollectionView.backgroundColor = UIColor.systemBackground
        
        // Ensure scrolling is enabled
        categoriesCollectionView.isScrollEnabled = true
        categoriesCollectionView.bounces = true
        categoriesCollectionView.alwaysBounceVertical = true
        categoriesCollectionView.showsVerticalScrollIndicator = true
        
        // Register custom cell if needed, for now using the storyboard prototype
    }
    
    private func setupAccessibility() {
        categoriesCollectionView.accessibilityLabel = "Coaching categories"
        categoriesCollectionView.accessibilityHint = "Select a category to receive personalized mental health support"
    }
    
    // MARK: - Animation Methods
    
    private func animateCategoryCards() {
        // Animate collection view cells with staggered timing
        let cells = categoriesCollectionView.visibleCells
        
        for (index, cell) in cells.enumerated() {
            cell.alpha = 0
            cell.transform = CGAffineTransform(translationX: 0, y: 30)
            
            UIView.animate(withDuration: 0.6, delay: Double(index) * 0.1, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.2, options: .curveEaseOut) {
                cell.alpha = 1
                cell.transform = .identity
            }
        }
    }
    
    // MARK: - Navigation Methods
    
    private func showChatOption(for category: CoachingCategory) {
        let alertController = UIAlertController(
            title: category.title,
            message: "How would you like to receive coaching support?",
            preferredStyle: .actionSheet
        )
        
        // Text-based coaching option
        let textAction = UIAlertAction(title: "💬 Text Chat", style: .default) { [weak self] _ in
            self?.selectedCategory = category
            self?.performSegue(withIdentifier: "showTextChat", sender: self)
        }
        
        // Voice-based coaching option
        let voiceAction = UIAlertAction(title: "🎤 Voice Chat", style: .default) { [weak self] _ in
            self?.selectedCategory = category
            self?.performSegue(withIdentifier: "showVoiceChat", sender: self)
        }
        
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)
        
        alertController.addAction(textAction)
        alertController.addAction(voiceAction)
        alertController.addAction(cancelAction)
        
        // For iPad support
        if let popover = alertController.popoverPresentationController {
            popover.sourceView = view
            popover.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        
        present(alertController, animated: true)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showTextChat",
           let textChatVC = segue.destination as? TextChatViewController {
            textChatVC.selectedCategory = selectedCategory
        } else if segue.identifier == "showVoiceChat",
                  let voiceChatVC = segue.destination as? VoiceChatViewController {
            voiceChatVC.selectedCategory = selectedCategory
        }
    }
}

// MARK: - UICollectionViewDataSource

extension CoachingCategoriesViewController: UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return categories.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CategoryCell", for: indexPath)
        
        let category = categories[indexPath.item]
        
        // Configure cell content
        configureCategoryCell(cell, with: category)
        
        return cell
    }
    
    private func configureCategoryCell(_ cell: UICollectionViewCell, with category: CoachingCategory) {
        // Find the horizontal stack view and its subviews
        if let horizontalStack = cell.contentView.subviews.first as? UIStackView {
            let subviews = horizontalStack.arrangedSubviews
            
            // Configure icon (first subview - ImageView)
            if let iconImageView = subviews[0] as? UIImageView {
                iconImageView.image = UIImage(systemName: category.icon)
                iconImageView.tintColor = category.color
                iconImageView.contentMode = .scaleAspectFit
                iconImageView.backgroundColor = UIColor.clear
            }
            
            // Configure text stack (second subview - StackView)
            if subviews.count > 1, let textStack = subviews[1] as? UIStackView {
                let textSubviews = textStack.arrangedSubviews
                
                // Configure title (first in text stack - Label)
                if let titleLabel = textSubviews[0] as? UILabel {
                    titleLabel.text = category.title
                    titleLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
                    titleLabel.textColor = UIColor.label
                    titleLabel.textAlignment = .left
                    titleLabel.numberOfLines = 1
                }
                
                // Configure description (second in text stack - Label)
                if textSubviews.count > 1, let descriptionLabel = textSubviews[1] as? UILabel {
                    // Create a shorter, 2-line description
                    let shortDescription = createTwoLineDescription(from: category.description)
                    descriptionLabel.text = shortDescription
                    descriptionLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
                    descriptionLabel.textColor = UIColor.secondaryLabel
                    descriptionLabel.textAlignment = .left
                    descriptionLabel.numberOfLines = 2
                    descriptionLabel.lineBreakMode = .byTruncatingTail
                }
            }
        }
        
        // Configure cell appearance
        cell.backgroundColor = UIColor.secondarySystemBackground
        cell.layer.cornerRadius = 12
        cell.layer.masksToBounds = true
        
        // Add subtle shadow
        cell.layer.shadowColor = UIColor.label.cgColor
        cell.layer.shadowOffset = CGSize(width: 0, height: 2)
        cell.layer.shadowRadius = 4
        cell.layer.shadowOpacity = 0.1
        cell.layer.masksToBounds = false
        
        // Configure accessibility
        cell.accessibilityLabel = category.title
        cell.accessibilityHint = category.description + ". Tap to select this coaching category."
        cell.isAccessibilityElement = true
    }
    
    private func createTwoLineDescription(from description: String) -> String {
        // Create concise 2-line descriptions for better layout
        switch description {
        case let d where d.contains("Manage worries"):
            return "Manage worries, fears and\nanxious thoughts effectively"
        case let d where d.contains("Find support for low"):
            return "Support for low moods and\nemotional wellness"
        case let d where d.contains("Learn techniques"):
            return "Techniques for daily stress\nand pressure management"
        case let d where d.contains("Gentle support"):
            return "Gentle support for processing\ndifficult experiences"
        case let d where d.contains("Improve communication"):
            return "Improve communication and\nconnection with others"
        case let d where d.contains("Build confidence"):
            return "Build confidence and\npositive self-image"
        case let d where d.contains("Improve sleep"):
            return "Improve sleep quality and\nhealthy sleep habits"
        case let d where d.contains("Navigate loss"):
            return "Navigate loss and process\ngrief in healthy ways"
        case let d where d.contains("Learn healthy ways"):
            return "Learn healthy ways to\nunderstand and express anger"
        case let d where d.contains("Overall mental health"):
            return "Overall mental health support\nand well-being coaching"
        default:
            return description
        }
    }
}

// MARK: - UICollectionViewDelegate

extension CoachingCategoriesViewController: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        // Deselect cell immediately
        collectionView.deselectItem(at: indexPath, animated: true)
        
        // Add haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        
        // Animate cell selection
        if let cell = collectionView.cellForItem(at: indexPath) {
            UIView.animate(withDuration: 0.1, animations: {
                cell.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            }) { _ in
                UIView.animate(withDuration: 0.1) {
                    cell.transform = .identity
                }
            }
        }
        
        // Show chat options for selected category
        let category = categories[indexPath.item]
        showChatOption(for: category)
    }
    
    func collectionView(_ collectionView: UICollectionView, shouldHighlightItemAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    func collectionView(_ collectionView: UICollectionView, didHighlightItemAt indexPath: IndexPath) {
        if let cell = collectionView.cellForItem(at: indexPath) {
            UIView.animate(withDuration: 0.2) {
                cell.backgroundColor = UIColor.tertiarySystemBackground
            }
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didUnhighlightItemAt indexPath: IndexPath) {
        if let cell = collectionView.cellForItem(at: indexPath) {
            UIView.animate(withDuration: 0.2) {
                cell.backgroundColor = UIColor.secondarySystemBackground
            }
        }
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension CoachingCategoriesViewController: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let screenWidth = collectionView.bounds.width
        let margins: CGFloat = 40 // Left and right margins
        let spacing: CGFloat = 16 // Inter-item spacing
        let availableWidth = screenWidth - margins - spacing
        let itemWidth = availableWidth / 2
        
        // Shorter height for the new left-aligned design
        return CGSize(width: itemWidth, height: 80)
    }
    
    // MARK: - Theme Management
    
    private func setupThemeNotification() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(themeDidChange),
            name: .themeDidChange,
            object: nil
        )
    }
    
    @objc private func themeDidChange() {
        applyCurrentTheme()
    }
    
    private func applyCurrentTheme() {
        let theme = SettingsManager.shared.theme
        
        view.backgroundColor = theme.backgroundColor
        categoriesCollectionView.backgroundColor = theme.backgroundColor
        
        // Update navigation bar
        navigationController?.navigationBar.backgroundColor = theme.primaryColor
        navigationController?.navigationBar.tintColor = theme.textColor
        
        // Reload collection view to apply theme to cells
        categoriesCollectionView.reloadData()
    }
}