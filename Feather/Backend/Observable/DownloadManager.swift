//
//  enum.swift
//  Feather
//
//  Created by samara on 3.05.2025.
//

import Foundation
import Combine
import UIKit.UIImpactFeedbackGenerator
import BackgroundTasks

class Download: ObservableObject, Identifiable, @unchecked Sendable {
	@Published var progress: Double = 0.0
	@Published var bytesDownloaded: Int64 = 0
	@Published var totalBytes: Int64 = 0
	@Published var unpackageProgress: Double = 0.0
	
	var overallProgress: Double {
		onlyArchiving
		? unpackageProgress
		: (0.3 * unpackageProgress) + (0.7 * progress)
	}
	
	var task: URLSessionDownloadTask?
	var resumeData: Data?
	
	let id: String
	let url: URL
	let fileName: String
	let onlyArchiving: Bool
	var sourceProvenance: SourceAppProvenance?
	
	init(
		id: String,
		url: URL,
		onlyArchiving: Bool = false,
		sourceProvenance: SourceAppProvenance? = nil
	) {
		self.id = id
		self.url = url
		self.onlyArchiving = onlyArchiving
		self.sourceProvenance = sourceProvenance
		self.fileName = url.lastPathComponent
	}
}

struct JailbreakDownloadedIPA: Identifiable, Codable, Equatable {
    let id: String
    let fileName: String
    let appName: String
    let version: String
    let date: Date
}

class DownloadManager: NSObject, ObservableObject {
	static let shared = DownloadManager()
	
	@Published var downloads: [Download] = []
	@Published private(set) var completedJailbreakDownloads: [JailbreakDownloadedIPA] = []
	
	var manualDownloads: [Download] {
		downloads.filter { isManualDownload($0.id) }
	}
	
	private var _session: URLSession!
	
