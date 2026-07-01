//
//  MHCBottomSheetController.swift
//  MahjongCompanion
//
//  A self-contained bottom sheet that works on iOS 14 (no UISheetPresentationController).
//  Subclasses fill `contentStack`; the sheet sizes to its content and slides up.
//

import UIKit

class MHCBottomSheetController: UIViewController {

    private let dimmingView = UIView()
    private let containerView = MHCCardView()
    private let grabber = UIView()
    let scrollView = UIScrollView()
    let contentStack = UIStackView()

    private var containerBottomConstraint: NSLayoutConstraint!
    private var containerHeightConstraint: NSLayoutConstraint!

    init() {
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .crossDissolve
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        setupViews()
        buildContent()
    }

    /// Subclasses override to populate `contentStack`.
    func buildContent() {}

    private func setupViews() {
        dimmingView.backgroundColor = UIColor.black.withAlphaComponent(0.45)
        dimmingView.alpha = 0
        dimmingView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(dimmingView)
        let tap = UITapGestureRecognizer(target: self, action: #selector(didTapDimming))
        dimmingView.addGestureRecognizer(tap)

        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        containerView.layer.cornerRadius = 24
        view.addSubview(containerView)

        grabber.backgroundColor = MHCDesign.Color.separator
        grabber.layer.cornerRadius = 2.5
        grabber.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(grabber)

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        containerView.addSubview(scrollView)

        contentStack.axis = .vertical
        contentStack.spacing = MHCDesign.Spacing.item
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)

        containerBottomConstraint = containerView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: 600)
        let maxHeight = containerView.heightAnchor.constraint(lessThanOrEqualTo: view.heightAnchor, multiplier: 0.85)
        maxHeight.priority = .required

        // The container has no top constraint, so its height must be driven by its
        // content. Pinning contentStack to the scrollView's top/bottom only sizes the
        // scroll *contentSize*, not the scrollView's frame — leaving the container
        // height ambiguous. That ambiguity resolves fine on a settled hierarchy but
        // can collapse to ~0 when the sheet is presented mid-transition, so only the
        // dimming shows and the card is invisible. This ties the scrollView frame
        // height to its content (below maxHeight priority, so tall content scrolls).
        let scrollHeight = scrollView.heightAnchor.constraint(equalTo: contentStack.heightAnchor)
        scrollHeight.priority = .defaultHigh

        NSLayoutConstraint.activate([
            dimmingView.topAnchor.constraint(equalTo: view.topAnchor),
            dimmingView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            dimmingView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dimmingView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            containerBottomConstraint,
            maxHeight,

            grabber.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 10),
            grabber.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            grabber.widthAnchor.constraint(equalToConstant: 40),
            grabber.heightAnchor.constraint(equalToConstant: 5),

            scrollView.topAnchor.constraint(equalTo: grabber.bottomAnchor, constant: 12),
            scrollView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: containerView.safeAreaLayoutGuide.bottomAnchor, constant: -8),
            scrollHeight,

            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40)
        ])

        // Swipe down to dismiss.
        let pan = UIPanGestureRecognizer(target: self, action: #selector(didPan(_:)))
        containerView.addGestureRecognizer(pan)
    }

    // MARK: Animation

    /// Guards the entrance animation so it runs exactly once, and only after the
    /// view has been laid out with real (non-zero) bounds. Presenting the sheet
    /// mid-transition (e.g. right as a pushed screen appears) means viewDidAppear
    /// can fire before layout is settled — animating then leaves the dimming
    /// visible but the card stuck off-screen. Driving the entrance from
    /// viewDidLayoutSubviews avoids that race entirely.
    private var didAnimateIn = false

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard !didAnimateIn, view.bounds.height > 0 else { return }
        didAnimateIn = true

        // Lay out at the starting (off-screen) position, then spring the card up.
        view.layoutIfNeeded()
        containerBottomConstraint.constant = 0
        UIView.animate(withDuration: 0.32, delay: 0, usingSpringWithDamping: 0.9,
                       initialSpringVelocity: 0.4, options: [.curveEaseOut]) {
            self.dimmingView.alpha = 1
            self.view.layoutIfNeeded()
        }
    }

    func dismissSheet(completion: (() -> Void)? = nil) {
        containerBottomConstraint.constant = containerView.bounds.height + 40
        UIView.animate(withDuration: 0.25, animations: {
            self.dimmingView.alpha = 0
            self.view.layoutIfNeeded()
        }, completion: { _ in
            self.dismiss(animated: false, completion: completion)
        })
    }

    @objc private func didTapDimming() {
        MHCThemeManager.shared.tapFeedback()
        dismissSheet()
    }

    @objc private func didPan(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: view).y
        switch gesture.state {
        case .changed:
            if translation > 0 {
                containerView.transform = CGAffineTransform(translationX: 0, y: translation)
                dimmingView.alpha = 1 - min(translation / 300, 0.7)
            }
        case .ended, .cancelled:
            let velocity = gesture.velocity(in: view).y
            if translation > 120 || velocity > 800 {
                containerView.transform = .identity
                dismissSheet()
            } else {
                UIView.animate(withDuration: 0.2) {
                    self.containerView.transform = .identity
                    self.dimmingView.alpha = 1
                }
            }
        default:
            break
        }
    }

    // MARK: Content helpers

    func addTitle(_ text: String) {
        let label = UILabel()
        label.text = text
        label.font = MHCDesign.Font.title()
        label.textColor = MHCDesign.Color.textPrimary
        label.numberOfLines = 0
        contentStack.addArrangedSubview(label)
    }

    func addSubtitle(_ text: String, color: UIColor = MHCDesign.Color.textSecondary) {
        let label = UILabel()
        label.text = text
        label.font = MHCDesign.Font.caption()
        label.textColor = color
        contentStack.addArrangedSubview(label)
    }

    func addParagraph(title: String, body: String) {
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = MHCDesign.Font.captionBold()
        titleLabel.textColor = MHCDesign.Color.primary

        let bodyLabel = UILabel()
        bodyLabel.text = body
        bodyLabel.font = MHCDesign.Font.body()
        bodyLabel.textColor = MHCDesign.Color.textPrimary
        bodyLabel.numberOfLines = 0

        contentStack.addArrangedSubview(titleLabel)
        contentStack.addArrangedSubview(bodyLabel)
        contentStack.setCustomSpacing(4, after: titleLabel)
        contentStack.setCustomSpacing(MHCDesign.Spacing.item, after: bodyLabel)
    }

    func addSpacer(_ height: CGFloat) {
        let spacer = UIView()
        spacer.translatesAutoresizingMaskIntoConstraints = false
        spacer.heightAnchor.constraint(equalToConstant: height).isActive = true
        contentStack.addArrangedSubview(spacer)
    }
}
