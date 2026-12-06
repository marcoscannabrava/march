import QtQuick

Item {
  property color color: "#ffffff"

  Image {
    anchors.fill: parent
    source: "file:///usr/share/plymouth/themes/omarchy/logo.png"
    fillMode: Image.PreserveAspectFit
    smooth: true
  }
}