	#if !targetEnvironment(macCatalyst)
	private func _updateBackgroundAudioState() {
		if #unavailable(iOS 26.0){
			if !downloads.isEmpty {
				BackgroundAudioManager.shared.start()
			} else  {
				BackgroundAudioManager.shared.stop()
			}
		}
	}
	#endif
	
	override init() {
		super.init()
		let configuration = URLSessionConfiguration.default
		_session = URLSession(configuration: configuration, delegate: self, delegateQueue: nil)
		loadCompletedJailbreakDownloads()
	}
	
	func startDownload(
		from url: URL,
		id: String = UUID().uuidString,
		sourceProvenance: SourceAppProvenance? = nil
	) -> Download {
		let requestHasSourceProvenance = sourceProvenance != nil
		if let existingDownload = downloads.first(where: {
			$0.url == url && ($0.sourceProvenance != nil) == requestHasSourceProvenance
		}) {
			resumeDownload(existingDownload)
			return existingDownload
		}
		
		let download = Download(id: id, url: url, sourceProvenance: sourceProvenance)
		
		let task = _session.downloadTask(with: url)
		download.task = task
		task.resume()
		
		downloads.append(download)
		
		#if !targetEnvironment(macCatalyst)
		if #available(iOS 26.0, *) {
			BackgroundTaskManager.shared.startTask(for: id, filename: url.lastPathComponent)
		} else {
			_updateBackgroundAudioState()
		}
		#endif
		
		return download
	}
	
	func startArchive(
		from url: URL,
		id: String = UUID().uuidString
	) -> Download {
		let download = Download(id: id, url: url, onlyArchiving: true)
		downloads.append(download)
		
		#if !targetEnvironment(macCatalyst)
		_updateBackgroundAudioState()
		#endif
		
		return download
	}
	
	func resumeDownload(_ download: Download) {
		if let resumeData = download.resumeData {
			let task = _session.downloadTask(withResumeData: resumeData)
			download.task = task
			task.resume()
			
			#if !targetEnvironment(macCatalyst)
			_updateBackgroundAudioState()
			#endif
		} else if let url = download.task?.originalRequest?.url {
			let task = _session.downloadTask(with: url)
			download.task = task
			task.resume()
			
			#if !targetEnvironment(macCatalyst)
			_updateBackgroundAudioState()
			#endif
		}
	}
	
	func cancelDownload(_ download: Download) {
		download.task?.cancel()
		
		if let index = downloads.firstIndex(where: { $0.id == download.id }) {
			downloads.remove(at: index)
			
			#if !targetEnvironment(macCatalyst)
			_updateBackgroundAudioState()

			if #available(iOS 26.0, *) {
				BackgroundTaskManager.shared.stopTask(for: download.id, success: false)
			}
			#endif
		}
	}
	
	func isManualDownload(_ string: String) -> Bool {
		return string.contains("FeatherManualDownload")
	}
	
	func getDownload(by id: String) -> Download? {
		return downloads.first(where: { $0.id == id })
	}
	
	func getDownloadIndex(by id: String) -> Int? {
		return downloads.firstIndex(where: { $0.id == id })
	}
	
	func getDownloadTask(by task: URLSessionDownloadTask) -> Download? {
		return downloads.first(where: { $0.task == task })
	}

    // MARK: - SignZ Jailbreak download staging

    private var jailbreakDownloadsDirectory: URL {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return documents.appendingPathComponent("JailbreakDownloads", isDirectory: true)
    }

    private var jailbreakDownloadsIndexURL: URL {
        jailbreakDownloadsDirectory.appendingPathComponent("downloads.json")
    }

    private func loadCompletedJailbreakDownloads() {
        do {
            try FileManager.default.createDirectory(at: jailbreakDownloadsDirectory, withIntermediateDirectories: true)
            let data = try Data(contentsOf: jailbreakDownloadsIndexURL)
            let saved = try JSONDecoder().decode([JailbreakDownloadedIPA].self, from: data)
            completedJailbreakDownloads = saved.filter {
                FileManager.default.fileExists(atPath: jailbreakDownloadsDirectory.appendingPathComponent($0.fileName).path)
            }.sorted { $0.date > $1.date }
        } catch {
            completedJailbreakDownloads = []
        }
    }

    private func saveCompletedJailbreakDownloads() {
        do {
            try FileManager.default.createDirectory(at: jailbreakDownloadsDirectory, withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(completedJailbreakDownloads)
            try data.write(to: jailbreakDownloadsIndexURL, options: .atomic)
        } catch {
            print("SignZ jailbreak download index error: \(error.localizedDescription)")
        }
    }

    func isJailbreakDownload(_ download: Download) -> Bool {
        download.id.contains("FeatherManualDownload_Jailbreak_")
    }

    func url(for item: JailbreakDownloadedIPA) -> URL {
        jailbreakDownloadsDirectory.appendingPathComponent(item.fileName)
    }

    private func storeCompletedJailbreakDownload(at sourceURL: URL, download: Download, suggestedName: String) throws {
        let directory = jailbreakDownloadsDirectory
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        let safeName = URL(fileURLWithPath: suggestedName).lastPathComponent
        let ext = URL(fileURLWithPath: safeName).pathExtension.lowercased()
        guard ext == "ipa" || ext == "tipa" else {
            throw NSError(domain: "SignZDownload", code: 1, userInfo: [NSLocalizedDescriptionKey: "Tệp tải xuống không phải IPA/TIPA."])
        }

        let destination = directory.appendingPathComponent("\(UUID().uuidString)_\(safeName)")
        try FileManager.default.moveItem(at: sourceURL, to: destination)

        let parts = download.id.replacingOccurrences(of: "FeatherManualDownload_Jailbreak_", with: "").components(separatedBy: "_")
        let appName = parts.first ?? "Jailbreak App"
        let version = parts.count > 1 ? parts[1] : ""
        let record = JailbreakDownloadedIPA(
            id: UUID().uuidString,
            fileName: destination.lastPathComponent,
            appName: appName,
            version: version,
            date: Date()
        )

        DispatchQueue.main.async {
            self.completedJailbreakDownloads.insert(record, at: 0)
            self.saveCompletedJailbreakDownloads()
            if let index = self.getDownloadIndex(by: download.id) {
                self.downloads.remove(at: index)
            }
            #if !targetEnvironment(macCatalyst)
            if #available(iOS 26.0, *) {
                BackgroundTaskManager.shared.stopTask(for: download.id, success: true)
            } else {
                self._updateBackgroundAudioState()
            }
            #endif
        }
    }

    func importJailbreakDownload(_ item: JailbreakDownloadedIPA, completion: @escaping (Error?) -> Void) {
        let fileURL = url(for: item)
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            completion(NSError(domain: "SignZDownload", code: 2, userInfo: [NSLocalizedDescriptionKey: "Không tìm thấy tệp IPA đã tải."]))
            return
        }

        FR.handlePackageFile(fileURL) { error in
            if let error {
                completion(error)
                return
            }
            self.removeJailbreakDownload(item)
            completion(nil)
        }
    }

    func removeJailbreakDownload(_ item: JailbreakDownloadedIPA) {
        try? FileManager.default.removeItem(at: url(for: item))
        completedJailbreakDownloads.removeAll { $0.id == item.id }
        saveCompletedJailbreakDownloads()
    }
}

