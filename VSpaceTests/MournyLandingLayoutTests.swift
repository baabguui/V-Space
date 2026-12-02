import XCTest
@testable import VSpace

final class MournyLandingLayoutTests: XCTestCase {

    // MARK: - 첫 착지점 (경쟁 없음 → jitter 범위 좌측 끝으로 타이브레이크)

    func test_nextLanding_firstCall_landsOnFirstRingAtLeftmostJitterAngle() {
        let sut = MournyLandingLayout()

        let point = sut.nextLanding(baseAngle: 0, center: .zero, radius: 0, scale: 1)

        // ring0 거리 = radius(0) + landingOffset(20)
        XCTAssertEqual(hypot(point.x, point.y), 20, accuracy: 0.0001)
        // 아무 착지점도 없을 때 모든 후보가 동점(무한대)이라 첫 후보(baseAngle - jitter)가 선택된다
        XCTAssertEqual(atan2(point.y, point.x), -0.7, accuracy: 0.0001)
    }

    // MARK: - 좁은 ring에서 혼잡 시 다음 ring으로 이동

    func test_nextLanding_whenFirstRingTooCrowded_movesToSecondRing() {
        let sut = MournyLandingLayout()

        _ = sut.nextLanding(baseAngle: 0, center: .zero, radius: 0, scale: 1)
        let second = sut.nextLanding(baseAngle: 0, center: .zero, radius: 0, scale: 1)

        // radius 0에서는 ring0(거리 20)의 jitter 범위 내 최대 간격(~25.8)이
        // minSpacing(55 × scale 1)보다 작아 반드시 ring1(거리 75)로 밀려난다
        XCTAssertEqual(hypot(second.x, second.y), 75, accuracy: 0.0001)
    }

    // MARK: - scale이 작으면 필요 간격이 줄어 같은 ring에도 재진입 가능

    func test_nextLanding_withSmallScale_staysOnFirstRingInsteadOfMoving() {
        let sut = MournyLandingLayout()

        _ = sut.nextLanding(baseAngle: 0, center: .zero, radius: 0, scale: 0.1)
        let second = sut.nextLanding(baseAngle: 0, center: .zero, radius: 0, scale: 0.1)

        // effectiveSpacing(55 × 0.1 = 5.5)이 ring0 jitter 범위 내 최대 간격(~25.8)보다 작아
        // ring0 안에서 가장 먼 후보(baseAngle + jitter)를 그대로 재사용한다
        XCTAssertEqual(hypot(second.x, second.y), 20, accuracy: 0.0001)
        XCTAssertEqual(atan2(second.y, second.x), 0.7, accuracy: 0.0001)
    }
}
