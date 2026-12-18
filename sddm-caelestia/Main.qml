import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtGraphicalEffects 1.12
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: colSurface

    // Caelestia Material 3 Dark Palette (from theme.conf)
    readonly property color colSurface:          config.Surface          || "#111214"
    readonly property color colContainer:        config.SurfaceContainer || "#202226"
    readonly property color colHigh:             config.SurfaceHigh      || "#2A2E33"
    readonly property color colOutline:          config.OutlineVariant   || "#40454C"
    readonly property color colOnSurface:        config.OnSurface        || "#E1E7EF"
    readonly property color colOnSurfaceVariant: config.OnSurfaceVariant || "#A5ACB7"
    readonly property color colPrimary:          config.Primary          || "#9EC0EF"
    readonly property color colOnPrimary:        config.OnPrimary        || "#15191E"
    readonly property color colTertiary:         config.Tertiary         || "#BF9DDB"
    readonly property color colError:            config.Error            || "#F2B8B5"
    readonly property color colWarning:          config.Warning          || "#EFE0B0"

    property int selectedSessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property int selectedUserIndex:    userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property string errorMessage:      ""
    property bool loggingIn:           false
    property bool showPassword:        false

    FontLoader {
        id: rubikFont
        source: "fonts/Rubik.ttf"
    }

    FontLoader {
        id: monoFont
        source: "fonts/JetBrainsMono-Medium.ttf"
    }

    readonly property string uiFont:   rubikFont.status === FontLoader.Ready ? rubikFont.name : "Sans"
    readonly property string codeFont: monoFont.status === FontLoader.Ready ? monoFont.name : "Monospace"

    // Hidden model helpers (safe cross-version SDDM role access)
    ComboBox {
        id: userHelper
        visible: false
        model: userModel
        textRole: "name"
        currentIndex: root.selectedUserIndex
    }

    ComboBox {
        id: sessionHelper
        visible: false
        model: sessionModel
        textRole: "name"
        currentIndex: root.selectedSessionIndex
    }

    function activeUsername() {
        if (userHelper.currentText && userHelper.currentText.length > 0)
            return userHelper.currentText;
        return userModel.lastUser || "";
    }

    function activeSessionName() {
        return sessionHelper.currentText || "i3";
    }

    function doLogin() {
        if (loggingIn) return;
        var uname = activeUsername();
        if (!uname) return;
        loggingIn = true;
        errorMessage = "";
        sddm.login(uname, passwordField.text, root.selectedSessionIndex);
    }

    function formatPtDate(d) {
        var days = ["Domingo", "Segunda-feira", "Terça-feira", "Quarta-feira", "Quinta-feira", "Sexta-feira", "Sábado"];
        var months = ["janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho", "agosto", "setembro", "outubro", "novembro", "dezembro"];
        return days[d.getDay()] + ", " + d.getDate() + " de " + months[d.getMonth()];
    }

    function formatTime(d) {
        var h = d.getHours();
        var m = d.getMinutes();
        return (h < 10 ? "0" : "") + h + ":" + (m < 10 ? "0" : "") + m;
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.loggingIn = false;
            root.errorMessage = "Senha incorreta. Tente novamente.";
            passwordField.text = "";
            passwordField.forceActiveFocus();
            shakeAnim.start();
        }
        function onLoginSucceeded() {
            root.loggingIn = false;
            root.errorMessage = "";
        }
    }

    // Full-bleed Caelestia blurred wallpaper
    Image {
        id: wallpaper
        anchors.fill: parent
        source: config.Background || "background.png"
        fillMode: Image.PreserveAspectCrop
        smooth: true
        asynchronous: false
    }

    // Subtle top/bottom atmospheric scrim
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0.05, 0.06, 0.08, 0.42) }
            GradientStop { position: 0.5; color: Qt.rgba(0.05, 0.06, 0.08, 0.14) }
            GradientStop { position: 1.0; color: Qt.rgba(0.05, 0.06, 0.08, 0.55) }
        }
    }

    // Clock update timer
    property date now: new Date()
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    // Top-right subtle status pill (Keyboard layout + Caps Lock)
    Row {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 24
        anchors.rightMargin: 28
        spacing: 10

        Rectangle {
            visible: keyboard && keyboard.capsLock
            height: 30
            width: capsText.implicitWidth + 24
            radius: 15
            color: Qt.rgba(colWarning.r, colWarning.g, colWarning.b, 0.18)
            border.width: 1
            border.color: Qt.rgba(colWarning.r, colWarning.g, colWarning.b, 0.45)

            Text {
                id: capsText
                anchors.centerIn: parent
                text: "CAPS LOCK"
                font.family: root.codeFont
                font.pixelSize: 11
                font.letterSpacing: 1
                color: colWarning
            }
        }

        Rectangle {
            height: 30
            width: kbText.implicitWidth + 24
            radius: 15
            color: Qt.rgba(colContainer.r, colContainer.g, colContainer.b, 0.65)
            border.width: 1
            border.color: Qt.rgba(colOnSurface.r, colOnSurface.g, colOnSurface.b, 0.12)

            Text {
                id: kbText
                anchors.centerIn: parent
                text: {
                    if (keyboard && keyboard.layouts && keyboard.layouts.length > 0 && keyboard.currentLayout >= 0) {
                        return keyboard.layouts[keyboard.currentLayout].shortName.toUpperCase();
                    }
                    return "BR · ABNT2";
                }
                font.family: root.codeFont
                font.pixelSize: 11
                font.letterSpacing: 0.8
                color: colOnSurfaceVariant
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (keyboard && keyboard.layouts && keyboard.layouts.length > 1) {
                        keyboard.currentLayout = (keyboard.currentLayout + 1) % keyboard.layouts.length;
                    }
                }
            }
        }
    }

    // Main centered stack: Clock + Frosted Glass Login Card
    Column {
        id: mainColumn
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -24
        spacing: 34

        opacity: 0
        Component.onCompleted: {
            fadeIn.start();
            passwordField.forceActiveFocus();
        }
        NumberAnimation on opacity {
            id: fadeIn
            from: 0; to: 1
            duration: 420
            easing.type: Easing.OutCubic
        }

        // Large Caelestia Clock & PT-BR Date
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 6

            Text {
                id: clockLabel
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.formatTime(root.now)
                font.family: root.uiFont
                font.pixelSize: 88
                font.weight: Font.Light
                font.letterSpacing: -2
                color: colOnSurface

                layer.enabled: true
                layer.effect: DropShadow {
                    verticalOffset: 4
                    radius: 18
                    samples: 25
                    color: Qt.rgba(0, 0, 0, 0.45)
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.formatPtDate(root.now)
                font.family: root.uiFont
                font.pixelSize: 16
                font.weight: Font.Normal
                font.letterSpacing: 0.4
                color: colOnSurfaceVariant
            }
        }

        // Frosted Glass Login Card
        Item {
            id: cardWrapper
            width: 356
            height: cardContent.implicitHeight + 56
            anchors.horizontalCenter: parent.horizontalCenter

            SequentialAnimation {
                id: shakeAnim
                NumberAnimation { target: cardWrapper; property: "x"; to: cardWrapper.x - 10; duration: 45 }
                NumberAnimation { target: cardWrapper; property: "x"; to: cardWrapper.x + 10; duration: 45 }
                NumberAnimation { target: cardWrapper; property: "x"; to: cardWrapper.x - 8;  duration: 45 }
                NumberAnimation { target: cardWrapper; property: "x"; to: cardWrapper.x + 8;  duration: 45 }
                NumberAnimation { target: cardWrapper; property: "x"; to: cardWrapper.x;      duration: 45 }
            }

            Rectangle {
                id: loginCard
                anchors.fill: parent
                radius: 26
                color: Qt.rgba(colSurface.r, colSurface.g, colSurface.b, 0.68)
                border.width: 1
                border.color: Qt.rgba(colOnSurface.r, colOnSurface.g, colOnSurface.b, 0.14)

                layer.enabled: true
                layer.effect: DropShadow {
                    verticalOffset: 14
                    radius: 32
                    samples: 33
                    color: Qt.rgba(0, 0, 0, 0.50)
                }
            }

            ColumnLayout {
                id: cardContent
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 28
                anchors.rightMargin: 28
                spacing: 16

                // User Avatar Badge
                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    width: 72
                    height: 72
                    radius: 36
                    color: Qt.rgba(colPrimary.r, colPrimary.g, colPrimary.b, 0.16)
                    border.width: 2
                    border.color: Qt.rgba(colPrimary.r, colPrimary.g, colPrimary.b, 0.55)

                    Text {
                        anchors.centerIn: parent
                        text: {
                            var u = root.activeUsername();
                            return u.length > 0 ? u.charAt(0).toUpperCase() : "U";
                        }
                        font.family: root.uiFont
                        font.pixelSize: 30
                        font.weight: Font.Medium
                        color: colPrimary
                    }
                }

                // Username Row (with subtle arrows only when >1 user)
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 12

                    Text {
                        visible: userModel.count > 1
                        text: "‹"
                        font.family: root.uiFont
                        font.pixelSize: 22
                        color: colOnSurfaceVariant
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -6
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.selectedUserIndex = (root.selectedUserIndex - 1 + userModel.count) % userModel.count;
                                passwordField.forceActiveFocus();
                            }
                        }
                    }

                    Text {
                        text: root.activeUsername()
                        font.family: root.uiFont
                        font.pixelSize: 18
                        font.weight: Font.Medium
                        color: colOnSurface
                    }

                    Text {
                        visible: userModel.count > 1
                        text: "›"
                        font.family: root.uiFont
                        font.pixelSize: 22
                        color: colOnSurfaceVariant
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -6
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.selectedUserIndex = (root.selectedUserIndex + 1) % userModel.count;
                                passwordField.forceActiveFocus();
                            }
                        }
                    }
                }

                // Password Pill Input
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 46
                    radius: 23
                    color: Qt.rgba(colContainer.r, colContainer.g, colContainer.b, 0.88)
                    border.width: passwordField.activeFocus ? 1.5 : 1
                    border.color: root.errorMessage.length > 0
                        ? colError
                        : (passwordField.activeFocus
                            ? colPrimary
                            : Qt.rgba(colOnSurface.r, colOnSurface.g, colOnSurface.b, 0.14))

                    Behavior on border.color { ColorAnimation { duration: 150 } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 18
                        anchors.rightMargin: 12
                        spacing: 8

                        TextInput {
                            id: passwordField
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
                            passwordCharacter: "•"
                            font.family: root.uiFont
                            font.pixelSize: 14
                            color: colOnSurface
                            selectionColor: colPrimary
                            selectedTextColor: colOnPrimary
                            clip: true
                            focus: true
                            enabled: !root.loggingIn

                            Keys.onReturnPressed: root.doLogin()
                            Keys.onEnterPressed:  root.doLogin()
                            onTextChanged: {
                                if (root.errorMessage.length > 0) root.errorMessage = "";
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Senha"
                                font.family: root.uiFont
                                font.pixelSize: 14
                                color: colOnSurfaceVariant
                                opacity: 0.65
                                visible: passwordField.text.length === 0
                            }
                        }

                        // Toggle password visibility
                        Rectangle {
                            width: 28
                            height: 28
                            radius: 14
                            color: eyeMouse.containsMouse ? Qt.rgba(colOnSurface.r, colOnSurface.g, colOnSurface.b, 0.10) : "transparent"

                            Text {
                                anchors.centerIn: parent
                                text: root.showPassword ? "◉" : "◎"
                                font.family: root.codeFont
                                font.pixelSize: 13
                                color: colOnSurfaceVariant
                            }

                            MouseArea {
                                id: eyeMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.showPassword = !root.showPassword;
                                    passwordField.forceActiveFocus();
                                }
                            }
                        }
                    }
                }

                // Error Message
                Text {
                    visible: root.errorMessage.length > 0
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: root.errorMessage
                    font.family: root.uiFont
                    font.pixelSize: 12
                    color: colError
                    wrapMode: Text.WordWrap
                }

                // Primary Pill Submit Button
                Rectangle {
                    id: loginButton
                    Layout.fillWidth: true
                    Layout.preferredHeight: 44
                    radius: 22
                    color: loginMouse.pressed
                        ? Qt.darker(colPrimary, 1.12)
                        : (loginMouse.containsMouse ? Qt.lighter(colPrimary, 1.06) : colPrimary)
                    opacity: root.loggingIn ? 0.65 : 1.0

                    Behavior on color { ColorAnimation { duration: 120 } }

                    Text {
                        anchors.centerIn: parent
                        text: root.loggingIn ? "Entrando..." : "Entrar"
                        font.family: root.uiFont
                        font.pixelSize: 14
                        font.weight: Font.Medium
                        color: colOnPrimary
                    }

                    MouseArea {
                        id: loginMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.doLogin()
                    }
                }
            }
        }
    }

    // Bottom Floating Pill Dock: Session Selector + Power Controls
    RowLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 32
        anchors.rightMargin: 32
        anchors.bottomMargin: 26

        // Session Selector Pill (i3 / Ubuntu / etc.)
        Rectangle {
            id: sessionPill
            height: 38
            width: sessionRow.implicitWidth + 28
            radius: 19
            color: sessionMouse.containsMouse
                ? Qt.rgba(colHigh.r, colHigh.g, colHigh.b, 0.85)
                : Qt.rgba(colSurface.r, colSurface.g, colSurface.b, 0.66)
            border.width: 1
            border.color: sessionPopup.visible
                ? colPrimary
                : Qt.rgba(colOnSurface.r, colOnSurface.g, colOnSurface.b, 0.14)

            Behavior on color { ColorAnimation { duration: 120 } }

            Row {
                id: sessionRow
                anchors.centerIn: parent
                spacing: 8

                Rectangle {
                    width: 8
                    height: 8
                    radius: 4
                    anchors.verticalCenter: parent.verticalCenter
                    color: colPrimary
                }

                Text {
                    text: root.activeSessionName()
                    font.family: root.uiFont
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    color: colOnSurface
                }

                Text {
                    text: "▴"
                    font.family: root.uiFont
                    font.pixelSize: 11
                    color: colOnSurfaceVariant
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            MouseArea {
                id: sessionMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (sessionPopup.visible) sessionPopup.close();
                    else sessionPopup.open();
                }
            }

            Popup {
                id: sessionPopup
                x: 0
                y: -(height + 10)
                width: Math.max(220, sessionPill.width)
                padding: 8
                closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent

                background: Rectangle {
                    radius: 16
                    color: Qt.rgba(colSurface.r, colSurface.g, colSurface.b, 0.92)
                    border.width: 1
                    border.color: Qt.rgba(colOnSurface.r, colOnSurface.g, colOnSurface.b, 0.16)
                }

                contentItem: Column {
                    spacing: 4
                    Repeater {
                        model: sessionModel
                        delegate: Rectangle {
                            width: sessionPopup.width - 16
                            height: 36
                            radius: 10
                            color: index === root.selectedSessionIndex
                                ? Qt.rgba(colPrimary.r, colPrimary.g, colPrimary.b, 0.22)
                                : (itemMouse.containsMouse ? Qt.rgba(colOnSurface.r, colOnSurface.g, colOnSurface.b, 0.08) : "transparent")

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: 12
                                text: model.name
                                font.family: root.uiFont
                                font.pixelSize: 13
                                font.weight: index === root.selectedSessionIndex ? Font.Medium : Font.Normal
                                color: index === root.selectedSessionIndex ? colPrimary : colOnSurface
                            }

                            MouseArea {
                                id: itemMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.selectedSessionIndex = index;
                                    sessionPopup.close();
                                    passwordField.forceActiveFocus();
                                }
                            }
                        }
                    }
                }
            }
        }

        Item { Layout.fillWidth: true }

        // Power Action Pills (Suspender / Reiniciar / Desligar)
        Rectangle {
            height: 38
            width: powerRow.implicitWidth + 16
            radius: 19
            color: Qt.rgba(colSurface.r, colSurface.g, colSurface.b, 0.66)
            border.width: 1
            border.color: Qt.rgba(colOnSurface.r, colOnSurface.g, colOnSurface.b, 0.14)

            Row {
                id: powerRow
                anchors.centerIn: parent
                spacing: 4

                // Suspend
                Rectangle {
                    visible: sddm.canSuspend
                    height: 30
                    width: suspTxt.implicitWidth + 20
                    radius: 15
                    color: suspMouse.containsMouse ? Qt.rgba(colOnSurface.r, colOnSurface.g, colOnSurface.b, 0.10) : "transparent"

                    Text {
                        id: suspTxt
                        anchors.centerIn: parent
                        text: "Suspender"
                        font.family: root.uiFont
                        font.pixelSize: 12
                        color: colOnSurfaceVariant
                    }

                    MouseArea {
                        id: suspMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: sddm.suspend()
                    }
                }

                // Reboot
                Rectangle {
                    visible: sddm.canReboot
                    height: 30
                    width: rebTxt.implicitWidth + 20
                    radius: 15
                    color: rebMouse.containsMouse ? Qt.rgba(colOnSurface.r, colOnSurface.g, colOnSurface.b, 0.10) : "transparent"

                    Text {
                        id: rebTxt
                        anchors.centerIn: parent
                        text: "Reiniciar"
                        font.family: root.uiFont
                        font.pixelSize: 12
                        color: colOnSurfaceVariant
                    }

                    MouseArea {
                        id: rebMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: sddm.reboot()
                    }
                }

                // Shutdown
                Rectangle {
                    visible: sddm.canPowerOff
                    height: 30
                    width: offTxt.implicitWidth + 20
                    radius: 15
                    color: offMouse.containsMouse ? Qt.rgba(colError.r, colError.g, colError.b, 0.20) : "transparent"

                    Text {
                        id: offTxt
                        anchors.centerIn: parent
                        text: "Desligar"
                        font.family: root.uiFont
                        font.pixelSize: 12
                        color: offMouse.containsMouse ? colError : colOnSurfaceVariant
                    }

                    MouseArea {
                        id: offMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: sddm.powerOff()
                    }
                }
            }
        }
    }
}
