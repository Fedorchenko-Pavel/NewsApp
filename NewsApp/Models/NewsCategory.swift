//
//  NewsCategory.swift
//  NewsApp
//
//  Created by Admin on 03.12.2026.
//

import Foundation

enum NewsCategory: String, CaseIterable, Identifiable {
    case general
    case business
    case entertainment
    case health
    case science
    case sports
    case technology

    var id: String { rawValue }

    var title: String {
        switch self {
        case .general: "Загальні"
        case .business: "Бізнес"
        case .entertainment: "Розваги"
        case .health: "Здоров'я"
        case .science: "Наука"
        case .sports: "Спорт"
        case .technology: "Технології"
        }
    }
}
