//
//  LoadingPresentable.swift
//  MusicSearch
//
//  Created by Kiseok on 2/22/26.
//

import UIKit
import MSDesignSystem

@MainActor
public protocol LoadingPresentable: AnyObject {
	var loadingIndicatorView: UIActivityIndicatorView { get }
}

@MainActor
extension LoadingPresentable {
	public func setLoading(_ isLoading: Bool) {
		self.loadingIndicatorView.color = DSColor.textSecondary.uiColor
		self.loadingIndicatorView.accessibilityLabel = DSLoadingIndicator.accessibilityLabel
		if isLoading {
			self.loadingIndicatorView.startAnimating()
		} else {
			self.loadingIndicatorView.stopAnimating()
		}
	}
}
