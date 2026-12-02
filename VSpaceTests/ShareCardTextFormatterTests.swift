import XCTest
@testable import VSpace

final class ShareCardTextFormatterTests: XCTestCase {

    // MARK: - 날짜/기간 계산 가능

    func test_make_fullAcquiredAndDisposalDates_usesDateFormatWithDurationAndJosa() {
        let keepsake = makeKeepsake(
            name: "커피",     // 받침 없음 → 를
            ability: "사랑",  // 받침 있음 → 을
            acquiredYear: 2010, acquiredMonth: 5, acquiredDay: 20,
            disposalYear: 2020, disposalMonth: 6, disposalDay: 15
        )

        let expected = String(
            format: NSLocalizedString("shareImage.cardText.format", comment: ""),
            "2010년 5월 20일",
            "10년 1개월",
            "사랑", "을 ",
            "커피", "를 "
        )

        XCTAssertEqual(ShareCardTextFormatter.make(keepsake: keepsake), expected)
    }

    // MARK: - 만난날 미상 → formatWithoutDate 폴백

    func test_make_acquiredDateFullyUnknown_fallsBackToFormatWithoutDate() {
        let keepsake = makeKeepsake(
            name: "커피",
            ability: "사랑",
            acquiredYear: 0, acquiredMonth: 0, acquiredDay: 0,
            disposalYear: 2020, disposalMonth: 6, disposalDay: 15
        )

        let expected = String(
            format: NSLocalizedString("shareImage.cardText.formatWithoutDate", comment: ""),
            NSLocalizedString("ritual.cardDetail.defaultDuration", comment: ""),
            "사랑", "을 ",
            "커피", "를 "
        )

        XCTAssertEqual(ShareCardTextFormatter.make(keepsake: keepsake), expected)
    }

    // MARK: - ability nil/empty → 기본값

    func test_make_abilityNil_usesDefaultAbility() {
        let keepsake = makeKeepsake(
            name: "커피",
            ability: nil,
            acquiredYear: 2010, acquiredMonth: 5, acquiredDay: 20,
            disposalYear: 2020, disposalMonth: 6, disposalDay: 15
        )

        let defaultAbility = NSLocalizedString("keepsake.defaultAbility", comment: "")
        let expected = String(
            format: NSLocalizedString("shareImage.cardText.format", comment: ""),
            "2010년 5월 20일",
            "10년 1개월",
            defaultAbility, "를 ",
            "커피", "를 "
        )

        XCTAssertEqual(ShareCardTextFormatter.make(keepsake: keepsake), expected)
    }

    func test_make_abilityEmpty_usesDefaultAbility() {
        let keepsake = makeKeepsake(
            name: "커피",
            ability: "",
            acquiredYear: 2010, acquiredMonth: 5, acquiredDay: 20,
            disposalYear: 2020, disposalMonth: 6, disposalDay: 15
        )

        let defaultAbility = NSLocalizedString("keepsake.defaultAbility", comment: "")
        let expected = String(
            format: NSLocalizedString("shareImage.cardText.format", comment: ""),
            "2010년 5월 20일",
            "10년 1개월",
            defaultAbility, "를 ",
            "커피", "를 "
        )

        XCTAssertEqual(ShareCardTextFormatter.make(keepsake: keepsake), expected)
    }

    // MARK: - 하위 호환성 (레거시 Date → PartialDate 변환)

    func test_make_legacyAcquiredDate_isConvertedToPartialDateForFormatting() {
        let keepsake = makeKeepsake(
            name: "커피",
            ability: "사랑",
            acquiredYear: 0, acquiredMonth: 0, acquiredDay: 0,
            disposalYear: 2020, disposalMonth: 6, disposalDay: 15
        )
        keepsake.acquiredDate = Calendar.current.date(from: DateComponents(year: 2010, month: 5, day: 20, hour: 12))

        let expected = String(
            format: NSLocalizedString("shareImage.cardText.format", comment: ""),
            "2010년 5월 20일",
            "10년 1개월",
            "사랑", "을 ",
            "커피", "를 "
        )

        XCTAssertEqual(ShareCardTextFormatter.make(keepsake: keepsake), expected)
    }

    func test_make_legacyDisposalDate_isConvertedToPartialDateForFormatting() {
        let keepsake = makeKeepsake(
            name: "커피",
            ability: "사랑",
            acquiredYear: 2010, acquiredMonth: 5, acquiredDay: 20,
            disposalYear: 0, disposalMonth: 0, disposalDay: 0
        )
        keepsake.disposalDate = Calendar.current.date(from: DateComponents(year: 2020, month: 6, day: 15, hour: 12))!

        let expected = String(
            format: NSLocalizedString("shareImage.cardText.format", comment: ""),
            "2010년 5월 20일",
            "10년 1개월",
            "사랑", "을 ",
            "커피", "를 "
        )

        XCTAssertEqual(ShareCardTextFormatter.make(keepsake: keepsake), expected)
    }

    // MARK: - Fixtures

    private func makeKeepsake(
        name: String,
        ability: String?,
        acquiredYear: Int, acquiredMonth: Int, acquiredDay: Int,
        disposalYear: Int, disposalMonth: Int, disposalDay: Int
    ) -> Keepsake {
        let keepsake = Keepsake()
        keepsake.name = name
        keepsake.ability = ability
        keepsake.recordType = .photo
        keepsake.resourceFileName = "img_test.png"
        keepsake.thumbnailFileName = "thumb_test.png"
        keepsake.disposalDate = .distantFuture
        keepsake.acquiredYear = acquiredYear
        keepsake.acquiredMonth = acquiredMonth
        keepsake.acquiredDay = acquiredDay
        keepsake.disposalYear = disposalYear
        keepsake.disposalMonth = disposalMonth
        keepsake.disposalDay = disposalDay
        return keepsake
    }
}
