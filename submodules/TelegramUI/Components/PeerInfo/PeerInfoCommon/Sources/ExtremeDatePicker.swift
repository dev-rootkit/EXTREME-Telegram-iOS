import UIKit

final class ExtremeDatePicker: UIViewController {
    enum Kind: Int32 {
        case alias = 1670544000
        case gift = 1728086400
        case collectible = 1735776000
    }

    private let picker = UIDatePicker()
    private let completion: (Int32) -> Void

    init(kind: Kind, current: Int32?, completion: @escaping (Int32) -> Void) {
        self.completion = completion
        super.init(nibName: nil, bundle: nil)
        title = "Дата получения"
        let now = Date()
        let start = min(now, Date(timeIntervalSince1970: TimeInterval(kind.rawValue)))
        picker.datePickerMode = .dateAndTime
        picker.preferredDatePickerStyle = .wheels
        picker.minimumDate = start
        picker.maximumDate = now
        picker.date = current.map { min(now, max(start, Date(timeIntervalSince1970: TimeInterval($0)))) } ?? now
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(done))
    }

    required init?(coder: NSCoder) { return nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        if navigationController?.viewControllers.first === self {
            navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(cancel))
        }
        var button = UIButton.Configuration.tinted()
        button.title = "Случайная дата"
        button.image = UIImage(systemName: "shuffle")
        button.imagePadding = 8
        let shuffle = UIButton(configuration: button)
        shuffle.addTarget(self, action: #selector(randomize), for: .touchUpInside)
        let stack = UIStackView(arrangedSubviews: [picker, shuffle])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.widthAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.widthAnchor),
            shuffle.heightAnchor.constraint(greaterThanOrEqualToConstant: 44)
        ])
    }

    @objc private func randomize() {
        guard let start = picker.minimumDate, let end = picker.maximumDate else { return }
        picker.setDate(start.addingTimeInterval(Double.random(in: 0...end.timeIntervalSince(start))), animated: true)
    }

    @objc private func cancel() { dismiss(animated: true) }

    @objc private func done() {
        let value = Int32(clamping: Int64(picker.date.timeIntervalSince1970))
        guard let navigation = navigationController else { return }
        let apply = completion
        if navigation.viewControllers.first === self {
            navigation.dismiss(animated: true) { apply(value) }
            return
        }
        navigation.popViewController(animated: true)
        if let coordinator = navigation.transitionCoordinator, coordinator.animate(alongsideTransition: nil, completion: { _ in apply(value) }) { return }
        apply(value)
    }
}
