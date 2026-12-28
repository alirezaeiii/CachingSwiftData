//
//  RefreshableContentView.swift
//  CachingSwiftData
//
//  Created by Ali on 12/29/26.
//

import SwiftUI
import PopupView

struct RefreshableContentView<Content: View>: View {

    let isRefreshing: Bool
    let warning: String?
    let clearWarning: () -> Void
    let content: () -> Content

    private var isWarningPresented: Binding<Bool> {
        Binding(
            get: {
                warning != nil
            },
            set: { isPresented in
                if !isPresented {
                    Task { @MainActor in
                        clearWarning()
                    }
                }
            }
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            if isRefreshing {
                ProgressView()
                    .padding(.vertical, 8)
            }

            content()
        }
        .popup(isPresented: isWarningPresented) {
            if let warning {
                Text(warning)
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.red)
                    .cornerRadius(12)
            }
        } customize: {
            $0.type(.toast)
                .position(.bottom)
                .autohideIn(3)
        }
    }
}
