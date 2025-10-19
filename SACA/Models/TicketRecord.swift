//
//  TicketRecord.swift
//  SACA
//
//  Created by wangzai on 10/17/25.
//

import Foundation
import SwiftUI
import Combine

// 票据状态枚举
enum TicketStatus: String, Codable, CaseIterable {
    case unused = "unused"      // 未使用
    case used = "used"          // 已使用
    
    var displayName: String {
        switch self {
        case .unused:
            return "未使用"
        case .used:
            return "已使用"
        }
    }
}

// 票据记录数据模型
struct TicketRecord: Codable, Identifiable {
    let id: String
    let qrContent: String
    let createdAt: Date
    var status: TicketStatus
    
    init(qrContent: String) {
        self.id = UUID().uuidString
        self.qrContent = qrContent
        self.createdAt = Date()
        self.status = .unused
    }
}

// 本地存储管理器
class TicketStorageManager: ObservableObject {
    @Published var tickets: [TicketRecord] = []
    
    private let fileName = "tickets.json"
    private var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private var fileURL: URL {
        documentsDirectory.appendingPathComponent(fileName)
    }
    
    init() {
        loadTickets()
    }
    
    // 添加新票据
    func addTicket(_ ticket: TicketRecord) {
        tickets.append(ticket)
        saveTickets()
    }
    
    // 验证票据是否存在且未使用
    func validateTicket(qrContent: String) -> Bool {
        return tickets.contains { $0.qrContent == qrContent && $0.status == .unused }
    }
    
    // 获取票据记录
    func getTicket(qrContent: String) -> TicketRecord? {
        return tickets.first { $0.qrContent == qrContent }
    }
    
    // 使用票据（标记为已使用）
    func useTicket(qrContent: String) -> Bool {
        if let index = tickets.firstIndex(where: { $0.qrContent == qrContent && $0.status == .unused }) {
            tickets[index].status = .used
            saveTickets()
            return true
        }
        return false
    }
    
    // 检查票据状态
    func getTicketStatus(qrContent: String) -> TicketStatus? {
        return tickets.first { $0.qrContent == qrContent }?.status
    }
    
    // 保存到文件
    private func saveTickets() {
        do {
            let data = try JSONEncoder().encode(tickets)
            try data.write(to: fileURL)
        } catch {
            print("保存票据失败: \(error)")
        }
    }
    
    // 从文件加载
    private func loadTickets() {
        do {
            let data = try Data(contentsOf: fileURL)
            tickets = try JSONDecoder().decode([TicketRecord].self, from: data)
        } catch {
            print("加载票据失败: \(error)")
            tickets = []
        }
    }
}
