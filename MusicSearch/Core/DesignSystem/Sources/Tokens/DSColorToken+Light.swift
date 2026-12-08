/// 흑백 팔레트. Figma 토큰에는 `dark` 모드만 있어서, 생성된 다크 토큰 값을 키로 다크·라이트 값을 바꿔 쓴다.
/// 포인트 색도 무채색(다크 흰색·라이트 검정)이고, 회색은 푸른 기를 뺀 단계로 둔다.
/// 컬러는 앨범 아트·블러 배경·상태 색(오류·성공)에만 남긴다.
extension DSColorToken {
    func resolved(isLight: Bool) -> DSColorToken {
        (isLight ? DSMonoPalette.light : DSMonoPalette.dark)[self] ?? self
    }
}

private func token(_ rgb: UInt32, _ alpha: Double = 1) -> DSColorToken {
    DSColorToken(rgb: rgb, alpha: alpha)
}

/// 키는 생성된 다크 토큰 값(`DesignTokens.swift`)이다. 같은 값을 쓰는 토큰은 같이 바뀐다.
private enum DSMonoPalette {
    static let white = token(0xFFFFFF)
    static let black = token(0x000000)
    static let tint = token(0x7DDEF5)
    static let surfaceBase = token(0x121212)
    static let surfaceRaised = token(0x1C1C1E)
    static let surfaceOverlay = token(0x2C2C2E)
    static let borderDefault = token(0x3A3A3C)
    static let textSecondary = token(0x9C9CA1)
    static let textDisabled = token(0x48484A)

    static let dark: [DSColorToken: DSColorToken] = [
        tint: white,
        surfaceBase: token(0x141414),
        surfaceRaised: token(0x202020),
        surfaceOverlay: token(0x2E2E2E),
        borderDefault: token(0x3C3C3C),
        textSecondary: token(0x9C9C9C),
        textDisabled: token(0x484848),
    ]

    static let light: [DSColorToken: DSColorToken] = [
        // 글자·포인트·강조 버튼 ↔ 바탕
        white: black,
        black: token(0xF2F2F2),
        tint: black,
        surfaceBase: token(0xEAEAEA),
        surfaceRaised: token(0xE2E2E2),
        surfaceOverlay: token(0xD6D6D6),
        borderDefault: token(0xC4C4C4),
        // 카드 채움·테두리·그림자·탭
        token(0xFFFFFF, 0.122): token(0x000000, 0.06),
        token(0xFFFFFF, 0.302): token(0x000000, 0.12),
        token(0xFFFFFF, 0.071): token(0x000000, 0.04),
        token(0xFFFFFF, 0.141): token(0x000000, 0.08),
        token(0x000000, 0.2): token(0x000000, 0.1),
        token(0xFFFFFF, 0.6): token(0x000000, 0.55),
        textSecondary: token(0x6B6B6B),
        textDisabled: token(0xADADAD),
        // 오류
        token(0x3A0A0A): token(0xFFE5E5),
        token(0xFF8A80): token(0xB3261E),
    ]
}
