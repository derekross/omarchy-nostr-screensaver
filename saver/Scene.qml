import QtQuick

// The animation, without any window: colors in, picture out.
ShaderEffect {
  id: scene

  property real time: 0
  property real sceneSeconds: 26
  // Character width: 14 on a 1440-pixel-high screen, scaled to others so the
  // drawings stay readable, but never too small to see.
  property real cell: Math.max(8, height * 14 / 1440)
  property vector2d resolution: Qt.vector2d(width, height)
  property color background: "#09050f"
  property color accent: "#a03df0"
  property color bright: "#fbf5ff"
  property color spark: "#ffa53d"
  property var masks: Image { source: "masks.png"; smooth: true; visible: false }
  property var glyphs: Image { source: "glyphs.png"; smooth: true; visible: false }

  blending: false
  fragmentShader: "saver.frag.qsb"
}
