//
//  ShareCardView.swift
//  VSpace
//
//  공유 이미지(800×800)를 렌더링하기 위한 고정 캔버스 뷰
//

import UIKit
import SnapKit

final class ShareCardView: UIView {

    // MARK: - Constants

    static let canvasSize: CGFloat = 800

    private enum Layout {
        static let grassColumnCount = 8
        static let grassColumnWidth = canvasSize / CGFloat(grassColumnCount)
        static let grassExclusionRadius: CGFloat = 260
        static let grassExclusionRetryCount = 5
        static let grassScale: CGFloat = 2.5

        static let thumbnailSize: CGFloat = 300
        // 캔버스 정중앙(400)과 이전 위치(top 160 → center 310)의 중간값
        static let thumbnailCenterY: CGFloat = (400 + 310) / 2

        static let mournyScaleFactor: CGFloat = 1.7
        static let mournySize: CGFloat = 80 * mournyScaleFactor
        static let mournyLandingOffset: CGFloat = 20 * mournyScaleFactor
        static let mournyLandingStep: CGFloat = 55 * mournyScaleFactor
        static let mournyMinSpacing: CGFloat = 55 * mournyScaleFactor

        static let cardHorizontalInset: CGFloat = 80
        static let cardBottomInset: CGFloat = 60
        static let cardTextTop: CGFloat = 24
        static let cardTextHorizontalInset: CGFloat = 24
        static let cardDateTop: CGFloat = 20
        static let cardDateBottomInset: CGFloat = 18
    }

    // MARK: - UI

