//
//  BarcodeType.swift
//  BarCodeGenerator
//
//  Created by Jacek Kosiński on 02/02/2026.
//

import Foundation

enum BarcodeType: String, CaseIterable, Identifiable {
    case code128 = "Code 128"
    case qrCode = "QR Code"
    case aztec = "Aztec (Matrix)"

    var id: String { rawValue }
}
