import QtQuick
import Quickshell
import qs.Common
import qs.DCommon.Widgets
import qs.Modules.Plugins

PluginSettings {
    id: root

    pluginId: "clavisDock"

    function applyAndRestart() {
        const args = [
            "$HOME/.local/bin/clavis-dock", "apply",
            positionSetting.value,
            autoHideSetting.value ? "true" : "false",
            String(iconSizeSetting.value),
            magnificationSetting.value ? "true" : "false",
            String(scaleSetting.value)
        ];
        Quickshell.execDetached(["sh", "-c", args.join(" ")]);
        statusText.text = "已应用，dock 正在重启…";
    }

    StyledText {
        width: parent.width
        text: "Clavis Dock"
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.surfaceText
    }

    StyledText {
        width: parent.width
        text: "底部 dock 由 Coloris（Clavis Shell）提供。修改后点「应用并重启 Dock」，会写入 ~/.config/clavis/dock.json 并重启 dock 进程。"
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
        wrapMode: Text.WordWrap
    }

    SelectionSetting {
        id: positionSetting
        settingKey: "position"
        label: "屏幕边缘"
        options: [
            { label: "底部", value: "bottom" },
            { label: "左侧", value: "left" },
            { label: "右侧", value: "right" }
        ]
        defaultValue: "bottom"
    }

    ToggleSetting {
        id: autoHideSetting
        settingKey: "autoHide"
        label: "自动隐藏"
        description: "指针离开后收起，需要时从边缘划出"
        defaultValue: false
    }

    ToggleSetting {
        id: magnificationSetting
        settingKey: "magnification"
        label: "悬停放大"
        defaultValue: true
    }

    SliderSetting {
        id: iconSizeSetting
        settingKey: "iconSize"
        label: "图标大小"
        defaultValue: 48
        minimum: 32
        maximum: 80
    }

    SliderSetting {
        id: scaleSetting
        settingKey: "magnificationScale"
        label: "放大倍数"
        description: "100 = 不放大，200 = 两倍"
        defaultValue: 150
        minimum: 100
        maximum: 200
    }

    DButton {
        text: "应用并重启 Dock"
        onClicked: root.applyAndRestart()
    }

    StyledText {
        id: statusText
        width: parent.width
        text: ""
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
        wrapMode: Text.WordWrap
    }
}
