// Koi Pond: the night pond from the Koi Pond theme loops behind the clock.
// Koi drift under floating lanterns, and every key you type drops a ripple
// on the water. Without the video (theme removed, no qt6-multimedia) it falls
// back to the wallpaper, so the lock screen always has a background.
//
// Video: ~/.config/omarchy/themes/koi-pond/backgrounds/loops/2-koi-pond-night.mp4
// From the Koi Pond theme: https://github.com/ricardopera/omarchy-koi-pond-theme
import QtQuick
import QtQuick.Effects
import QtMultimedia
import Quickshell
import qs.Commons
import qs.Commons as Commons
import "../plugins/io.github.sirjul1337.lock-explorer/designs"

DesignBase {
  id: lock
  inputItem: field.input
  shakeOnFail: true
  flashOnFail: false

  readonly property string pondPath: Quickshell.env("HOME") + "/.config/omarchy/themes/koi-pond/backgrounds/loops/2-koi-pond-night.mp4"
  // Built like DesignBase.videoUrl: fileUrl() appends ?v= for images, which
  // FFmpeg would read as part of the file name.
  readonly property string pondUrl: "file://" + String(pondPath).split("/").map(encodeURIComponent).join("/")
  readonly property color moonlight: Qt.rgba(0.86, 0.90, 0.98, 1)
  readonly property color seal: "#c8432b"
  property bool pondFailed: false

  // Still underneath: frame 0 of the same loop, shown before the first video
  // frame and if the video won't play. The plugin's Wallpaper is no use here,
  // since the Koi Pond background is itself a video.
  Rectangle { anchors.fill: parent; color: Commons.Color.lock.background }
  Image {
    anchors.fill: parent
    source: "file://" + String(Quickshell.env("HOME") + "/.config/omarchy/themes/koi-pond/backgrounds/2-koi-pond-night.jpg").split("/").map(encodeURIComponent).join("/")
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
    sourceSize.width: width
    sourceSize.height: height
  }

  // The player only exists while the lock is actually on screen: the explorer
  // keeps designs loaded in unmapped windows, and a live MediaPlayer there would
  // keep the decoder busy for nothing.
  readonly property bool mapped: visible && Window.window !== null && Window.window.visible

  Loader {
    id: pond
    anchors.fill: parent
    active: lock.mapped && !lock.pondFailed
    sourceComponent: Item {
      id: pondItem
      readonly property bool showing: player.hasVideo && player.playbackState === MediaPlayer.PlayingState

      function sync() {
        if (lock.videoPlaying && lock.animating) player.play()
        else player.pause()
      }

      MediaPlayer {
        id: player
        source: lock.pondUrl
        videoOutput: output
        loops: MediaPlayer.Infinite
        onErrorOccurred: function(error, errorString) {
          lock.pondFailed = true
          console.warn("koi-pond lock: cannot play", lock.pondPath, errorString)
        }
      }

      VideoOutput {
        id: output
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
        opacity: pondItem.showing ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
      }

      Connections {
        target: lock
        function onVideoPlayingChanged() { pondItem.sync() }
        function onAnimatingChanged() { pondItem.sync() }
      }
      Component.onCompleted: sync()
    }
  }

  // Soft darkening top and bottom so the text stays readable over bright koi.
  Rectangle {
    anchors.fill: parent
    gradient: Gradient {
      GradientStop { position: 0.0; color: Qt.rgba(0.01, 0.02, 0.04, 0.45) }
      GradientStop { position: 0.30; color: Qt.rgba(0.01, 0.02, 0.04, 0.08) }
      GradientStop { position: 0.62; color: Qt.rgba(0.01, 0.02, 0.04, 0.10) }
      GradientStop { position: 1.0; color: Qt.rgba(0.01, 0.02, 0.04, 0.55) }
    }
  }
  Rectangle {
    anchors.centerIn: parent
    width: Math.min(parent.width * 0.6, 1300)
    height: parent.height * 0.62
    radius: height / 2
    color: Qt.rgba(0.01, 0.03, 0.05, 0.30)
    layer.enabled: true
    layer.effect: MultiEffect { blurEnabled: true; blur: 1.0; blurMax: 64; autoPaddingEnabled: true }
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    onClicked: function(mouse) {
      lock.wakeRequested()
      lock.forcePasswordFocus()
      lock.drop(mouse.x, mouse.y, 300, lock.moonlight, 0.55)
    }
    onPositionChanged: lock.wakeRequested()
  }

  // ---------------------------------------------------------------- ripples
  Item { id: ripples; anchors.fill: parent }

  Component {
    id: ringComponent
    Rectangle {
      id: ring
      property real cx: 0
      property real cy: 0
      property real spread: 260
      property real peak: 0.5
      property int life: 1900
      property int delay: 0

      x: cx - spread / 2
      y: cy - spread / 2
      width: spread
      height: spread
      radius: spread / 2
      color: "transparent"
      border.width: 1.5
      opacity: 0
      scale: 0.05
      antialiasing: true

      SequentialAnimation {
        running: true
        PauseAnimation { duration: ring.delay }
        ParallelAnimation {
          NumberAnimation { target: ring; property: "scale"; from: 0.05; to: 1; duration: ring.life; easing.type: Easing.OutQuad }
          SequentialAnimation {
            NumberAnimation { target: ring; property: "opacity"; from: 0; to: ring.peak; duration: 140 }
            NumberAnimation { target: ring; property: "opacity"; to: 0; duration: ring.life - 140; easing.type: Easing.InQuad }
          }
        }
        ScriptAction { script: ring.destroy() }
      }
    }
  }

  // Three rings, a breath apart, the way a drop spreads on still water.
  function drop(x, y, spread, tint, peak) {
    if (!lock.animating) return
    for (var k = 0; k < 3; k++) {
      var r = ringComponent.createObject(ripples, {
        cx: x, cy: y, spread: spread * (1 - k * 0.18), peak: peak * (1 - k * 0.3),
        life: 1900 - k * 250, delay: k * 170
      })
      if (r) r.border.color = tint
    }
  }

  // A key lands somewhere on the open water around the clock, not in one spot.
  function keyDrop() {
    var a = Math.random() * Math.PI * 2
    var rx = lock.width * (0.16 + Math.random() * 0.20)
    var ry = lock.height * (0.18 + Math.random() * 0.20)
    lock.drop(lock.width / 2 + Math.cos(a) * rx, lock.height / 2 + Math.sin(a) * ry,
              170 + Math.random() * 170, lock.withAlpha(lock.moonlight, 0.9), 0.5)
  }

  Typing {
    lock: lock
    onTyped: lock.keyDrop()
    onDeleted: {
      var p = field.mapToItem(lock, field.width / 2, field.height / 2)
      lock.drop(p.x, p.y, 140, lock.withAlpha(lock.moonlight, 0.7), 0.3)
    }
  }

  Connections {
    target: lock
    function onFailureMessageChanged() {
      if (lock.failureMessage.length === 0) return
      var p = field.mapToItem(lock, field.width / 2, field.height / 2)
      lock.drop(p.x, p.y, Math.max(lock.width, lock.height) * 0.9, Commons.Color.lock.textError, 0.55)
    }
  }

  // ---------------------------------------------------------------- text
  Text {
    anchors.left: parent.left
    anchors.top: parent.top
    anchors.leftMargin: Math.round(lock.width * 0.035)
    anchors.topMargin: Math.round(lock.height * 0.05)
    text: lock.greeting() + ", " + lock.displayName
    textFormat: Text.PlainText
    color: lock.withAlpha(Commons.Color.lock.text, 0.78)
    font.family: Style.font.family
    font.pixelSize: Style.font.subtitle
    font.letterSpacing: 3
  }

  Column {
    id: clockColumn
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.verticalCenter: parent.verticalCenter
    anchors.verticalCenterOffset: -Math.round(lock.height * 0.07)
    spacing: 6

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: lock.clock("HH:mm")
      color: Commons.Color.lock.text
      font.family: Style.font.family
      font.pixelSize: Math.round(Style.font.baseSize * 10)
      font.weight: Font.Light
      font.letterSpacing: 4
      layer.enabled: true
      layer.effect: MultiEffect { shadowEnabled: true; shadowColor: Qt.rgba(0, 0.02, 0.05, 0.85); shadowBlur: 1.0; shadowVerticalOffset: 3 }
    }

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: lock.date("dddd, d MMMM").toUpperCase()
      color: lock.withAlpha(Commons.Color.lock.text, 0.72)
      font.family: Style.font.family
      font.pixelSize: Style.font.title
      font.letterSpacing: 7
      layer.enabled: true
      layer.effect: MultiEffect { shadowEnabled: true; shadowColor: Qt.rgba(0, 0.02, 0.05, 0.85); shadowBlur: 0.8 }
    }
  }

  PasswordField {
    id: field
    lock: lock
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.top: clockColumn.bottom
    anchors.topMargin: Math.round(lock.height * 0.06)
    width: 420
    height: 56
    radius: height / 2
    showLockGlyph: false
    shakeOnFail: false
    placeholder: lock.tr("Password")
    color: Qt.rgba(0.03, 0.07, 0.09, 0.55)
    outlineColor: lock.withAlpha(lock.moonlight, 0.22)
    outlineThickness: 1
  }

  // ---------------------------------------------------------------- hanko seal
  Item {
    id: hanko
    width: 64
    height: 92
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    anchors.rightMargin: Math.round(lock.width * 0.03)
    anchors.bottomMargin: Math.round(lock.height * 0.06)
    rotation: -4
    opacity: 0.88

    Rectangle {
      anchors.fill: parent
      radius: 7
      color: lock.seal
      border.width: 2
      border.color: Qt.darker(lock.seal, 1.25)
    }
    Rectangle {
      anchors.fill: parent
      anchors.margins: 5
      radius: 4
      color: "transparent"
      border.width: 1.5
      border.color: Qt.rgba(1, 0.95, 0.9, 0.85)
    }
    Column {
      anchors.centerIn: parent
      spacing: -4
      Repeater {
        model: ["錦", "鯉"]
        Text {
          required property string modelData
          anchors.horizontalCenter: parent.horizontalCenter
          text: modelData
          color: Qt.rgba(1, 0.96, 0.92, 0.95)
          font.family: "Noto Serif CJK JP"
          font.pixelSize: 30
          font.weight: Font.Bold
        }
      }
    }
  }
}
