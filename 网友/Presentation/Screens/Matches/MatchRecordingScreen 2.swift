import SwiftUI
import AVFoundation

struct MatchRecordingScreen: View {
    let session: MatchSession
    @Environment(\.dismiss) private var dismiss

    @State private var recordingState: RecordingState = .idle
    @State private var elapsedTime: TimeInterval = 0
    @State private var timer: Timer?
    @State private var showStopConfirmation = false
    @State private var cameraPermissionDenied = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 摄像头预览区域
                cameraPreviewSection

                // 录像控制区域
                controlSection

                // 提示信息
                RecordingTipsView()
                    .padding()
            }
            .background(Color.backgroundPrimary)
            .navigationTitle("比赛录像")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        if recordingState != .idle {
                            showStopConfirmation = true
                        } else {
                            dismiss()
                        }
                    }
                }
            }
            .alert("确认退出", isPresented: $showStopConfirmation) {
                Button("继续录制", role: .cancel) { }
                Button("停止并退出", role: .destructive) {
                    stopRecording()
                    dismiss()
                }
            } message: {
                Text("正在录制中，确定要停止录像并退出吗？")
            }
            .alert("需要相机权限", isPresented: $cameraPermissionDenied) {
                Button("去设置") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Button("取消", role: .cancel) {
                    dismiss()
                }
            } message: {
                Text("请在设置中允许访问相机以使用录像功能")
            }
            .onAppear {
                checkCameraPermission()
            }
            .onDisappear {
                stopTimer()
            }
        }
    }

    // MARK: - Camera Preview Section

    private var cameraPreviewSection: some View {
        ZStack {
            // 摄像头预览占位
            Rectangle()
                .fill(Color.black)

            VStack(spacing: 16) {
                Image(systemName: "video.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.white.opacity(0.5))

                Text("摄像头预览")
                    .font(.headline)
                    .foregroundColor(.white.opacity(0.7))

                Text("建议横屏录制以获得最佳效果")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.5))
            }

            // 录制中指示器
            if recordingState == .recording {
                VStack {
                    HStack {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 12, height: 12)

                        Text("REC")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)

                        Spacer()
                    }
                    .padding()

                    Spacer()
                }
            }
        }
        .aspectRatio(16/9, contentMode: .fit)
        .cornerRadius(12)
        .padding()
    }

    // MARK: - Control Section

    private var controlSection: some View {
        VStack(spacing: 20) {
            // 比赛信息
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(session.courtName)
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)

                    Text("vs \(session.opponentName)")
                        .font(.headline)
                        .foregroundColor(.textPrimary)
                }

                Spacer()

                Text(session.matchType.displayName)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.backgroundSecondary)
                    .cornerRadius(4)
            }
            .padding(.horizontal)

            Divider()

            // 录像控制
            RecordingControlView(
                state: $recordingState,
                elapsedTime: $elapsedTime,
                onStart: startRecording,
                onPause: pauseRecording,
                onResume: resumeRecording,
                onStop: {
                    showStopConfirmation = true
                }
            )
            .padding()
        }
        .padding(.vertical)
        .background(Color.backgroundSecondary)
    }

    // MARK: - Actions

    private func checkCameraPermission() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            break
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                if !granted {
                    DispatchQueue.main.async {
                        cameraPermissionDenied = true
                    }
                }
            }
        case .denied, .restricted:
            cameraPermissionDenied = true
        @unknown default:
            break
        }
    }

    private func startRecording() {
        recordingState = .recording
        startTimer()
        // TODO: 实际录像逻辑
    }

    private func pauseRecording() {
        recordingState = .paused
        stopTimer()
        // TODO: 暂停录像
    }

    private func resumeRecording() {
        recordingState = .recording
        startTimer()
        // TODO: 恢复录像
    }

    private func stopRecording() {
        recordingState = .idle
        stopTimer()
        // TODO: 停止录像并保存
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            elapsedTime += 1
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}

// MARK: - Preview

#Preview {
    MatchRecordingScreen(session: MatchSession.previewInProgress)
}
