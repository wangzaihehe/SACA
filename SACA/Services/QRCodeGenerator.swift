//
//  QRCodeGenerator.swift
//  SACA
//
//  Created by wangzai on 10/17/25.
//

import SwiftUI
import CoreImage.CIFilterBuiltins
import Combine

// 二维码生成器
class QRCodeGenerator: ObservableObject {
    @Published var currentQRImage: UIImage?
    @Published var currentQRContent: String = ""
    
    private let context = CIContext()
    private let filter = CIFilter.qrCodeGenerator()
    
    // 生成新的二维码
    func generateNewQRCode() -> String {
        let uuid = UUID().uuidString
        let qrContent = "ticket:\(uuid)"
        
        // 生成二维码图片
        generateQRCode(from: qrContent)
        
        currentQRContent = qrContent
        return qrContent
    }
    
    // 从字符串生成二维码图片
    private func generateQRCode(from string: String) {
        let data = Data(string.utf8)
        filter.setValue(data, forKey: "inputMessage")
        
        guard let outputImage = filter.outputImage else { return }
        
        let transform = CGAffineTransform(scaleX: 10, y: 10)
        let scaledImage = outputImage.transformed(by: transform)
        
        if let cgImage = context.createCGImage(scaledImage, from: scaledImage.extent) {
            currentQRImage = UIImage(cgImage: cgImage)
        }
    }
    
    // 从字符串生成二维码图片（用于验证页面显示）
    func generateQRCodeImage(from string: String) -> UIImage? {
        let data = Data(string.utf8)
        filter.setValue(data, forKey: "inputMessage")
        
        guard let outputImage = filter.outputImage else { return nil }
        
        let transform = CGAffineTransform(scaleX: 10, y: 10)
        let scaledImage = outputImage.transformed(by: transform)
        
        if let cgImage = context.createCGImage(scaledImage, from: scaledImage.extent) {
            return UIImage(cgImage: cgImage)
        }
        
        return nil
    }
}
