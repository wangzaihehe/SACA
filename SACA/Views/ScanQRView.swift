//
//  ScanQRView.swift
//  SACA
//
//  Created by wangzai on 10/17/25.
//

import SwiftUI
import AVFoundation

struct ScanQRView: View {
    @ObservedObject var storageManager: TicketStorageManager
    @StateObject private var permissionManager = CameraPermissionManager()
    @State private var scannedCode = ""
    @State private var isScanning = true
    @State private var showingResult = false
    @State private var isValidTicket = false
    @State private var ticketStatus: TicketStatus?
    @State private var foundTicket: TicketRecord?
    @State private var isProcessing = false
    
    init(storageManager: TicketStorageManager) {
        self.storageManager = storageManager
    }
    
    var body: some View {
        ZStack {
            // 相机预览
            if permissionManager.permissionStatus == .authorized {
                QRCodeScanner(scannedCode: $scannedCode, isScanning: $isScanning)
                    .clipped()
                    .onChange(of: scannedCode) { _, newValue in
                        if !newValue.isEmpty && !isProcessing {
                            validateTicket(newValue)
                        }
                    }
                    .onChange(of: isScanning) { _, newValue in
                        if newValue {
                            resetScanningState()
                        }
                    }
            } else {
                // 权限请求界面
                VStack(spacing: 20) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                    
                    Text("需要相机权限")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("请允许访问相机以扫描二维码")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    Button(action: {
                        permissionManager.requestPermission()
                    }) {
                        Text(permissionManager.permissionStatus == .denied ? "前往设置授权" : "授权相机权限")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(10)
                    }
                }
                .padding()
            }
            
            // 扫描框覆盖层
            if permissionManager.permissionStatus == .authorized {
                VStack {
                    Spacer()
                    
                    // 扫描框和提示（只在扫描时显示）
                    if isScanning {
                        VStack(spacing: 20) {
                            Text("将二维码放入扫描框内")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.black.opacity(0.7))
                                .cornerRadius(10)
                            
                            // 扫描框
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.white, lineWidth: 3)
                                .frame(width: 250, height: 250)
                                .overlay(
                                    VStack {
                                        HStack {
                                            Rectangle()
                                                .fill(Color.white)
                                                .frame(width: 20, height: 3)
                                            Spacer()
                                            Rectangle()
                                                .fill(Color.white)
                                                .frame(width: 20, height: 3)
                                        }
                                        Spacer()
                                        HStack {
                                            Rectangle()
                                                .fill(Color.white)
                                                .frame(width: 3, height: 20)
                                            Spacer()
                                            Rectangle()
                                                .fill(Color.white)
                                                .frame(width: 3, height: 20)
                                        }
                                    }
                                    .padding(20)
                                )
                        }
                    }
                    
                    Spacer()
                }
            }
            
            // 重新扫描按钮（独立显示，始终可见）
            if permissionManager.permissionStatus == .authorized {
                VStack {
                    Spacer()
                    
                    Button(action: {
                        resetScanningState()
                    }) {
                        HStack {
                            Image(systemName: "qrcode.viewfinder")
                            Text(isScanning ? "重新扫描" : "开始扫描")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(10)
                    }
                    .padding(.bottom, 50)
                }
            }
            
            // 验证结果弹窗
            if showingResult {
                Color.black.opacity(0.6)
                    .ignoresSafeArea()
                    .onTapGesture {
                        showingResult = false
                    }
                
                VStack(spacing: 24) {
                    // 状态图标
                    Image(systemName: isValidTicket ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(isValidTicket ? .green : .red)
                    
                    // 标题
                    Text(getResultTitle())
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                    
                    // 描述
                    Text(getResultDescription())
                        .font(.body)
                        .fontWeight(.medium)
                        .foregroundColor(.black.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    // 票据详情
                    if let ticket = foundTicket {
                        VStack(spacing: 12) {
                            HStack {
                                Text("票据ID:")
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .foregroundColor(.black.opacity(0.7))
                                Text(ticket.id.prefix(8) + "...")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(.black)
                            }
                            
                            HStack {
                                Text("生成时间:")
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .foregroundColor(.black.opacity(0.7))
                                Text(formatDate(ticket.createdAt))
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(.black)
                            }
                            
                            HStack {
                                Text("状态:")
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .foregroundColor(.black.opacity(0.7))
                                Text(ticket.status.displayName)
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(ticket.status == .used ? .red : .green)
                            }
                            
                            // 二维码内容
                            VStack(alignment: .leading, spacing: 4) {
                                Text("二维码内容:")
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .foregroundColor(.black.opacity(0.7))
                                
                                Text(ticket.qrContent)
                                    .font(.system(.caption, design: .monospaced))
                                    .fontWeight(.medium)
                                    .foregroundColor(.black)
                                    .padding(8)
                                    .background(Color.gray.opacity(0.15))
                                    .cornerRadius(6)
                            }
                        }
                        .padding()
                        .background(Color.gray.opacity(0.05))
                        .cornerRadius(12)
                    } else {
                        // 无效票据的二维码内容
                        VStack(alignment: .leading, spacing: 4) {
                            Text("扫描内容:")
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.black.opacity(0.7))
                            
                            Text(scannedCode)
                                .font(.system(.caption, design: .monospaced))
                                .fontWeight(.medium)
                                .foregroundColor(.black)
                                .padding(8)
                                .background(Color.gray.opacity(0.15))
                                .cornerRadius(6)
                        }
                        .padding()
                        .background(Color.gray.opacity(0.05))
                        .cornerRadius(12)
                    }
                    
                    // 继续扫描按钮
                    Button(action: {
                        resetScanningState()
                    }) {
                        Text("继续扫描")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 32)
                            .padding(.vertical, 12)
                            .background(Color.blue)
                            .cornerRadius(12)
                    }
                }
                .padding(24)
                .background(Color.white)
                .cornerRadius(20)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                .padding(.horizontal, 20)
            }
        }
        .navigationTitle("扫码验证")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func validateTicket(_ qrContent: String) {
        guard !isProcessing else { return }
        
        isProcessing = true
        
        // 检查票据是否存在
        guard let ticket = storageManager.getTicket(qrContent: qrContent) else {
            // 票据不存在
            isValidTicket = false
            ticketStatus = nil
            foundTicket = nil
            showingResult = true
            isScanning = false
            isProcessing = false
            return
        }
        
        // 检查票据状态
        ticketStatus = ticket.status
        foundTicket = ticket
        
        if ticket.status == .unused {
            // 票据有效且未使用，自动核销
            let useSuccess = storageManager.useTicket(qrContent: qrContent)
            isValidTicket = useSuccess
            if useSuccess {
                ticketStatus = .used
            }
        } else {
            // 票据已使用
            isValidTicket = false
        }
        
        showingResult = true
        isScanning = false
        isProcessing = false
    }
    
    private func resetScanningState() {
        scannedCode = ""
        showingResult = false
        isValidTicket = false
        ticketStatus = nil
        foundTicket = nil
        isProcessing = false
        isScanning = true
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func getResultTitle() -> String {
        if isValidTicket {
            return "票据核销成功"
        } else if let status = ticketStatus {
            switch status {
            case .used:
                return "票据已使用"
            case .unused:
                return "票据验证失败"
            }
        } else {
            return "无效票据"
        }
    }
    
    private func getResultColor() -> Color {
        if isValidTicket {
            return .green
        } else {
            return .red
        }
    }
    
    private func getResultDescription() -> String {
        if isValidTicket {
            return "票据已成功核销，无法再次使用"
        } else if let status = ticketStatus {
            switch status {
            case .used:
                return "此票据已被使用过，无法重复核销"
            case .unused:
                return "票据验证过程中出现错误"
            }
        } else {
            return "此二维码不是有效的票据"
        }
    }
}

#Preview {
    ScanQRView(storageManager: TicketStorageManager())
}
