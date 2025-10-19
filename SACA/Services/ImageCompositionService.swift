//
//  ImageCompositionService.swift
//  SACA
//
//  Created by wangzai on 10/17/25.
//

import SwiftUI
import Photos
import UIKit
import Combine

// 图片合成服务
class ImageCompositionService: ObservableObject {
    @Published var isSaving = false
    @Published var saveResult: SaveResult?
    
    enum SaveResult: Equatable {
        case success
        case failure(String)
        case permissionDenied
    }
    
    // 合成票据图片
    func composeTicketImage(qrImage: UIImage, qrContent: String, ticketNumber: Int) -> UIImage? {
        // 加载背景图片
        guard let backgroundImage = UIImage(named: "background-1") else {
            print("❌ 无法加载背景图片 'background-1'")
            print("📁 检查 Assets.xcassets/background-1.imageset/ 是否存在")
            return nil
        }
        
        print("✅ 成功加载背景图片，尺寸: \(backgroundImage.size)")
        
        // 创建画布
        let canvasSize = backgroundImage.size
        UIGraphicsBeginImageContextWithOptions(canvasSize, false, 0.0)
        
        // 绘制背景
        backgroundImage.draw(in: CGRect(origin: .zero, size: canvasSize))
        
        // === 新的：用归一化坐标把二维码放到海报中下部的方框位置 ===
        // 归一化矩形：x/y/width/height 都是 0~1，相对整张背景图
        // 适配这张"占星风"海报：二维码位于偏下居中的金色方框里
        // 你可以微调下面这三个参数来精准对齐
        let normX: CGFloat = 0.413   // 左边距占背景宽度的比例
        let normY: CGFloat = 0.577   // 上边距占背景高度的比例（越大越靠下）
        let normW: CGFloat = 0.18    // 二维码宽度占背景宽度的比例（高度同宽，保持正方）
        
        let qrRect = CGRect(
            x: canvasSize.width * normX,
            y: canvasSize.height * normY,
            width: canvasSize.width * normW,
            height: canvasSize.width * normW
        ).integral
        
        // 防止越界（如果将来换其他图也安全）
        let clampedRect = qrRect.intersection(CGRect(origin: .zero, size: canvasSize))
        
        print("📐 二维码位置: \(qrRect)")
        print("📐 安全区域: \(clampedRect)")
        print("📐 背景尺寸: \(canvasSize)")
        
        // 绘制二维码
        qrImage.draw(in: clampedRect)
        
        // 添加票据信息文字（二维码下方，完美嵌入空白区域）
        let textRect = CGRect(
            x: clampedRect.minX,
            y: clampedRect.maxY + 20, // 减少间距，让文字更贴近二维码
            width: clampedRect.width,
            height: 40
        )
        
        let textAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 16, weight: .bold),
            .foregroundColor: UIColor.white,
            .strokeColor: UIColor.black,
            .strokeWidth: -2,
            .paragraphStyle: {
                let style = NSMutableParagraphStyle()
                style.alignment = .center
                return style
            }()
        ]
        
        let displayText = "251\(String(format: "%03d", ticketNumber))"
        displayText.draw(in: textRect, withAttributes: textAttributes)
        
        // 获取合成后的图片
        let composedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        if composedImage != nil {
            print("✅ 图片合成成功")
        } else {
            print("❌ 图片合成失败")
        }
        
        return composedImage
    }
    
    // 保存图片到相册
    func saveImageToPhotoLibrary(_ image: UIImage) {
        isSaving = true
        saveResult = nil
        
        // 检查相册权限
        let status = PHPhotoLibrary.authorizationStatus(for: .addOnly)
        
        switch status {
        case .authorized, .limited:
            performSave(image)
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .addOnly) { [weak self] newStatus in
                DispatchQueue.main.async {
                    if newStatus == .authorized || newStatus == .limited {
                        self?.performSave(image)
                    } else {
                        self?.isSaving = false
                        self?.saveResult = .permissionDenied
                    }
                }
            }
        case .denied, .restricted:
            isSaving = false
            saveResult = .permissionDenied
        @unknown default:
            isSaving = false
            saveResult = .failure("未知权限状态")
        }
    }
    
    private func performSave(_ image: UIImage) {
        PHPhotoLibrary.shared().performChanges({
            PHAssetChangeRequest.creationRequestForAsset(from: image)
        }) { [weak self] success, error in
            DispatchQueue.main.async {
                self?.isSaving = false
                if success {
                    self?.saveResult = .success
                } else {
                    self?.saveResult = .failure(error?.localizedDescription ?? "保存失败")
                }
            }
        }
    }
    
    // 获取权限状态描述
    func getPermissionStatusDescription() -> String {
        let status = PHPhotoLibrary.authorizationStatus(for: .addOnly)
        switch status {
        case .authorized, .limited:
            return "已授权"
        case .denied:
            return "已拒绝"
        case .restricted:
            return "受限制"
        case .notDetermined:
            return "未确定"
        @unknown default:
            return "未知"
        }
    }
}
