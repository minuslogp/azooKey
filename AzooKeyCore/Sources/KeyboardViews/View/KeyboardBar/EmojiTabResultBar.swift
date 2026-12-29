//
//  EmojiTabResultBar.swift
//  azooKey
//
//  Created by ensan on 2023/03/15.
//  Copyright © 2023 ensan. All rights reserved.
//

import SwiftUI
import SwiftUIUtils

@MainActor
struct EmojiTabResultBar<Extension: ApplicationSpecificKeyboardViewExtension>: View {
    let tabBarData: TabBarData
    @Environment(Extension.Theme.self) private var theme
    @Environment(\.userActionManager) private var action
    @EnvironmentObject private var variableStates: VariableStates
    private var buttonHeight: CGFloat {
        Design.keyboardBarHeight(
            interfaceHeight: variableStates.interfaceSize.height,
            context: variableStates.layoutContext
        ) * 0.9
    }
    var body: some View {
        let hasResults = !variableStates.resultModel.results.isEmpty
        HStack {
            TabBarView<Extension>(data: tabBarData, pinnedOnly: hasResults)
            KeyboardBarButton<Extension>(systemImage: "magnifyingglass") {
                self.action.registerActions([
                    .moveTab(.system(.user_japanese)),
                    .setUpsideComponent(.search([.emoji])),
                ], variableStates: variableStates)
            }
            .accessibilityLabel("絵文字を検索")
            if hasResults {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 10) {
                        ForEach(variableStates.resultModel.results, id: \.id) {(data: ResultData) in
                            switch data.candidate.label {
                            case .text(let value):
                                if data.candidate.inputable {
                                    Button(value) {
                                        KeyboardFeedback<Extension>.click()
                                        self.pressed(candidate: data.candidate)
                                    }
                                    .buttonStyle(EmojiTabResultBarButtonStyle<Extension>(height: buttonHeight))
                                    .contextMenu {
                                        ResultContextMenuView(candidate: data.candidate, displayResetLearningButton: false)
                                    }
                                } else {
                                    Text(value)
                                        .font(Design.fonts.resultViewFont(theme: theme, userSizePrefrerence: Extension.SettingProvider.resultViewFontSize))
                                        .underline(true, color: .accentColor)
                                }
                            case .systemImage(let name, let accessibilityLabel):
                                Button {
                                    KeyboardFeedback<Extension>.click()
                                    self.pressed(candidate: data.candidate)
                                } label: {
                                    Image(systemName: name)
                                        .accessibilityLabel(accessibilityLabel ?? name)
                                }
                                .buttonStyle(EmojiTabResultBarButtonStyle<Extension>(height: buttonHeight))
                            }
                        }
                    }
                    .padding(.horizontal, 5)
                }
            }
        }
    }

    private func pressed(candidate: any ResultViewItemData) {
        self.action.notifyComplete(candidate, variableStates: variableStates)
    }
}

struct EmojiTabResultBarButtonStyle<Extension: ApplicationSpecificKeyboardViewExtension>: ButtonStyle {
    private let height: CGFloat
    private let userSizePrefrerence: CGFloat
    @Environment(Extension.Theme.self) private var theme

    @MainActor init(height: CGFloat) {
        self.userSizePrefrerence = Extension.SettingProvider.resultViewFontSize
        self.height = height
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Design.fonts.resultViewFont(theme: theme, userSizePrefrerence: self.userSizePrefrerence, fontSize: height * 0.9))
            .frame(height: height)
            .foregroundStyle(theme.resultTextColor.color) // 文字色は常に不透明度1で描画する
            .background(
                configuration.isPressed ?
                    theme.pushedKeyFillColor.color.opacity(0.5) :
                    theme.resultBackgroundColor.color
            )
            .cornerRadius(5.0)
    }
}
