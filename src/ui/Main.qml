import QtQuick
import QtQuick.Window
import "components"
import "../desktop"

Window {
    id: window
    width: 1280
    height: 720
    minimumWidth: 960
    minimumHeight: 600
    visible: true
    visibility: (Qt.platform.os === "linux") ? Window.FullScreen : Window.Windowed
    title: "ARENA OS Shell"
    color: "#06080C"

    property bool isUnlocked: false

    // Default fallback catalog if not injected from host runner
    property var allGames: [
        {
            "id": "cyber-arena",
            "title": "Cyber Arena: Overdrive",
            "developer": "Arena Studios",
            "genre": "Action / Cyberpunk",
            "bannerColor": "#00F0FF",
            "accentColor": "#005577",
            "posterArt": "assets/art/cyber-arena-poster.png",
            "heroArt": "assets/art/cyber-arena-hero.png",
            "summary": "High-octane neon combat in an obsidian metropolis. Outmaneuver rogue corporate security syndicates with cutting-edge cybernetics.",
            "playtime": "14 hrs",
            "executable": "/usr/bin/true"
        },
        {
            "id": "shadow-protocol",
            "title": "Shadow Protocol",
            "developer": "Ghostworks",
            "genre": "Tactical Stealth",
            "bannerColor": "#9D4EDD",
            "accentColor": "#3C096C",
            "posterArt": "assets/art/shadow-protocol-poster.png",
            "heroArt": "assets/art/shadow-protocol-hero.png",
            "summary": "Infiltrate rogue orbital defense grids in zero gravity. Hack telemetry arrays and execute silent takedowns without raising station alarms.",
            "playtime": "22 hrs",
            "executable": "/usr/bin/true"
        },
        {
            "id": "solar-drift",
            "title": "Solar Drift",
            "developer": "Hyperion Labs",
            "genre": "Sci-Fi Racing",
            "bannerColor": "#FF007F",
            "accentColor": "#7209B7",
            "posterArt": "assets/art/solar-drift-poster.png",
            "heroArt": "assets/art/solar-drift-hero.png",
            "summary": "Anti-gravity hyper-speed racing across dying stars. Harness solar flares and slipstream dynamics at Mach 4.",
            "playtime": "8 hrs",
            "executable": "/usr/bin/true"
        },
        {
            "id": "void-runner",
            "title": "Void Runner",
            "developer": "Null Sector",
            "genre": "Roguelike Platformer",
            "bannerColor": "#39FF14",
            "accentColor": "#0A5C0A",
            "posterArt": "assets/art/void-runner-poster.png",
            "heroArt": "assets/art/void-runner-hero.png",
            "summary": "Descend into shifting subterranean labyrinth cores. Master precision quantum grappling to escape systemic collapse.",
            "playtime": "41 hrs",
            "executable": "/usr/bin/true"
        },
        {
            "id": "terminal-velocity",
            "title": "Terminal Velocity",
            "developer": "Apex Flight Dynamics",
            "genre": "Combat Simulator",
            "bannerColor": "#FFB703",
            "accentColor": "#FB8500",
            "posterArt": "assets/art/terminal-velocity-poster.png",
            "heroArt": "assets/art/terminal-velocity-hero.png",
            "summary": "Atmospheric dogfights above scorched post-collapse continents. Engage enemy squadrons with hyper-kinetic railguns and vector thrust.",
            "playtime": "19 hrs",
            "executable": "/usr/bin/true"
        }
    ]

    property var currentSelectedGame: (allGames && allGames.length > 0) ? allGames[0] : null

    onAllGamesChanged: {
        if (allGames && allGames.length > 0) {
            currentSelectedGame = allGames[0]
        }
    }

    // Dynamic Reactive Background with Cinematic Hero Artwork
    DynamicBackground {
        activeAccent: window.currentSelectedGame ? window.currentSelectedGame.bannerColor : "#00F0FF"
        activeTitle: window.currentSelectedGame ? window.currentSelectedGame.title : ""
        heroArtSource: (window.currentSelectedGame && window.currentSelectedGame.heroArt) ? window.currentSelectedGame.heroArt : ""
    }

    // Container for Gaming Shell (Cleanly hidden when locked or in Desktop Mode)
    Item {
        id: gamingContainer
        anchors.fill: parent
        visible: window.isUnlocked && desktopSurface.opacity < 0.95

        // Top Status & Navigation Bar
        StatusBar {
            id: statusBar
            onDesktopModeRequested: {
                console.log("[ARENA UI] Switch to Desktop Mode triggered")
                transitionOverlay.startTransition("gamer", "KDE Plasma Wayland")
            }
            onHudToggleRequested: {
                hudOverlay.isShown = !hudOverlay.isShown
            }
            onSettingsRequested: {
                settingsModal.isShown = true
            }
            onPowerMenuRequested: {
                powerMenu.isShown = true
            }
        }

        // Hero Overview Area for Currently Selected Game (Scales responsively)
        Item {
            id: heroArea
            anchors.top: statusBar.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: posterGrid.top
            anchors.topMargin: 20
            anchors.bottomMargin: 10
            anchors.leftMargin: 40
            anchors.rightMargin: 40

            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: window.height < 700 ? 6 : 12
                width: Math.min(parent.width * 0.65, 750)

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
                        font.pixelSize: window.height < 700 ? 10 : 12
                        font.bold: true
                        font.letterSpacing: 1.5
                        color: window.currentSelectedGame ? window.currentSelectedGame.bannerColor : "#00F0FF"
                    }
                }

                // Big Game Title
                Text {
                    text: window.currentSelectedGame ? window.currentSelectedGame.title : "Arena OS"
                    font.pixelSize: window.height < 700 ? 28 : 38
                    font.bold: true
                    color: "#FFFFFF"
                    elide: Text.ElideRight
                    width: parent.width
                }

                // Game Summary
                Text {
                    text: window.currentSelectedGame ? window.currentSelectedGame.summary : "Welcome to Arena OS."
                    font.pixelSize: window.height < 700 ? 13 : 15
                    color: "#94A3B8"
                    wrapMode: Text.WordWrap
                    maximumLineCount: window.height < 700 ? 2 : 3
                    elide: Text.ElideRight
                    width: parent.width
                }

                Item { height: window.height < 700 ? 4 : 10; width: 1 }

                // Launch Button
                Row {
                    spacing: 16

                    Rectangle {
                        height: window.height < 700 ? 38 : 44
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
                                font.pixelSize: window.height < 700 ? 12 : 14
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
                        height: window.height < 700 ? 38 : 44
                        width: 110
                        radius: 10
                        color: "#161F30"
                        border.color: "#334155"
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: "DETAILS"
                            font.pixelSize: window.height < 700 ? 11 : 13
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

        // Bottom Poster Grid (Responsive dynamic height: 45% of window height)
        PosterGrid {
            id: posterGrid
            height: Math.min(Math.max(window.height * 0.45, 270), 390)
            gamesModel: window.allGames
            onGameSelected: (game) => {
                window.currentSelectedGame = game
            }
            onGameLaunched: (game) => {
                notificationPopup.showNotification("Launching " + game.title + "...")
            }
        }
    } // End of gamingContainer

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
        anchors.bottomMargin: 16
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

    // System Settings Modal
    SettingsModal {
        id: settingsModal
        isFullscreen: window.visibility === Window.FullScreen
        onFullscreenToggled: (fs) => {
            window.visibility = fs ? Window.FullScreen : Window.Windowed
        }
    }

    // Active KDE Plasma Crimson Desktop Mode Surface
    DesktopSurface {
        id: desktopSurface
        onReturnToGamingRequested: {
            desktopSurface.hideDesktop()
            notificationPopup.showNotification("Returning to Gaming Mode...")
        }
    }

    // Black Screen Smooth Session Transition Overlay
    SessionTransitionOverlay {
        id: transitionOverlay
        onTransitionCompleted: {
            desktopSurface.showDesktop()
            transitionOverlay.opacity = 0.0
            if (typeof sessionBridge !== "undefined") {
                sessionBridge.switchToDesktop()
            }
        }
    }

    // Initial Login & Lock Screen
    LoginScreen {
        id: loginScreen
        onLoginSucceeded: (user) => {
            window.isUnlocked = true
            notificationPopup.showNotification("Welcome back, " + user.toUpperCase() + "!")
        }
        onPowerMenuRequested: {
            powerMenu.isShown = true
        }
    }

    // Power & Session Dialog
    PowerMenu {
        id: powerMenu
        onLockScreenRequested: {
            window.isUnlocked = false
            loginScreen.lockScreen()
        }
        onTerminalRequested: {
            notificationPopup.showNotification("Dropping to TTY Terminal...")
            Qt.quit()
        }
        onRestartRequested: {
            notificationPopup.showNotification("Restarting ARENA OS...")
        }
        onShutdownRequested: {
            notificationPopup.showNotification("Shutting down ARENA OS...")
        }
    }

    // Keyboard & Gamepad Global Event Filter
    Item {
        focus: window.isUnlocked
        anchors.fill: parent

        Keys.onPressed: (event) => {
            if (!window.isUnlocked) return

            // Hotkey: F11 for Fullscreen Toggle
            if (event.key === Qt.Key_F11) {
                window.visibility = (window.visibility === Window.FullScreen) ? Window.Windowed : Window.FullScreen
                event.accepted = true
                return
            }

            // Hotkey: Ctrl + G for HUD
            if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_G) {
                hudOverlay.isShown = !hudOverlay.isShown
                event.accepted = true
                return
            }

            // Dismiss open modals with Escape
            if (event.key === Qt.Key_Escape) {
                if (powerMenu.isShown) { powerMenu.isShown = false; event.accepted = true; return }
                if (settingsModal.isShown) { settingsModal.isShown = false; event.accepted = true; return }
                if (hudOverlay.isShown) { hudOverlay.isShown = false; event.accepted = true; return }
            }

            // Carousel Navigation (Only when modals are closed and not in Desktop Mode)
            if (!hudOverlay.isShown && !settingsModal.isShown && !powerMenu.isShown && desktopSurface.opacity < 0.1) {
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
