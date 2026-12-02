//
//  ShareCardTextFormatter.swift
//  VSpace
//
//  공유 이미지 카드에 들어가는 문구를 생성합니다
//

import Foundation

enum ShareCardTextFormatter {

    /// 만난날/기간 계산 가능 여부에 따라 "shareImage.cardText.format" 또는
    /// "shareImage.cardText.formatWithoutDate" 포맷으로 카드 문구를 생성합니다
    static func make(keepsake: Keepsake) -> String {
        let acquired = PartialDate(
            year: keepsake.acquiredYear,
            month: keepsake.acquiredMonth,
            day: keepsake.acquiredDay
        )
        let disposal = PartialDate(
            year: keepsake.disposalYear,
            month: keepsake.disposalMonth,
            day: keepsake.disposalDay
        )

        // 하위 호환성 (acquiredYear가 0인데 acquiredDate가 있는 경우)
        let finalAcquired = (acquired.year == 0 && keepsake.acquiredDate != nil)
            ? PartialDate(
                year: Calendar.current.component(.year, from: keepsake.acquiredDate!),
                month: Calendar.current.component(.month, from: keepsake.acquiredDate!),
                day: Calendar.current.component(.day, from: keepsake.acquiredDate!)
              )
            : acquired

        let finalDisposal = (disposal.year == 0 && keepsake.disposalDate != .distantFuture)
            ? PartialDate(
                year: Calendar.current.component(.year, from: keepsake.disposalDate),
                month: Calendar.current.component(.month, from: keepsake.disposalDate),
                day: Calendar.current.component(.day, from: keepsake.disposalDate)
              )
            : disposal

        let ability = keepsake.ability.flatMap { $0.isEmpty ? nil : $0 }
            ?? NSLocalizedString("keepsake.defaultAbility", comment: "함께 하기")
        let name = keepsake.name

        if let durationParts = PartialDate.durationParts(from: finalAcquired, to: finalDisposal) {
            return String(
                format: NSLocalizedString("shareImage.cardText.format", comment: ""),
                finalAcquired.formattedKorean(),
                durationParts,
                ability,
                eulReul(ability),
                name,
                eulReul(name)
            )
        }

        return String(
            format: NSLocalizedString("shareImage.cardText.formatWithoutDate", comment: ""),
            NSLocalizedString("ritual.cardDetail.defaultDuration", comment: ""),
            ability,
            eulReul(ability),
            name,
            eulReul(name)
        )
    }

    private static func eulReul(_ word: String) -> String {
        guard let last = word.unicodeScalars.last,
              last.value >= 0xAC00, last.value <= 0xD7A3 else { return "을/를 " }
        return (last.value - 0xAC00) % 28 == 0 ? "를 " : "을 "
    }
}
