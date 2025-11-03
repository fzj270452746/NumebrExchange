//
//  MahjongTileView.swift
//  NumebrExchange
//
//  Created by Hades on 11/2/25.
//

import UIKit

class MahjongTileView: UIView {
    private let tileImageView = UIImageView()
    private let valueLabel = UILabel()
    private var tileModel: MahjongTile?
    
    var isSelected: Bool = false {
        didSet {
            updateSelectionState()
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        configureTileView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureTileView()
    }
    
    private func configureTileView() {
        backgroundColor = UIColor(red: 0.95, green: 0.95, blue: 0.85, alpha: 1.0)
        layer.cornerRadius = 8
        layer.borderWidth = 2
        layer.borderColor = UIColor(red: 0.8, green: 0.6, blue: 0.4, alpha: 1.0).cgColor
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 2, height: 2)
        layer.shadowOpacity = 0.3
        layer.shadowRadius = 4
        
        tileImageView.contentMode = .scaleAspectFit
        tileImageView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(tileImageView)
        
        valueLabel.font = UIFont.boldSystemFont(ofSize: 16)
        valueLabel.textColor = UIColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 1.0)
        valueLabel.textAlignment = .center
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(valueLabel)
        
        NSLayoutConstraint.activate([
            tileImageView.topAnchor.constraint(equalTo: topAnchor, constant: 4),
            tileImageView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 4),
            tileImageView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -4),
            tileImageView.heightAnchor.constraint(equalTo: heightAnchor, multiplier: 0.7),
            
            valueLabel.topAnchor.constraint(equalTo: tileImageView.bottomAnchor, constant: 2),
            valueLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            valueLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4)
        ])
    }
    
    func configureWithTile(_ tile: MahjongTile) {
        self.tileModel = tile
        tileImageView.image = UIImage(named: tile.imageName)
        valueLabel.text = "\(tile.numericValue)"
    }
    
    private func updateSelectionState() {
        if isSelected {
            layer.borderColor = UIColor(red: 0.9, green: 0.3, blue: 0.1, alpha: 1.0).cgColor
            layer.borderWidth = 3
            transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
            backgroundColor = UIColor(red: 1.0, green: 0.95, blue: 0.9, alpha: 1.0)
        } else {
            layer.borderColor = UIColor(red: 0.8, green: 0.6, blue: 0.4, alpha: 1.0).cgColor
            layer.borderWidth = 2
            transform = .identity
            backgroundColor = UIColor(red: 0.95, green: 0.95, blue: 0.85, alpha: 1.0)
        }
    }
    
    func animateTap() {
        UIView.animate(withDuration: 0.1, animations: {
            self.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.transform = self.isSelected ? CGAffineTransform(scaleX: 1.1, y: 1.1) : .identity
            }
        }
    }
}


