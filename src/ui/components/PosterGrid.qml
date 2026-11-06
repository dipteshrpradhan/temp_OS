import QtQuick

Item {
    id: root
    height: 440
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 40

    property var gamesModel: []
    property int currentIndex: 0
    signal gameSelected(var game)
    signal gameLaunched(var game)

    ListView {
        id: posterList
        anchors.fill: parent
        orientation: ListView.Horizontal
        spacing: 24
        clip: false
        model: root.gamesModel
        currentIndex: root.currentIndex

        preferredHighlightBegin: parent.width * 0.12
        preferredHighlightEnd: parent.width * 0.88
        highlightRangeMode: ListView.StrictlyEnforceRange
        highlightMoveDuration: 220

        delegate: PosterCard {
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
