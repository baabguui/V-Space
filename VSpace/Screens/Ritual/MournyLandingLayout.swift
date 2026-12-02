//
//  MournyLandingLayout.swift
//  VSpace
//
//  Mourny 진입 애니메이션의 착지점(ring 배치) 계산을 담당합니다
//

import UIKit

final class MournyLandingLayout {

    // MARK: - Constants

    private let landingOffset: CGFloat   // 1링 시작 여백 (radius 바깥)
    private let landingStep: CGFloat     // 링 간격 (혼잡 시 바깥으로 이동)
    private let maxRings: Int            // 최대 링 수
    private let minSpacing: CGFloat      // 착지점 간 최소 거리
    private let angleJitter: CGFloat     // 착지 각도 흔들림 (rad)
    private let scalesStepWithCount: Bool // true면 scale이 작아질수록(개수가 많아질수록) 링 간격도 같이 줄어듦

    // MARK: - Properties

    private var landingPoints: [CGPoint] = []

    // MARK: - Init

    /// 기본값은 RitualViewController의 원래 상수/동작과 동일 — 캔버스가 더 큰 컨텍스트(공유 이미지 등)에서는
    /// 비율을 유지한 채 더 큰 값을 넘기거나, scalesStepWithCount를 켜서 ring 간격까지 축소에 맞출 수 있다
    init(
        landingOffset: CGFloat = 20,
        landingStep: CGFloat = 55,
        maxRings: Int = 5,
        minSpacing: CGFloat = 55,
        angleJitter: CGFloat = 0.7,
        scalesStepWithCount: Bool = false
    ) {
        self.landingOffset = landingOffset
        self.landingStep = landingStep
        self.maxRings = maxRings
        self.minSpacing = minSpacing
        self.angleJitter = angleJitter
        self.scalesStepWithCount = scalesStepWithCount
    }

    // MARK: - Public

    /// 안쪽 링부터 균등 각도 스윕으로 빈 자리를 확실히 탐색.
    /// 랜덤 샘플링 대신 균등 분할로 각 링의 빈 자리를 놓치지 않음.
    /// 스케일이 작을수록 필요 간격이 줄어 이미 채워진 링에도 진입 가능.
    func nextLanding(baseAngle: CGFloat, center: CGPoint, radius: CGFloat, scale: CGFloat) -> CGPoint {
        let point = bestLanding(center: center, radius: radius, baseAngle: baseAngle, scale: scale)
        landingPoints.append(point)
        return point
    }

    // MARK: - Private

    private func bestLanding(center: CGPoint, radius: CGFloat, baseAngle: CGFloat, scale: CGFloat) -> CGPoint {
        let effectiveSpacing = minSpacing * scale  // 스케일 비례 최소 간격
        let effectiveStep = scalesStepWithCount ? landingStep * scale : landingStep
        let sweepCount = 36  // 각도 균등 분할 수 (해상도)

        for ring in 0..<maxRings {
            let dist = radius + landingOffset + CGFloat(ring) * effectiveStep
            // jitter 범위를 sweepCount 등분하여 균등하게 탐색
            let candidates = (0..<sweepCount).map { i -> CGPoint in
                let t = CGFloat(i) / CGFloat(sweepCount - 1)
                let angle = baseAngle + (-angleJitter + t * 2 * angleJitter)
                return landingPoint(center: center, distance: dist, angle: angle)
            }
            let valid = candidates.filter { distanceToNearest($0) >= effectiveSpacing }
            if let best = valid.max(by: { distanceToNearest($0) < distanceToNearest($1) }) {
                return best
            }
        }
        // 모든 링이 꽉 찬 경우 가장 바깥 링에서 최선 선택
        let dist = radius + landingOffset + CGFloat(maxRings - 1) * effectiveStep
        var best = landingPoint(center: center, distance: dist, angle: baseAngle)
        var bestDist = distanceToNearest(best)
        for i in 0..<sweepCount {
            let t = CGFloat(i) / CGFloat(sweepCount - 1)
            let angle = baseAngle + (-angleJitter + t * 2 * angleJitter)
            let candidate = landingPoint(center: center, distance: dist, angle: angle)
            let d = distanceToNearest(candidate)
            if d > bestDist { bestDist = d; best = candidate }
        }
        return best
    }

    private func distanceToNearest(_ point: CGPoint) -> CGFloat {
        landingPoints
            .map { hypot($0.x - point.x, $0.y - point.y) }
            .min() ?? .greatestFiniteMagnitude
    }

    private func landingPoint(center: CGPoint, distance: CGFloat, angle: CGFloat) -> CGPoint {
        CGPoint(
            x: center.x + cos(angle) * distance,
            y: center.y + sin(angle) * distance
        )
    }
}
