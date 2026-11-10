import QtQuick

Item {
    id: root
    height: 360
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 24

    property var gamesModel: []
    property int currentIndex: 0
    signal gameSelected(var game)
    signal gameLaunched(var game)

    ListView {
        id: posterList
        anchors.fill: parent
        orientation: ListView.Horizontal
        spacing: 20
        clip: true
        model: root.gamesModel
        currentIndex: root.currentIndex

        preferredHighlightBegin: parent.width * 0.10
        preferredHighlightEnd: parent.width * 0.90
        highlightRangeMode: ListView.StrictlyEnforceRange
        highlightMoveDuration: 220

        delegate: PosterCard {
            height: posterList.height - 16
            width: Math.min(height * 0.68, 250)
            gameData: modelData
            isCurrent: ListView.isCurrentItem
            onLaunched: (game) => {
                root.currentIndex = index
                root.gameLaunched(game)
            }
        }

        onCurrentIndexChanged: {
            root.currentIndex = currentIndex
            if (model && model.length > currentIndex) {
                root.gameSelected(model[currentIndex])
            }
        }
    }

    // Keyboard navigation handlers
    function moveLeft() {
        if (posterList.currentIndex > 0) {
            posterList.currentIndex--
        }
    }

    function moveRight() {
        if (posterList.currentIndex < posterList.count - 1) {
            posterList.currentIndex++
        }
    }

    function launchCurrent() {
        if (posterList.model && posterList.model.length > posterList.currentIndex) {
            root.gameLaunched(posterList.model[posterList.currentIndex])
        }
    }
}
