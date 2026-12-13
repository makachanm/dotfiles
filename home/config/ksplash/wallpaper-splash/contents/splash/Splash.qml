import QtQuick
import QtQuick.Effects

Rectangle {
    id: root
    color: "black"
    clip: true

    property int stage

    onStageChanged: {
        if (stage >= 2 && !unblurAnim.started) {
            unblurAnim.started = true;
            unblurAnim.start();
        }
    }

    Image {
        id: wallpaperImage
        anchors.fill: parent
        source: "file://@wallpaper@"
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
        smooth: true
    }

    MultiEffect {
        id: blurEffect
        source: wallpaperImage
        anchors.fill: wallpaperImage
        visible: blur > 0
        autoPaddingEnabled: false
        blurEnabled: true
        blurMax: 50
        blur: 1.0
    }

    Rectangle {
        id: dimOverlay
        anchors.fill: parent
        color: "black"
        opacity: 0.30
    }

    ParallelAnimation {
        id: unblurAnim
        property bool started: false

        NumberAnimation {
            target: blurEffect
            property: "blur"
            from: 1.0
            to: 0.0
            duration: 900
            easing.type: Easing.InOutQuad
        }

        NumberAnimation {
            target: dimOverlay
            property: "opacity"
            from: 0.30
            to: 0.0
            duration: 900
            easing.type: Easing.InOutQuad
        }
    }
}
