import SwiftUI

/// Chỉ đăng nhập: tài khoản do quản trị viên cấp trên trang quản trị.
struct AuthSheetView: View {
    @Environment(AuthSession.self) private var auth: AuthSession?
    @Environment(\.dismiss) private var dismiss

    /// Màn chặn khi chưa đăng nhập: không có nút Hủy, hiện lý do nếu bị máy chủ đăng xuất.
    var isGate = false

    @State private var email = ""
    @State private var password = ""
    @State private var error: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Email hoặc tên đăng nhập", text: $email)
                        .textContentType(.username)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                    SecureField("Mật khẩu", text: $password)
                        .textContentType(.password)
                } footer: {
                    if let message = error ?? (isGate ? auth?.lastNotice : nil) { Text(message).foregroundStyle(.red) }
                }
                Section {
                    Button {
                        Task { await submit() }
                    } label: {
                        HStack {
                            Spacer()
                            if auth?.isBusy == true { ProgressView() }
                            else { Text("Đăng nhập").fontWeight(.semibold) }
                            Spacer()
                        }
                    }
                    .disabled(auth?.isBusy == true)
                } footer: {
                    Text("Tài khoản do quản trị viên cấp. Liên hệ quản trị viên nếu bạn chưa có tài khoản.")
                }
            }
            .navigationTitle("Đăng nhập")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !isGate { ToolbarItem(placement: .cancellationAction) { Button("Hủy") { dismiss() } } }
            }
        }
    }

    private func submit() async {
        guard let auth else { return }
        error = nil
        do {
            try await auth.signIn(email: email, password: password)
            dismiss()
        } catch {
            self.error = error.localizedDescription
        }
    }
}
