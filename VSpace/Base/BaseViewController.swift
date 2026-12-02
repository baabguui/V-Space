//
//  BaseViewController.swift
//  VSpace
//
//  재사용 가능한 Alert 헬퍼를 포함하는 베이스 뷰컨트롤러
//

import UIKit
import RxSwift
import SnapKit

class BaseViewController: UIViewController {

    // MARK: - Properties

    let disposeBag = DisposeBag()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .vsWhite
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        view.endEditing(true)
    }

    // MARK: - Alert Helper

    /// 재사용 가능한 Alert 표시 메서드
    /// - Parameters:
    ///   - title: Alert 제목
    ///   - message: Alert 메시지
    ///   - confirmTitle: 확인 버튼 타이틀 (기본: "확인")
    ///   - confirmStyle: 확인 버튼 스타일 (기본: .default / 삭제 시 .destructive 사용)
    ///   - cancelTitle: 취소 버튼 타이틀 (nil이면 취소 버튼 미표시)
    ///   - onConfirm: 확인 버튼 탭 콜백
    ///   - onCancel: 취소 버튼 탭 콜백
    func showAlert(
        title: String,
        message: String,
        confirmTitle: String = NSLocalizedString("alert.default.confirm", comment: ""),
        confirmStyle: UIAlertAction.Style = .default,
        cancelTitle: String? = NSLocalizedString("alert.default.cancel", comment: ""),
        onConfirm: (() -> Void)? = nil,
        onCancel: (() -> Void)? = nil
    ) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)

        if let cancelTitle {
            let cancelAction = UIAlertAction(title: cancelTitle, style: .cancel) { _ in
                onCancel?()
            }
            alert.addAction(cancelAction)
        }

        let confirmAction = UIAlertAction(title: confirmTitle, style: confirmStyle) { _ in
            onConfirm?()
        }
        alert.addAction(confirmAction)

        present(alert, animated: true)
    }

    // MARK: - Toast Helper

    /// 화면 하단에 잠시 떴다가 사라지는 토스트 메시지를 표시합니다
    /// - Parameters:
    ///   - message: 표시할 메시지
    ///   - duration: 메시지가 유지되는 시간 (기본 2초)
    func showToast(_ message: String, duration: TimeInterval = 2.0) {
        let container = UIView()
        container.backgroundColor = UIColor.vsPrimary.withAlphaComponent(0.9)
        container.layer.cornerRadius = 12
        container.alpha = 0

        let label = UILabel()
        label.text = message
        label.font = .pretendard(.medium, size: 14)
        label.textColor = .vsWhite
        label.textAlignment = .center
        label.numberOfLines = 0

        container.addSubview(label)
        view.addSubview(container)

        label.snp.makeConstraints {
            $0.top.bottom.equalToSuperview().inset(12)
            $0.leading.trailing.equalToSuperview().inset(20)
        }
        container.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(40)
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(40)
        }

        UIView.animate(withDuration: 0.25, animations: {
            container.alpha = 1
        }, completion: { _ in
            UIView.animate(
                withDuration: 0.25,
                delay: duration,
                options: [],
                animations: { container.alpha = 0 },
                completion: { _ in container.removeFromSuperview() }
            )
        })
    }
}