extension DownloadManager: URLSessionDownloadDelegate {
	
	func handlePachageFile(url: URL, dl: Download) throws {
		FR.handlePackageFile(url, download: dl) { err in
			if err != nil {
				let generator = UINotificationFeedbackGenerator()
				generator.notificationOccurred(.error)
			}
			
			DispatchQueue.main.async {
				if let index = DownloadManager.shared.getDownloadIndex(by: dl.id) {
					DownloadManager.shared.downloads.remove(at: index)
					
					#if !targetEnvironment(macCatalyst)
					if #available(iOS 26.0, *) {
						BackgroundTaskManager.shared.updateProgress(for: dl.id, progress: 1.0)
					}
					
					self._updateBackgroundAudioState()
					#endif
				}
			}
		}
	}
	
	func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
		guard let download = getDownloadTask(by: downloadTask) else { return }
		
		let tempDirectory = FileManager.default.temporaryDirectory
		let customTempDir = tempDirectory.appendingPathComponent("FeatherDownloads", isDirectory: true)
		
		do {
			try FileManager.default.createDirectoryIfNeeded(at: customTempDir)
			
			// Use the server-suggested filename if available, otherwise fallback
			let suggestedFileName = downloadTask.response?.suggestedFilename ?? download.fileName
			let destinationURL = customTempDir.appendingPathComponent(suggestedFileName)
			
			try FileManager.default.removeFileIfNeeded(at: destinationURL)
			try FileManager.default.moveItem(at: location, to: destinationURL)

            if isJailbreakDownload(download) {
                try storeCompletedJailbreakDownload(at: destinationURL, download: download, suggestedName: suggestedFileName)
                return
            }

			try handlePachageFile(url: destinationURL, dl: download)
		} catch {
			print("Error handling downloaded file: \(error.localizedDescription)")
		}
	}
	
	func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64, totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
		guard let download = getDownloadTask(by: downloadTask) else { return }
		
		DispatchQueue.main.async {
			download.progress = totalBytesExpectedToWrite > 0
			? Double(totalBytesWritten) / Double(totalBytesExpectedToWrite)
			: 0
			download.bytesDownloaded = totalBytesWritten
			download.totalBytes = totalBytesExpectedToWrite
			
			#if !targetEnvironment(macCatalyst)
			if #available(iOS 26.0, *) {
				BackgroundTaskManager.shared.updateProgress(for: download.id, progress: download.overallProgress)
			}
			#endif
		}
	}
	
	func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
		guard
			let _ = error,
			let downloadTask = task as? URLSessionDownloadTask,
			let download = getDownloadTask(by: downloadTask)
		else {
			return
		}
		
		DispatchQueue.main.async {
			if let index = self.getDownloadIndex(by: download.id) {
				self.downloads.remove(at: index)
			}
		}
	}
}
