//
//  ContentView.swift
//  SACA
//
//  Created by wangzai on 10/17/25.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var showingGuide = false
    @StateObject private var sharedStorageManager = TicketStorageManager()
    
    var body: some View {
        TabView(selection: $selectedTab) {
            GenerateQRView(storageManager: sharedStorageManager)
                .tabItem {
                    Image(systemName: "qrcode")
                    Text("生成二维码")
                }
                .tag(0)
            
            ScanQRView(storageManager: sharedStorageManager)
                .tabItem {
                    Image(systemName: "qrcode.viewfinder")
                    Text("扫码验证")
                }
                .tag(1)
        }
        .accentColor(.blue)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showingGuide = true
                }) {
                    Image(systemName: "questionmark.circle")
                }
            }
        }
        .sheet(isPresented: $showingGuide) {
            AppUsageGuide()
        }
    }
}

#Preview {
    ContentView()
}
