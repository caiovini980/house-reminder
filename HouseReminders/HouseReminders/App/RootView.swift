//
//  RootView.swift
//  HouseReminders
//

import SwiftUI

/// The app's only scene content: shows how far sign-in has got.
struct RootView: View {
    let session: SessionStore

    var body: some View {
        content
            .task { await session.start() }
    }

    @ViewBuilder
    private var content: some View {
        switch session.phase {
        case .connecting:
            ProgressView("Conectando…")
        case let .failed(failure):
            failureView(failure)
        case let .signedIn(uid):
            ConnectedPlaceholderView(uid: uid)
        }
    }

    private func icon(for failure: SignInFailure) -> String {
        failure == .cancelled ? "exclamationmark.triangle" : "wifi.exclamationmark"
    }

    private func failureView(_ failure: SignInFailure) -> some View {
        ContentUnavailableView {
            Label("Não foi possível conectar.", systemImage: icon(for: failure))
        } description: {
            Text(failure.message)
            #if DEBUG
            if let debugCode = failure.debugCode {
                Text(debugCode)
                    .font(.caption.monospaced())
            }
            #endif
        } actions: {
            Button("Tentar novamente") {
                Task { await session.retry() }
            }
            .buttonStyle(.borderedProminent)
        }
    }
}

#if DEBUG
private func rootPreview(_ behavior: PreviewAuthService.Behavior) -> some View {
    RootView(session: SessionStore(auth: PreviewAuthService(behavior: behavior)))
}

#Preview("Conectando") { rootPreview(.hangs) }
#Preview("Conectado") { rootPreview(.alreadySignedIn(uid: "preview-uid")) }
#Preview("Sem internet") { rootPreview(.fails(domainName: "firebaseAuth", codeName: "networkError")) }
#Preview("Anônimo desativado") { rootPreview(.fails(domainName: "firebaseAuth", codeName: "operationNotAllowed")) }
#Preview("Muitas tentativas") { rootPreview(.fails(domainName: "firebaseAuth", codeName: "tooManyRequests")) }
#Preview("Cancelado") { rootPreview(.fails(domainName: "url", codeName: "cancelled")) }
#Preview("Erro inesperado") { rootPreview(.failsUnexpectedly) }
#endif
