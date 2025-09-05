import UIKit

class CenterSnapFlowLayout: UICollectionViewFlowLayout {
    override func prepare() {
        super.prepare()
        scrollDirection = .horizontal
        minimumLineSpacing = 5
        minimumInteritemSpacing = 0
    }

    override func targetContentOffset(forProposedContentOffset proposedContentOffset: CGPoint, withScrollingVelocity velocity: CGPoint) -> CGPoint {
        guard let collectionView = collectionView else {
            print("Collection view is nil")
            return proposedContentOffset
        }

        let targetRect = CGRect(x: proposedContentOffset.x, y: 0, width: collectionView.bounds.width, height: collectionView.bounds.height)
        guard let attributes = layoutAttributesForElements(in: targetRect) else {
            print("No layout attributes found")
            return proposedContentOffset
        }

        let centerX = collectionView.bounds.width / 2 + proposedContentOffset.x
        var closestAttribute: UICollectionViewLayoutAttributes?
        var minDistance = CGFloat.greatestFiniteMagnitude

        for attr in attributes where attr.representedElementCategory == .cell {
            let distance = abs(attr.center.x - centerX)
            if distance < minDistance {
                minDistance = distance
                closestAttribute = attr
            }
        }

        guard let closest = closestAttribute else {
            print("No closest attribute found")
            return proposedContentOffset
        }

        let index = closest.indexPath.item

        if let vc = collectionView.delegate as? PreviewViewController {
            DispatchQueue.main.async {
                vc.didSnapToItem(at: index)
            }
        }

        let itemWidth = itemSize.width
        let spacing = minimumLineSpacing
        // Center of the item: index * (width + spacing) + width / 2
        let itemCenterX = CGFloat(index) * (itemWidth + spacing) + itemWidth / 2
        // Offset to center the item: itemCenterX - bounds.width / 2
        let offsetX = itemCenterX - collectionView.bounds.width / 2
        let maxOffsetX = max(0, collectionView.contentSize.width - collectionView.bounds.width + collectionView.contentInset.right)
        let clampedOffsetX = min(max(-collectionView.contentInset.left, offsetX), maxOffsetX)
        print("Target offset: \(clampedOffsetX), closest item: \(index), centerX: \(centerX), itemCenterX = \(itemCenterX), contentSize = \(collectionView.contentSize.width), bounds = \(collectionView.bounds.width)")
        return CGPoint(x: clampedOffsetX, y: proposedContentOffset.y)
    }

    override func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool {
        return true
    }

    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        guard let collectionView = collectionView,
              let attributes = super.layoutAttributesForElements(in: rect) else { return nil }
        
        let copiedAttributes = attributes.map { $0.copy() as! UICollectionViewLayoutAttributes }
        
        let collectionViewCenterX = collectionView.bounds.width / 2 + collectionView.contentOffset.x
        for attr in copiedAttributes where attr.representedElementCategory == .cell {
            let distance = abs(attr.center.x - collectionViewCenterX)
            let scale = max(1.0 - distance / (collectionView.bounds.width / 2), 0.85)
            attr.transform = CGAffineTransform(scaleX: scale, y: scale)
        }
        
        return copiedAttributes
    }
}
