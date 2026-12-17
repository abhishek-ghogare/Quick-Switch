#Requires AutoHotkey v2.0
#SingleInstance Force
#UseHook True
#WinActivateForce

F1::ActivateApp("firefox.exe")
F2::ActivateApp("ms-teams.exe")
F3::ActivateApp("olk.exe")
F4::ActivateApp("Code.exe")
F5::ActivateApp("msrdc.exe")

ActivateApp(process) {
    static windowOrders := Map()
    windows := WinGetList("ahk_exe " process)
    if windows.Length {
        remaining := Map()
        for hwnd in windows
            remaining[hwnd] := true
        order := []
        if windowOrders.Has(process) {
            for hwnd in windowOrders[process] {
                if remaining.Has(hwnd) {
                    order.Push(hwnd)
                    remaining.Delete(hwnd)
                }
            }
        }
        for hwnd in windows {
            if remaining.Has(hwnd)
                order.Push(hwnd)
        }
        windowOrders[process] := order

        ; Z-order restores the last-focused window; a stable order prevents cycling between only two.
        hwnd := windows[1]
        active := WinExist("A")
        for index, candidate in order {
            if candidate = active {
                hwnd := order[Mod(index, order.Length) + 1]
                break
            }
        }
        target := "ahk_id " hwnd
        WinActivate(target)
        if !WinWaitActive(target, , 2) {
            ShowNotice("Could not focus " process)
            return
        }
        WinGetPos(&x, &y, &width, &height, target)
        CoordMode("Mouse", "Screen")
        MouseGetPos(&mouseX, &mouseY)
        if (mouseX >= x && mouseX < x + width && mouseY >= y && mouseY < y + height)
            return
        if !DllCall("User32\SetCursorPos", "Int", x + width // 2, "Int", y + height // 2, "Int")
            throw OSError()
    } else
        ShowNotice("Not open: " process)
}

ShowNotice(message) {
    static dismiss := () => ToolTip()
    ToolTip(message)
    SetTimer(dismiss, -1500)
}
