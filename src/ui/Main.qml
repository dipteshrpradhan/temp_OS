import QtQuick
import QtQuick.Window
import "components"

Window {
    id: window
    width: 1280
    height: 720
    visible: true
    title: "ARENA OS Shell"
    color: "#06080C"

    property var allGames: []
    property var currentSelectedGame: null

    // Load Game Catalog JSON
    Component.onCompleted: {
        loadGamesCatalog()
    }

    function loadGamesCatalog() {
        var xhr = new XMLHttpRequest()
        xhr.open("GET", Qt.resolvedUrl("games.json"))
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200 || xhr.status === 0) {
                    var parsed = JSON.parse(xhr.responseText)
                    window.allGames = parsed
                    if (parsed.length > 0) {
                        window.currentSelectedGame = parsed[0]
                    }
                }
            }
        }
        xhr.send()
    }

    // Dynamic Reactive Background with Cinematic Hero Artwork
    DynamicBackground {
        activeAccent: window.currentSelectedGame ? window.currentSelectedGame.bannerColor : "#00F0FF"
        activeTitle: window.currentSelectedGame ? window.currentSelectedGame.title : ""
        heroArtSource: (window.currentSelectedGame && window.currentSelectedGame.heroArt) ? window.currentSelectedGame.heroArt : ""
    }

    // Top Status & Navigation Bar
    StatusBar {
        id: statusBar
        onDesktopModeRequested: {
            console.log("[ARENA UI] Switch to Desktop Mode triggered")
            notificationPopup.showNotification("Switching to Desktop Session...")
        }
        onHudToggleRequested: {
            hudOverlay.isShown = !hudOverlay.isShown
        }
    }

    // Hero Overview Area for Currently Selected Game
    Item {
        anchors.top: statusBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: posterGrid.top
        anchors.margins: 40

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 12
            width: parent.width * 0.65

            // Highlight Tag
            Row {
                spacing: 8
                Rectangle {
                    width: 8
                    height: 8
                    radius: 4
                    color: window.currentSelectedGame ? window.currentSelectedGame.bannerColor : "#00F0FF"
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    text: window.currentSelectedGame ? window.currentSelectedGame.genre.toUpperCase() : "FEATURED"
                    font.pixelSize: 12
                    font.bold: true
                    font.letterSpacing: 1.5
                    color: window.currentSelectedGame ? window.currentSelectedGame.bannerColor : "#00F0FF"
                }
            }

            // Big Game Title
            Text {
                text: window.currentSelectedGame ? window.currentSelectedGame.title : "Arena OS"
                font.pixelSize: 38
                font.bold: true
                color: "#FFFFFF"
                elide: Text.ElideRight
                width: parent.width
            }

            // Game Summary
            Text {
                text: window.currentSelectedGame ? window.currentSelectedGame.summary : "Welcome to Arena OS."
                font.pixelSize: 15
                color: "#94A3B8"
                wrapMode: Text.WordWrap
                width: parent.width
            }

            Item { height: 10; width: 1 }

            // Launch Button
            Row {
                spacing: 16

                Rectangle {
                    height: 44
                    width: launchBtnText.width + 48
                    radius: 10
                    color: launchMouse.containsMouse ? "#33F3FF" : "#00F0FF"

                    Row {
                        anchors.centerIn: parent
                        spacing: 10
                        Text { text: "▶"; font.pixelSize: 14; color: "#06080C"; font.bold: true }
                        Text {
                            id: launchBtnText
                            text: "PLAY NOW"
                            font.pixelSize: 14
                            font.bold: true
                            font.letterSpacing: 1.0
                            color: "#06080C"
                        }
                    }

                    MouseArea {
                        id: launchMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (window.currentSelectedGame) {
                                notificationPopup.showNotification("Launching " + window.currentSelectedGame.title + "...")
                            }
                        }
                    }
                }

                // Details Button
                Rectangle {
                    height: 44
                    width: 120
                    radius: 10
                    color: "#161F30"
                    border.color: "#334155"
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: "DETAILS"
                        font.pixelSize: 13
                        font.bold: true
                        color: "#CBD5E1"
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            hudOverlay.isShown = true
                        }
                    }
                }
            }
        }
    }

    // Bottom Poster Grid (Interactive Carousel)
    PosterGrid {
        id: posterGrid
        gamesModel: window.allGames
        onGameSelected: (game) => {
            window.currentSelectedGame = game
        }
        onGameLaunched: (game) => {
            notificationPopup.showNotification("Launching " + game.title + "...")
        }
    }

    // Notification Toast Pill
    Rectangle {
        id: notificationPopup
        height: 38
        width: notifyText.width + 36
        radius: 19
        color: "#E60B0E14"
        border.color: "#00F0FF"
        border.width: 1
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 20
        anchors.horizontalCenter: parent.horizontalCenter
        visible: opacity > 0
        opacity: 0.0

        Behavior on opacity {
            NumberAnimation { duration: 180 }
        }

        Text {
            id: notifyText
            anchors.centerIn: parent
            font.pixelSize: 13
            font.bold: true
            color: "#00F0FF"
        }

        Timer {
            id: notifyTimer
            interval: 2200
            onTriggered: notificationPopup.opacity = 0.0
        }

        function showNotification(msg) {
            notifyText.text = msg
            notificationPopup.opacity = 1.0
            notifyTimer.restart()
        }
    }

    // The Ctrl + G HUD Overlay
    HUD {
        id: hudOverlay
    }

    // Keyboard & Gamepad Global Event Filter
    Item {
        focus: true
        anchors.fill: parent

        Keys.onPressed: (event) => {
            // Hotkey: Ctrl + G for HUD
            if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_G) {
                hudOverlay.isShown = !hudOverlay.isShown
                event.accepted = true
                return
            }

            // Dismiss HUD with Escape
            if (event.key === Qt.Key_Escape && hudOverlay.isShown) {
                hudOverlay.isShown = false
                event.accepted = true
                return
            }

            // Carousel Navigation
            if (!hudOverlay.isShown) {
                if (event.key === Qt.Key_Left) {
                    posterGrid.moveLeft()
                    event.accepted = true
                } else if (event.key === Qt.Key_Right) {
                    posterGrid.moveRight()
                    event.accepted = true
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Space) {
                    posterGrid.launchCurrent()
                    event.accepted = true
                }
            }
        }
    }
}
