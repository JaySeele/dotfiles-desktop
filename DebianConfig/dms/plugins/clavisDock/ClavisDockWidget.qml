import QtQuick
import qs.Common
import qs.Widgets
import qs.Modules.Plugins

// DMS 2.0 插件组件：仅用于承载设置页，不需要出现在状态栏/程序坞里。
PluginComponent {
    id: root

    horizontalBarPill: Component {
        StyledRect {
            width: 22
            height: 22
            radius: 6
            color: Theme.chipSurface

            StyledText {
                anchors.centerIn: parent
                text: "dock"
                color: Theme.surfaceText
                font.family: "Material Symbols Rounded"
                font.pixelSize: 14
            }
        }
    }

    verticalBarPill: verticalBarPill
}
