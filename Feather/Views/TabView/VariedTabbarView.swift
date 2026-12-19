//
//  VariedTabbarView.swift
//  SignZ
//
//  Keep the adaptive iPad navigation; use the SignZ glass bar on compact iPhone layouts.
//

import SwiftUI

struct VariedTabbarView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        if #available(iOS 18, *), horizontalSizeClass != .compact {
            ExtendedTabbarView()
        } else {
            TabbarView()
        }
    }
}
