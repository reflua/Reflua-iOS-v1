import SwiftUI

struct IntroView: View {
    let onStart: () -> Void

    @State private var page = 0

    var body: some View {
        GeometryReader { proxy in
            let isCompact = proxy.size.height < 700

            VStack(alignment: .leading, spacing: 0) {
                header
                    .padding(.top, isCompact ? Spacing.space16 : 28)

                TabView(selection: $page) {
                    IntroPage(
                        title: "아이디어가 봇이 되는 곳",
                        lines: ["코드를 작성하고, 실행하고, 관리하세요.", "Reflua와 함께 나만의 봇을 만들어 보세요."]
                    ) {
                        CodeIllustration()
                    }
                    .padding(.top, isCompact ? Spacing.space16 : 55)
                    .tag(0)

                    IntroPage(
                        title: "연결은 간단하게",
                        lines: ["카카오톡 계정으로 가상 기기를 만들고,", "Worker를 통해 봇과 연결해요."]
                    ) {
                        ConnectionIllustration()
                    }
                    .padding(.top, isCompact ? Spacing.space16 : 59)
                    .tag(1)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                PageIndicator(page: page)
                    .padding(.horizontal, Spacing.space24)

                Button(page == 0 ? "다음" : "시작하기") {
                    if page == 0 {
                        withAnimation { page = 1 }
                    } else {
                        onStart()
                    }
                }
                .buttonStyle(.refluaPrimary)
                .padding(.horizontal, Spacing.space24)
                .padding(.top, isCompact ? Spacing.space24 : 92)
                .padding(.bottom, 10)
            }
        }
        .background(Color.bgPage)
    }

    private var header: some View {
        HStack(spacing: 11) {
            Image(.moon)
                .resizable()
                .frame(width: 25, height: 25)
                .accessibilityHidden(true)
            Text("Reflua")
                .typography(.body1, weight: .bold)
                .foregroundStyle(Color.textPrimary)
        }
        .padding(.leading, 28)
    }
}

private struct IntroPage<Illustration: View>: View {
    let title: String
    let lines: [String]
    @ViewBuilder let illustration: Illustration

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                illustration
                    .frame(maxWidth: .infinity)
                    .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: 24))

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .typography(.h3)
                        .foregroundStyle(Color.textPrimary)
                        .padding(.bottom, 7)
                    ForEach(lines, id: \.self) { line in
                        Text(line)
                            .typography(.small)
                            .foregroundStyle(Color.textSecondary)
                    }
                }
                .padding(.top, 40)
                .padding(.leading, Spacing.space4)
            }
            .padding(.horizontal, Spacing.space24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
    }
}

private struct PageIndicator: View {
    let page: Int

    var body: some View {
        HStack(spacing: Spacing.space8) {
            ForEach(0..<2, id: \.self) { index in
                Capsule()
                    .fill(index == page ? Color.bgBrand : Color.bgMuted)
                    .frame(width: index == page ? 24 : 8, height: 4)
            }
        }
        .animation(.default, value: page)
        .accessibilityElement()
        .accessibilityLabel("2페이지 중 \(page + 1)페이지")
    }
}

#Preview {
    IntroView {}
}
