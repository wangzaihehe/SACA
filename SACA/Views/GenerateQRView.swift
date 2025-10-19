//
//  GenerateQRView.swift
//  SACA
//
//  Created by wangzai on 10/17/25.
//

import SwiftUI

struct GenerateQRView: View {
    @ObservedObject var storageManager: TicketStorageManager
    @StateObject private var qrGenerator = QRCodeGenerator()
    @StateObject private var imageCompositionService = ImageCompositionService()
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    init(storageManager: TicketStorageManager) {
        self.storageManager = storageManager
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // 标题
                Text("生成票据二维码")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top)
                
                // 二维码显示区域
                VStack(spacing: 15) {
                    if let qrImage = qrGenerator.currentQRImage {
                        Image(uiImage: qrImage)
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 200, height: 200)
                            .background(Color.white)
                            .cornerRadius(10)
                            .shadow(radius: 5)
                    } else {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 200, height: 200)
                            .overlay(
                                Text("点击生成二维码")
                                    .foregroundColor(.gray)
                            )
                    }
                    
                    // 二维码内容显示
                    if !qrGenerator.currentQRContent.isEmpty {
                        VStack(spacing: 8) {
                            Text("二维码内容:")
                                .font(.headline)
                            
                            Text(qrGenerator.currentQRContent)
                                .font(.system(.body, design: .monospaced))
                                .padding()
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(8)
                                .onTapGesture {
                                    UIPasteboard.general.string = qrGenerator.currentQRContent
                                    alertMessage = "已复制到剪贴板"
                                    showingAlert = true
                                }
                            
                            Text("点击复制")
                                .font(.caption)
                                .foregroundColor(.blue)
                        }
                    }
                }
                
                // 生成按钮
                Button(action: generateNewQRCode) {
                    HStack {
                        Image(systemName: "qrcode")
                        Text("生成新二维码")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
                }
                .padding(.horizontal)
                
                // 保存票据图片按钮
                if qrGenerator.currentQRImage != nil && !qrGenerator.currentQRContent.isEmpty {
                    Button(action: saveTicketImage) {
                        HStack {
                            if imageCompositionService.isSaving {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.8)
                            } else {
                                Image(systemName: "photo")
                            }
                            Text(imageCompositionService.isSaving ? "保存中..." : "保存票据图片")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(10)
                    }
                    .padding(.horizontal)
                    .disabled(imageCompositionService.isSaving)
                }
                
                // 历史记录
                if !storageManager.tickets.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("历史记录")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        ScrollView {
                            LazyVStack(spacing: 8) {
                                ForEach(storageManager.tickets.reversed()) { ticket in
                                    TicketHistoryRow(ticket: ticket)
                                }
                            }
                            .padding(.horizontal)
                        }
                        .frame(maxHeight: 200)
                    }
                }
                
                Spacer()
            }
            .padding()
            .alert("提示", isPresented: $showingAlert) {
                Button("确定") { }
            } message: {
                Text(alertMessage)
            }
            .onChange(of: imageCompositionService.saveResult) { _, result in
                if let result = result {
                    switch result {
                    case .success:
                        alertMessage = "票据图片已保存到相册！"
                        showingAlert = true
                    case .failure(let error):
                        alertMessage = "保存失败：\(error)"
                        showingAlert = true
                    case .permissionDenied:
                        alertMessage = "需要相册权限才能保存图片，请在设置中开启"
                        showingAlert = true
                    }
                }
            }
        }
    }
    
    private func generateNewQRCode() {
        let qrContent = qrGenerator.generateNewQRCode()
        let ticket = TicketRecord(qrContent: qrContent)
        storageManager.addTicket(ticket)
        
        alertMessage = "二维码生成成功！"
        showingAlert = true
    }
    
    private func saveTicketImage() {
        guard let qrImage = qrGenerator.currentQRImage else {
            alertMessage = "请先生成二维码"
            showingAlert = true
            return
        }
        
        // 找到当前二维码对应的票据序号
        let ticketNumber = storageManager.tickets.count
        
        guard let composedImage = imageCompositionService.composeTicketImage(
            qrImage: qrImage,
            qrContent: qrGenerator.currentQRContent,
            ticketNumber: ticketNumber
        ) else {
            alertMessage = "图片合成失败"
            showingAlert = true
            return
        }
        
        imageCompositionService.saveImageToPhotoLibrary(composedImage)
    }
}

// 历史记录行组件
struct TicketHistoryRow: View {
    let ticket: TicketRecord
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: ticket.createdAt)
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("ID: \(ticket.id.prefix(8))...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(ticket.status.displayName)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(ticket.status == .used ? Color.red.opacity(0.2) : Color.green.opacity(0.2))
                        .foregroundColor(ticket.status == .used ? .red : .green)
                        .cornerRadius(4)
                }
                
                Text(ticket.qrContent)
                    .font(.system(.caption, design: .monospaced))
                    .lineLimit(1)
                
                Text(formattedDate)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: {
                UIPasteboard.general.string = ticket.qrContent
            }) {
                Image(systemName: "doc.on.doc")
                    .foregroundColor(.blue)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }
}

#Preview {
    GenerateQRView(storageManager: TicketStorageManager())
}
