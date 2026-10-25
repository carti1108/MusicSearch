//
//  ErrorPresentable.swift
//  MusicSearch
//
//  Created by Kiseok on 2/22/26.
//

import UIKit

/// 오류 알림 문구. 시스템 Alert를 그대로 쓰고 문구만 한곳에 모은다.
public enum ErrorAlertCopy {
	public static let title = "오류"
	public static let confirm = "확인"
	public static let cancel = "취소"
	public static let retry = "재시도"
}

@MainActor
public protocol ErrorPresentable: AnyObject {
	var lastPresentedErrorMessage: String? { get set }
}

@MainActor
extension ErrorPresentable where Self: UIViewController {
	public func presentErrorIfNeeded(
		_ message: String?,
		title: String = ErrorAlertCopy.title,
		confirmTitle: String = ErrorAlertCopy.confirm,
		cancelTitle: String = ErrorAlertCopy.cancel,
		retryTitle: String = ErrorAlertCopy.retry,
		onRetry: (() -> Void)? = nil
	) {
		guard let message, !message.isEmpty else {
			self.lastPresentedErrorMessage = nil
			return
		}
		guard self.lastPresentedErrorMessage != message else { return }
		guard self.presentedViewController == nil else { return }
		self.lastPresentedErrorMessage = message

		let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
		if let onRetry {
			alert.addAction(UIAlertAction(title: cancelTitle, style: .cancel))
			alert.addAction(UIAlertAction(title: retryTitle, style: .default, handler: { _ in
				onRetry()
			}))
		} else {
			alert.addAction(UIAlertAction(title: confirmTitle, style: .default))
		}
		self.present(alert, animated: true)
	}
}
