//
//  AppUsageGuide.swift
//  SACA
//
//  Created by wangzai on 10/17/25.
//

import SwiftUI

// 应用使用指南
struct AppUsageGuide: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    // 标题
                    Text("票据核验App使用指南")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.bottom)
                    
                    // 功能介绍
                    VStack(alignment: .leading, spacing: 15) {
                        Text("📱 主要功能")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        FeatureRow(icon: "qrcode", title: "生成二维码", description: "点击按钮生成唯一的票据二维码")
                        FeatureRow(icon: "qrcode.viewfinder", title: "扫码验证", description: "使用相机扫描二维码验证票据有效性")
                        FeatureRow(icon: "doc.on.doc", title: "复制内容", description: "点击二维码内容可复制到剪贴板")
                        FeatureRow(icon: "clock", title: "历史记录", description: "查看所有生成过的票据记录")
                    }
                    
                    Divider()
                    
                    // 使用步骤
                    VStack(alignment: .leading, spacing: 15) {
                        Text("📋 使用步骤")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        StepRow(number: "1", description: "首次使用时，允许相机权限")
                        StepRow(number: "2", description: "在\"生成二维码\"页面点击\"生成新二维码\"")
                        StepRow(number: "3", description: "二维码会显示在屏幕上，可以复制内容")
                        StepRow(number: "4", description: "切换到\"扫码验证\"页面")
                        StepRow(number: "5", description: "将摄像头对准二维码进行扫描")
                        StepRow(number: "6", description: "查看验证结果（有效/无效）")
                    }
                    
                    Divider()
                    
                    // 重要说明
                    VStack(alignment: .leading, spacing: 15) {
                        Text("⚠️ 重要说明")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        InfoRow(icon: "checkmark.circle.fill", text: "所有生成的二维码永远有效，不会过期")
                        InfoRow(icon: "checkmark.circle.fill", text: "数据保存在本地，应用重启后仍然保留")
                        InfoRow(icon: "checkmark.circle.fill", text: "每次生成的二维码内容都是唯一的")
                        InfoRow(icon: "checkmark.circle.fill", text: "只有本应用生成的二维码才能被验证为有效")
                    }
                    
                    Spacer(minLength: 50)
                }
                .padding()
            }
            .navigationTitle("使用指南")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// 功能行组件
struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.body)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
}

// 步骤行组件
struct StepRow: View {
    let number: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.headline)
                .foregroundColor(.white)
                .frame(width: 24, height: 24)
                .background(Color.blue)
                .clipShape(Circle())
            
            Text(description)
                .font(.body)
            
            Spacer()
        }
    }
}

// 信息行组件
struct InfoRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.green)
                .frame(width: 30)
            
            Text(text)
                .font(.body)
            
            Spacer()
        }
    }
}

#Preview {
    AppUsageGuide()
}
