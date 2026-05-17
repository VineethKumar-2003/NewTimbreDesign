//
//  UploadView.swift
//  NewTimbreDesign
//
//  Created by Vineeth Kumar G on 08/05/26.
//

import SwiftUI
import PhotosUI
import UniformTypeIdentifiers
import AVFoundation

// MARK: - Transferable wrapper to get a local file URL for the picked video

struct VideoTransferable: Transferable {
    let url: URL

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { video in
            SentTransferredFile(video.url)
        } importing: { received in
            let dest = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString + "." + received.file.pathExtension)
            try FileManager.default.copyItem(at: received.file, to: dest)
            return VideoTransferable(url: dest)
        }
    }
}

// MARK: - Upload Screen

struct UploadView: View {
    @State private var pickerItem: PhotosPickerItem?
    @State private var videoURL: URL?
    @State private var videoAspectRatio: CGFloat = 9.0 / 16.0
    @State private var isLoading = false
    @State private var navigateToEditor = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                VStack(spacing: 0) {
                    headerSection
                    Spacer()
                    uploadZone
                    Spacer()
                }
                .padding(.horizontal, 24)

                if isLoading {
                    loadingOverlay
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $navigateToEditor) {
                ContentView(aspectRatio: videoAspectRatio)
                    .navigationBarHidden(true)
            }
        }
        .preferredColorScheme(.dark)
        .onChange(of: pickerItem) { _, newItem in
            guard let newItem else { return }
            isLoading = true
            Task {
                if let video = try? await newItem.loadTransferable(type: VideoTransferable.self) {
                    let ratio = await readAspectRatio(from: video.url)
                    await MainActor.run {
                        videoURL = video.url
                        videoAspectRatio = ratio
                        isLoading = false
                        navigateToEditor = true
                    }
                } else {
                    await MainActor.run { isLoading = false }
                }
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 8) {
            Text("Timbre")
                .font(.system(size: 38, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text("Edit videos effortlessly")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.white.opacity(0.40))
        }
        .padding(.top, 60)
    }

    // MARK: - Upload Zone (tappable)

    private var uploadZone: some View {
        PhotosPicker(selection: $pickerItem, matching: .videos) {
            ZStack {
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color(white: 0.06))
                RoundedRectangle(cornerRadius: 28)
                    .strokeBorder(
                        style: StrokeStyle(lineWidth: 1.5, dash: [8, 6])
                    )
                    .foregroundStyle(.white.opacity(0.16))

                VStack(spacing: 18) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 58))
                        .foregroundStyle(.white.opacity(0.50))

                    VStack(spacing: 6) {
                        Text("Tap to import a video")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                        Text("MP4, MOV, M4V and more")
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.38))
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 300)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Browse Button

    private var browseButton: some View {
        PhotosPicker(selection: $pickerItem, matching: .videos) {
            Text("Browse Photos")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(.white, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Loading Overlay

    private var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.65).ignoresSafeArea()
            VStack(spacing: 16) {
                ProgressView()
                    .tint(.white)
                    .scaleEffect(1.5)
                Text("Importing video…")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.white.opacity(0.70))
            }
        }
    }
}

// MARK: - AVFoundation aspect-ratio reader

private func readAspectRatio(from url: URL) async -> CGFloat {
    let asset = AVURLAsset(url: url)
    guard let track = try? await asset.loadTracks(withMediaType: .video).first,
          let naturalSize = try? await track.load(.naturalSize),
          let transform = try? await track.load(.preferredTransform) else {
        return 9.0 / 16.0
    }
    let t = naturalSize.applying(transform)
    let w = abs(t.width), h = abs(t.height)
    guard w > 0, h > 0 else { return 9.0 / 16.0 }
    return min(max(w / h, 0.3), 3.0)
}

#Preview {
    UploadView()
}
