import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import QtQuick.Controls as Controls
import QtQuick.Dialogs as Dialogs
import Qt.labs.folderlistmodel
import org.kde.kirigami as Kirigami

import com.github.mnmun.gallery 1.0

Kirigami.ApplicationWindow {
    id: root

    width: 800
    height: 700

    title: "gallery"

    property string selectedPath: ""
    property var sortedItems: []
    property string sortMode: "name-asc"

    FolderListModel {
        id: folderModel

        showDirs: false
        showFiles: true
        nameFilters: ["*.3fr", "*.ani", "*.arw", "*.avif", "*.avifs", "*.bmp", "*.bw", "*.cr2", "*.cr3", "*.crw", "*.cur", "*.dcr", "*.dds", "*.dng", "*.erf", "*.exr", "*.ff", "*.fff", "*.gif", "*.hdr", "*.heic", "*.heif", "*.hif", "*.icns", "*.ico", "*.iff", "*.iiq", "*.ilbm", "*.im1", "*.im24", "*.im32", "*.im8", "*.jfif", "*.jpeg", "*.jpg", "*.jxl", "*.k25", "*.kdc", "*.kra", "*.lbm", "*.mdc", "*.mef", "*.mos", "*.mrw", "*.nef", "*.nrw", "*.ora", "*.orf", "*.pbm", "*.pcx", "*.pdd", "*.pef", "*.pfm", "*.pgm", "*.phm", "*.pic", "*.png", "*.ppm", "*.psb", "*.psd", "*.psdt", "*.pxr", "*.qoi", "*.raf", "*.ras", "*.raw", "*.rgb", "*.rgba", "*.rw2", "*.rwl", "*.sct", "*.sgi", "*.sr2", "*.srf", "*.srw", "*.sti", "*.sun", "*.svg", "*.svgz", "*.tga", "*.tif", "*.tiff", "*.tim", "*.wbmp", "*.webp", "*.x3f", "*.xbm", "*.xcf", "*.xpm"]
        caseSensitive: false
    }

    Connections {
        target: folderModel

        function onStatusChanged() {
            if (folderModel.status === FolderListModel.Ready)
                root.rebuildSorted();
        }
    }

    Kirigami.Action {
        id: chooseFolderAction
        onTriggered: folderDialog.open()
    }

    Kirigami.Action {
        id: openAboutAction
        onTriggered: root.openAbout()
    }

    function setSort(mode) {
        sortMode = mode;
        rebuildSorted();
    }

    function rebuildSorted() {
        const items = [];
        for (let i = 0; i < folderModel.count; ++i) {
            items.push({
                fileName: folderModel.get(i, "fileName"),
                fileUrl: folderModel.get(i, "fileUrl"),
                fileSuffix: folderModel.get(i, "fileSuffix"),
                fileModified: folderModel.get(i, "fileModified")
            });
        }

        const cmpStr = (x, y) => x < y ? -1 : (x > y ? 1 : 0);
        const cmpName = (a, b) => cmpStr(a.fileName.toLowerCase(), b.fileName.toLowerCase());

        switch (sortMode) {
        case "name-asc":
            items.sort(cmpName);
            break;
        case "name-desc":
            items.sort((a, b) => cmpName(b, a));
            break;
        case "type":
            items.sort((a, b) => cmpStr(a.fileSuffix.toLowerCase(), b.fileSuffix.toLowerCase()) || cmpName(a, b));
            break;
        case "date-asc":
            items.sort((a, b) => a.fileModified - b.fileModified);
            break;
        case "date-desc":
            items.sort((a, b) => b.fileModified - a.fileModified);
            break;
        case "random":
            for (let i = items.length - 1; i > 0; --i) {
                const j = Math.floor(Math.random() * (i + 1));
                [items[i], items[j]] = [items[j], items[i]];
            }
            break;
        }

        sortedItems = items;
    }

    Component {
        id: previewComponent

        Window {
            id: previewWindow

            property url imageSource
            property string imageTitle: ""

            title: imageTitle
            width: 800
            height: 600
            transientParent: root

            onClosing: destroy()

            Rectangle {
                anchors.fill: parent
                color: Kirigami.Theme.backgroundColor

                AnimatedImage {
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.smallSpacing
                    source: previewWindow.imageSource
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    playing: true
                }
            }
        }
    }

    function openPreview(fileUrl, fileName) {
        const window = previewComponent.createObject(root, {
            imageSource: fileUrl,
            imageTitle: fileName
        });
        window.show();
    }

    Dialogs.FolderDialog {
        id: folderDialog

        onAccepted: {
            root.selectedPath = decodeURIComponent(selectedFolder.toString().replace(/^file:\/\//, ""));
            folderModel.folder = selectedFolder;

            if (contentLoader.sourceComponent === welcomeComponent)
                contentLoader.sourceComponent = mainComponent;
        }
    }

    pageStack.initialPage: appPage
    pageStack.globalToolBar.style: Kirigami.ApplicationHeaderStyle.None

    Kirigami.Page {
        id: appPage

        Loader {
            id: contentLoader

            anchors.fill: parent
            sourceComponent: welcomeComponent
        }
    }

    Component {
        id: aboutWindowComponent

        Kirigami.ApplicationWindow {
            id: aboutWindow

            width: 480
            height: 560
            title: i18n("About")
            transientParent: root

            onClosing: destroy()

            pageStack.initialPage: Kirigami.Page {
                title: i18n("About")

                Item {
                    anchors.fill: parent

                    ColumnLayout {
                        anchors.centerIn: parent
                        width: Math.min(parent.width - Kirigami.Units.gridUnit * 2, Kirigami.Units.gridUnit * 25)
                        spacing: Kirigami.Units.smallSpacing

                        Kirigami.Icon {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.preferredWidth: Kirigami.Units.iconSizes.enormous
                            Layout.preferredHeight: Kirigami.Units.iconSizes.enormous
                            source: About.programLogo
                        }

                        Kirigami.Heading {
                            Layout.fillWidth: true
                            level: 1
                            horizontalAlignment: Text.AlignHCenter
                            text: About.displayName
                        }

                        Controls.Label {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: i18n("Version %1", About.version)
                        }

                        Controls.Label {
                            Layout.fillWidth: true
                            wrapMode: Text.WordWrap
                            horizontalAlignment: Text.AlignHCenter
                            text: About.shortDescription
                        }

                        Controls.Label {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: i18n("Licensed under the MIT License")
                        }

                        Controls.Button {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.topMargin: Kirigami.Units.largeSpacing
                            text: i18n("Homepage")
                            icon.name: "internet-web-browser"
                            onClicked: Qt.openUrlExternally(About.homepage)
                        }

                        Kirigami.Separator {
                            Layout.fillWidth: true
                            Layout.topMargin: Kirigami.Units.smallSpacing
                        }

                        Kirigami.Heading {
                            Layout.fillWidth: true
                            level: 3
                            text: i18n("Authors")
                        }

                        Repeater {
                            model: About.authors

                            delegate: RowLayout {
                                required property var modelData

                                Layout.fillWidth: true
                                spacing: Kirigami.Units.smallSpacing

                                Controls.Label {
                                    text: modelData.name
                                }

                                Controls.Label {
                                    Layout.fillWidth: true
                                    visible: modelData.emailAddress !== ""
                                    text: "<" + modelData.emailAddress + ">"
                                    color: Kirigami.Theme.disabledTextColor
                                    elide: Text.ElideRight
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    function openAbout() {
        const window = aboutWindowComponent.createObject(root);
        window.show();
    }

    Component {
        id: welcomeComponent

        Item {
            anchors.fill: parent

            ColumnLayout {
                anchors.centerIn: parent
                spacing: Kirigami.Units.smallSpacing

                Controls.Button {
                    Layout.alignment: Qt.AlignHCenter
                    text: i18n("Open Folder...")
                    icon.name: "document-open-folder"
                    action: chooseFolderAction
                }

                Controls.Button {
                    Layout.alignment: Qt.AlignHCenter
                    text: i18n("About")
                    icon.name: "help-about"
                    action: openAboutAction
                }
            }
        }
    }

    Component {
        id: mainComponent

        Item {
            id: mainPage

            function sortAndKeepScroll(mode) {
                const y = gridView.contentY;
                root.setSort(mode);
                Qt.callLater(() => gridView.contentY = y);
            }

            ColumnLayout {
                anchors.fill: parent
                spacing: Kirigami.Units.smallSpacing

                RowLayout {
                    id: toolBar

                    Layout.fillWidth: true
                    spacing: Kirigami.Units.smallSpacing

                    Controls.ToolButton {
                        action: chooseFolderAction
                        icon.name: "document-open-folder"
                        text: i18n("Open Folder...")
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Controls.ToolButton {
                        id: sortButton
                        icon.name: "view-sort"
                        text: i18n("Sort By")

                        onClicked: sortMenu.open()

                        Controls.Menu {
                            id: sortMenu
                            y: sortButton.height

                            Controls.MenuItem {
                                text: i18n("Name A → Z")
                                onTriggered: mainPage.sortAndKeepScroll("name-asc")
                            }
                            Controls.MenuItem {
                                text: i18n("Name Z → A")
                                onTriggered: mainPage.sortAndKeepScroll("name-desc")
                            }
                            Controls.MenuSeparator {}
                            Controls.MenuItem {
                                text: i18n("Type")
                                onTriggered: mainPage.sortAndKeepScroll("type")
                            }
                            Controls.MenuSeparator {}
                            Controls.MenuItem {
                                text: i18n("Date New → Old")
                                onTriggered: mainPage.sortAndKeepScroll("date-desc")
                            }
                            Controls.MenuItem {
                                text: i18n("Date Old → New")
                                onTriggered: mainPage.sortAndKeepScroll("date-asc")
                            }
                            Controls.MenuSeparator {}
                            Controls.MenuItem {
                                text: i18n("Random")
                                onTriggered: mainPage.sortAndKeepScroll("random")
                            }
                        }
                    }

                    Controls.ToolButton {
                        Layout.alignment: Qt.AlignHCenter
                        text: i18n("About")
                        icon.name: "help-about"
                        action: openAboutAction
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 0

                    GridView {
                        id: gridView

                        property int thumbSize: 180

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        model: root.sortedItems

                        cellWidth: thumbSize
                        cellHeight: thumbSize + Kirigami.Units.gridUnit * 2

                        Controls.ScrollBar.vertical: scrollBar

                        delegate: Item {
                            id: delegateItem
                            required property var modelData
                            required property int index

                            readonly property bool animated: ["gif", "webp", "apng"].indexOf(modelData.fileSuffix.toLowerCase()) !== -1

                            width: GridView.view.cellWidth
                            height: GridView.view.cellHeight

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: Kirigami.Units.smallSpacing
                                spacing: Kirigami.Units.smallSpacing

                                Loader {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    sourceComponent: delegateItem.animated ? animatedComponent : staticComponent
                                }

                                Controls.Label {
                                    Layout.fillWidth: true
                                    text: delegateItem.modelData.fileName
                                    elide: Text.ElideRight
                                    horizontalAlignment: Text.AlignHCenter
                                }
                            }

                            Component {
                                id: staticComponent

                                Image {
                                    source: delegateItem.modelData.fileUrl
                                    fillMode: Image.PreserveAspectFit
                                    asynchronous: true
                                    sourceSize.width: 300
                                    cache: true
                                }
                            }

                            Component {
                                id: animatedComponent

                                AnimatedImage {
                                    source: delegateItem.modelData.fileUrl
                                    fillMode: Image.PreserveAspectFit
                                    asynchronous: true
                                    playing: true
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.openPreview(delegateItem.modelData.fileUrl, delegateItem.modelData.fileName)
                            }
                        }
                    }

                    Controls.ScrollBar {
                        id: scrollBar
                        orientation: Qt.Vertical
                        Layout.fillHeight: true
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    Controls.Label {
                        text: i18n("Current folder:")
                        Layout.alignment: Qt.AlignVCenter
                    }

                    Controls.TextField {
                        Layout.fillWidth: true
                        readOnly: true
                        text: root.selectedPath
                    }

                    Controls.Slider {
                        id: thumbSlider

                        Layout.preferredWidth: Kirigami.Units.gridUnit * 10
                        from: 100
                        to: 400
                        value: 180
                        onValueChanged: gridView.thumbSize = Math.round(value)
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.NoButton
                onWheel: wheel => {
                    if (wheel.modifiers & Qt.ControlModifier) {
                        thumbSlider.value += wheel.angleDelta.y > 0 ? 10 : -10;
                        wheel.accepted = true;
                    } else {
                        wheel.accepted = false;
                    }
                }
            }
        }
    }
}
