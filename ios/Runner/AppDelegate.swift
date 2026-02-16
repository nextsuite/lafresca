import Flutter
import UIKit
import AVKit
import MediaPlayer

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    // Configura el canal
    let controller = window?.rootViewController as! FlutterViewController
    let channel = FlutterMethodChannel(name: "update_now_playing", binaryMessenger: controller.binaryMessenger)

    channel.setMethodCallHandler { [weak self] (call, result) in
        guard call.method == "updateNowPlaying" else {
            result(FlutterMethodNotImplemented)
            return
        }
        if let args = call.arguments as? [String: String],
           let title = args["title"],
           let artist = args["artist"] {
            self?.updateNowPlaying(title: title, artist: artist)
            result(nil)
        } else {
            result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing title or artist", details: nil))
        }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func updateNowPlaying(title: String, artist: String) {
    var nowPlayingInfo = [String: Any]()
    
    // Configura el título y el artista
    nowPlayingInfo[MPMediaItemPropertyTitle] = title
    nowPlayingInfo[MPMediaItemPropertyArtist] = artist
    
    // Configura una imagen de portada estática (opcional)
    if let image = UIImage(named: "cover") {
        nowPlayingInfo[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(boundsSize: image.size) { _ in
            return image
        }
    }
    
    // Indica que es un stream en vivo
    nowPlayingInfo[MPNowPlayingInfoPropertyIsLiveStream] = true
    
    // Establece los metadatos en los controles del sistema
    MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
  }
}
