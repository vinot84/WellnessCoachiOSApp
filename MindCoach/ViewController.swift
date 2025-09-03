//
//  ViewController.swift
//  MindCoach
//
//  Created by AI Assistant on 31/08/2025.
//

import UIKit

class ViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var welcomeLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var getStartedButton: UIButton!
    @IBOutlet weak var logoImageView: UIImageView!
    
    // MARK: - Lifecycle Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupAccessibility()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Hide navigation bar on welcome screen
        navigationController?.setNavigationBarHidden(true, animated: animated)
        
        // Add subtle animation to welcome elements
        animateWelcomeElements()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // Show navigation bar when leaving welcome screen
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        // Configure background
        view.backgroundColor = UIColor.systemBackground
        
        // Configure welcome label
        welcomeLabel?.text = "Welcome to MindCoach"
        welcomeLabel?.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        welcomeLabel?.textColor = UIColor.label
        welcomeLabel?.textAlignment = .center
        welcomeLabel?.numberOfLines = 0
        
        // Configure subtitle label
        subtitleLabel?.text = "Your AI-powered mental wellness companion. Get personalized coaching and support whenever you need it."
        subtitleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        subtitleLabel?.textColor = UIColor.secondaryLabel
        subtitleLabel?.textAlignment = .center
        subtitleLabel?.numberOfLines = 0
        
        // Configure get started button
        getStartedButton?.setTitle("Get Started", for: .normal)
        getStartedButton?.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        getStartedButton?.backgroundColor = UIColor.systemBlue
        getStartedButton?.setTitleColor(.white, for: .normal)
        getStartedButton?.layer.cornerRadius = 25
        getStartedButton?.layer.masksToBounds = true
        
        // Add button shadow for depth
        getStartedButton?.layer.shadowColor = UIColor.systemBlue.cgColor
        getStartedButton?.layer.shadowOffset = CGSize(width: 0, height: 4)
        getStartedButton?.layer.shadowRadius = 8
        getStartedButton?.layer.shadowOpacity = 0.3
        getStartedButton?.layer.masksToBounds = false
        
        // Configure logo placeholder
        logoImageView?.backgroundColor = UIColor.systemGray5
        logoImageView?.layer.cornerRadius = 60
        logoImageView?.contentMode = .scaleAspectFit
        logoImageView?.clipsToBounds = true
        
        // Create a simple mind/brain icon using SF Symbols
        if let brainImage = UIImage(systemName: "brain.head.profile") {
            logoImageView?.image = brainImage
            logoImageView?.tintColor = UIColor.systemBlue
            logoImageView?.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.1)
        }
    }
    
    private func setupAccessibility() {
        // Configure accessibility for VoiceOver users
        welcomeLabel?.accessibilityLabel = "Welcome to MindCoach"
        subtitleLabel?.accessibilityLabel = "Your AI-powered mental wellness companion. Get personalized coaching and support whenever you need it."
        getStartedButton?.accessibilityLabel = "Get Started with MindCoach"
        getStartedButton?.accessibilityHint = "Tap to begin your mental wellness journey"
        logoImageView?.accessibilityLabel = "MindCoach app logo"
    }
    
    // MARK: - Animation Methods
    
    private func animateWelcomeElements() {
        // Initial state - hidden
        welcomeLabel?.alpha = 0
        subtitleLabel?.alpha = 0
        getStartedButton?.alpha = 0
        logoImageView?.alpha = 0
        
        welcomeLabel?.transform = CGAffineTransform(translationX: 0, y: -30)
        subtitleLabel?.transform = CGAffineTransform(translationX: 0, y: -20)
        getStartedButton?.transform = CGAffineTransform(translationX: 0, y: 30)
        logoImageView?.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        
        // Animate elements with staggered timing
        UIView.animate(withDuration: 0.8, delay: 0.2, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.2, options: .curveEaseOut) {
            self.logoImageView?.alpha = 1
            self.logoImageView?.transform = .identity
        }
        
        UIView.animate(withDuration: 0.8, delay: 0.4, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.2, options: .curveEaseOut) {
            self.welcomeLabel?.alpha = 1
            self.welcomeLabel?.transform = .identity
        }
        
        UIView.animate(withDuration: 0.8, delay: 0.6, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.2, options: .curveEaseOut) {
            self.subtitleLabel?.alpha = 1
            self.subtitleLabel?.transform = .identity
        }
        
        UIView.animate(withDuration: 0.8, delay: 0.8, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.2, options: .curveEaseOut) {
            self.getStartedButton?.alpha = 1
            self.getStartedButton?.transform = .identity
        }
    }
    
    // MARK: - IBActions
    
    @IBAction func getStartedButtonTapped(_ sender: UIButton) {
        // Add button press feedback
        UIView.animate(withDuration: 0.1, animations: {
            sender.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                sender.transform = .identity
            }
        }
        
        // Navigate to coaching categories
        performSegue(withIdentifier: "showCoachingCategories", sender: self)
    }
    
    // MARK: - Navigation
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showCoachingCategories" {
            // Prepare for navigation to coaching categories
            if let categoriesVC = segue.destination as? CoachingCategoriesViewController {
                // Pass any necessary data
            }
        }
    }
}

// MARK: - Status Bar Style

extension ViewController {
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .default
    }
}