    private let thumbnailImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        return iv
    }()

    private let cardView: UIView = {
        let v = UIView()
        v.backgroundColor = .vsWhite
        v.layer.cornerRadius = 20
        v.layer.borderWidth = 4
        v.layer.borderColor = UIColor.vsStroke.cgColor
        return v
    }()

    private let cardTextLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.medium, size: 26)
        label.textColor = .vsPrimary
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }()

    private let dateLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.medium, size: 18)
        label.textColor = .vsSecondary
        label.textAlignment = .center
        return label
    }()

    private var mournyImageViews: [UIImageView] = []

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not available")
    }

    // MARK: - Layout

    override func layoutSubviews() {
        super.layoutSubviews()
        thumbnailImageView.layer.cornerRadius = thumbnailImageView.bounds.width / 2
    }

    // MARK: - Public

    func configure(thumbnail: UIImage?, mournyCount: Int, cardText: String, dateText: String) {
        thumbnailImageView.image = thumbnail
        cardTextLabel.text = cardText
        dateLabel.text = dateText
        setupMourny(count: mournyCount)
    }

    // MARK: - Setup

    private func setup() {
        backgroundColor = .vsSurface
        setupGrassBackground()

        addSubview(thumbnailImageView)
        addSubview(cardView)
        cardView.addSubview(cardTextLabel)
        cardView.addSubview(dateLabel)

        thumbnailImageView.snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.centerY.equalToSuperview().offset(Layout.thumbnailCenterY - Self.canvasSize / 2)
            $0.size.equalTo(Layout.thumbnailSize)
        }

        cardView.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(Layout.cardHorizontalInset)
            $0.bottom.equalToSuperview().inset(Layout.cardBottomInset)
        }

        cardTextLabel.snp.makeConstraints {
            $0.top.equalToSuperview().inset(Layout.cardTextTop)
            $0.leading.trailing.equalToSuperview().inset(Layout.cardTextHorizontalInset)
        }

        dateLabel.snp.makeConstraints {
            $0.top.equalTo(cardTextLabel.snp.bottom).offset(Layout.cardDateTop)
            $0.leading.trailing.equalToSuperview().inset(Layout.cardTextHorizontalInset)
            $0.bottom.equalToSuperview().inset(Layout.cardDateBottomInset)
        }
    }

    /// `RitualViewController.setupGrass()`와 같은 에셋(grass1~9)을 사용하지만,
    /// 월드 스케일/뷰포트 개념이 없는 정적 캔버스용 별도 스캐터 알고리즘입니다
    private func setupGrassBackground() {
        let center = CGPoint(x: Self.canvasSize / 2, y: Self.canvasSize / 2)

        for col in 0..<Layout.grassColumnCount {
            let count = Int.random(in: 1...3)
            for _ in 0..<count {
                var x: CGFloat = 0
                var y: CGFloat = 0
                for _ in 0..<Layout.grassExclusionRetryCount {
                    x = CGFloat(col) * Layout.grassColumnWidth + CGFloat.random(in: 0..<Layout.grassColumnWidth)
                    y = CGFloat.random(in: 0...Self.canvasSize)
                    if hypot(x - center.x, y - center.y) >= Layout.grassExclusionRadius { break }
                }

                let name = "grass\(Int.random(in: 1...9))"
                let image = UIImage(named: name)
                let iv = UIImageView(image: image)
                iv.contentMode = .scaleAspectFit
                let imageSize = image?.size ?? CGSize(width: Layout.mournySize, height: Layout.mournySize)
                iv.frame = CGRect(x: 0, y: 0,
                                   width: imageSize.width * Layout.grassScale,
                                   height: imageSize.height * Layout.grassScale)
                iv.center = CGPoint(x: x, y: y)
                insertSubview(iv, at: 0)
            }
        }
    }

    /// 썸네일 주위에 Mourny 화환을 배치합니다
    private func setupMourny(count: Int) {
        mournyImageViews.forEach { $0.removeFromSuperview() }
        mournyImageViews = []
        guard count > 0 else { return }

        let landingLayout = MournyLandingLayout(
            landingOffset: Layout.mournyLandingOffset,
            landingStep: Layout.mournyLandingStep,
            minSpacing: Layout.mournyMinSpacing,
            scalesStepWithCount: true
        )
        let scale = RitualViewModel.scale(for: count)
        let iconSize = Layout.mournySize * scale
        let center = CGPoint(x: Self.canvasSize / 2, y: Layout.thumbnailCenterY)
        let radius = Layout.thumbnailSize / 2

        // 4방향(앞/뒤/좌/우)을 라운드로빈으로 배정해 한쪽으로 몰리지 않게 하고, 순서는 섞어서
        // 매번 "앞부터" 같은 고정 패턴으로 안 보이게 한다. MournyEvent.random()은 풀이 앞3/뒤3/좌우2라
        // 방향이 위아래로 편향되는데, 그건 의식 화면과 공유되는 로직이라 여기서는 건드리지 않고
        // 공유 이미지 전용으로 방향만 따로 배정한다 (에셋 선택은 그대로 방향별 풀에서 랜덤)
        let sectors: [MournyEvent.Direction] = [.front, .back, .horizontal(fromLeft: true), .horizontal(fromLeft: false)]
        let directions = (0..<count).map { sectors[$0 % sectors.count] }.shuffled()

        // z-order는 삽입 순서가 아니라 실제 위치(y좌표)로 정해야 해서, 뷰를 먼저 다 만들어두고
        // 아래에서 한 번에 정렬해서 삽입한다
        var entries: [(view: UIImageView, landing: CGPoint, isAboveThumbnail: Bool)] = []

        for direction in directions {
            let baseAngle: CGFloat
            let namePool: [String]
            switch direction {
            case .front:
                baseAngle = -.pi / 2
                namePool = ["frontMournyA", "frontMournyB", "frontMournyC"]
            case .back:
                baseAngle = .pi / 2
                namePool = ["backMournyA", "backMournyB", "backMournyC"]
            case .horizontal(let fromLeft):
                baseAngle = fromLeft ? .pi : 0
                namePool = ["horizontalMournyA", "horizontalMournyB"]
            }
            let name = namePool.randomElement()!
            let landing = landingLayout.nextLanding(baseAngle: baseAngle, center: center, radius: radius, scale: scale)

            // 공유 이미지는 위치가 방향을 그대로 나타내므로(위=front, 아래=back, 좌우=horizontal),
            // animateDonePhase처럼 back을 front로 바꿔치기하지 않고 실제 방향의 에셋을 그대로 쓴다.
            // 도착한 상태를 보여주는 것이므로 arrive 버전을 사용한다
            let displayName = name + "-arrive"

            let iv = UIImageView(image: UIImage(named: displayName))
            iv.contentMode = .scaleAspectFit
            iv.frame = CGRect(x: 0, y: 0, width: iconSize, height: iconSize)
            iv.center = landing

            // 오른쪽에서 들어오는 horizontal은 좌우 반전 (RitualViewController.spawnMourny와 동일 패턴)
            if case .horizontal(let fromLeft) = direction, !fromLeft {
                iv.transform = CGAffineTransform(scaleX: -1, y: 1)
            }

            // ring과 무관하게 순수하게 y좌표로만 판단 — 썸네일보다 아래에 있으면 무조건 앞
            entries.append((view: iv, landing: landing, isAboveThumbnail: landing.y > center.y))
        }

        // insertSubview(_, belowSubview:)와 insertSubview(_, aboveSubview:)는 같은 기준점에
        // 반복해서 넣을 때 "나중에 넣은 게 더 앞"이 되는 방향이 서로 반대다 — belowSubview는
        // 나중에 넣을수록 기준점에 가까워져(=더 앞), aboveSubview는 나중에 넣을수록 기준점에
        // 가까워져(=덜 앞) 들어간다. 그래서 두 그룹의 정렬 방향을 다르게 줘야 둘 다
        // "y가 클수록(아래쪽일수록) 더 앞"이 된다
        let belowGroup = entries.filter { !$0.isAboveThumbnail }.sorted { $0.landing.y < $1.landing.y }
        let aboveGroup = entries.filter { $0.isAboveThumbnail }.sorted { $0.landing.y > $1.landing.y }

        for entry in belowGroup {
            insertSubview(entry.view, belowSubview: thumbnailImageView)
            mournyImageViews.append(entry.view)
        }
        for entry in aboveGroup {
            insertSubview(entry.view, aboveSubview: thumbnailImageView)
            mournyImageViews.append(entry.view)
        }
    }
}
