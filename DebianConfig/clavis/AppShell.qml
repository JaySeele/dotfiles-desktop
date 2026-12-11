// Debian 移植入口：Dock + Keystone 灵动岛 + 侧栏/设置宿主。
// 完整版见同目录 AppShell.full.qml（桌面卡片/锁屏/壁纸等未加载）。
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common
import qs.Services
import qs.Modules.Bar
import qs.Modules.Dock
import qs.Modules.Keystone
import qs.Modules.Sidebars
import qs.Modules.ControlCenter

Item {
    LazyLoader {
        id: controlCenterLoader

        active: false
        Component.onCompleted: ControlCenterService.registerLoader(controlCenterLoader)
        onItemChanged: {
            if (item)
                ControlCenterService.registerWindow(item);
        }

        ControlCenterWindow {
            id: controlCenterWindow

            onPopoutClosed: ControlCenterService.windowClosed(controlCenterWindow)
        }
    }

    Bar {}
    DockHost {}
    Keystone {}
    SidebarHostWindow {
        id: sidebarHost
    }
}
