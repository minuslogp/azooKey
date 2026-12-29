//
//  TabNavigationView.swift
//  azooKey
//
//  Created by ensan on 2021/02/21.
//  Copyright © 2021 ensan. All rights reserved.
//

import Foundation
import SwiftUI

struct TabBarView<Extension: ApplicationSpecificKeyboardViewExtension>: View {
    let data: TabBarData
    var pinnedOnly = false
    @Environment(\.userActionManager) private var action
    @EnvironmentObject private var variableStates: VariableStates

    private func itemView(_ item: TabBarItem) -> some View {
        Button {
            self.action.registerActions(item.actions.map {$0.actionType}, variableStates: variableStates)
        } label: {
            switch item.label {
            case let .text(text):
                Text(text)
            case let .image(image):
                Image(systemName: image)
            }
        }
        .buttonStyle(
            ResultButtonStyle<Extension>(
                height: Design.keyboardBarHeight(
                    interfaceHeight: variableStates.interfaceSize.height,
                    context: variableStates.layoutContext
                ) * 0.6
            )
        )
    }

    var body: some View {
        let pinned = data.items.filter(\.pinned)
        HStack {
            if !pinned.isEmpty {
                ForEach(pinned.indices, id: \.self) { index in
                    itemView(pinned[index])
                }
                Divider()
            }
            if !pinnedOnly {
                let other = data.items.filter { !$0.pinned }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(other.indices, id: \.self) { index in
                            itemView(other[index])
                        }
                    }
                }
            }
        }
        .frame(
            height: Design.keyboardBarHeight(
                interfaceHeight: variableStates.interfaceSize.height,
                context: variableStates.layoutContext
            )
        )
    }
}
