//
//  MusicDiggingRouter.swift
//  MusicSearch
//
//  Created by Kiseok on 3/4/26.
//

import CartiRIBsConcurrency
import FeatureMusicDiggingInterface

@MainActor
protocol MusicDiggingInteractable: Interactable {
	var router: MusicDiggingRouting? { get set }
	var listener: MusicDiggingListener? { get set }
}

@MainActor
protocol MusicDiggingViewControllable: ViewControllable {}

@MainActor
final class MusicDiggingRouter: ViewableRouter<MusicDiggingInteractable, MusicDiggingViewControllable>, MusicDiggingRouting {
	override init(interactor: MusicDiggingInteractable, viewController: MusicDiggingViewControllable) {
		super.init(interactor: interactor, viewController: viewController)
		interactor.router = self
	}
}
