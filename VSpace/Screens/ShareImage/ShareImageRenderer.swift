//
//  ShareImageRenderer.swift
//  VSpace
//
//  ShareCardView를 800×800 UIImage로 렌더링합니다
//

import UIKit

enum ShareImageRenderer {
    static func makeImage(thumbnail: UIImage?, mournyCount: Int, cardText: String, dateText: String) -> UIImage {
        let size = ShareCardView.canvasSize
        let view = ShareCardView(frame: CGRect(x: 0, y: 0, width: size, height: size))
        view.configure(thumbnail: thumbnail, mournyCount: mournyCount, cardText: cardText, dateText: dateText)

        // drawHierarchy(afterScreenUpdates: true)가 UILabel 텍스트 등을 정확히 캡처하려면
        // 뷰가 실제 윈도우에 붙어있어야 한다(layer.render(in:)는 UIImageView는 그리지만
        // 화면에 표시된 적 없는 UILabel 텍스트는 빈 채로 렌더링한다).
        // 화면 밖으로 멀리 위치시켜 사용자에게는 보이지 않게 잠깐 붙였다가 캡처 후 제거한다.
        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ ($0 as? UIWindowScene)?.windows.first })
            .first
        else {
            view.layoutIfNeeded()
            let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
            return renderer.image { context in view.layer.render(in: context.cgContext) }
        }

        view.frame.origin = CGPoint(x: window.bounds.width + size, y: window.bounds.height + size)
        window.addSubview(view)
        view.layoutIfNeeded()

        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        let image = renderer.image { _ in
            view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
        }
        view.removeFromSuperview()
        return image
    }
}
