; === [ЧАСТЬ 1/4: НАЧАЛО — MYKAELKEY 3.2] ===
#Requires AutoHotkey v2.0
#SingleInstance Force
A_HotkeyInterval := 2000
A_MaxHotkeysPerInterval := 500

; Автоматический перезапуск от имени администратора (нужно для Warcraft III и BlockInput)
if !A_IsAdmin {
    try {
        if A_IsCompiled
            Run '*RunAs "' A_ScriptFullPath '"'
        else
            Run '*RunAs "' A_AhkPath '" "' A_ScriptFullPath '"'
        ExitApp()
    }
}

; === БАЗОВЫЕ ДАННЫЕ ===
AppVersion := "3.2"
IniFile := A_ScriptDir "\settings.ini"

; Палитра «Invoker Obsidian»
UI_BG        := "0D1119"
UI_HEADER    := "090D15"
UI_CARD      := "151C2A"
UI_BORDER    := "243047"
UI_INPUT     := "0E1420"
UI_INPUT_BRD := "334155"
UI_BTN       := "1E293B"
UI_BTN_HOV   := "2A3A54"
UI_TEXT      := "F1F5F9"
UI_MUTED     := "94A3B8"
UI_DIM       := "64748B"
UI_QUAS      := "38BDF8"
UI_WEX       := "A855F7"
UI_EXORT     := "F59E0B"
UI_GREEN     := "059669"
UI_GREEN_HOV := "10B981"
UI_RED       := "DC2626"
UI_RED_HOV   := "EF4444"

ActionList := [
    "Ничего",
    "Авто-стойка",
    "3 Quas",
    "3 Wex",
    "3 Exort",
    "release",
    "release + Авто-стойка",
    "release + 3 Quas",
    "release + 3 Wex",
    "release + 3 Exort",
    "quickcast",
    "quickcast + Авто-стойка",
    "quickcast + 3 Quas",
    "quickcast + 3 Wex",
    "quickcast + 3 Exort"
]

StanceList := ["Выкл", "3 Quas", "3 Wex", "3 Exort"]
ForgeGroupList := ["Выкл", "1", "2", "3", "4", "5", "6", "7", "8", "9"]
ForgePostList := ["Герой (F1)", "Все (All)", "Форжи"]
InvokeCDPresets := [0, 22, 17, 16, 12, 8, 5, 4, 2]

DefaultSlot2RelX := 0.440
DefaultSlot2RelY := 0.855
DefaultBarRelX := 0.440
DefaultBarRelY := 0.885
DefaultPortraitRelX := 0.032
DefaultPortraitRelY := 0.055
DefaultReleaseDelayMs := 140

Spells := [
    {id: "ColdSnap",       name: "Cold Snap",       gameKey: "y", combo: "qqqr", defKey: "y", defAct: "Авто-стойка",           targeted: true,  color: "38BDF8"},
    {id: "IceWall",        name: "Ice Wall",        gameKey: "g", combo: "qqer", defKey: "g", defAct: "Авто-стойка",           targeted: false, color: "67E8F9"},
    {id: "GhostWalk",      name: "Ghost Walk",      gameKey: "v", combo: "qqwr", defKey: "v", defAct: "3 Wex",                 targeted: false, color: "818CF8"},
    {id: "Alacrity",       name: "Alacrity",        gameKey: "z", combo: "wwer", defKey: "z", defAct: "release + Авто-стойка", targeted: true,  color: "E879F9"},
    {id: "Tornado",        name: "Tornado",         gameKey: "x", combo: "wwqr", defKey: "x", defAct: "Авто-стойка",           targeted: true,  color: "A855F7"},
    {id: "EMP",            name: "EMP",             gameKey: "c", combo: "wwwr", defKey: "c", defAct: "Авто-стойка",           targeted: true,  color: "C084FC"},
    {id: "SunStrike",      name: "Sun Strike",      gameKey: "t", combo: "eeer", defKey: "t", defAct: "Авто-стойка",           targeted: true,  color: "F59E0B"},
    {id: "ForgeSpirit",    name: "Forge Spirit",    gameKey: "f", combo: "eeqr", defKey: "f", defAct: "release + Авто-стойка", targeted: false, color: "FB923C"},
    {id: "ChaosMeteor",    name: "Chaos Meteor",    gameKey: "d", combo: "eewr", defKey: "d", defAct: "Авто-стойка",           targeted: true,  color: "F97316"},
    {id: "DeafeningBlast", name: "Deafening Blast", gameKey: "b", combo: "qwer", defKey: "b", defAct: "release + Авто-стойка", targeted: true,  color: "FDE047"}
]

; 6 слотов инвентаря Warcraft III (PostMessage VK + ScanCode, сетка 2x3: Numpad 7, 8, 4, 5, 1, 2)
ItemSlots := [
    {id: "Item1", name: "Предмет 1 (Num7)", short: "N7", numKey: "Numpad7", vk: 0x67, sc: 0x47, defKey: "Space"},
    {id: "Item2", name: "Предмет 2 (Num8)", short: "N8", numKey: "Numpad8", vk: 0x68, sc: 0x48, defKey: ""},
    {id: "Item3", name: "Предмет 3 (Num4)", short: "N4", numKey: "Numpad4", vk: 0x64, sc: 0x4B, defKey: ""},
    {id: "Item4", name: "Предмет 4 (Num5)", short: "N5", numKey: "Numpad5", vk: 0x65, sc: 0x4C, defKey: ""},
    {id: "Item5", name: "Предмет 5 (Num1)", short: "N1", numKey: "Numpad1", vk: 0x61, sc: 0x4F, defKey: ""},
    {id: "Item6", name: "Предмет 6 (Num2)", short: "N2", numKey: "Numpad2", vk: 0x62, sc: 0x50, defKey: ""}
]

SpellByOrbs := Map(
    "qqq", "y",
    "eqq", "g",
    "qqw", "v",
    "eww", "z",
    "qww", "x",
    "www", "c",
    "eee", "t",
    "eeq", "f",
    "eew", "d",
    "eqw", "b"
)

SpellNameByKey := Map()
SpellByKey := Map()
for sp in Spells {
    SpellNameByKey[sp.gameKey] := sp.name " (" StrUpper(sp.gameKey) ")"
    SpellByKey[sp.gameKey] := sp
}

KeyToSC := Map(
    "1", "sc002", "2", "sc003", "3", "sc004", "4", "sc005", "5", "sc006",
    "6", "sc007", "7", "sc008", "8", "sc009", "9", "sc00A", "0", "sc00B",
    "-", "sc00C", "=", "sc00D",
    "tab", "sc00F",
    "q", "sc010", "й", "sc010",
    "w", "sc011", "ц", "sc011",
    "e", "sc012", "у", "sc012",
    "r", "sc013", "к", "sc013",
    "t", "sc014", "е", "sc014",
    "y", "sc015", "н", "sc015",
    "u", "sc016", "г", "sc016",
    "i", "sc017", "ш", "sc017",
    "o", "sc018", "щ", "sc018",
    "p", "sc019", "з", "sc019",
    "[", "sc01A", "х", "sc01A",
    "]", "sc01B", "ъ", "sc01B",
    "a", "sc01E", "ф", "sc01E",
    "s", "sc01F", "ы", "sc01F",
    "d", "sc020", "в", "sc020",
    "f", "sc021", "а", "sc021",
    "g", "sc022", "п", "sc022",
    "h", "sc023", "р", "sc023",
    "j", "sc024", "о", "sc024",
    "k", "sc025", "л", "sc025",
    "l", "sc026", "д", "sc026",
    ";", "sc027", "ж", "sc027",
    "'", "sc028", "э", "sc028",
    "``", "sc029", "ё", "sc029",
    "\", "sc02B",
    "z", "sc02C", "я", "sc02C",
    "x", "sc02D", "ч", "sc02D",
    "c", "sc02E", "с", "sc02E",
    "v", "sc02F", "м", "sc02F",
    "b", "sc030", "и", "sc030",
    "n", "sc031", "т", "sc031",
    "m", "sc032", "ь", "sc032",
    ",", "sc033", "б", "sc033",
    ".", "sc034", "ю", "sc034",
    "/", "sc035",
    "space", "sc039",
    "capslock", "sc03A"
)

SCToCanonical := Map(
    0x02, "1", 0x03, "2", 0x04, "3", 0x05, "4", 0x06, "5",
    0x07, "6", 0x08, "7", 0x09, "8", 0x0A, "9", 0x0B, "0",
    0x0C, "-", 0x0D, "=", 0x0F, "Tab",
    0x10, "Q", 0x11, "W", 0x12, "E", 0x13, "R", 0x14, "T",
    0x15, "Y", 0x16, "U", 0x17, "I", 0x18, "O", 0x19, "P",
    0x1A, "[", 0x1B, "]",
    0x1E, "A", 0x1F, "S", 0x20, "D", 0x21, "F", 0x22, "G",
    0x23, "H", 0x24, "J", 0x25, "K", 0x26, "L", 0x27, ";",
    0x28, "'", 0x29, "``", 0x2B, "\",
    0x2C, "Z", 0x2D, "X", 0x2E, "C", 0x2F, "V", 0x30, "B",
    0x31, "N", 0x32, "M", 0x33, ",", 0x34, ".", 0x35, "/",
    0x39, "Space", 0x3A, "CapsLock"
)

RuToEn := Map(
    "й", "Q", "ц", "W", "у", "E", "к", "R", "е", "T", "н", "Y", "г", "U", "ш", "I", "щ", "O", "з", "P",
    "х", "[", "ъ", "]", "ф", "A", "ы", "S", "в", "D", "а", "F", "п", "G", "р", "H", "о", "J", "л", "K",
    "д", "L", "ж", ";", "э", "'", "ё", "``", "я", "Z", "ч", "X", "с", "C", "м", "V", "и", "B", "т", "N",
    "ь", "M", "б", ",", "ю", "."
)

KeyToCode := Map(
    "0", "vk30sc00B",
    "1", "vk31sc002", "2", "vk32sc003", "3", "vk33sc004",
    "4", "vk34sc005", "5", "vk35sc006", "6", "vk36sc007",
    "7", "vk37sc008", "8", "vk38sc009", "9", "vk39sc00A",
    "q", "vk51sc010", "w", "vk57sc011", "e", "vk45sc012", "r", "vk52sc013",
    "t", "vk54sc014", "y", "vk59sc015", "u", "vk55sc016", "i", "vk49sc017",
    "o", "vk4Fsc018", "p", "vk50sc019", "a", "vk41sc01E", "s", "vk53sc01F",
    "d", "vk44sc020", "f", "vk46sc021", "g", "vk47sc022", "h", "vk48sc023",
    "j", "vk4Asc024", "k", "vk4Bsc025", "l", "vk4Csc026", "z", "vk5Asc02C",
    "x", "vk58sc02D", "c", "vk43sc02E", "v", "vk56sc02F", "b", "vk42sc030",
    "n", "vk4Esc031", "m", "vk4Dsc032",
    "space", "vk20sc039", "tab", "vk09sc00F", "capslock", "vk14sc03A"
)

; === СОСТОЯНИЕ РАБОТЫ ===
IsRunning := false
ScriptPaused := false
ChatMode := false
IsBusy := false
LastActiveHwnd := 0

UseRecordMode := true
UseTurboFIFO := false
PreferredStance := "e"
ReOrderNoCD := false
MaxSlots := 2
CurrentSkillsDelay := 15
CurrentPressDuration := 20
CurrentReleaseDelay := DefaultReleaseDelayMs
CurrentSendMode := "Event"
IgnoreWindowCheck := false
ShowTooltips := true
HudEnabled := true
InvokeCDMs := 0
LastInvokeTick := 0

PendingSpell := ""
PendingSpellDrainMaxMs := 0
AbortAfterOrbs := false
InputBufferMaxMs := 260

SelfCastAlacrity := true
PortraitRelX := DefaultPortraitRelX
PortraitRelY := DefaultPortraitRelY
LastSelfAlacSlotTick := 0

ForgeGroup := "2"
AllGroup := "Выкл"
ForgePostSelect := "Герой (F1)"
CurrentForgeDelay := 320
ForgeBindCooldownMs := 1200
Slot2RelX := DefaultSlot2RelX
Slot2RelY := DefaultSlot2RelY
BarRelX := DefaultBarRelX
BarRelY := DefaultBarRelY
SmartCheckReady := false
LastForgeBindTick := 0
ForgeSummonTick := 0
LastRButtonTick := 0
LastRButtonX := 0
LastRButtonY := 0
ForgeBindPending := false
ForgeBindAttempt := 1
ForgeBindForceBlind := false
ForgeBindRetries := 0
ForgeBindDeadline := 0

LastGroupRecallKey := ""
LastGroupRecallTick := 0
GroupRecallFailCooldownUntil := 0

LastInvokerSeenTick := 0
LastInvokerAbsentTick := 0
LastOrbActivityTick := 0
AsyncVerifyPending := ""

ItemPendingUpTimers := Map()
LCtrlTapOnly := false
LCtrlDownTick := 0
LCtrlTapClean := false
LCtrlTapMaxMs := 260

Vision_Enabled := true
Vision_AutoPassthrough := true
Vision_Slot1RelX := 0.8340
Vision_Slot1RelY := 0.8790
Vision_Slot2RelX := 0.9000
Vision_Slot2RelY := 0.8790
Vision_InvokeRelX := 0.9660
Vision_InvokeRelY := 0.9470
Vision_Calib1 := false
Vision_Calib2 := false
Vision_Calibrated := false
Vision_Aligned := false
Vision_PrimarySlot := 1
Vision_InvokeCalibrated := false
Vision_Templates := Map()
Vision_InvokeTemplate := []
Vision_CompareCallCount := 0

IsCapturingKey := false
ItemCaptureGen := 0
ActiveInputHook := ""
CapturedMouseKey := ""
ItemBindings := Map()
for it in ItemSlots
    ItemBindings[it.id] := it.defKey

Slots := []
Orbs := []
RegisteredHotkeys := []
FailedHotkeyBinds := []

HudGui := ""
HudText := ""
HudAccentBar := ""
HudLastKey := ""
HudLastX := -99999
HudLastY := -99999
HudLastVisible := false

TestGui := ""
TestGuiVisible := false
SandboxMode := 0
DryRunSilent := false
LastDryRunEvents := []
DryRunOnStepFn := ""
Vision_MockCaptureFn := ""
TestOverrideNowTick := 0
TestSimulateAltHeld := false
TestSimulatePriorKey := ""

; === ТЁМНЫЙ UI-ДВИЖОК (WIN10/11 DARK MODE + КАСТОМНЫЕ КОНТРОЛЫ) ===
UI_HoverRegistry := Map()
UI_LastHoverHwnd := 0
UI_AllowDarkWinFn := 0

UI_InitDarkMode() {
    global UI_AllowDarkWinFn
    try {
        hUx := DllCall("kernel32\GetModuleHandle", "str", "uxtheme.dll", "ptr")
        if (!hUx)
            hUx := DllCall("kernel32\LoadLibrary", "str", "uxtheme.dll", "ptr")
        if (hUx) {
            pSetAppMode := DllCall("kernel32\GetProcAddress", "ptr", hUx, "ptr", 135, "ptr")
            if (pSetAppMode)
                DllCall(pSetAppMode, "int", 2) ; AllowDark
            UI_AllowDarkWinFn := DllCall("kernel32\GetProcAddress", "ptr", hUx, "ptr", 133, "ptr")
            pFlush := DllCall("kernel32\GetProcAddress", "ptr", hUx, "ptr", 136, "ptr")
            if (pFlush)
                DllCall(pFlush)
        }
    }
    OnMessage(0x0200, UI_OnMouseMove)
}

UI_ApplyDarkWindow(guiObj, captionBGR := 0x00150D09) {
    global UI_AllowDarkWinFn
    hwnd := guiObj.Hwnd
    try {
        if (UI_AllowDarkWinFn)
            DllCall(UI_AllowDarkWinFn, "ptr", hwnd, "int", 1)
        DllCall("dwmapi\DwmSetWindowAttribute", "ptr", hwnd, "int", 20, "int*", 1, "int", 4)
        DllCall("dwmapi\DwmSetWindowAttribute", "ptr", hwnd, "int", 19, "int*", 1, "int", 4)
        DllCall("dwmapi\DwmSetWindowAttribute", "ptr", hwnd, "int", 35, "int*", captionBGR, "int", 4)
        DllCall("dwmapi\DwmSetWindowAttribute", "ptr", hwnd, "int", 36, "int*", 0x00F9F5F1, "int", 4)
        DllCall("dwmapi\DwmSetWindowAttribute", "ptr", hwnd, "int", 34, "int*", 0x00473024, "int", 4)
    }
}

UI_ApplyDarkControl(ctrl, themeName := "DarkMode_Explorer") {
    global UI_AllowDarkWinFn
    try {
        if (UI_AllowDarkWinFn)
            DllCall(UI_AllowDarkWinFn, "ptr", ctrl.Hwnd, "int", 1)
        DllCall("uxtheme\SetWindowTheme", "ptr", ctrl.Hwnd, "str", themeName, "ptr", 0)
    }
}

UI_RegisterHover(hwnd, obj) {
    global UI_HoverRegistry
    UI_HoverRegistry[hwnd] := obj
}

UI_OnMouseMove(wParam, lParam, msg, hwnd) {
    global UI_HoverRegistry, UI_LastHoverHwnd
    if (hwnd = UI_LastHoverHwnd)
        return
    prevObj := (UI_LastHoverHwnd != 0 && UI_HoverRegistry.Has(UI_LastHoverHwnd)) ? UI_HoverRegistry[UI_LastHoverHwnd] : ""
    nextObj := UI_HoverRegistry.Has(hwnd) ? UI_HoverRegistry[hwnd] : ""
    if (prevObj != "" && prevObj != nextObj) {
        try prevObj.SetHover(false)
    }
    if (nextObj != "") {
        UI_LastHoverHwnd := hwnd
        if (nextObj != prevObj) {
            try nextObj.SetHover(true)
        }
        SetTimer(UI_CheckMouseLeave, -160)
    } else {
        UI_LastHoverHwnd := 0
    }
}

UI_CheckMouseLeave() {
    global UI_HoverRegistry, UI_LastHoverHwnd
    if (UI_LastHoverHwnd = 0)
        return
    try MouseGetPos(, , , &curHwnd, 2)
    catch
        curHwnd := 0
    if (curHwnd != UI_LastHoverHwnd) {
        prevObj := UI_HoverRegistry.Has(UI_LastHoverHwnd) ? UI_HoverRegistry[UI_LastHoverHwnd] : ""
        curObj := UI_HoverRegistry.Has(curHwnd) ? UI_HoverRegistry[curHwnd] : ""
        if (curObj != "" && curObj = prevObj) {
            UI_LastHoverHwnd := curHwnd
            SetTimer(UI_CheckMouseLeave, -160)
            return
        }
        if (prevObj != "")
            try prevObj.SetHover(false)
        UI_LastHoverHwnd := 0
    } else {
        SetTimer(UI_CheckMouseLeave, -160)
    }
}

UI_AddCard(guiObj, x, y, w, h, title, accentHex := "38BDF8") {
    global UI_CARD, UI_BORDER
    guiObj.AddText("x" (x + 1) " y" (y + 1) " w" (w - 2) " h" (h - 2) " Background" UI_CARD " +0x4000000 Disabled")
    guiObj.AddText("x" x " y" y " w" w " h1 Background" UI_BORDER " +0x4000000 Disabled")
    guiObj.AddText("x" x " y" (y + h - 1) " w" w " h1 Background" UI_BORDER " +0x4000000 Disabled")
    guiObj.AddText("x" x " y" y " w1 h" h " Background" UI_BORDER " +0x4000000 Disabled")
    guiObj.AddText("x" (x + w - 1) " y" y " w1 h" h " Background" UI_BORDER " +0x4000000 Disabled")
    guiObj.AddText("x" (x + 12) " y" (y + 10) " w3 h13 Background" accentHex " +0x4000000 Disabled")
    guiObj.SetFont("s8 Bold", "Segoe UI")
    guiObj.AddText("x" (x + 21) " y" (y + 9) " w" (w - 32) " h16 Background" UI_CARD " cCBD5E1", title)
    guiObj.SetFont("s8.5 Norm", "Segoe UI")
}

UI_AddDarkDDL(guiObj, opts, items) {
    ddl := guiObj.AddDropDownList(opts " Background161F30 cF1F5F9", items)
    UI_ApplyDarkControl(ddl, "DarkMode_CFD")
    return ddl
}

UI_GdipToken := 0
UI_GdipModule := 0

UI_InitGdip() {
    global UI_GdipToken, UI_GdipModule
    if (UI_GdipToken)
        return true
    UI_GdipModule := DllCall("kernel32\LoadLibrary", "str", "gdiplus.dll", "ptr")
    if (!UI_GdipModule)
        return false
    si := Buffer(A_PtrSize = 8 ? 24 : 16, 0)
    NumPut("uint", 1, si, 0)
    token := 0
    if (DllCall("gdiplus\GdiplusStartup", "ptr*", &token, "ptr", si, "ptr", 0, "int") = 0) {
        UI_GdipToken := token
        return true
    }
    return false
}

UI_ShutdownGdip() {
    global UI_GdipToken, UI_GdipModule
    if (UI_GdipToken) {
        try DllCall("gdiplus\GdiplusShutdown", "ptr", UI_GdipToken)
        UI_GdipToken := 0
    }
    if (UI_GdipModule) {
        try DllCall("kernel32\FreeLibrary", "ptr", UI_GdipModule)
        UI_GdipModule := 0
    }
}

UI_AddFrameBorder(guiObj, x, y, w, h, colorHex) {
    guiObj.AddText("x" x " y" y " w" w " h1 Background" colorHex " Disabled")
    guiObj.AddText("x" x " y" (y + h - 1) " w" w " h1 Background" colorHex " Disabled")
    guiObj.AddText("x" x " y" y " w1 h" h " Background" colorHex " Disabled")
    guiObj.AddText("x" (x + w - 1) " y" y " w1 h" h " Background" colorHex " Disabled")
}

UI_GetCtrlPhysSize(ctrl, &pw, &ph) {
    rc := Buffer(16, 0)
    if DllCall("user32\GetClientRect", "ptr", ctrl.Hwnd, "ptr", rc, "int") {
        pw := NumGet(rc, 8, "int")
        ph := NumGet(rc, 12, "int")
        if (pw > 0 && ph > 0)
            return true
    }
    scale := A_ScreenDPI / 96.0
    ctrl.GetPos(, , &lw, &lh)
    pw := Max(16, Round(lw * scale))
    ph := Max(16, Round(lh * scale))
    return true
}

UI_LoadIconHBitmap(filePath, dstW, dstH) {
    if (!UI_InitGdip() || dstW <= 0 || dstH <= 0)
        return 0

    pSrc := 0, pDst := 0, pGfx := 0, pAttr := 0, hbm := 0
    try {
        if (DllCall("gdiplus\GdipCreateBitmapFromFile", "wstr", filePath, "ptr*", &pSrc, "int") != 0 || !pSrc)
            return 0
        srcW := 0, srcH := 0
        DllCall("gdiplus\GdipGetImageWidth", "ptr", pSrc, "uint*", &srcW, "int")
        DllCall("gdiplus\GdipGetImageHeight", "ptr", pSrc, "uint*", &srcH, "int")
        if (srcW <= 0 || srcH <= 0)
            return 0

        if (DllCall("gdiplus\GdipCreateBitmapFromScan0", "int", dstW, "int", dstH, "int", 0, "int", 0x26200A, "ptr", 0, "ptr*", &pDst, "int") != 0 || !pDst)
            return 0
        if (DllCall("gdiplus\GdipGetImageGraphicsContext", "ptr", pDst, "ptr*", &pGfx, "int") != 0 || !pGfx)
            return 0

        DllCall("gdiplus\GdipSetInterpolationMode", "ptr", pGfx, "int", 7, "int")
        DllCall("gdiplus\GdipSetPixelOffsetMode",   "ptr", pGfx, "int", 4, "int")
        DllCall("gdiplus\GdipSetSmoothingMode",     "ptr", pGfx, "int", 4, "int")
        DllCall("gdiplus\GdipGraphicsClear",        "ptr", pGfx, "uint", 0xFF111827, "int")

        DllCall("gdiplus\GdipCreateImageAttributes", "ptr*", &pAttr, "int")
        if (pAttr)
            DllCall("gdiplus\GdipSetImageAttributesWrapMode", "ptr", pAttr, "int", 3, "uint", 0, "int", 0, "int")

        DllCall("gdiplus\GdipDrawImageRectRectI",
            "ptr", pGfx, "ptr", pSrc,
            "int", 0, "int", 0, "int", dstW, "int", dstH,
            "int", 0, "int", 0, "int", srcW, "int", srcH,
            "int", 2, "ptr", pAttr, "ptr", 0, "ptr", 0, "int")

        DllCall("gdiplus\GdipCreateHBITMAPFromBitmap", "ptr", pDst, "ptr*", &hbm, "uint", 0xFF111827, "int")
    } finally {
        if (pAttr)
            DllCall("gdiplus\GdipDisposeImageAttributes", "ptr", pAttr)
        if (pGfx)
            DllCall("gdiplus\GdipDeleteGraphics", "ptr", pGfx)
        if (pDst)
            DllCall("gdiplus\GdipDisposeImage", "ptr", pDst)
        if (pSrc)
            DllCall("gdiplus\GdipDisposeImage", "ptr", pSrc)
    }
    return hbm
}

UI_SetPictureIcon(picCtrl, filePath) {
    UI_GetCtrlPhysSize(picCtrl, &pw, &ph)
    hbm := UI_LoadIconHBitmap(filePath, pw, ph)
    if (hbm) {
        try {
            picCtrl.Value := "HBITMAP:" hbm
            return true
        } catch {
            try DllCall("gdi32\DeleteObject", "ptr", hbm)
        }
    }
    try {
        picCtrl.Value := "*w" pw " *h" ph " " filePath
        return true
    } catch {
        return false
    }
}

UI_FindIconFile(names*) {
    iconDir := A_ScriptDir "\icons"
    if !DirExist(iconDir)
        return ""
    for name in names {
        for ext in ["png", "jpg", "jpeg", "ico", "bmp"] {
            path := iconDir "\" name "." ext
            if FileExist(path)
                return path
        }
    }
    return ""
}

UI_SaveIconRectBMP(pixels, bw, bh, x1, y1, x2, y2, outPath) {
    if (!IsObject(pixels) || bw <= 0 || bh <= 0)
        return false
    x1 := Max(0, Min(bw - 1, Round(x1)))
    y1 := Max(0, Min(bh - 1, Round(y1)))
    x2 := Max(x1, Min(bw - 1, Round(x2)))
    y2 := Max(y1, Min(bh - 1, Round(y2)))

    imgW := x2 - x1 + 1
    imgH := y2 - y1 + 1
    if (imgW < 12 || imgH < 12)
        return false

    dir := SubStr(outPath, 1, InStr(outPath, "\", , -1) - 1)
    if (dir != "" && !DirExist(dir))
        try DirCreate(dir)

    rowStride := ((imgW * 3 + 3) // 4) * 4
    imgSize := rowStride * imgH
    fileSize := 54 + imgSize
    buf := Buffer(fileSize, 0)

    NumPut("ushort", 0x4D42, "uint", fileSize, "uint", 0, "uint", 54, buf, 0)
    NumPut("uint", 40, "int", imgW, "int", imgH, "ushort", 1, "ushort", 24, "uint", 0, "uint", imgSize, buf, 14)

    Loop imgH {
        dstRow := A_Index - 1
        srcY := y2 - dstRow
        rowOff := 54 + dstRow * rowStride
        Loop imgW {
            col := A_Index - 1
            srcX := x1 + col
            sOff := (srcY * bw + srcX) * 4
            dOff := rowOff + col * 3
            NumPut("uchar", NumGet(pixels, sOff, "uchar"),
                   "uchar", NumGet(pixels, sOff + 1, "uchar"),
                   "uchar", NumGet(pixels, sOff + 2, "uchar"), buf, dOff)
        }
    }

    try {
        f := FileOpen(outPath, "w")
        f.RawWrite(buf, fileSize)
        f.Close()
        return true
    } catch {
        return false
    }
}

UI_SaveIconBMP(pixels, bw, bh, centerX, centerY, halfSize, outPath) {
    return UI_SaveIconRectBMP(pixels, bw, bh, centerX - halfSize, centerY - halfSize, centerX + halfSize, centerY + halfSize, outPath)
}

UI_RefreshSpellIcons() {
    global Spells, SpellCtrls, HeaderOrbCtrls
    for sp in Spells {
        sc := SpellCtrls[sp.id]
        path := UI_FindIconFile(sp.id, sp.gameKey)
        if (path != "" && UI_SetPictureIcon(sc.pic, path)) {
            sc.pic.Visible := true
            sc.fallback.Visible := false
            continue
        }
        sc.pic.Visible := false
        sc.fallback.Visible := true
    }
    for orb in HeaderOrbCtrls {
        path := UI_FindIconFile(orb.name, orb.key)
        if (path != "" && UI_SetPictureIcon(orb.pic, path)) {
            orb.pic.Visible := true
            orb.fallback.Visible := false
            continue
        }
        orb.pic.Visible := false
        orb.fallback.Visible := true
    }
}

FormatKeyDisplay(rawKey) {
    rk := Trim(rawKey)
    if (rk = "" || rk = "None" || rk = "Нет" || rk = "Пусто")
        return "—"
    mods := ""
    base := rk
    if RegExMatch(rk, "^([\^!+#]*)(.+)$", &m) {
        mods := m[1], base := Trim(m[2])
    }
    pref := ""
    if InStr(mods, "^")
        pref .= "Ctrl+"
    if InStr(mods, "!")
        pref .= "Alt+"
    if InStr(mods, "+")
        pref .= "Shift+"
    if InStr(mods, "#")
        pref .= "Win+"
    if (StrLen(base) = 1)
        base := StrUpper(base)
    return pref base
}

class DarkButton {
    __New(guiObj, x, y, w, h, label, bgHex := "1E293B", fgHex := "F1F5F9", borderHex := "334155", hoverHex := "2A3A54", fontOpts := "s8.5 Bold") {
        this.bgHex := bgHex
        this.fgHex := fgHex
        this.borderHex := borderHex
        this.hoverHex := hoverHex
        this._enabled := true
        this._hovered := false
        this._text := label
        this._callbacks := []

        this.border := guiObj.AddText("x" x " y" y " w" w " h" h " Background" borderHex " +0x4000000 Disabled")
        guiObj.SetFont(fontOpts, "Segoe UI")
        this.face := guiObj.AddText("x" (x + 1) " y" (y + 1) " w" (w - 2) " h" (h - 2) " Center 0x200 Background" bgHex " c" fgHex, label)
        guiObj.SetFont("s8.5 Norm", "Segoe UI")
        this.face.OnEvent("Click", this._OnClick.Bind(this))
        this.Hwnd := this.face.Hwnd
        UI_RegisterHover(this.Hwnd, this)
    }

    Text {
        get => this._text
        set {
            this._text := value
            this.face.Value := value
        }
    }

    Enabled {
        get => this._enabled
        set {
            this._enabled := !!value
            if (!this._enabled)
                this._hovered := false
            this._Refresh()
        }
    }

    SetStyle(bgHex, fgHex, borderHex, hoverHex := "") {
        this.bgHex := bgHex
        this.fgHex := fgHex
        this.borderHex := borderHex
        this.hoverHex := (hoverHex != "") ? hoverHex : bgHex
        this._Refresh()
    }

    SetHover(state) {
        if (!this._enabled)
            state := false
        if (this._hovered = state)
            return
        this._hovered := state
        this._Refresh()
    }

    OnEvent(evName, fn) {
        if (evName = "Click")
            this._callbacks.Push(fn)
    }

    _OnClick(*) {
        if (!this._enabled)
            return
        for fn in this._callbacks
            fn.Call(this)
    }

    _Refresh() {
        if (!this._enabled) {
            this.border.Opt("Background1C2536")
            this.face.Opt("Background111724 c475569")
        } else {
            bg := this._hovered ? this.hoverHex : this.bgHex
            this.border.Opt("Background" this.borderHex)
            this.face.Opt("Background" bg " c" this.fgHex)
        }
        this.border.Redraw()
        this.face.Redraw()
    }
}

class DarkCheck {
    __New(guiObj, x, y, w, label, checked := false, surfaceHex := "151C2A", accentHex := "38BDF8") {
        this._value := checked ? 1 : 0
        this._enabled := true
        this._hovered := false
        this.surfaceHex := surfaceHex
        this.accentHex := accentHex
        this._callbacks := []

        this.boxBorder := guiObj.AddText("x" x " y" (y + 1) " w16 h16 Background334155 +0x4000000 Disabled")
        guiObj.SetFont("s8.5 Bold", "Segoe UI")
        this.box := guiObj.AddText("x" (x + 1) " y" (y + 2) " w14 h14 Center 0x200 Background0E1420 c09101D", "")
        guiObj.SetFont("s8.5 Norm", "Segoe UI")
        this.lbl := guiObj.AddText("x" (x + 22) " y" y " w" Max(20, w - 22) " h18 0x200 Background" surfaceHex " cE2E8F0", label)

        this.box.OnEvent("Click", this._Toggle.Bind(this))
this.box.OnEvent("DoubleClick", this._Toggle.Bind(this))
this.lbl.OnEvent("Click", this._Toggle.Bind(this))
this.lbl.OnEvent("DoubleClick", this._Toggle.Bind(this))
        UI_RegisterHover(this.box.Hwnd, this)
        UI_RegisterHover(this.lbl.Hwnd, this)
        this._Refresh()
    }

    Value {
        get => this._value
        set {
            this._value := value ? 1 : 0
            this._Refresh()
        }
    }

    Enabled {
        get => this._enabled
        set {
            this._enabled := !!value
            if (!this._enabled)
                this._hovered := false
            this._Refresh()
        }
    }

    SetHover(state) {
        if (!this._enabled)
            state := false
        if (this._hovered = state)
            return
        this._hovered := state
        this._Refresh()
    }

    OnEvent(evName, fn) {
        if (evName = "Click")
            this._callbacks.Push(fn)
    }

    _Toggle(*) {
        if (!this._enabled)
            return
        this._value := this._value ? 0 : 1
        this._Refresh()
        for fn in this._callbacks
            fn.Call(this)
    }

    _Refresh() {
        if (!this._enabled) {
            this.boxBorder.Opt("Background1E293B")
            this.box.Opt("Background" (this._value ? "2A3B52" : "0D121D") " c64748B")
            this.box.Value := this._value ? "✓" : ""
            this.lbl.Opt("c52627A")
        } else if (this._value) {
            this.boxBorder.Opt("Background" this.accentHex)
            this.box.Opt("Background" this.accentHex " c09101D")
            this.box.Value := "✓"
            this.lbl.Opt("c" (this._hovered ? "FFFFFF" : "F1F5F9"))
        } else {
            this.boxBorder.Opt("Background" (this._hovered ? this.accentHex : "3B4C66"))
            this.box.Opt("Background0E1420 c09101D")
            this.box.Value := ""
            this.lbl.Opt("c" (this._hovered ? "F1F5F9" : "CBD5E1"))
        }
        this.boxBorder.Redraw()
        this.box.Redraw()
        this.lbl.Redraw()
    }
}

class DarkRadio {
    __New(guiObj, x, y, w, label, groupArr, checked := false, surfaceHex := "151C2A", accentHex := "38BDF8") {
        this._value := checked ? 1 : 0
        this._enabled := true
        this._hovered := false
        this.group := groupArr
        this.surfaceHex := surfaceHex
        this.accentHex := accentHex
        this._callbacks := []
        groupArr.Push(this)

        this.boxBorder := guiObj.AddText("x" x " y" (y + 1) " w16 h16 Background334155 +0x4000000 Disabled")
        guiObj.SetFont("s9 Bold", "Segoe UI")
        this.box := guiObj.AddText("x" (x + 1) " y" (y + 2) " w14 h14 Center 0x200 Background0E1420 c" accentHex, "")
        guiObj.SetFont("s8.5 Norm", "Segoe UI")
        this.lbl := guiObj.AddText("x" (x + 22) " y" y " w" Max(20, w - 22) " h18 0x200 Background" surfaceHex " cE2E8F0", label)

        this.box.OnEvent("Click", this._Select.Bind(this))
this.box.OnEvent("DoubleClick", this._Select.Bind(this))
this.lbl.OnEvent("Click", this._Select.Bind(this))
this.lbl.OnEvent("DoubleClick", this._Select.Bind(this))
        UI_RegisterHover(this.box.Hwnd, this)
        UI_RegisterHover(this.lbl.Hwnd, this)
        this._Refresh()
    }

    Value {
        get => this._value
        set {
            this._value := value ? 1 : 0
            if (this._value) {
                for peer in this.group {
                    if (peer != this && peer._value) {
                        peer._value := 0
                        peer._Refresh()
                    }
                }
            }
            this._Refresh()
        }
    }

    Enabled {
        get => this._enabled
        set {
            this._enabled := !!value
            if (!this._enabled)
                this._hovered := false
            this._Refresh()
        }
    }

    SetHover(state) {
        if (!this._enabled)
            state := false
        if (this._hovered = state)
            return
        this._hovered := state
        this._Refresh()
    }

    OnEvent(evName, fn) {
        if (evName = "Click")
            this._callbacks.Push(fn)
    }

    _Select(*) {
        if (!this._enabled)
            return
        this.Value := 1
        for fn in this._callbacks
            fn.Call(this)
    }

    _Refresh() {
        if (!this._enabled) {
            this.boxBorder.Opt("Background1E293B")
            this.box.Opt("Background0D121D c475569")
            this.box.Value := this._value ? "●" : ""
            this.lbl.Opt("c52627A")
        } else if (this._value) {
            this.boxBorder.Opt("Background" this.accentHex)
            this.box.Opt("Background12253A c" this.accentHex)
            this.box.Value := "●"
            this.lbl.Opt("cF1F5F9")
        } else {
            this.boxBorder.Opt("Background" (this._hovered ? this.accentHex : "3B4C66"))
            this.box.Opt("Background0E1420 c" this.accentHex)
            this.box.Value := ""
            this.lbl.Opt("c" (this._hovered ? "F1F5F9" : "CBD5E1"))
        }
        this.boxBorder.Redraw()
        this.box.Redraw()
        this.lbl.Redraw()
    }
}

class DarkKeyBox {
    __New(guiObj, x, y, w, h, initKey := "", accentHex := "38BDF8") {
        this._rawKey := Trim(initKey)
        this._enabled := true
        this._hovered := false
        this._capturing := false
        this.accentHex := accentHex

        this.border := guiObj.AddText("x" x " y" y " w" w " h" h " Background334155 +0x4000000 Disabled")
        guiObj.SetFont("s8.5 Bold", "Segoe UI")
        this.face := guiObj.AddText("x" (x + 1) " y" (y + 1) " w" (w - 2) " h" (h - 2) " Center 0x200 Background0E1420 cF8FAFC", FormatKeyDisplay(this._rawKey))
        guiObj.SetFont("s8.5 Norm", "Segoe UI")
        this.face.OnEvent("Click", this._OnClick.Bind(this))
        UI_RegisterHover(this.face.Hwnd, this)
        this._Refresh()
    }

    Value {
        get => this._rawKey
        set {
            this._rawKey := Trim(value)
            this.face.Value := FormatKeyDisplay(this._rawKey)
            this._Refresh()
        }
    }

    Enabled {
        get => this._enabled
        set {
            this._enabled := !!value
            if (!this._enabled)
                this._hovered := false
            this._Refresh()
        }
    }

    SetCapturing(state) {
        this._capturing := !!state
        this.face.Value := this._capturing ? "..." : FormatKeyDisplay(this._rawKey)
        this._Refresh()
    }

    SetHover(state) {
        if (!this._enabled)
            state := false
        if (this._hovered = state)
            return
        this._hovered := state
        this._Refresh()
    }

    _OnClick(*) {
        if (!this._enabled)
            return
        CaptureSpellKey(this)
    }

    _Refresh() {
        if (this._capturing) {
            this.border.Opt("Background" this.accentHex)
            this.face.Opt("Background102A43 c38BDF8")
        } else if (!this._enabled) {
            this.border.Opt("Background1C2536")
            this.face.Opt("Background0B101A c475569")
        } else {
            empty := (this._rawKey = "")
            this.border.Opt("Background" (this._hovered ? this.accentHex : "334155"))
            this.face.Opt("Background" (this._hovered ? "162033" : "0E1420") " c" (empty ? "475569" : "F8FAFC"))
        }
        this.border.Redraw()
        this.face.Redraw()
    }
}

class DarkNumberBox {
    __New(guiObj, x, y, w, h, initVal, minVal, maxVal, step := 1) {
        this.minVal := minVal
        this.maxVal := maxVal
        this.step := step
        this._enabled := true

        btnW := 16
        editW := w - (btnW * 2) - 2
        this.border := guiObj.AddText("x" x " y" y " w" w " h" h " Background334155 +0x4000000 Disabled")

        guiObj.SetFont("s9 Bold", "Segoe UI")
        this.btnMinus := guiObj.AddText("x" (x + 1) " y" (y + 1) " w" btnW " h" (h - 2) " Center 0x200 Background1B2436 c94A3B8", "−")
        guiObj.SetFont("s8.5 Bold", "Segoe UI")
        this.edit := guiObj.AddEdit("x" (x + 1 + btnW) " y" (y + 2) " w" editW " h" (h - 4) " Center Number -E0x200 Background0E1420 cF8FAFC", String(initVal))
        guiObj.SetFont("s9 Bold", "Segoe UI")
        this.btnPlus := guiObj.AddText("x" (x + 1 + btnW + editW) " y" (y + 1) " w" btnW " h" (h - 2) " Center 0x200 Background1B2436 c94A3B8", "+")
        guiObj.SetFont("s8.5 Norm", "Segoe UI")

        this.btnMinus.OnEvent("Click", this._Step.Bind(this, -this.step))
this.btnMinus.OnEvent("DoubleClick", this._Step.Bind(this, -this.step))
this.btnPlus.OnEvent("Click", this._Step.Bind(this, this.step))
this.btnPlus.OnEvent("DoubleClick", this._Step.Bind(this, this.step))
    }

    Value {
        get => this.edit.Value
        set => this.edit.Value := String(value)
    }

    Enabled {
        get => this._enabled
        set {
            this._enabled := !!value
            this.edit.Enabled := this._enabled
            if (!this._enabled) {
                this.border.Opt("Background1C2536")
                this.btnMinus.Opt("Background111724 c334155")
                this.btnPlus.Opt("Background111724 c334155")
            } else {
                this.border.Opt("Background334155")
                this.btnMinus.Opt("Background1B2436 cCBD5E1")
                this.btnPlus.Opt("Background1B2436 cCBD5E1")
            }
            this.border.Redraw(), this.btnMinus.Redraw(), this.btnPlus.Redraw()
        }
    }

    _Step(delta, *) {
        if (!this._enabled)
            return
        cur := ParseInt(this.edit.Value, this.minVal, this.minVal, this.maxVal)
        this.edit.Value := String(Max(this.minVal, Min(this.maxVal, cur + delta)))
    }
}

; Инициализация тёмной темы Windows перед созданием окон
UI_InitDarkMode()

; === ГЛАВНОЕ ОКНО MYKAELKEY 3.2 (INVOKER OBSIDIAN — 2 КОЛОНКИ, 840x640) ===
MainGui := Gui("-MaximizeBox", "MyKaelKey " AppVersion)
MainGui.BackColor := UI_BG
MainGui.SetFont("s8.5", "Segoe UI")
UI_ApplyDarkWindow(MainGui)

EditableCtrls := []
SpellCtrls := Map()
ItemCtrls := Map()

; --- ШАПКА ---
MainGui.AddText("x0 y0 w840 h46 Background" UI_HEADER " +0x4000000 Disabled")
HeaderOrbCtrls := []
for orbDef in [{x: 14, name: "Quas", key: "q", bg: "0E3A5E", fg: "38BDF8"}, {x: 40, name: "Wex", key: "w", bg: "3B1C5A", fg: "C084FC"}, {x: 66, name: "Exort", key: "e", bg: "5C310C", fg: "F59E0B"}] {
    UI_AddFrameBorder(MainGui, orbDef.x, 12, 22, 22, orbDef.fg)
    MainGui.SetFont("s8.5 Bold", "Segoe UI")
    orbFb := MainGui.AddText("x" (orbDef.x + 1) " y13 w20 h20 Center 0x200 Background" orbDef.bg " c" orbDef.fg, StrUpper(orbDef.key))
    orbPic := MainGui.AddPicture("x" (orbDef.x + 1) " y13 w20 h20 Hidden")
    HeaderOrbCtrls.Push({name: orbDef.name, key: orbDef.key, pic: orbPic, fallback: orbFb})
}

MainGui.SetFont("s11 Bold", "Segoe UI")
MainGui.AddText("x98 y6 w220 h20 Background" UI_HEADER " cF8FAFC", "MYKAELKEY " AppVersion)
MainGui.SetFont("s7.5 Norm", "Segoe UI")
MainGui.AddText("x98 y26 w380 h15 Background" UI_HEADER " c64748B", "Invoker Macro Engine  •  FIFO / Turbo-FIFO  •  SpellVision v3.2")

CtrlHeaderBadgeBrd := MainGui.AddText("x666 y11 w160 h24 Background334155 +0x4000000 Disabled")
MainGui.SetFont("s8.5 Bold", "Segoe UI")
CtrlHeaderBadge := MainGui.AddText("x667 y12 w158 h22 Center 0x200 Background1E293B c94A3B8", "●  ОСТАНОВЛЕН")
MainGui.SetFont("s8.5 Norm", "Segoe UI")

MainGui.AddText("x0 y46 w280 h2 Background" UI_QUAS " +0x4000000 Disabled")
MainGui.AddText("x280 y46 w280 h2 Background" UI_WEX " +0x4000000 Disabled")
MainGui.AddText("x560 y46 w280 h2 Background" UI_EXORT " +0x4000000 Disabled")

; --- ЛЕВАЯ КОЛОНКА: КАРТОЧКА 1 — 10 ЗАКЛИНАНИЙ ---
UI_AddCard(MainGui, 12, 58, 432, 384, "ЗАКЛИНАНИЯ  (FIFO / АВТО-СТОЙКА / QUICKCAST)", UI_EXORT)

for idx, sp in Spells {
    rowY := 90 + (idx - 1) * 30
    UI_AddFrameBorder(MainGui, 20, rowY - 2, 26, 26, sp.color)
    MainGui.SetFont("s8 Bold", "Segoe UI")
    fbCtrl := MainGui.AddText("x21 y" (rowY - 1) " w24 h24 Center 0x200 Background111827 c" sp.color, StrUpper(sp.gameKey))
    picCtrl := MainGui.AddPicture("x21 y" (rowY - 1) " w24 h24 Hidden")

    MainGui.SetFont("s8.5 Norm", "Segoe UI")
    MainGui.AddText("x54 y" (rowY + 1) " w98 h20 0x200 Background" UI_CARD " cF1F5F9", sp.name)

    MainGui.SetFont("s7.5 Bold", "Consolas")
    MainGui.AddText("x154 y" (rowY + 3) " w36 h16 Center 0x200 Background1E293B c94A3B8", StrUpper(sp.combo))
    MainGui.SetFont("s8.5 Norm", "Segoe UI")

    hkCtrl := DarkKeyBox(MainGui, 196, rowY, 56, 22, sp.defKey, sp.color)
    ddlCtrl := UI_AddDarkDDL(MainGui, "x258 y" rowY " w174", ActionList)
    try ddlCtrl.Choose(sp.defAct)

    SpellCtrls[sp.id] := {hk: hkCtrl, ddl: ddlCtrl, pic: picCtrl, fallback: fbCtrl}
    EditableCtrls.Push(hkCtrl, ddlCtrl)
}
MainGui.AddText("x24 y396 w408 h1 Background" UI_BORDER " +0x4000000 Disabled")
CtrlUseCtrl := DarkCheck(MainGui, 24, 410, 118, "Ctrl + Hotkey", false, UI_CARD, UI_EXORT)
CtrlRecordMode := DarkCheck(MainGui, 148, 410, 140, "Record mode (слоты)", true, UI_CARD, UI_QUAS)
CtrlTurboFIFO := DarkCheck(MainGui, 294, 410, 140, "Turbo-FIFO (шары)", false, UI_CARD, UI_WEX)
CtrlTurboFIFO.OnEvent("Click", OnTurboFIFOClick)
EditableCtrls.Push(CtrlUseCtrl, CtrlRecordMode)

; --- ЛЕВАЯ КОЛОНКА: КАРТОЧКА 5 — ОПЦИИ И СПРАВКА ---
UI_AddCard(MainGui, 12, 452, 432, 112, "ОПЦИИ И ГОРЯЧИЕ КЛАВИШИ", UI_QUAS)

CtrlIgnoreWin := DarkCheck(MainGui, 24, 484, 118, "Везде (F8)", false, UI_CARD, UI_QUAS)
CtrlShowTips := DarkCheck(MainGui, 152, 484, 116, "Подсказки", true, UI_CARD, UI_QUAS)
CtrlHudEnabled := DarkCheck(MainGui, 278, 484, 150, "HUD-бейдж [ЧАТ]", true, UI_CARD, UI_QUAS)
CtrlHudEnabled.OnEvent("Click", OnHudEnabledClick)
EditableCtrls.Push(CtrlIgnoreWin, CtrlShowTips)

MainGui.AddText("x24 y512 w408 h1 Background" UI_BORDER " +0x4000000 Disabled")
MainGui.SetFont("s7.5 Norm", "Segoe UI")
MainGui.AddText("x24 y520 w408 h16 Background" UI_CARD " c94A3B8", "F2: Бинд форжей   •   F3: Слот 2 (Smart-ХП)   •   F4: Alacrity   •   F5: Портрет")
MainGui.AddText("x24 y538 w408 h16 Background" UI_CARD " c64748B", "F6: КД Invoke   •   F7: Сброс памяти   •   F9: Слоты (1/2)   •   F12: Пауза")
MainGui.SetFont("s8.5 Norm", "Segoe UI")

; --- ПРАВАЯ КОЛОНКА: КАРТОЧКА 2 — ИНВЕНТАРЬ WC3 ---
UI_AddCard(MainGui, 456, 58, 372, 124, "ИНВЕНТАРЬ WC3 — POSTMESSAGE (0 МС)", UI_QUAS)

for idx, it in ItemSlots {
    col := Mod(idx - 1, 2)
    row := (idx - 1) // 2
    baseX := (col = 0) ? 468 : 648
    rowY := 90 + row * 28

    MainGui.SetFont("s8 Bold", "Consolas")
    MainGui.AddText("x" baseX " y" (rowY + 2) " w24 h18 Center 0x200 Background1E293B c38BDF8", it.short)
    MainGui.SetFont("s8.5 Norm", "Segoe UI")

    itBtn := DarkButton(MainGui, baseX + 28, rowY, 114, 22, it.defKey != "" ? it.defKey : "Пусто", UI_INPUT, it.defKey != "" ? UI_TEXT : UI_DIM, UI_INPUT_BRD, "162033", "s8.5 Bold")
    itClr := DarkButton(MainGui, baseX + 145, rowY, 22, 22, "×", "1B2436", "94A3B8", UI_INPUT_BRD, "3F1D2B", "s9 Bold")

    itBtn.OnEvent("Click", CaptureItemKey.Bind(it.id))
    itClr.OnEvent("Click", ClearItemSlot.Bind(it.id))

    ItemCtrls[it.id] := {btn: itBtn, clr: itClr}
    EditableCtrls.Push(itBtn, itClr)
}

; --- ПРАВАЯ КОЛОНКА: КАРТОЧКА 3 — СФЕРЫ, СТОЙКА И ТАЙМИНГИ ---
UI_AddCard(MainGui, 456, 192, 372, 176, "СФЕРЫ, АВТО-СТОЙКА И ТАЙМИНГИ", UI_WEX)

MainGui.SetFont("s8 Bold", "Segoe UI")
MainGui.AddText("x468 y227 w32 h16 Background" UI_CARD " c38BDF8", "QQQ")
CtrlQQQ := DarkKeyBox(MainGui, 502, 224, 72, 22, "", UI_QUAS)
MainGui.AddText("x584 y227 w36 h16 Background" UI_CARD " cC084FC", "WWW")
CtrlWWW := DarkKeyBox(MainGui, 622, 224, 72, 22, "", UI_WEX)
MainGui.AddText("x704 y227 w28 h16 Background" UI_CARD " cF59E0B", "EEE")
CtrlEEE := DarkKeyBox(MainGui, 734, 224, 72, 22, "", UI_EXORT)
MainGui.SetFont("s8.5 Norm", "Segoe UI")
EditableCtrls.Push(CtrlQQQ, CtrlWWW, CtrlEEE)

MainGui.AddText("x468 y257 w46 h16 Background" UI_CARD " c94A3B8", "Стойка:")
CtrlStance := UI_AddDarkDDL(MainGui, "x516 y254 w100", StanceList)
try CtrlStance.Choose("3 Exort")
CtrlStance.OnEvent("Change", OnStanceChange)

MainGui.AddText("x626 y257 w44 h16 Background" UI_CARD " c94A3B8", "Ввод:")
SendModeGroup := []
CtrlModeEvent := DarkRadio(MainGui, 672, 256, 66, "Event", SendModeGroup, true, UI_CARD, UI_WEX)
CtrlModeInput := DarkRadio(MainGui, 742, 256, 66, "Input", SendModeGroup, false, UI_CARD, UI_WEX)

MainGui.AddText("x468 y287 w36 h16 Background" UI_CARD " c94A3B8", "Delay")
CtrlSkillsDelay := DarkNumberBox(MainGui, 506, 284, 68, 22, 15, 0, 200, 5)
MainGui.AddText("x584 y287 w30 h16 Background" UI_CARD " c94A3B8", "Hold")
CtrlPressDuration := DarkNumberBox(MainGui, 616, 284, 68, 22, 20, 0, 100, 5)
MainGui.AddText("x694 y287 w46 h16 Background" UI_CARD " c94A3B8", "Release")
CtrlReleaseDelay := DarkNumberBox(MainGui, 742, 284, 74, 22, DefaultReleaseDelayMs, 0, 500, 10)

MainGui.AddText("x468 y315 w40 h16 Background" UI_CARD " c94A3B8", "Слоты")
CtrlRecordNum := DarkNumberBox(MainGui, 510, 312, 58, 22, 2, 1, 2, 1)
MainGui.AddText("x582 y315 w44 h16 Background" UI_CARD " c94A3B8", "КД (F6)")
CtrlInvokeCD := DarkNumberBox(MainGui, 628, 312, 66, 22, 0, 0, 30, 1)

CtrlLCtrlTap := DarkCheck(MainGui, 468, 342, 174, "LCtrl: Tap-only (Ctrl+1..9)", false, UI_CARD, UI_WEX)
CtrlReOrderNoCD := DarkCheck(MainGui, 646, 342, 172, "6.85+ Re-order (S2)", false, UI_CARD, UI_WEX)
CtrlReOrderNoCD.OnEvent("Click", OnReOrderNoCDClick)
EditableCtrls.Push(CtrlSkillsDelay, CtrlPressDuration, CtrlReleaseDelay, CtrlRecordNum, CtrlInvokeCD, CtrlModeEvent, CtrlModeInput, CtrlLCtrlTap)

; --- ПРАВАЯ КОЛОНКА: КАРТОЧКА 4 — ALACRITY, ФОРЖИ И SPELLVISION v3 ---
UI_AddCard(MainGui, 456, 378, 372, 186, "ALACRITY, ФОРЖИ И SPELLVISION v3", "10B981")

CtrlSelfAlacrity := DarkCheck(MainGui, 468, 410, 212, "Alacrity на себя (F4 | Alt+Z)", true, UI_CARD, "E879F9")
CtrlSelfAlacrity.OnEvent("Click", OnSelfAlacrityClick)
CtrlPortraitInfo := MainGui.AddText("x682 y411 w134 h16 Right Background" UI_CARD " c94A3B8", "F5: 3.2% / 5.5%")

MainGui.AddText("x468 y440 w44 h16 Background" UI_CARD " c94A3B8", "Форжи:")
CtrlForgeGroup := UI_AddDarkDDL(MainGui, "x514 y437 w54", ForgeGroupList)
try CtrlForgeGroup.Choose("2")
CtrlForgeGroup.OnEvent("Change", OnForgeGroupChange)

MainGui.AddText("x576 y440 w26 h16 Background" UI_CARD " c94A3B8", "Все:")
CtrlAllGroup := UI_AddDarkDDL(MainGui, "x604 y437 w60", ForgeGroupList)
try CtrlAllGroup.Choose("Выкл")
CtrlAllGroup.OnEvent("Change", OnAllGroupChange)

MainGui.AddText("x674 y440 w26 h16 Background" UI_CARD " c94A3B8", "Зад:")
CtrlForgeDelay := DarkNumberBox(MainGui, 702, 437, 78, 22, 320, 100, 1000, 10)
MainGui.SetFont("s7.5 Norm", "Segoe UI")
MainGui.AddText("x784 y441 w32 h15 Right Background" UI_CARD " c64748B", "мс")
MainGui.SetFont("s8.5 Norm", "Segoe UI")
EditableCtrls.Push(CtrlForgeGroup, CtrlAllGroup, CtrlForgeDelay)

MainGui.AddText("x468 y468 w44 h16 Background" UI_CARD " c94A3B8", "После:")
CtrlForgePost := UI_AddDarkDDL(MainGui, "x514 y465 w104", ForgePostList)
try CtrlForgePost.Choose("Герой (F1)")
CtrlForgePost.OnEvent("Change", OnForgePostChange)

MainGui.SetFont("s7.5 Norm", "Segoe UI")
CtrlSlot2Info := MainGui.AddText("x624 y468 w192 h16 Right Background" UI_CARD " c94A3B8", "F3: 44.0%/85.5% | Smart: выкл")
MainGui.SetFont("s8.5 Norm", "Segoe UI")

MainGui.AddText("x468 y494 w348 h1 Background" UI_BORDER " +0x4000000 Disabled")

CtrlVisionEnabled := DarkCheck(MainGui, 468, 504, 154, "Vision v3 (7x7 BitBlt)", true, UI_CARD, "10B981")
CtrlVisionPassthrough := DarkCheck(MainGui, 628, 504, 188, "Авто-пропуск (шоп/кур.)", true, UI_CARD, "10B981")
CtrlVisionEnabled.OnEvent("Click", OnVisionEnabledClick)
CtrlVisionPassthrough.OnEvent("Click", OnVisionPassthroughClick)

MainGui.SetFont("s8 Bold", "Segoe UI")
CtrlVisionInfo := MainGui.AddText("x468 y532 w152 h16 Background" UI_CARD " c38BDF8", "Иконки: 0/10  |  R: —")
MainGui.SetFont("s7.5 Norm", "Segoe UI")
MainGui.AddText("x622 y533 w194 h16 Right Background" UI_CARD " c64748B", "Ctrl+Shift: 1(S1) 2(S2) 5(R) 3/4")
MainGui.SetFont("s8.5 Norm", "Segoe UI")

; --- НИЖНЯЯ ПАНЕЛЬ (ФУТЕР) ---
MainGui.AddText("x0 y574 w840 h1 Background" UI_BORDER " +0x4000000 Disabled")
MainGui.AddText("x0 y575 w840 h65 Background" UI_HEADER " +0x4000000 Disabled")

MainGui.SetFont("s8 Norm", "Segoe UI")
CtrlStatus := MainGui.AddText("x14 y581 w812 h16 Background" UI_HEADER " c94A3B8", "Статус: Остановлен")
MainGui.SetFont("s8.5 Norm", "Segoe UI")

BtnStart := DarkButton(MainGui, 14,  602, 164, 30, "▶   START",              UI_GREEN, "FFFFFF", "10B981", UI_GREEN_HOV, "s9 Bold")
BtnHide  := DarkButton(MainGui, 188, 602, 130, 30, "Свернуть в трей",        UI_BTN,   UI_TEXT,  UI_INPUT_BRD, UI_BTN_HOV, "s8.5 Bold")
BtnTest  := DarkButton(MainGui, 328, 602, 166, 30, "Тест и песочница (60)",  "1A223A", "C7D2FE", "4F46E5", "273257", "s8.5 Bold")
BtnReset := DarkButton(MainGui, 504, 602, 166, 30, "По умолчанию",           UI_BTN,   UI_MUTED, UI_INPUT_BRD, UI_BTN_HOV, "s8.5 Bold")
BtnExit  := DarkButton(MainGui, 680, 602, 146, 30, "Выход",                  "281620", "FCA5A5", "7F1D1D", "451A25", "s8.5 Bold")
EditableCtrls.Push(BtnReset)

BtnStart.OnEvent("Click", ToggleRun)
BtnHide.OnEvent("Click", HideToTray)
BtnTest.OnEvent("Click", OpenTestWindow)
BtnReset.OnEvent("Click", ResetDefaults)
BtnExit.OnEvent("Click", ExitProgram)
MainGui.OnEvent("Close", ExitProgram)

; === НАСТРОЙКА МЕНЮ В ТРЕЕ ===
A_TrayMenu.Delete()
A_TrayMenu.Add("Показать окно", ShowMainGui)
A_TrayMenu.Add("Окно тестирования (60 тестов)", OpenTestWindow)
A_TrayMenu.Add("Start / Stop", ToggleRun)
A_TrayMenu.Add()
A_TrayMenu.Add("Выход", ExitProgram)
A_TrayMenu.Default := "Показать окно"

; Загружаем настройки и показываем окно
LoadSettings()
UpdateCalibrationLabels()
UpdateStatus()
UI_RefreshSpellIcons()
MainGui.Show("w840 h640")
; === [КОНЕЦ ЧАСТИ 1/4] ===
; === [ЧАСТЬ 2/4: НАЧАЛО] ===
; === УПРАВЛЕНИЕ ОКНОМ, ТРЕЕМ И HUD-БЕЙДЖЕМ ===
ShowMainGui(*) {
    MainGui.Show()
}

HideToTray(*) {
    CancelKeyCapture()
    MainGui.Hide()
    TrayTip("Программа свёрнута в трей. Двойной клик по иконке — открыть окно.", "MyKaelKey " AppVersion)
}

ExitProgram(*) {
    CancelKeyCapture()
    CloseTestWindow()
    StopRunning()
    DestroyHud()
    SaveSettings()
    UI_ShutdownGdip()
    ExitApp()
}

DestroyHud() {
    global HudGui, HudText, HudAccentBar
    global HudLastKey, HudLastX, HudLastY, HudLastVisible
    if IsObject(HudGui) {
        try HudGui.Destroy()
    }
    HudGui := ""
    HudText := ""
    HudAccentBar := ""
    HudLastKey := ""
    HudLastX := -99999
    HudLastY := -99999
    HudLastVisible := false
}

UpdateHud() {
    global HudGui, HudText, HudAccentBar, HudEnabled, IsRunning, ScriptPaused, ChatMode, DryRunSilent
    global HudLastKey, HudLastX, HudLastY, HudLastVisible
    if (DryRunSilent)
        return

    showBadge := (HudEnabled && IsRunning && (ChatMode || ScriptPaused) && IsGameActive())
    if (!showBadge) {
        if (HudLastVisible && IsObject(HudGui))
            try HudGui.Hide()
        HudLastVisible := false
        return
    }

    hwnd := WinActive("A")
    if (!hwnd)
        return
    try WinGetClientPos(&cx, &cy, &cw, &ch, "ahk_id " hwnd)
    catch
        return
    if (cw <= 0 || ch <= 0)
        return

    badgeLabel := ScriptPaused ? "MyKaelKey  •  ПАУЗА (F12)" : "MyKaelKey  •  ЧАТ (Esc / Enter)"
    accentColor := ScriptPaused ? "EF4444" : "38BDF8"
    stateKey := accentColor "|" badgeLabel

    if !IsObject(HudGui) {
        HudGui := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x20")
        HudGui.MarginX := 0
        HudGui.MarginY := 0
        HudGui.BackColor := "243047"
        HudGui.AddText("x1 y1 w234 h26 Background0F1522 +0x4000000 Disabled")
        HudAccentBar := HudGui.AddText("x1 y1 w4 h26 Background" accentColor " +0x4000000 Disabled")
        HudGui.SetFont("s8.5 Bold", "Segoe UI")
        HudText := HudGui.AddText("x10 y1 w222 h26 Center 0x200 Background0F1522 cF8FAFC", badgeLabel)
        try WinSetTransparent(238, HudGui)
        HudLastKey := stateKey
        HudLastVisible := false
    } else if (stateKey != HudLastKey) {
        HudAccentBar.Opt("Background" accentColor)
        HudAccentBar.Redraw()
        HudText.Value := badgeLabel
        HudLastKey := stateKey
    }

    ; Учитываем DPI-масштабирование (+DPIScale), чтобы бейдж был ровно по центру при 125–150% DPI
    hudPhysW := Round(236 * A_ScreenDPI / 96.0)
    posX := cx + (cw // 2) - (hudPhysW // 2)
    posY := cy + 8

    if (!HudLastVisible || posX != HudLastX || posY != HudLastY) {
        try HudGui.Show("x" posX " y" posY " w236 h28 NoActivate")
        HudLastX := posX
        HudLastY := posY
        HudLastVisible := true
    }
}

; === ЗАХВАТ КЛАВИШ ДЛЯ ЗАКЛИНАНИЙ, СФЕР И ИНВЕНТАРЯ ===
CondCapturing(*) => IsCapturingKey

ShouldRestoreItemAfterCapture(myGen, curGen) {
    return (myGen = curGen)
}

SetItemSlotKey(slotId, keyStr) {
    global ItemBindings, ItemCtrls, UI_INPUT, UI_TEXT, UI_DIM, UI_INPUT_BRD
    keyStr := Trim(keyStr)
    ItemBindings[slotId] := keyStr
    ItemCtrls[slotId].btn.Text := (keyStr = "" ? "Пусто" : keyStr)
    ItemCtrls[slotId].btn.SetStyle(UI_INPUT, keyStr != "" ? UI_TEXT : UI_DIM, UI_INPUT_BRD, "162033")
}

ClearItemSlot(slotId, *) {
    global IsRunning, IsCapturingKey, ItemCaptureGen
    if (IsRunning)
        return
    ItemCaptureGen += 1
    if (IsCapturingKey)
        CancelKeyCapture()
    SetItemSlotKey(slotId, "")
    SaveSettings()
}

CancelKeyCapture() {
    global IsCapturingKey, ActiveInputHook, CapturedMouseKey
    if (!IsCapturingKey)
        return
    CapturedMouseKey := ""
    if IsObject(ActiveInputHook) {
        try ActiveInputHook.Stop()
    }
}

FinishMouseCapture(btnName, *) {
    global IsCapturingKey, ActiveInputHook, CapturedMouseKey
    if (!IsCapturingKey)
        return
    CapturedMouseKey := btnName
    if IsObject(ActiveInputHook) {
        try ActiveInputHook.Stop()
    }
}

NormalizeCapturedKey(rawKey) {
    global SCToCanonical, RuToEn
    ek := Trim(rawKey)
    if (ek = "")
        return ""

    low := StrLower(ek)
    if (low = "lwin" || low = "rwin")
        return ""

    modAliases := Map(
        "lcontrol", "LCtrl", "lctrl", "LCtrl",
        "rcontrol", "RCtrl", "rctrl", "RCtrl",
        "lshift", "LShift",
        "rshift", "RShift",
        "lalt", "LAlt",
        "ralt", "RAlt",
        "space", "Space",
        "tab", "Tab",
        "capslock", "CapsLock",
        "xbutton1", "XButton1",
        "xbutton2", "XButton2",
        "mbutton", "MButton"
    )
    if modAliases.Has(low)
        return modAliases[low]

    if RuToEn.Has(low)
        return RuToEn[low]

    try {
        sc := GetKeySC(ek)
        if (sc > 0 && SCToCanonical.Has(sc))
            return SCToCanonical[sc]
    }

    if (StrLen(ek) = 1)
        return StrUpper(ek)

    return ek
}

; Захват клавиши (с поддержкой Ctrl/Alt/Shift + клавиша) для DarkKeyBox заклинаний и сфер
CaptureSpellKey(keyBox) {
    global IsRunning, IsCapturingKey, ActiveInputHook
    if (IsRunning)
        return
    if (IsCapturingKey) {
        CancelKeyCapture()
        return
    }

    IsCapturingKey := true
    keyBox.SetCapturing(true)
    ShowTip("Нажми клавишу (или Ctrl/Alt/Shift + клавишу)`nEsc — отмена | Del — очистить", 4000)

    endReason := ""
    endKey := ""
    hasCtrl := false, hasAlt := false, hasShift := false
    try {
        ActiveInputHook := InputHook("L0 T6")
        ActiveInputHook.VisibleText := false
        ActiveInputHook.VisibleNonText := false
        ActiveInputHook.KeyOpt("{All}", "ES")
        ActiveInputHook.KeyOpt("{LCtrl}{RCtrl}{LShift}{RShift}{LAlt}{RAlt}{LWin}{RWin}", "-ES")
        ActiveInputHook.Start()
        ActiveInputHook.Wait()
        endReason := ActiveInputHook.EndReason
        endKey := ActiveInputHook.EndKey
        hasCtrl  := GetKeyState("LCtrl", "P") || GetKeyState("RCtrl", "P")
        hasAlt   := GetKeyState("LAlt", "P")  || GetKeyState("RAlt", "P")
        hasShift := GetKeyState("LShift", "P") || GetKeyState("RShift", "P")
    } finally {
        ActiveInputHook := ""
        IsCapturingKey := false
        keyBox.SetCapturing(false)
    }

    if (endReason != "EndKey")
        return

    if (endKey = "Escape") {
        ShowTip("Отменено", 900)
        return
    }
    if (endKey = "Backspace" || endKey = "Delete") {
        keyBox.Value := ""
        SaveSettings()
        ShowTip("Клавиша очищена", 1000)
        return
    }

    picked := NormalizeCapturedKey(endKey)
    if (picked = "") {
        ShowTip("Эта клавиша не поддерживается", 1600)
        return
    }

    mods := (hasCtrl ? "^" : "") (hasAlt ? "!" : "") (hasShift ? "+" : "")
    storeKey := (StrLen(picked) = 1) ? StrLower(picked) : picked
    keyBox.Value := mods storeKey
    SaveSettings()
    ShowTip("Назначено: " FormatKeyDisplay(keyBox.Value), 1200)
}

CheckItemKeyConflict(slotId, candidateKey) {
    global Spells, SpellCtrls, ItemSlots, ItemBindings, CtrlQQQ, CtrlWWW, CtrlEEE
    global CtrlUseCtrl, CtrlForgeGroup, CtrlAllGroup, CtrlLCtrlTap, CtrlSelfAlacrity

    useCtrl := (CtrlUseCtrl.Value = 1)
    lctrlTap := (CtrlLCtrlTap.Value = 1)
    selfAlac := (CtrlSelfAlacrity.Value = 1)
    alacKey := Trim(SpellCtrls["Alacrity"].hk.Value)
    forgeGrp := ValidateGroup(CtrlForgeGroup.Text, "2")
    allGrp := ValidateGroup(CtrlAllGroup.Text, "Выкл")

    bindings := []
    for sp in Spells {
        raw := Trim(SpellCtrls[sp.id].hk.Value)
        if !IsEmptyKey(raw)
            bindings.Push({name: sp.name, rawKey: raw, applyUseCtrl: true})
    }
    for item in [{name: "QQQ", ctrl: CtrlQQQ}, {name: "WWW", ctrl: CtrlWWW}, {name: "EEE", ctrl: CtrlEEE}] {
        raw := Trim(item.ctrl.Value)
        if !IsEmptyKey(raw)
            bindings.Push({name: item.name, rawKey: raw, applyUseCtrl: true})
    }
    for it in ItemSlots {
        if (it.id = slotId)
            continue
        raw := Trim(ItemBindings[it.id])
        if !IsEmptyKey(raw)
            bindings.Push({name: it.name, rawKey: raw, applyUseCtrl: false})
    }
    bindings.Push({name: "Этот слот", rawKey: candidateKey, applyUseCtrl: false})

    errs := ValidateBindings(bindings, useCtrl, forgeGrp, allGrp, lctrlTap, selfAlac, alacKey)
    for err in errs {
        if InStr(err, "Этот слот")
            return err
    }
    return ""
}

CaptureItemKey(slotId, *) {
    global IsRunning, IsCapturingKey, ItemCaptureGen, ActiveInputHook, CapturedMouseKey
    global ItemCtrls, ItemBindings, CtrlLCtrlTap
    if (IsRunning)
        return
    if (IsCapturingKey) {
        CancelKeyCapture()
        return
    }

    ItemCaptureGen += 1
    myGen := ItemCaptureGen
    prevKey := ItemBindings[slotId]
    IsCapturingKey := true
    CapturedMouseKey := ""
    ItemCtrls[slotId].btn.Text := "Нажми..."
    ItemCtrls[slotId].btn.SetStyle("102A43", "38BDF8", "38BDF8", "102A43")
    ShowTip("Нажми любую клавишу (Space / LCtrl / CapsLock / букву / мышь)`nEsc — отмена | Del — очистить", 4500)

    HotIf(CondCapturing)
    try Hotkey("*XButton1", FinishMouseCapture.Bind("XButton1"), "On")
    try Hotkey("*XButton2", FinishMouseCapture.Bind("XButton2"), "On")
    try Hotkey("*MButton",  FinishMouseCapture.Bind("MButton"),  "On")
    HotIf()

    endReason := ""
    endKey := ""
    try {
        ActiveInputHook := InputHook("L0 T6")
        ActiveInputHook.VisibleText := false
        ActiveInputHook.VisibleNonText := false
        ActiveInputHook.KeyOpt("{All}", "ES")
        ActiveInputHook.Start()
        ActiveInputHook.Wait()
        endReason := ActiveInputHook.EndReason
        endKey := ActiveInputHook.EndKey
    } finally {
        HotIf(CondCapturing)
        try Hotkey("*XButton1", "Off")
        try Hotkey("*XButton2", "Off")
        try Hotkey("*MButton",  "Off")
        HotIf()
        ActiveInputHook := ""
        IsCapturingKey := false
    }

    ; Если пока ждали клавишу слот очистили («×») или нажали «По умолчанию», синхронизируем кнопку с актуальным состоянием
    if !ShouldRestoreItemAfterCapture(myGen, ItemCaptureGen) {
        SetItemSlotKey(slotId, ItemBindings[slotId])
        return
    }

    picked := ""
    if (CapturedMouseKey != "") {
        picked := CapturedMouseKey
    } else if (endReason = "EndKey") {
        if (endKey = "Escape") {
            SetItemSlotKey(slotId, prevKey)
            ShowTip("Отменено", 1000)
            return
        }
        if (endKey = "Backspace" || endKey = "Delete") {
            SetItemSlotKey(slotId, "")
            SaveSettings()
            ShowTip("Слот очищен", 1000)
            return
        }
        picked := NormalizeCapturedKey(endKey)
    } else {
        SetItemSlotKey(slotId, prevKey)
        return
    }

    if (picked = "") {
        SetItemSlotKey(slotId, prevKey)
        ShowTip("Эта клавиша не поддерживается", 1800)
        return
    }

    conflict := CheckItemKeyConflict(slotId, picked)
    if (conflict != "") {
        SetItemSlotKey(slotId, prevKey)
        ShowTip("Занято! " conflict, 3000)
        return
    }

    SetItemSlotKey(slotId, picked)
    SaveSettings()
    if (picked = "LCtrl" && CtrlLCtrlTap.Value = 0)
        ShowTip("Назначено: LCtrl (для Ctrl+1..9 и Ctrl+Shift+1..5 включи «LCtrl: Tap-only»)", 3000)
    else
        ShowTip("Назначено: " picked, 1200)
}

; === СОХРАНЕНИЕ И ЗАГРУЗКА НАСТРОЕК ===
ValidateGroup(val, defaultVal := "Выкл") {
    val := Trim(val)
    return (val = "Выкл" || RegExMatch(val, "^[1-9]$")) ? val : defaultVal
}

ValidateForgePost(val) {
    global ForgePostList
    val := Trim(val)
    return ArrayContains(ForgePostList, val) ? val : "Герой (F1)"
}

StanceTextToOrb(txt) {
    if (txt = "3 Quas")
        return "q"
    if (txt = "3 Wex")
        return "w"
    if (txt = "3 Exort")
        return "e"
    return ""
}

StanceOrbToText(orb) {
    if (orb = "q")
        return "3 Quas"
    if (orb = "w")
        return "3 Wex"
    if (orb = "e")
        return "3 Exort"
    return "Выкл"
}

IsValidSlot2Coords(rx, ry) {
    return (rx >= 0.25 && rx <= 0.70 && ry >= 0.72 && ry <= 0.99)
}

IsValidPortraitCoords(rx, ry) {
    return (rx >= 0.005 && rx <= 0.14 && ry >= 0.01 && ry <= 0.25)
}

; Синхронизирует рабочие глобальные переменные с UI сразу после LoadSettings / ResetDefaults
SyncGlobalsFromUI() {
    global UseRecordMode, UseTurboFIFO, PreferredStance, ReOrderNoCD, MaxSlots
    global CurrentSkillsDelay, CurrentPressDuration, CurrentReleaseDelay, DefaultReleaseDelayMs
    global InvokeCDMs, CurrentSendMode, LCtrlTapOnly, IgnoreWindowCheck, ShowTooltips, HudEnabled
    global SelfCastAlacrity, ForgeGroup, AllGroup, ForgePostSelect, CurrentForgeDelay
    global Vision_Enabled, Vision_AutoPassthrough
    global CtrlRecordMode, CtrlTurboFIFO, CtrlStance, CtrlReOrderNoCD, CtrlRecordNum
    global CtrlSkillsDelay, CtrlPressDuration, CtrlReleaseDelay, CtrlInvokeCD
    global CtrlModeEvent, CtrlLCtrlTap, CtrlIgnoreWin, CtrlShowTips, CtrlHudEnabled
    global CtrlSelfAlacrity, CtrlForgeGroup, CtrlAllGroup, CtrlForgePost, CtrlForgeDelay
    global CtrlVisionEnabled, CtrlVisionPassthrough

    UseRecordMode := (CtrlRecordMode.Value = 1)
    UseTurboFIFO := (CtrlTurboFIFO.Value = 1)
    PreferredStance := StanceTextToOrb(CtrlStance.Text)
    ReOrderNoCD := (CtrlReOrderNoCD.Value = 1)
    MaxSlots := ParseInt(CtrlRecordNum.Value, 2, 1, 2)
    CurrentSkillsDelay := ParseInt(CtrlSkillsDelay.Value, 15, 0, 200)
    CurrentPressDuration := ParseInt(CtrlPressDuration.Value, 20, 0, 100)
    CurrentReleaseDelay := ParseInt(CtrlReleaseDelay.Value, DefaultReleaseDelayMs, 0, 500)
    InvokeCDMs := ParseInt(CtrlInvokeCD.Value, 0, 0, 30) * 1000
    CurrentSendMode := CtrlModeEvent.Value ? "Event" : "Input"
    LCtrlTapOnly := (CtrlLCtrlTap.Value = 1)
    IgnoreWindowCheck := (CtrlIgnoreWin.Value = 1)
    ShowTooltips := (CtrlShowTips.Value = 1)
    HudEnabled := (CtrlHudEnabled.Value = 1)
    SelfCastAlacrity := (CtrlSelfAlacrity.Value = 1)
    ForgeGroup := ValidateGroup(CtrlForgeGroup.Text, "2")
    AllGroup := ValidateGroup(CtrlAllGroup.Text, "Выкл")
    ForgePostSelect := ValidateForgePost(CtrlForgePost.Text)
    CurrentForgeDelay := ParseInt(CtrlForgeDelay.Value, 320, 100, 1000)
    Vision_Enabled := (CtrlVisionEnabled.Value = 1)
    Vision_AutoPassthrough := (CtrlVisionPassthrough.Value = 1)
}

LoadSettings(filePath := "") {
    global IniFile, Spells, SpellCtrls, ItemSlots
    global DefaultSlot2RelX, DefaultSlot2RelY, DefaultBarRelX, DefaultBarRelY
    global DefaultPortraitRelX, DefaultPortraitRelY, DefaultReleaseDelayMs
    global CtrlUseCtrl, CtrlQQQ, CtrlWWW, CtrlEEE, CtrlStance, PreferredStance
    global CtrlSkillsDelay, CtrlPressDuration, CtrlReleaseDelay, CtrlRecordMode, CtrlTurboFIFO, UseTurboFIFO
    global CtrlRecordNum, CtrlInvokeCD, CtrlModeInput, CtrlModeEvent, CtrlLCtrlTap, LCtrlTapOnly
    global CtrlReOrderNoCD, ReOrderNoCD, CtrlIgnoreWin, CtrlShowTips, CtrlHudEnabled, HudEnabled
    global CtrlSelfAlacrity, SelfCastAlacrity, PortraitRelX, PortraitRelY
    global CtrlForgeGroup, ForgeGroup, CtrlAllGroup, AllGroup, CtrlForgePost, ForgePostSelect
    global CtrlForgeDelay, CurrentForgeDelay
    global Slot2RelX, Slot2RelY, BarRelX, BarRelY, SmartCheckReady

    isMainIni := (filePath = "")
    targetIni := isMainIni ? IniFile : filePath

    for sp in Spells {
        key := IniRead(targetIni, "Spells", sp.id "_Key", sp.defKey)
        act := IniRead(targetIni, "Spells", sp.id "_Act", sp.defAct)
        SpellCtrls[sp.id].hk.Value := key
        try
            SpellCtrls[sp.id].ddl.Choose(act)
        catch
            try SpellCtrls[sp.id].ddl.Choose(sp.defAct)
    }

    for it in ItemSlots {
        itKey := Trim(IniRead(targetIni, "Items", it.id "_Key", it.defKey))
        itOldLCtrl := ParseInt(IniRead(targetIni, "Items", it.id "_LCtrl", "0"), 0, 0, 1)
        if (itKey = "" && itOldLCtrl = 1)
            itKey := "LCtrl"
        SetItemSlotKey(it.id, itKey)
    }

    CtrlUseCtrl.Value := ParseInt(IniRead(targetIni, "Options", "UseCtrl", "0"), 0, 0, 1)
    CtrlQQQ.Value := IniRead(targetIni, "Orbs", "QQQ", "")
    CtrlWWW.Value := IniRead(targetIni, "Orbs", "WWW", "")
    CtrlEEE.Value := IniRead(targetIni, "Orbs", "EEE", "")

    stOrb := StrLower(Trim(IniRead(targetIni, "Options", "PreferredStance", "e")))
    PreferredStance := (stOrb = "q" || stOrb = "w" || stOrb = "e") ? stOrb : ""
    try CtrlStance.Choose(StanceOrbToText(PreferredStance))

    CtrlSkillsDelay.Value := ParseInt(IniRead(targetIni, "Options", "SkillsDelay", "15"), 15, 0, 200)
    CtrlPressDuration.Value := ParseInt(IniRead(targetIni, "Options", "PressDuration", "20"), 20, 0, 100)
    CtrlReleaseDelay.Value := ParseInt(IniRead(targetIni, "Options", "ReleaseDelay", String(DefaultReleaseDelayMs)), DefaultReleaseDelayMs, 0, 500)
    CtrlRecordMode.Value := ParseInt(IniRead(targetIni, "Options", "RecordMode", "1"), 1, 0, 1)
    UseTurboFIFO := (ParseInt(IniRead(targetIni, "Options", "TurboFIFO", "0"), 0, 0, 1) = 1)
    CtrlTurboFIFO.Value := UseTurboFIFO ? 1 : 0
    CtrlRecordNum.Value := ParseInt(IniRead(targetIni, "Options", "RecordNumber", "2"), 2, 1, 2)
    CtrlInvokeCD.Value := ParseInt(IniRead(targetIni, "Options", "InvokeCD", "0"), 0, 0, 30)

    mode := IniRead(targetIni, "Options", "SendMode", "Event")
    if (mode = "Input")
        CtrlModeInput.Value := 1
    else
        CtrlModeEvent.Value := 1

    LCtrlTapOnly := (ParseInt(IniRead(targetIni, "Options", "LCtrlTapOnly", "0"), 0, 0, 1) = 1)
    CtrlLCtrlTap.Value := LCtrlTapOnly ? 1 : 0
    ReOrderNoCD := (ParseInt(IniRead(targetIni, "Options", "ReOrderNoCD", "0"), 0, 0, 1) = 1)
    CtrlReOrderNoCD.Value := ReOrderNoCD ? 1 : 0

    CtrlIgnoreWin.Value := ParseInt(IniRead(targetIni, "Options", "IgnoreWindow", "0"), 0, 0, 1)
    CtrlShowTips.Value := ParseInt(IniRead(targetIni, "Options", "ShowTooltips", "1"), 1, 0, 1)
    HudEnabled := (ParseInt(IniRead(targetIni, "Options", "HudEnabled", "1"), 1, 0, 1) = 1)
    CtrlHudEnabled.Value := HudEnabled ? 1 : 0

    SelfCastAlacrity := (ParseInt(IniRead(targetIni, "Options", "SelfCastAlacrity", "1"), 1, 0, 1) = 1)
    CtrlSelfAlacrity.Value := SelfCastAlacrity ? 1 : 0
    rawPortX := ParseFloat(IniRead(targetIni, "Options", "PortraitRelX", String(DefaultPortraitRelX)), DefaultPortraitRelX, 0.005, 0.995)
    rawPortY := ParseFloat(IniRead(targetIni, "Options", "PortraitRelY", String(DefaultPortraitRelY)), DefaultPortraitRelY, 0.005, 0.995)
    if IsValidPortraitCoords(rawPortX, rawPortY) {
        PortraitRelX := rawPortX
        PortraitRelY := rawPortY
    } else {
        PortraitRelX := DefaultPortraitRelX
        PortraitRelY := DefaultPortraitRelY
        if (isMainIni && FileExist(targetIni)) {
            IniWrite(Format("{:.4f}", PortraitRelX), targetIni, "Options", "PortraitRelX")
            IniWrite(Format("{:.4f}", PortraitRelY), targetIni, "Options", "PortraitRelY")
        }
    }

    ForgeGroup := ValidateGroup(IniRead(targetIni, "Options", "ForgeGroup", "2"), "2")
    try CtrlForgeGroup.Choose(ForgeGroup)
    AllGroup := ValidateGroup(IniRead(targetIni, "Options", "AllGroup", "Выкл"), "Выкл")
    try CtrlAllGroup.Choose(AllGroup)
    ForgePostSelect := ValidateForgePost(IniRead(targetIni, "Options", "ForgePostSelect", "Герой (F1)"))
    try CtrlForgePost.Choose(ForgePostSelect)

    CurrentForgeDelay := ParseInt(IniRead(targetIni, "Options", "ForgeDelay", "320"), 320, 100, 1000)
    CtrlForgeDelay.Value := CurrentForgeDelay

    rawSlotX := ParseFloat(IniRead(targetIni, "Options", "Slot2RelX", String(DefaultSlot2RelX)), DefaultSlot2RelX, 0.01, 0.99)
    rawSlotY := ParseFloat(IniRead(targetIni, "Options", "Slot2RelY", String(DefaultSlot2RelY)), DefaultSlot2RelY, 0.01, 0.99)
    if IsValidSlot2Coords(rawSlotX, rawSlotY) {
        Slot2RelX := rawSlotX
        Slot2RelY := rawSlotY
        BarRelX := ParseFloat(IniRead(targetIni, "Options", "BarRelX", String(Slot2RelX)), Slot2RelX, 0.01, 0.99)
        BarRelY := ParseFloat(IniRead(targetIni, "Options", "BarRelY", String(DefaultBarRelY)), DefaultBarRelY, 0.72, 0.995)
        SmartCheckReady := (ParseInt(IniRead(targetIni, "Options", "SmartCheck", "0"), 0, 0, 1) = 1)
    } else {
        Slot2RelX := DefaultSlot2RelX
        Slot2RelY := DefaultSlot2RelY
        BarRelX := DefaultBarRelX
        BarRelY := DefaultBarRelY
        SmartCheckReady := false
        if (isMainIni && FileExist(targetIni)) {
            IniWrite(Format("{:.4f}", Slot2RelX), targetIni, "Options", "Slot2RelX")
            IniWrite(Format("{:.4f}", Slot2RelY), targetIni, "Options", "Slot2RelY")
            IniWrite("0", targetIni, "Options", "SmartCheck")
        }
    }

    Vision_LoadSettings(targetIni)
    SyncGlobalsFromUI()
    UpdateCalibrationLabels()
}

SaveSettings(filePath := "") {
    global IniFile, Spells, SpellCtrls, ItemSlots, ItemBindings, DefaultReleaseDelayMs
    global CtrlUseCtrl, CtrlQQQ, CtrlWWW, CtrlEEE, PreferredStance
    global CtrlSkillsDelay, CtrlPressDuration, CtrlReleaseDelay, CtrlRecordMode, CtrlTurboFIFO
    global CtrlRecordNum, CtrlInvokeCD, CtrlModeEvent, CtrlLCtrlTap, CtrlReOrderNoCD
    global CtrlIgnoreWin, CtrlShowTips, CtrlHudEnabled
    global CtrlSelfAlacrity, PortraitRelX, PortraitRelY
    global CtrlForgeGroup, CtrlAllGroup, CtrlForgePost, CtrlForgeDelay
    global Slot2RelX, Slot2RelY, BarRelX, BarRelY, SmartCheckReady
    global CtrlVisionEnabled, CtrlVisionPassthrough

    targetIni := (filePath != "") ? filePath : IniFile

    for sp in Spells {
        IniWrite(SpellCtrls[sp.id].hk.Value, targetIni, "Spells", sp.id "_Key")
        IniWrite(SpellCtrls[sp.id].ddl.Text, targetIni, "Spells", sp.id "_Act")
    }

    for it in ItemSlots {
        IniWrite(ItemBindings[it.id], targetIni, "Items", it.id "_Key")
        IniWrite("0", targetIni, "Items", it.id "_LCtrl")
    }

    IniWrite(CtrlUseCtrl.Value, targetIni, "Options", "UseCtrl")
    IniWrite(CtrlQQQ.Value, targetIni, "Orbs", "QQQ")
    IniWrite(CtrlWWW.Value, targetIni, "Orbs", "WWW")
    IniWrite(CtrlEEE.Value, targetIni, "Orbs", "EEE")
    IniWrite(PreferredStance, targetIni, "Options", "PreferredStance")

    IniWrite(ParseInt(CtrlSkillsDelay.Value, 15, 0, 200), targetIni, "Options", "SkillsDelay")
    IniWrite(ParseInt(CtrlPressDuration.Value, 20, 0, 100), targetIni, "Options", "PressDuration")
    IniWrite(ParseInt(CtrlReleaseDelay.Value, DefaultReleaseDelayMs, 0, 500), targetIni, "Options", "ReleaseDelay")
    IniWrite(CtrlRecordMode.Value, targetIni, "Options", "RecordMode")
    IniWrite(CtrlTurboFIFO.Value, targetIni, "Options", "TurboFIFO")
    IniWrite(ParseInt(CtrlRecordNum.Value, 2, 1, 2), targetIni, "Options", "RecordNumber")
    IniWrite(ParseInt(CtrlInvokeCD.Value, 0, 0, 30), targetIni, "Options", "InvokeCD")
    IniWrite(CtrlModeEvent.Value ? "Event" : "Input", targetIni, "Options", "SendMode")
    IniWrite(CtrlLCtrlTap.Value, targetIni, "Options", "LCtrlTapOnly")
    IniWrite(CtrlReOrderNoCD.Value, targetIni, "Options", "ReOrderNoCD")
    IniWrite(CtrlIgnoreWin.Value, targetIni, "Options", "IgnoreWindow")
    IniWrite(CtrlShowTips.Value, targetIni, "Options", "ShowTooltips")
    IniWrite(CtrlHudEnabled.Value, targetIni, "Options", "HudEnabled")
    IniWrite(CtrlSelfAlacrity.Value, targetIni, "Options", "SelfCastAlacrity")
    IniWrite(Format("{:.4f}", PortraitRelX), targetIni, "Options", "PortraitRelX")
    IniWrite(Format("{:.4f}", PortraitRelY), targetIni, "Options", "PortraitRelY")
    IniWrite(ValidateGroup(CtrlForgeGroup.Text, "2"), targetIni, "Options", "ForgeGroup")
    IniWrite(ValidateGroup(CtrlAllGroup.Text, "Выкл"), targetIni, "Options", "AllGroup")
    IniWrite(ValidateForgePost(CtrlForgePost.Text), targetIni, "Options", "ForgePostSelect")
    IniWrite(ParseInt(CtrlForgeDelay.Value, 320, 100, 1000), targetIni, "Options", "ForgeDelay")
    IniWrite(Format("{:.4f}", Slot2RelX), targetIni, "Options", "Slot2RelX")
    IniWrite(Format("{:.4f}", Slot2RelY), targetIni, "Options", "Slot2RelY")
    IniWrite(Format("{:.4f}", BarRelX), targetIni, "Options", "BarRelX")
    IniWrite(Format("{:.4f}", BarRelY), targetIni, "Options", "BarRelY")
    IniWrite(SmartCheckReady ? 1 : 0, targetIni, "Options", "SmartCheck")

    IniWrite(CtrlVisionEnabled.Value, targetIni, "SpellVision", "Enabled")
    IniWrite(CtrlVisionPassthrough.Value, targetIni, "SpellVision", "AutoPassthrough")
    Vision_SaveCalibration(targetIni)
    Vision_SaveTemplates(targetIni)
}

ResetDefaults(*) {
    global Spells, SpellCtrls, ItemSlots, ItemCaptureGen
    global DefaultSlot2RelX, DefaultSlot2RelY, DefaultBarRelX, DefaultBarRelY
    global DefaultPortraitRelX, DefaultPortraitRelY, DefaultReleaseDelayMs
    global CtrlUseCtrl, CtrlQQQ, CtrlWWW, CtrlEEE, CtrlStance, PreferredStance
    global CtrlSkillsDelay, CtrlPressDuration, CtrlReleaseDelay, CtrlRecordMode, CtrlTurboFIFO
    global CtrlRecordNum, CtrlInvokeCD, CtrlModeEvent, CtrlLCtrlTap
    global CtrlReOrderNoCD, CtrlIgnoreWin, CtrlShowTips, CtrlHudEnabled
    global CtrlSelfAlacrity, PortraitRelX, PortraitRelY
    global CtrlForgeGroup, CtrlAllGroup, CtrlForgePost, CtrlForgeDelay
    global Slot2RelX, Slot2RelY, BarRelX, BarRelY, SmartCheckReady
    global CtrlVisionEnabled, CtrlVisionPassthrough

    ItemCaptureGen += 1
    CancelKeyCapture()
    for sp in Spells {
        SpellCtrls[sp.id].hk.Value := sp.defKey
        try SpellCtrls[sp.id].ddl.Choose(sp.defAct)
    }
    for it in ItemSlots
        SetItemSlotKey(it.id, it.defKey)
    CtrlUseCtrl.Value := 0
    CtrlQQQ.Value := ""
    CtrlWWW.Value := ""
    CtrlEEE.Value := ""
    PreferredStance := "e"
    try CtrlStance.Choose("3 Exort")
    CtrlSkillsDelay.Value := 15
    CtrlPressDuration.Value := 20
    CtrlReleaseDelay.Value := DefaultReleaseDelayMs
    CtrlRecordMode.Value := 1
    CtrlTurboFIFO.Value := 0
    CtrlRecordNum.Value := 2
    CtrlInvokeCD.Value := 0
    CtrlModeEvent.Value := 1
    CtrlLCtrlTap.Value := 0
    CtrlReOrderNoCD.Value := 0
    CtrlIgnoreWin.Value := 0
    CtrlShowTips.Value := 1
    CtrlHudEnabled.Value := 1
    CtrlSelfAlacrity.Value := 1
    PortraitRelX := DefaultPortraitRelX
    PortraitRelY := DefaultPortraitRelY
    try CtrlForgeGroup.Choose("2")
    try CtrlAllGroup.Choose("Выкл")
    try CtrlForgePost.Choose("Герой (F1)")
    CtrlForgeDelay.Value := 320
    Slot2RelX := DefaultSlot2RelX
    Slot2RelY := DefaultSlot2RelY
    BarRelX := DefaultBarRelX
    BarRelY := DefaultBarRelY
    SmartCheckReady := false
    CtrlVisionEnabled.Value := 1
    CtrlVisionPassthrough.Value := 1
    SyncGlobalsFromUI()
    UpdateCalibrationLabels()
    SaveSettings()
    UpdateStatus()
}

; === ВАЛИДАЦИЯ БИНДОВ ===
CollectCurrentBindings() {
    global Spells, SpellCtrls, ItemSlots, ItemBindings, CtrlQQQ, CtrlWWW, CtrlEEE
    list := []
    for sp in Spells {
        raw := Trim(SpellCtrls[sp.id].hk.Value)
        if !IsEmptyKey(raw)
            list.Push({name: sp.name, rawKey: raw, applyUseCtrl: true})
    }
    for item in [{name: "QQQ", ctrl: CtrlQQQ}, {name: "WWW", ctrl: CtrlWWW}, {name: "EEE", ctrl: CtrlEEE}] {
        raw := Trim(item.ctrl.Value)
        if !IsEmptyKey(raw)
            list.Push({name: item.name, rawKey: raw, applyUseCtrl: true})
    }
    for it in ItemSlots {
        raw := Trim(ItemBindings[it.id])
        if !IsEmptyKey(raw)
            list.Push({name: it.name, rawKey: raw, applyUseCtrl: false})
    }
    return list
}

ValidateBindings(bindings, useCtrl, forgeGroup := "Выкл", allGroup := "Выкл", lctrlTapOnly := false, selfAlacrity := false, alacrityRawKey := "") {
    global KeyToSC
    errors := []
    seen := Map()
    reservedNoMod := Map("sc010", "Q (Quas)", "sc011", "W (Wex)", "sc012", "E (Exort)", "sc013", "R (Invoke)")
    reservedService := Map(
        "f1", "F1 (выделение героя в Wc3)",
        "f2", "F2 (ручной бинд форжей)",
        "f3", "F3 (2-й слот форжа)",
        "f4", "F4 (Alacrity на себя)",
        "f5", "F5 (Портрет)",
        "f6", "F6 (КД Invoke)",
        "f7", "F7 (Сброс)",
        "f8", "F8 (Окно)",
        "f9", "F9 (Слоты)",
        "f12", "F12 (Пауза)",
        "enter", "Enter (Чат)",
        "numpadenter", "NumpadEnter (Чат)",
        "esc", "Esc (Выход из чата)",
        "escape", "Escape (Выход из чата)"
    )
    reservedVision := Map(
        "$^+sc002", "Ctrl+Shift+1 (Vision Слот 1)",
        "$^+sc003", "Ctrl+Shift+2 (Vision Слот 2)",
        "$^+sc004", "Ctrl+Shift+3 (Vision Обучение)",
        "$^+sc005", "Ctrl+Shift+4 (Vision Тест)",
        "$^+sc006", "Ctrl+Shift+5 (Vision Invoke R)"
    )

    forgeCtrlHotkey := (forgeGroup != "Выкл" && KeyToSC.Has(forgeGroup)) ? StrLower("$^" KeyToSC[forgeGroup]) : ""
    allCtrlHotkey   := (allGroup != "Выкл" && KeyToSC.Has(allGroup)) ? StrLower("$^" KeyToSC[allGroup]) : ""
    forgeBareHotkey := (forgeGroup != "Выкл" && KeyToSC.Has(forgeGroup)) ? StrLower("$" KeyToSC[forgeGroup]) : ""
    allBareHotkey   := (allGroup != "Выкл" && KeyToSC.Has(allGroup)) ? StrLower("$" KeyToSC[allGroup]) : ""

    alacAltHotkey := ""
    if (selfAlacrity && !IsEmptyKey(alacrityRawKey)) {
        alacHk := BuildHotkeyName(alacrityRawKey, useCtrl)
        alacAltHotkey := StrLower(AddModifierToHotkey(alacHk, "!"))
    }

    if (forgeGroup != "Выкл" && allGroup != "Выкл" && forgeGroup = allGroup)
        errors.Push("Конфликт групп форжей: «Форжи» и «Все» назначены на одну и ту же цифру (" forgeGroup ").")

    for b in bindings {
        bUseCtrl := b.HasOwnProp("applyUseCtrl") ? b.applyUseCtrl : useCtrl
        hk := BuildHotkeyName(b.rawKey, bUseCtrl)
        norm := StrLower(hk)
        shiftNorm := StrLower(AddShiftModifier(hk))

        if seen.Has(norm)
            errors.Push("Дубликат клавиши (" b.rawKey "): " seen[norm] " и " b.name)
        else
            seen[norm] := b.name

        noDollar := SubStr(norm, 2)
        if reservedNoMod.Has(noDollar)
            errors.Push("Конфликт для «" b.name "»: клавиша " reservedNoMod[noDollar] " занята сферами/Invoke.")
        if reservedService.Has(noDollar)
            errors.Push("Конфликт для «" b.name "»: клавиша " reservedService[noDollar] " занята службой скрипта.")
        if reservedVision.Has(norm)
            errors.Push("Конфликт для «" b.name "»: комбинация " reservedVision[norm] " занята калибровкой Vision.")
        else if (shiftNorm != "" && reservedVision.Has(shiftNorm))
            errors.Push("Конфликт для «" b.name "»: Shift-очередь пересекается с " reservedVision[shiftNorm] ".")
        if (noDollar = "lctrl" && useCtrl && !lctrlTapOnly)
            errors.Push("Конфликт для «" b.name "»: LCtrl несовместим с режимом [Ctrl + Hotkey] (включи «LCtrl: Tap-only» или смени клавишу).")
        if (forgeCtrlHotkey != "" && norm = forgeCtrlHotkey)
            errors.Push("Конфликт для «" b.name "»: Ctrl+" forgeGroup " используется автобиндом форжей.")
        if (allCtrlHotkey != "" && norm = allCtrlHotkey)
            errors.Push("Конфликт для «" b.name "»: Ctrl+" allGroup " используется общей группой (Инвокер+форжи).")
        if (forgeBareHotkey != "" && norm = forgeBareHotkey)
            errors.Push("Конфликт для «" b.name "»: клавиша " forgeGroup " используется для выбора группы форжей.")
        if (allBareHotkey != "" && norm = allBareHotkey)
            errors.Push("Конфликт для «" b.name "»: клавиша " allGroup " используется для выбора общей группы (Инвокер+форжи).")
        if (alacAltHotkey != "" && norm = alacAltHotkey && b.name != "Alacrity")
            errors.Push("Конфликт для «" b.name "»: Alt+" FormatKeyDisplay(alacrityRawKey) " используется для каста Alacrity на союзника.")
    }
    return errors
}

IsEmptyKey(rawKey) {
    return (rawKey = "" || rawKey = "None" || rawKey = "Нет" || rawKey = "Пусто")
}

; === ЗАПУСК И ОСТАНОВКА ПЕРЕХВАТА ===
ToggleRun(*) {
    global IsRunning
    CancelKeyCapture()
    if (IsRunning)
        StopRunning()
    else
        StartRunning()
}

IsDangerousSystemCombo(hkName) {
    norm := StrLower(hkName)
    return (norm = "$!sc00f" || norm = "$!tab" || norm = "$!+sc00f" || norm = "$!+tab"
        || norm = "$!f4" || norm = "$!+f4")
}

AddModifierToHotkey(hkName, modChar) {
    if !RegExMatch(hkName, "^(\$?)([\^!+#]*)(.+)$", &m)
        return ""
    prefix := m[1], mods := m[2], key := m[3]
    if InStr(mods, modChar)
        return ""
    lowKey := StrLower(key)
    if (modChar = "+" && (lowKey = "lshift" || lowKey = "rshift" || lowKey = "shift"))
        return ""
    if (modChar = "!" && (lowKey = "lalt" || lowKey = "ralt" || lowKey = "alt"))
        return ""
    if (modChar = "^" && (lowKey = "lctrl" || lowKey = "rctrl" || lowKey = "ctrl"))
        return ""

    allMods := mods modChar
    normMods := ""
    if InStr(allMods, "^")
        normMods .= "^"
    if InStr(allMods, "!")
        normMods .= "!"
    if InStr(allMods, "+")
        normMods .= "+"
    if InStr(allMods, "#")
        normMods .= "#"

    candidate := prefix normMods key
    if IsDangerousSystemCombo(candidate)
        return ""
    return candidate
}

AddShiftModifier(hkName) {
    return AddModifierToHotkey(hkName, "+")
}

BindWithShiftQueue(condFunc, hkName, callback, explicitSet, includeAlt := false) {
    if !IsDangerousSystemCombo(hkName)
        BindHotkey(condFunc, hkName, callback)

    shiftHk := AddShiftModifier(hkName)
    if (shiftHk != "" && !explicitSet.Has(StrLower(shiftHk)))
        BindHotkey(condFunc, shiftHk, callback)

    if (includeAlt) {
        altHk := AddModifierToHotkey(hkName, "!")
        if (altHk != "" && !explicitSet.Has(StrLower(altHk)))
            BindHotkey(condFunc, altHk, callback)

        if (altHk != "") {
            altShiftHk := AddShiftModifier(altHk)
            if (altShiftHk != "" && !explicitSet.Has(StrLower(altShiftHk)))
                BindHotkey(condFunc, altShiftHk, callback)
        }
    }
}

ExtractBaseKey(rawKey) {
    global RuToEn
    base := Trim(rawKey)
    if RegExMatch(base, "^[\^!+#]*(.+)$", &m)
        base := Trim(m[1])
    low := StrLower(base)
    if RuToEn.Has(low)
        return StrLower(RuToEn[low])
    return low
}

StartRunning() {
    global AppVersion, IsRunning, ScriptPaused, ChatMode, IsBusy, LastActiveHwnd
    global UseRecordMode, UseTurboFIFO, PreferredStance, ReOrderNoCD, MaxSlots
    global CurrentSkillsDelay, CurrentPressDuration, CurrentReleaseDelay, DefaultReleaseDelayMs
    global CurrentSendMode, IgnoreWindowCheck, ShowTooltips, HudEnabled, InvokeCDMs, LastInvokeTick
    global SelfCastAlacrity, LastSelfAlacSlotTick, ForgeGroup, AllGroup, ForgePostSelect, CurrentForgeDelay, LastForgeBindTick, ForgeSummonTick
    global LastGroupRecallKey, LastGroupRecallTick, GroupRecallFailCooldownUntil
    global LastInvokerSeenTick, LastInvokerAbsentTick, LastOrbActivityTick, AsyncVerifyPending
    global LCtrlTapOnly, LCtrlDownTick, LCtrlTapClean, PendingSpell, PendingSpellDrainMaxMs, AbortAfterOrbs
    global Vision_Enabled, Vision_AutoPassthrough, Vision_Templates, Vision_Calibrated, Vision_InvokeCalibrated
    global Slots, Orbs, Spells, SpellCtrls, ItemSlots, ItemBindings, EditableCtrls, BtnStart, UI_RED, UI_RED_HOV
    global FailedHotkeyBinds
    global CtrlUseCtrl, CtrlQQQ, CtrlWWW, CtrlEEE, CtrlStance, CtrlTurboFIFO, CtrlLCtrlTap, CtrlReOrderNoCD
    global CtrlSkillsDelay, CtrlPressDuration, CtrlReleaseDelay, CtrlRecordMode, CtrlRecordNum
    global CtrlInvokeCD, CtrlModeEvent, CtrlIgnoreWin, CtrlShowTips, CtrlHudEnabled
    global CtrlSelfAlacrity, CtrlForgeGroup, CtrlAllGroup, CtrlForgePost, CtrlForgeDelay
    global CtrlVisionEnabled, CtrlVisionPassthrough

    useCtrl := (CtrlUseCtrl.Value = 1)
    lctrlTap := (CtrlLCtrlTap.Value = 1)
    selfAlac := (CtrlSelfAlacrity.Value = 1)
    alacRawKey := Trim(SpellCtrls["Alacrity"].hk.Value)
    selectedForgeGroup := ValidateGroup(CtrlForgeGroup.Text, "2")
    selectedAllGroup := ValidateGroup(CtrlAllGroup.Text, "Выкл")
    curBindings := CollectCurrentBindings()
    errors := ValidateBindings(curBindings, useCtrl, selectedForgeGroup, selectedAllGroup, lctrlTap, selfAlac, alacRawKey)
    if (errors.Length > 0) {
        msg := "Обнаружены конфликты настроек:`n`n"
        for err in errors
            msg .= "• " err "`n"
        MsgBox(msg, "MyKaelKey " AppVersion " — Ошибка биндов", "Icon!")
        return false
    }

    explicitSet := Map()
    for b in curBindings {
        bUseCtrl := b.HasOwnProp("applyUseCtrl") ? b.applyUseCtrl : useCtrl
        explicitSet[StrLower(BuildHotkeyName(b.rawKey, bUseCtrl))] := true
    }

    SyncGlobalsFromUI()
    InvokeCDSec := InvokeCDMs // 1000

    CtrlSkillsDelay.Value := CurrentSkillsDelay
    CtrlPressDuration.Value := CurrentPressDuration
    CtrlReleaseDelay.Value := CurrentReleaseDelay
    CtrlRecordNum.Value := MaxSlots
    CtrlInvokeCD.Value := InvokeCDSec
    CtrlForgeDelay.Value := CurrentForgeDelay

    SaveSettings()
    CancelPendingForgeBind()
    ResetRButtonTrack()
    ClearItemPendingTimers()
    SetTimer(AsyncVerifyNoReleaseInvoke, 0)

    Slots := []
    Orbs := []
    FailedHotkeyBinds := []
    PendingSpell := ""
    PendingSpellDrainMaxMs := 0
    AbortAfterOrbs := false
    AsyncVerifyPending := ""
    ChatMode := false
    ScriptPaused := false
    IsBusy := false
    LastInvokeTick := 0
    LastSelfAlacSlotTick := 0
    LastForgeBindTick := 0
    ForgeSummonTick := 0
    LastGroupRecallKey := ""
    LastGroupRecallTick := 0
    GroupRecallFailCooldownUntil := 0
    LastInvokerSeenTick := 0
    LastInvokerAbsentTick := 0
    LastOrbActivityTick := 0
    LCtrlDownTick := 0
    LCtrlTapClean := false
    IsRunning := true
    LastActiveHwnd := WinExist("A")

    BindHotkey(CondGlobal, "F8", ToggleIgnoreWindow)
    BindHotkey(CondGlobal, "F12", TogglePause)

    BindHotkey(CondInGame, "~Enter", ToggleChatMode)
    BindHotkey(CondInGame, "~+Enter", ToggleChatMode)
    BindHotkey(CondInGame, "~^Enter", ToggleChatMode)
    BindHotkey(CondInGame, "~NumpadEnter", ToggleChatMode)
    BindHotkey(CondInGame, "~+NumpadEnter", ToggleChatMode)
    BindHotkey(CondInGame, "~^NumpadEnter", ToggleChatMode)
    BindHotkey(CondInGame, "~*Esc", ResetChatMode)
    BindHotkey(CondInGame, "F3", CalibrateSlot2)
    BindHotkey(CondInGame, "F4", ToggleSelfAlacrity)
    BindHotkey(CondInGame, "F5", CalibratePortrait)
    BindHotkey(CondInGame, "F6", CycleInvokeCD)
    BindHotkey(CondInGame, "F7", ResetMemory)
    BindHotkey(CondInGame, "F9", ToggleSlots)

    BindHotkey(CondInGame, "$^+sc002", Vision_CalibrateSlot.Bind(1))
    BindHotkey(CondInGame, "$^+sc003", Vision_CalibrateSlot.Bind(2))
    BindHotkey(CondInGame, "$^+sc004", Vision_AutoLearnAll)
    BindHotkey(CondInGame, "$^+sc005", Vision_TestNow)
    BindHotkey(CondInGame, "$^+sc006", Vision_CalibrateInvoke)

    BindHotkey(CondSpellActive, "F2", ManualBindForges)
    BindHotkey(CondSpellActive, "~*RButton", OnGameRButtonDown)
    BindHotkey(CondSpellActive, "~*RButton up", OnGameRButtonUp)
    BindHotkey(CondSpellActive, "~*LButton", OnResetMoveKeyDown)

    for cancelKey in ["s", "h", "a"] {
        cHk := BuildHotkeyName(cancelKey, false)
        if !explicitSet.Has(StrLower(cHk))
            BindHotkey(CondSpellActive, "~" cHk, OnResetMoveKeyDown)
    }

    if (ForgeGroup != "Выкл") {
        gHk := BuildHotkeyName(ForgeGroup, false)
        if !explicitSet.Has(StrLower(gHk))
            BindHotkey(CondSpellActive, "~" gHk, OnGroupKeyPressed.Bind(ForgeGroup))
    }
    if (AllGroup != "Выкл" && AllGroup != ForgeGroup) {
        aHk := BuildHotkeyName(AllGroup, false)
        if !explicitSet.Has(StrLower(aHk))
            BindHotkey(CondSpellActive, "~" aHk, OnGroupKeyPressed.Bind(AllGroup))
    }

    ; Ручной трекинг сфер Q/W/E и Invoke R (голые, Shift+ и Alt+, если не заняты биндами)
    BindHotkey(CondSpellActive, "~$sc010", TrackOrb.Bind("q"))
    BindHotkey(CondSpellActive, "~$sc011", TrackOrb.Bind("w"))
    BindHotkey(CondSpellActive, "~$sc012", TrackOrb.Bind("e"))
    BindHotkey(CondSpellActive, "~$sc013", TrackManualInvoke)
    if !explicitSet.Has("$+sc010")
        BindHotkey(CondSpellActive, "~$+sc010", TrackOrb.Bind("q"))
    if !explicitSet.Has("$+sc011")
        BindHotkey(CondSpellActive, "~$+sc011", TrackOrb.Bind("w"))
    if !explicitSet.Has("$+sc012")
        BindHotkey(CondSpellActive, "~$+sc012", TrackOrb.Bind("e"))
    if !explicitSet.Has("$+sc013")
        BindHotkey(CondSpellActive, "~$+sc013", TrackManualInvoke)
    if !explicitSet.Has("$!sc010")
        BindHotkey(CondSpellActive, "~$!sc010", TrackOrb.Bind("q"))
    if !explicitSet.Has("$!sc011")
        BindHotkey(CondSpellActive, "~$!sc011", TrackOrb.Bind("w"))
    if !explicitSet.Has("$!sc012")
        BindHotkey(CondSpellActive, "~$!sc012", TrackOrb.Bind("e"))
    if !explicitSet.Has("$!sc013")
        BindHotkey(CondSpellActive, "~$!sc013", TrackManualInvoke)

    for sp in Spells {
        rawKey := Trim(SpellCtrls[sp.id].hk.Value)
        if IsEmptyKey(rawKey)
            continue
        hkName := BuildHotkeyName(rawKey, useCtrl)
        actText := SpellCtrls[sp.id].ddl.Text
        triggerBase := ExtractBaseKey(rawKey)
        includeAlt := (sp.gameKey = "z")
        BindWithShiftQueue(CondSpellActive, hkName, CastSpell.Bind(sp.gameKey, sp.combo, actText, triggerBase), explicitSet, includeAlt)
    }

    for it in ItemSlots {
        rawKey := Trim(ItemBindings[it.id])
        if IsEmptyKey(rawKey)
            continue
        if (StrLower(rawKey) = "lctrl" && LCtrlTapOnly) {
            BindHotkey(CondSpellActive, "~*LCtrl", OnLCtrlTapDown)
            BindHotkey(CondGlobal, "~*LCtrl up", OnLCtrlTapUp.Bind(it.vk, it.sc, it.numKey, it.name))
        } else {
            BindWithShiftQueue(CondSpellActive, BuildHotkeyName(rawKey, false), CastItem.Bind(it.vk, it.sc, it.numKey, it.name), explicitSet, true)
        }
    }

    for orbItem in [{ctrl: CtrlQQQ, str: "qqq"}, {ctrl: CtrlWWW, str: "www"}, {ctrl: CtrlEEE, str: "eee"}] {
        rawKey := Trim(orbItem.ctrl.Value)
        if !IsEmptyKey(rawKey)
            BindWithShiftQueue(CondSpellActive, BuildHotkeyName(rawKey, useCtrl), CastOrbs.Bind(orbItem.str, ExtractBaseKey(rawKey)), explicitSet, false)
    }

    HotIf()

    InstallKeybdHook(true, true)
    InstallMouseHook(true, true)
    SetTimer(WatchGameFocus, 400)

    for ctrl in EditableCtrls
        ctrl.Enabled := false
    BtnStart.Text := "■   STOP"
    BtnStart.SetStyle(UI_RED, "FFFFFF", "F87171", UI_RED_HOV)
    UpdateStatus()
    UpdateHud()

    if (FailedHotkeyBinds.Length > 0)
        ShowTip("Внимание: не удалось привязать " FailedHotkeyBinds.Length " хоткей(ев) — проверь лог в окне тестов!", 3800)

    visState := (Vision_Enabled && Vision_Calibrated && Vision_Templates.Count > 0) ? ("ВКЛ (" Vision_Templates.Count "/10, R=" (Vision_InvokeCalibrated ? "ОК" : "—") ")") : "не обучено"
    LogSandbox("Перехват ЗАПУЩЕН (v" AppVersion ") | Режим=" CurrentSendMode ", Стойка=" StanceOrbToText(PreferredStance) ", TurboFIFO=" (UseTurboFIFO ? "ВКЛ" : "ВЫКЛ") ", Vision=" visState ", Форжи=" ForgeGroup "/" AllGroup "->" ForgePostSelect)
    return true
}

StopRunning() {
    global IsRunning, RegisteredHotkeys, EditableCtrls, BtnStart, ScriptPaused, ChatMode
    global LastForgeBindTick, ForgeSummonTick, LastSelfAlacSlotTick, LCtrlDownTick, LCtrlTapClean
    global PendingSpell, PendingSpellDrainMaxMs, AbortAfterOrbs, AsyncVerifyPending
    global GroupRecallFailCooldownUntil, LastGroupRecallKey, LastGroupRecallTick
    global UI_GREEN, UI_GREEN_HOV

    SetTimer(WatchGameFocus, 0)
    SetTimer(AsyncVerifyNoReleaseInvoke, 0)
    CancelPendingForgeBind()
    ResetRButtonTrack()
    ClearItemPendingTimers()

    for item in RegisteredHotkeys {
        HotIf(item.cond)
        try Hotkey(item.key, "Off")
    }
    HotIf()
    RegisteredHotkeys := []

    IsRunning := false
    ScriptPaused := false
    ChatMode := false
    PendingSpell := ""
    PendingSpellDrainMaxMs := 0
    AbortAfterOrbs := false
    AsyncVerifyPending := ""
    LastForgeBindTick := 0
    ForgeSummonTick := 0
    LastSelfAlacSlotTick := 0
    LCtrlDownTick := 0
    LCtrlTapClean := false
    GroupRecallFailCooldownUntil := 0
    LastGroupRecallKey := ""
    LastGroupRecallTick := 0

    for ctrl in EditableCtrls
        ctrl.Enabled := true
    BtnStart.Text := "▶   START"
    BtnStart.SetStyle(UI_GREEN, "FFFFFF", "10B981", UI_GREEN_HOV)
    UpdateHud()
    UpdateStatus()
    LogSandbox("Перехват ОСТАНОВЛЕН")
}

WatchGameFocus() {
    global IsRunning, LastActiveHwnd, ChatMode, ScriptPaused, LCtrlDownTick, LCtrlTapClean
    global AsyncVerifyPending, LastInvokerSeenTick
    if (!IsRunning)
        return

    curHwnd := WinExist("A")
    if (curHwnd != LastActiveHwnd) {
        LastActiveHwnd := curHwnd
        LCtrlDownTick := 0
        LCtrlTapClean := false
        LastInvokerSeenTick := 0
        AsyncVerifyPending := ""
        SetTimer(AsyncVerifyNoReleaseInvoke, 0)
        CancelPendingForgeBind()
        ResetRButtonTrack()
        if (curHwnd != 0 && IsGameActive()) {
            InstallKeybdHook(true, true)
            InstallMouseHook(true, true)
        }
        UpdateHud()
    } else if (ChatMode || ScriptPaused) {
        UpdateHud()
    }
}

BindHotkey(condFunc, keyName, callback) {
    global RegisteredHotkeys, FailedHotkeyBinds
    HotIf(condFunc)
    try {
        Hotkey(keyName, callback, "On")
        RegisteredHotkeys.Push({cond: condFunc, key: keyName})
        return true
    } catch as e {
        FailedHotkeyBinds.Push(keyName)
        LogSandbox("[WARN] Не удалось привязать '" keyName "': " e.Message)
        return false
    }
}

BuildHotkeyName(rawKey, useCtrl) {
    global KeyToSC
    mods := ""
    baseKey := Trim(rawKey)

    if RegExMatch(baseKey, "^([\^!+#]*)(.+)$", &m) {
        mods := m[1]
        baseKey := Trim(m[2])
    }

    normMods := ""
    if (useCtrl || InStr(mods, "^"))
        normMods .= "^"
    if InStr(mods, "!")
        normMods .= "!"
    if InStr(mods, "+")
        normMods .= "+"
    if InStr(mods, "#")
        normMods .= "#"

    lowKey := StrLower(baseKey)
    if (KeyToSC.Has(lowKey))
        baseKey := KeyToSC[lowKey]

    return "$" normMods baseKey
}

; === УСЛОВИЯ СРАБАТЫВАНИЯ ===
CondGlobal(*) => IsRunning
CondInGame(*) => IsRunning && IsGameActive()
CondSpellActive(*) => IsRunning && IsGameActive() && !ChatMode && !ScriptPaused

IsGameActive() {
    global IgnoreWindowCheck, MainGui, TestGui, TestGuiVisible, SandboxMode

    activeHwnd := WinActive("A")
    if (!activeHwnd)
        return false

    if (activeHwnd = MainGui.Hwnd)
        return false

    if (TestGuiVisible && IsObject(TestGui) && activeHwnd = TestGui.Hwnd)
        return (SandboxMode > 0)

    if (IgnoreWindowCheck)
        return true

    try {
        cls := WinGetClass("ahk_id " activeHwnd)
        if (cls = "Warcraft III" || cls = "OsWindow")
            return true

        proc := StrLower(WinGetProcessName("ahk_id " activeHwnd))
        return (proc = "war3.exe" || proc = "warcraft iii.exe" || proc = "frozen throne.exe" || proc = "w3l.exe")
    } catch {
        return false
    }
}

IsSandboxDryRun() {
    global TestGui, TestGuiVisible, SandboxMode, DryRunSilent
    if (DryRunSilent)
        return true
    return (SandboxMode = 1 && TestGuiVisible && IsObject(TestGui) && WinActive("ahk_id " TestGui.Hwnd))
}

NowTick() {
    global TestOverrideNowTick
    return (TestOverrideNowTick > 0) ? TestOverrideNowTick : A_TickCount
}

; === СЛУЖЕБНЫЕ ХОТКЕИ И НАСТРОЙКИ НА ЛЕТУ ===
OnStanceChange(*) {
    global PreferredStance, CtrlStance, IniFile
    PreferredStance := StanceTextToOrb(CtrlStance.Text)
    IniWrite(PreferredStance, IniFile, "Options", "PreferredStance")
    UpdateStatus()
    LogSandbox("[GUI] Авто-стойка: " StanceOrbToText(PreferredStance))
}

OnTurboFIFOClick(*) {
    global UseTurboFIFO, CtrlTurboFIFO, IniFile
    UseTurboFIFO := (CtrlTurboFIFO.Value = 1)
    IniWrite(UseTurboFIFO ? 1 : 0, IniFile, "Options", "TurboFIFO")
    UpdateStatus()
    LogSandbox("[GUI] Turbo-FIFO: " (UseTurboFIFO ? "ВКЛ" : "ВЫКЛ"))
}

OnReOrderNoCDClick(*) {
    global ReOrderNoCD, CtrlReOrderNoCD, IniFile
    ReOrderNoCD := (CtrlReOrderNoCD.Value = 1)
    IniWrite(ReOrderNoCD ? 1 : 0, IniFile, "Options", "ReOrderNoCD")
    LogSandbox("[GUI] 6.85+ Re-order (S2 без КД): " (ReOrderNoCD ? "ВКЛ" : "ВЫКЛ"))
}

OnSelfAlacrityClick(*) {
    global SelfCastAlacrity, CtrlSelfAlacrity, IniFile
    SelfCastAlacrity := (CtrlSelfAlacrity.Value = 1)
    IniWrite(SelfCastAlacrity ? 1 : 0, IniFile, "Options", "SelfCastAlacrity")
    UpdateStatus()
    LogSandbox("[GUI] Alacrity автокаст на себя: " (SelfCastAlacrity ? "ВКЛ" : "ВЫКЛ"))
}

OnVisionEnabledClick(*) {
    global Vision_Enabled, CtrlVisionEnabled, IniFile
    Vision_Enabled := (CtrlVisionEnabled.Value = 1)
    IniWrite(Vision_Enabled ? 1 : 0, IniFile, "SpellVision", "Enabled")
    UpdateStatus()
    LogSandbox("[GUI] SpellVision v3: " (Vision_Enabled ? "ВКЛ" : "ВЫКЛ"))
}

OnVisionPassthroughClick(*) {
    global Vision_AutoPassthrough, CtrlVisionPassthrough, IniFile
    Vision_AutoPassthrough := (CtrlVisionPassthrough.Value = 1)
    IniWrite(Vision_AutoPassthrough ? 1 : 0, IniFile, "SpellVision", "AutoPassthrough")
    UpdateStatus()
    LogSandbox("[GUI] Авто-пропуск (магазин/курьер): " (Vision_AutoPassthrough ? "ВКЛ" : "ВЫКЛ"))
}

OnHudEnabledClick(*) {
    global HudEnabled, CtrlHudEnabled, IniFile
    HudEnabled := (CtrlHudEnabled.Value = 1)
    IniWrite(HudEnabled ? 1 : 0, IniFile, "Options", "HudEnabled")
    UpdateHud()
}

OnForgeGroupChange(*) {
    global ForgeGroup, CtrlForgeGroup, IniFile
    ForgeGroup := ValidateGroup(CtrlForgeGroup.Text, "2")
    IniWrite(ForgeGroup, IniFile, "Options", "ForgeGroup")
    UpdateStatus()
    LogSandbox("[GUI] Автобинд форжей: " ForgeGroup)
}

OnAllGroupChange(*) {
    global AllGroup, CtrlAllGroup, IniFile
    AllGroup := ValidateGroup(CtrlAllGroup.Text, "Выкл")
    IniWrite(AllGroup, IniFile, "Options", "AllGroup")
    UpdateStatus()
    LogSandbox("[GUI] Общая группа (Инвокер+форжи): " AllGroup)
}

OnForgePostChange(*) {
    global ForgePostSelect, CtrlForgePost, IniFile
    ForgePostSelect := ValidateForgePost(CtrlForgePost.Text)
    IniWrite(ForgePostSelect, IniFile, "Options", "ForgePostSelect")
    LogSandbox("[GUI] После бинда форжей выделять: " ForgePostSelect)
}

ToggleSelfAlacrity(*) {
    global SelfCastAlacrity, CtrlSelfAlacrity, IniFile, DryRunSilent
    SelfCastAlacrity := !SelfCastAlacrity
    if (!DryRunSilent) {
        CtrlSelfAlacrity.Value := SelfCastAlacrity ? 1 : 0
        IniWrite(SelfCastAlacrity ? 1 : 0, IniFile, "Options", "SelfCastAlacrity")
        UpdateStatus()
        msg := SelfCastAlacrity ? "Alacrity на себя: ВКЛ (Alt+Z — союзнику)" : "Alacrity на себя: ВЫКЛ (ручной прицел)"
        ShowTip(msg)
        LogSandbox("[F4] " msg)
    }
}

GetActiveWindowCursorRel(&rx, &ry, &cx := 0, &cy := 0, &cw := 0, &ch := 0, &mx := 0, &my := 0, &hwnd := 0) {
    hwnd := WinActive("A")
    if (!hwnd)
        return false
    CoordMode("Mouse", "Screen")
    try {
        WinGetClientPos(&cx, &cy, &cw, &ch, "ahk_id " hwnd)
        MouseGetPos(&mx, &my)
    } catch {
        return false
    }
    if (cw <= 0 || ch <= 0)
        return false
    rx := (mx - cx) / cw
    ry := (my - cy) / ch
    return true
}

CalibratePortrait(*) {
    global PortraitRelX, PortraitRelY, IniFile, TestGui, TestGuiVisible

    if (TestGuiVisible && IsObject(TestGui) && WinActive("ahk_id " TestGui.Hwnd)) {
        ShowTip("Калибровку F5 нажимай внутри окна Warcraft III на иконке героя СЛЕВА ВВЕРХУ")
        return
    }

    if !GetActiveWindowCursorRel(&rx, &ry)
        return

    if !IsValidPortraitCoords(rx, ry) {
        msg := "Курсор вне портрета (" Round(rx * 100, 1) "% / " Round(ry * 100, 1) "%).`nНаведи на иконку Инвокера в ЛЕВОМ ВЕРХНЕМ углу (~3% / 5%) и нажми F5!"
        ShowTip(msg, 3500)
        LogSandbox("[F5] Отклонено: " Round(rx * 100, 1) "% / " Round(ry * 100, 1) "% (вне левого верхнего угла)")
        return
    }

    PortraitRelX := rx
    PortraitRelY := ry

    IniWrite(Format("{:.4f}", PortraitRelX), IniFile, "Options", "PortraitRelX")
    IniWrite(Format("{:.4f}", PortraitRelY), IniFile, "Options", "PortraitRelY")
    UpdateCalibrationLabels()

    msg := "Портрет (F5) сохранён: " Round(PortraitRelX * 100, 1) "% / " Round(PortraitRelY * 100, 1) "%"
    ShowTip(msg)
    LogSandbox("[F5] " msg)
}

CalibrateSlot2(*) {
    global Slot2RelX, Slot2RelY, BarRelX, BarRelY, SmartCheckReady, IniFile, TestGui, TestGuiVisible

    if (TestGuiVisible && IsObject(TestGui) && WinActive("ahk_id " TestGui.Hwnd)) {
        ShowTip("Калибровку F3 нажимай внутри Warcraft III на 2-й маленькой иконке (ФОРЖА) внизу")
        return
    }

    if !GetActiveWindowCursorRel(&rx, &ry, &cx, &cy, &cw, &ch, &mx, &my)
        return

    if !IsValidSlot2Coords(rx, ry) {
        msg := "Курсор не на нижней панели (" Round(rx * 100, 1) "% / " Round(ry * 100, 1) "%).`nПризови форжей (пока выделены герой + форжи), наведи на 2-ю иконку (ФОРЖА) ВНИЗУ и нажми F3!"
        ShowTip(msg, 3500)
        LogSandbox("[F3] Отклонено: " Round(rx * 100, 1) "% / " Round(ry * 100, 1) "% (вне нижней панели)")
        return
    }



    foundBar := false
    foundBarY := 0
    foundBarX := mx
    maxScanDown := Round(ch * 0.085)
    scanUp := 2
    scanY := Max(cy, my - scanUp)
    scanX := Max(cx, mx - 18)
    scanW := Min(cx + cw - scanX, 37)
    scanH := Min(cy + ch - scanY, scanUp + maxScanDown + 1)

    SetTimer(HideTip, 0)
    ToolTip()
    movedMouse := false
    try {
        MouseMove(cx + cw // 2, cy + ch // 2, 0)
        movedMouse := true
        Sleep(70)

        if (scanW >= 13 && scanH > 0 && Vision_CaptureRect(scanX, scanY, scanW, scanH, &pixels)) {
            if Vision_IsBufferAllBlack(pixels, scanW, scanH) {
                ShowTip("BitBlt получил чёрный экран! Включи оконный режим без рамки (Borderless / -window).", 4000)
                return
            }
            centerOffX := mx - scanX
            Loop scanH {
                rowIdx := A_Index - 1
                for offDx in [0, -5, 5, -10, 10] {
                    cxTry := centerOffX + offDx
                    if (cxTry >= 6 && cxTry < scanW - 6 && IsHealthBarPresentInBuf(pixels, scanW, scanH, cxTry, rowIdx)) {
                        rowEnd := rowIdx
                        while (rowEnd + 1 < scanH && IsHealthBarPresentInBuf(pixels, scanW, scanH, cxTry, rowEnd + 1))
                            rowEnd += 1
                        foundBarY := scanY + ((rowIdx + rowEnd) // 2)
                        foundBarX := scanX + cxTry
                        foundBar := true
                        break 2
                    }
                }
            }
        }
    } finally {
        if (movedMouse)
            try MouseMove(mx, my, 0)
    }
    Slot2RelX := rx
    Slot2RelY := ry
    if (foundBar) {
        BarRelX := (foundBarX - cx) / cw
        BarRelY := (foundBarY - cy) / ch
        SmartCheckReady := true
        msg := "Слот 2 (F3) сохранён: " Round(Slot2RelX * 100, 1) "% / " Round(Slot2RelY * 100, 1) "% | Smart-ХП (BitBlt) ВКЛ!"
    } else {
        BarRelX := rx
        BarRelY := Min(0.995, ry + 0.030)
        SmartCheckReady := false
        msg := "Слот 2 (F3) сохранён (таймер без Smart-ХП). Убедись, что ярко-зелёная полоска ХП видна под иконкой."
    }

    IniWrite(Format("{:.4f}", Slot2RelX), IniFile, "Options", "Slot2RelX")
    IniWrite(Format("{:.4f}", Slot2RelY), IniFile, "Options", "Slot2RelY")
    IniWrite(Format("{:.4f}", BarRelX), IniFile, "Options", "BarRelX")
    IniWrite(Format("{:.4f}", BarRelY), IniFile, "Options", "BarRelY")
    IniWrite(SmartCheckReady ? 1 : 0, IniFile, "Options", "SmartCheck")
    UpdateCalibrationLabels()

    ShowTip(msg, 3000)
    LogSandbox("[F3] " msg)
}

ToggleIgnoreWindow(*) {
    global IgnoreWindowCheck, CtrlIgnoreWin
    IgnoreWindowCheck := !IgnoreWindowCheck
    CtrlIgnoreWin.Value := IgnoreWindowCheck ? 1 : 0
    InstallKeybdHook(true, true)
    InstallMouseHook(true, true)
    UpdateStatus()
    msg := IgnoreWindowCheck ? "Режим: везде (без проверки окна)" : "Режим: только Warcraft III"
    ShowTip(msg)
    LogSandbox("[F8] " msg)
}

TogglePause(*) {
    global ScriptPaused, PendingSpell, PendingSpellDrainMaxMs, AbortAfterOrbs, LCtrlDownTick, LCtrlTapClean
    global AsyncVerifyPending, LastInvokerSeenTick
    ScriptPaused := !ScriptPaused
    LCtrlDownTick := 0
    LCtrlTapClean := false
    if (ScriptPaused) {
        LastInvokerSeenTick := 0
        PendingSpell := ""
        PendingSpellDrainMaxMs := 0
        AbortAfterOrbs := true
        AsyncVerifyPending := ""
        SetTimer(AsyncVerifyNoReleaseInvoke, 0)
        CancelPendingForgeBind()
        ResetRButtonTrack()
    }
    UpdateHud()
    UpdateStatus()
    msg := ScriptPaused ? "MyKaelKey: ПАУЗА" : "MyKaelKey: АКТИВЕН"
    ShowTip(msg)
    LogSandbox("[F12] " msg)
}

ToggleChatMode(*) {
    global ChatMode, PendingSpell, PendingSpellDrainMaxMs, AbortAfterOrbs, LCtrlDownTick, LCtrlTapClean
    global AsyncVerifyPending, LastInvokerSeenTick
    ChatMode := !ChatMode
    LCtrlDownTick := 0
    LCtrlTapClean := false
    if (ChatMode) {
        LastInvokerSeenTick := 0
        PendingSpell := ""
        PendingSpellDrainMaxMs := 0
        AbortAfterOrbs := true
        AsyncVerifyPending := ""
        SetTimer(AsyncVerifyNoReleaseInvoke, 0)
        CancelPendingForgeBind()
        ResetRButtonTrack()
    }
    UpdateHud()
    LogSandbox("[CHAT] Режим чата: " (ChatMode ? "ВКЛ (бинды заблокированы)" : "ВЫКЛ"))
}

ResetChatMode(*) {
    global ChatMode
    if (ChatMode) {
        ChatMode := false
        UpdateHud()
        LogSandbox("[ESC] Режим чата сброшен (ВЫКЛ)")
    }
}

ToggleSlots(*) {
    global MaxSlots, Slots, CtrlRecordNum, DryRunSilent
    MaxSlots := (MaxSlots = 2) ? 1 : 2
    if (!DryRunSilent)
        CtrlRecordNum.Value := MaxSlots
    while (Slots.Length > MaxSlots)
        Slots.Pop()
    if (!DryRunSilent) {
        UpdateStatus()
        ShowTip("Слотов Invoke: " MaxSlots)
        LogSandbox("[F9] Слотов Invoke: " MaxSlots " | Слоты: " FormatSlots())
    }
}

CycleInvokeCD(*) {
    global InvokeCDMs, InvokeCDPresets, CtrlInvokeCD, LastInvokeTick, DryRunSilent
    curSec := InvokeCDMs // 1000
    nextSec := InvokeCDPresets[1]

    for idx, val in InvokeCDPresets {
        if (val = curSec) {
            nextSec := (idx < InvokeCDPresets.Length) ? InvokeCDPresets[idx + 1] : InvokeCDPresets[1]
            break
        }
    }

    InvokeCDMs := nextSec * 1000
    if (!DryRunSilent)
        CtrlInvokeCD.Value := nextSec
    if (InvokeCDMs = 0)
        LastInvokeTick := 0
    if (!DryRunSilent) {
        UpdateStatus()
        msg := (nextSec = 0) ? "КД Invoke: выкл" : "КД Invoke: " nextSec " сек"
        ShowTip(msg)
        LogSandbox("[F6] " msg)
    }
}

ResetMemory(*) {
    global Slots, Orbs, ChatMode, LastInvokeTick, LastForgeBindTick, ForgeSummonTick
    global LastSelfAlacSlotTick, LCtrlDownTick, LCtrlTapClean
    global PendingSpell, PendingSpellDrainMaxMs, AbortAfterOrbs, AsyncVerifyPending
    global GroupRecallFailCooldownUntil, LastInvokerSeenTick, LastInvokerAbsentTick, LastOrbActivityTick
    global DryRunSilent

    Slots := []
    Orbs := []
    PendingSpell := ""
    PendingSpellDrainMaxMs := 0
    AbortAfterOrbs := false
    AsyncVerifyPending := ""
    SetTimer(AsyncVerifyNoReleaseInvoke, 0)
    ChatMode := false
    LastInvokeTick := 0
    LastForgeBindTick := 0
    ForgeSummonTick := 0
    LastSelfAlacSlotTick := 0
    LCtrlDownTick := 0
    LCtrlTapClean := false
    GroupRecallFailCooldownUntil := 0
    LastInvokerSeenTick := 0
    LastInvokerAbsentTick := 0
    LastOrbActivityTick := 0
    CancelPendingForgeBind()
    ResetRButtonTrack()
    if (!DryRunSilent) {
        UpdateHud()
        InstallKeybdHook(true, true)
        InstallMouseHook(true, true)
        ShowTip("Память слотов, сфер, форжей, буфера и КД сброшена")
        LogSandbox("[F7] Память слотов, сфер, форжей, чата, буфера и КД сброшена")
    }
}
; === [КОНЕЦ ЧАСТИ 2/4] ===
; === [ЧАСТЬ 3/4: НАЧАЛО] ===
; === МОДУЛЬ SPELLVISION v3.2 (7x7 RGB + Поканальная хроматичность + Invoke R + Closed-Loop) ===
Vision_LoadSettings(filePath := "") {
    global IniFile, Spells, Vision_Enabled, CtrlVisionEnabled, Vision_AutoPassthrough, CtrlVisionPassthrough
    global Vision_Slot1RelX, Vision_Slot1RelY, Vision_Slot2RelX, Vision_Slot2RelY
    global Vision_InvokeRelX, Vision_InvokeRelY, Vision_PrimarySlot
    global Vision_Calib1, Vision_Calib2, Vision_Calibrated, Vision_Aligned
    global Vision_InvokeCalibrated, Vision_Templates, Vision_InvokeTemplate

    targetIni := (filePath != "") ? filePath : IniFile
    Vision_Enabled := (ParseInt(IniRead(targetIni, "SpellVision", "Enabled", "1"), 1, 0, 1) = 1)
    CtrlVisionEnabled.Value := Vision_Enabled ? 1 : 0
    Vision_AutoPassthrough := (ParseInt(IniRead(targetIni, "SpellVision", "AutoPassthrough", "1"), 1, 0, 1) = 1)
    CtrlVisionPassthrough.Value := Vision_AutoPassthrough ? 1 : 0

    Vision_Slot1RelX := ParseFloat(IniRead(targetIni, "SpellVision", "Slot1RelX", "0.8340"), 0.8340, 0.50, 0.99)
    Vision_Slot1RelY := ParseFloat(IniRead(targetIni, "SpellVision", "Slot1RelY", "0.8790"), 0.8790, 0.50, 0.99)
    Vision_Slot2RelX := ParseFloat(IniRead(targetIni, "SpellVision", "Slot2RelX", "0.9000"), 0.9000, 0.50, 0.99)
    Vision_Slot2RelY := ParseFloat(IniRead(targetIni, "SpellVision", "Slot2RelY", "0.8790"), 0.8790, 0.50, 0.99)
    Vision_InvokeRelX := ParseFloat(IniRead(targetIni, "SpellVision", "InvokeRelX", "0.9660"), 0.9660, 0.50, 0.995)
    Vision_InvokeRelY := ParseFloat(IniRead(targetIni, "SpellVision", "InvokeRelY", "0.9470"), 0.9470, 0.50, 0.995)

    Vision_PrimarySlot := ParseInt(IniRead(targetIni, "SpellVision", "PrimarySlot", "1"), 1, 1, 2)
    Vision_Calibrated := (ParseInt(IniRead(targetIni, "SpellVision", "Calibrated", "0"), 0, 0, 1) = 1)
    Vision_Aligned := (ParseInt(IniRead(targetIni, "SpellVision", "Aligned", "0"), 0, 0, 1) = 1)
    Vision_InvokeCalibrated := (ParseInt(IniRead(targetIni, "SpellVision", "InvokeCalibrated", "0"), 0, 0, 1) = 1)
    Vision_Calib1 := Vision_Calibrated
    Vision_Calib2 := Vision_Calibrated

    Vision_Templates := Map()
    for sp in Spells {
        hexStr := Trim(IniRead(targetIni, "SpellIcons7", sp.gameKey, ""))
        if (StrLen(hexStr) = 294) {
            arr := Vision_HexToPatch(hexStr)
            if (arr.Length = 147)
                Vision_Templates[sp.gameKey] := arr
        }
    }

    invHex := Trim(IniRead(targetIni, "SpellIcons7", "invoke_r", ""))
    if (StrLen(invHex) = 294) {
        arr := Vision_HexToPatch(invHex)
        Vision_InvokeTemplate := (arr.Length = 147) ? arr : []
    } else {
        Vision_InvokeTemplate := []
        Vision_InvokeCalibrated := false
    }
}

Vision_SaveCalibration(filePath := "") {
    global IniFile, Vision_Slot1RelX, Vision_Slot1RelY, Vision_Slot2RelX, Vision_Slot2RelY
    global Vision_InvokeRelX, Vision_InvokeRelY, Vision_PrimarySlot
    global Vision_Calibrated, Vision_Aligned, Vision_InvokeCalibrated
    targetIni := (filePath != "") ? filePath : IniFile
    IniWrite(Format("{:.4f}", Vision_Slot1RelX), targetIni, "SpellVision", "Slot1RelX")
    IniWrite(Format("{:.4f}", Vision_Slot1RelY), targetIni, "SpellVision", "Slot1RelY")
    IniWrite(Format("{:.4f}", Vision_Slot2RelX), targetIni, "SpellVision", "Slot2RelX")
    IniWrite(Format("{:.4f}", Vision_Slot2RelY), targetIni, "SpellVision", "Slot2RelY")
    IniWrite(Format("{:.4f}", Vision_InvokeRelX), targetIni, "SpellVision", "InvokeRelX")
    IniWrite(Format("{:.4f}", Vision_InvokeRelY), targetIni, "SpellVision", "InvokeRelY")
    IniWrite(Vision_PrimarySlot, targetIni, "SpellVision", "PrimarySlot")
    IniWrite(Vision_Calibrated ? 1 : 0, targetIni, "SpellVision", "Calibrated")
    IniWrite(Vision_Aligned ? 1 : 0, targetIni, "SpellVision", "Aligned")
    IniWrite(Vision_InvokeCalibrated ? 1 : 0, targetIni, "SpellVision", "InvokeCalibrated")
}

Vision_SaveTemplates(filePath := "") {
    global IniFile, Vision_Templates, Vision_InvokeTemplate
    targetIni := (filePath != "") ? filePath : IniFile
    for gameKey, patch in Vision_Templates {
        if (patch.Length = 147)
            IniWrite(Vision_PatchToHex(patch), targetIni, "SpellIcons7", gameKey)
    }
    if (Vision_InvokeTemplate.Length = 147)
        IniWrite(Vision_PatchToHex(Vision_InvokeTemplate), targetIni, "SpellIcons7", "invoke_r")
}

Vision_PatchToHex(patch) {
    out := ""
    for v in patch
        out .= Format("{:02X}", Max(0, Min(255, Round(v))))
    return out
}

Vision_HexToPatch(hexStr) {
    len := StrLen(hexStr)
    if (Mod(len, 2) != 0 || len = 0)
        return []
    count := len // 2
    arr := []
    Loop count {
        part := SubStr(hexStr, (A_Index - 1) * 2 + 1, 2)
        try
            arr.Push(Integer("0x" part))
        catch
            return []
    }
    return arr
}

Vision_IsBufferAllBlack(pixels, bw, bh) {
    if (!IsObject(pixels) || bw <= 0 || bh <= 0)
        return true
    total := bw * bh
    step := Max(1, total // 128)
    idx := 0
    while (idx < total) {
        off := idx * 4
        if (NumGet(pixels, off, "uchar") != 0
            || NumGet(pixels, off + 1, "uchar") != 0
            || NumGet(pixels, off + 2, "uchar") != 0)
            return false
        idx += step
    }
    return true
}

Vision_CanRun(dryRun := false) {
    global Vision_Enabled, Vision_Calibrated, Vision_Templates, Vision_MockCaptureFn
    if (!Vision_Enabled || !Vision_Calibrated || Vision_Templates.Count = 0)
        return false
    if (dryRun)
        return IsObject(Vision_MockCaptureFn)
    return true
}

Vision_ApplySlotCalibration(slotNum, rx, ry) {
    global Vision_Slot1RelX, Vision_Slot1RelY, Vision_Slot2RelX, Vision_Slot2RelY
    global Vision_InvokeRelX, Vision_InvokeRelY
    global Vision_Calib1, Vision_Calib2, Vision_Calibrated, Vision_Aligned, Vision_InvokeCalibrated

    if (slotNum = 2 && Vision_Calib1 && Abs(rx - Vision_Slot1RelX) < 0.025 && Abs(ry - Vision_Slot1RelY) < 0.025)
        return "OVERLAP"
    if (slotNum = 1 && Vision_Calib2 && Abs(rx - Vision_Slot2RelX) < 0.025 && Abs(ry - Vision_Slot2RelY) < 0.025)
        return "OVERLAP"

    if (slotNum = 1) {
        Vision_Slot1RelX := rx
        Vision_Slot1RelY := ry
        Vision_Calib1 := true
    } else {
        Vision_Slot2RelX := rx
        Vision_Slot2RelY := ry
        Vision_Calib2 := true
    }

    Vision_Aligned := false
    Vision_Calibrated := (Vision_Calib1 && Vision_Calib2)
    if (Vision_Calibrated && !Vision_InvokeCalibrated) {
        dx := Abs(Vision_Slot2RelX - Vision_Slot1RelX)
        Vision_InvokeRelX := Min(0.990, Max(Vision_Slot1RelX, Vision_Slot2RelX) + dx)
        Vision_InvokeRelY := Min(0.990, ((Vision_Slot1RelY + Vision_Slot2RelY) / 2.0) + 0.068)
    }
    return "OK"
}

Vision_CalibrateSlot(slotNum, *) {
    global TestGui, TestGuiVisible

    if (TestGuiVisible && IsObject(TestGui) && WinActive("ahk_id " TestGui.Hwnd)) {
        ShowTip("Калибровку Ctrl+Shift+1/2 нажимай внутри Warcraft III")
        return
    }

    if !GetActiveWindowCursorRel(&rx, &ry, &cx, &cy, &cw, &ch, &mx, &my)
        return

    if (rx < 0.70 || ry < 0.72) {
        ShowTip("Наведи курсор на иконку магии в правом нижнем углу (над Wex или над Exort)!", 2800)
        return
    }

    stepPx := Max(2, Round(ch * 0.0050))
    rad := stepPx * 3
    minX := Max(cx, mx - rad)
    minY := Max(cy, my - rad)
    bw := Min(cx + cw - 1, mx + rad) - minX + 1
    bh := Min(cy + ch - 1, my + rad) - minY + 1

    SetTimer(HideTip, 0)
    ToolTip()
    if Vision_CaptureRect(minX, minY, bw, bh, &pixels) {
        if Vision_IsBufferAllBlack(pixels, bw, bh) {
            msg := "ОШИБКА: BitBlt получил ЧЁРНЫЙ экран!`nЗапусти Warcraft III в оконном режиме без рамки (Borderless / -window)."
            ShowTip(msg, 4500)
            LogSandbox("[VISION] " msg)
            return
        }
        probe := Vision_Extract7x7(pixels, bw, bh, mx - minX, my - minY, stepPx)
        if Vision_IsEmptyPatch(probe) {
            msg := "ОШИБКА: здесь пустая ячейка (" Round(rx * 100, 1) "% / " Round(ry * 100, 1) "%)!`nПризови 2 магии: Слот 1 — над Wex (~83%), Слот 2 — над Exort (~90%)."
            ShowTip(msg, 4500)
            LogSandbox("[VISION] Отклонено (пустая ячейка): " Round(rx * 100, 1) "% / " Round(ry * 100, 1) "%")
            return
        }
    }

    if (Vision_ApplySlotCalibration(slotNum, rx, ry) = "OVERLAP") {
        otherLabel := (slotNum = 2) ? "Слотом 1" : "Слотом 2"
        ShowTip("Слот " slotNum " совпадает с " otherLabel "! Наведи на соседнюю иконку магии.", 3200)
        return
    }

    msg := (slotNum = 1)
        ? ("Слот магии 1 (над Wex) сохранён: " Round(rx * 100, 1) "% / " Round(ry * 100, 1) "%")
        : ("Слот магии 2 (над Exort) сохранён: " Round(rx * 100, 1) "% / " Round(ry * 100, 1) "% (жми Ctrl+Shift+3)")

    Vision_SaveCalibration()
    UpdateCalibrationLabels()
    ShowTip(msg, 2400)
    LogSandbox("[VISION] " msg)
}

Vision_CalibrateInvoke(*) {
    global Vision_InvokeRelX, Vision_InvokeRelY, Vision_InvokeCalibrated, Vision_InvokeTemplate
    global TestGui, TestGuiVisible

    if (TestGuiVisible && IsObject(TestGui) && WinActive("ahk_id " TestGui.Hwnd)) {
        ShowTip("Калибровку Ctrl+Shift+5 нажимай внутри Warcraft III на иконке Invoke (R)")
        return
    }

    if !GetActiveWindowCursorRel(&rx, &ry, &cx, &cy, &cw, &ch, &mx, &my)
        return

    if (rx < 0.72 || ry < 0.78) {
        ShowTip("Наведи курсор на иконку Invoke (R) в правом нижнем углу и нажми Ctrl+Shift+5!", 2800)
        return
    }

    stepPx := Max(2, Round(ch * 0.0050))
    rad := stepPx * 3
    minX := Max(cx, mx - rad)
    minY := Max(cy, my - rad)
    bw := Min(cx + cw - 1, mx + rad) - minX + 1
    bh := Min(cy + ch - 1, my + rad) - minY + 1

    SetTimer(HideTip, 0)
    ToolTip()
    if !Vision_CaptureRect(minX, minY, bw, bh, &pixels)
        return
    if Vision_IsBufferAllBlack(pixels, bw, bh) {
        ShowTip("BitBlt получил чёрный экран! Включи оконный режим без рамки (Borderless / -window).", 4000)
        return
    }

    patch := Vision_Extract7x7(pixels, bw, bh, mx - minX, my - minY, stepPx)
    if Vision_IsEmptyPatch(patch) {
        ShowTip("Здесь пустая ячейка! Наведи на иконку Invoke (R) с выделенным Инвокером.", 3000)
        return
    }

    Vision_InvokeRelX := rx
    Vision_InvokeRelY := ry
    Vision_InvokeTemplate := patch
    Vision_InvokeCalibrated := true
    Vision_SaveCalibration()
    Vision_SaveTemplates()
    UpdateCalibrationLabels()

    msg := "Иконка Invoke (R) сохранена (" Round(rx * 100, 1) "% / " Round(ry * 100, 1) "%) — авто-пропуск магазина/курьера готов!"
    ShowTip(msg, 2800)
    LogSandbox("[VISION] " msg)
}

Vision_CaptureRect(minX, minY, bw, bh, &pixels, &elapsedMs := 0) {
    pixels := ""
    elapsedMs := 0
    if (bw <= 0 || bh <= 0)
        return false

    freq := 0, t0 := 0, t1 := 0
    DllCall("kernel32\QueryPerformanceFrequency", "int64*", &freq)
    DllCall("kernel32\QueryPerformanceCounter", "int64*", &t0)

    hdcScreen := DllCall("user32\GetDC", "ptr", 0, "ptr")
    hdcMem := 0, hbm := 0, oldBm := 0
    ok := false

    try {
        if (hdcScreen) {
            hdcMem := DllCall("gdi32\CreateCompatibleDC", "ptr", hdcScreen, "ptr")
            hbm := DllCall("gdi32\CreateCompatibleBitmap", "ptr", hdcScreen, "int", bw, "int", bh, "ptr")
            if (hdcMem && hbm) {
                oldBm := DllCall("gdi32\SelectObject", "ptr", hdcMem, "ptr", hbm, "ptr")
                bltOk := DllCall("gdi32\BitBlt",
                    "ptr", hdcMem, "int", 0, "int", 0, "int", bw, "int", bh,
                    "ptr", hdcScreen, "int", minX, "int", minY,
                    "uint", 0x00CC0020, "int")

                DllCall("gdi32\SelectObject", "ptr", hdcMem, "ptr", oldBm, "ptr")
                oldBm := 0

                if (bltOk) {
                    bi := Buffer(40, 0)
                    NumPut("uint", 40, "int", bw, "int", -bh, "ushort", 1, "ushort", 32, "uint", 0, bi, 0)
                    buf := Buffer(bw * bh * 4, 0)
                    if DllCall("gdi32\GetDIBits",
                        "ptr", hdcMem, "ptr", hbm, "uint", 0, "uint", bh,
                        "ptr", buf, "ptr", bi, "uint", 0, "int") {
                        pixels := buf
                        ok := true
                    }
                }
            }
        }
    } finally {
        if (hdcMem && oldBm)
            DllCall("gdi32\SelectObject", "ptr", hdcMem, "ptr", oldBm, "ptr")
        if (hbm)
            DllCall("gdi32\DeleteObject", "ptr", hbm, "int")
        if (hdcMem)
            DllCall("gdi32\DeleteDC", "ptr", hdcMem, "int")
        if (hdcScreen)
            DllCall("user32\ReleaseDC", "ptr", 0, "ptr", hdcScreen, "int")
    }

    DllCall("kernel32\QueryPerformanceCounter", "int64*", &t1)
    elapsedMs := (freq > 0) ? Round((t1 - t0) * 1000.0 / freq, 2) : 0
    return ok
}

Vision_CaptureSlotsEx(padPx := 10, includeInvoke := true) {
    global Vision_Slot1RelX, Vision_Slot1RelY, Vision_Slot2RelX, Vision_Slot2RelY
    global Vision_InvokeRelX, Vision_InvokeRelY, Vision_InvokeCalibrated
    global Vision_MockCaptureFn, DryRunSilent

    if (DryRunSilent && IsObject(Vision_MockCaptureFn))
        return Vision_MockCaptureFn.Call(padPx, includeInvoke)

    hwnd := WinActive("A")
    if (!hwnd)
        return ""

    try WinGetClientPos(&cx, &cy, &cw, &ch, "ahk_id " hwnd)
    catch
        return ""
    if (cw <= 0 || ch <= 0)
        return ""

    s1x := cx + Round(cw * Vision_Slot1RelX)
    s1y := cy + Round(ch * Vision_Slot1RelY)
    s2x := cx + Round(cw * Vision_Slot2RelX)
    s2y := cy + Round(ch * Vision_Slot2RelY)
    rx  := cx + Round(cw * Vision_InvokeRelX)
    ry  := cy + Round(ch * Vision_InvokeRelY)

    stepPx := Max(2, Round(ch * 0.0050))
    rad := stepPx * 3
    margin := rad + Max(0, padPx)

    needR := (includeInvoke && Vision_InvokeCalibrated) || (includeInvoke = "force")
    minX := Max(cx, Min(s1x, s2x, needR ? rx : s1x) - margin)
    minY := Max(cy, Min(s1y, s2y, needR ? ry : s1y) - margin)
    maxX := Min(cx + cw - 1, Max(s1x, s2x, needR ? rx : s2x) + margin)
    maxY := Min(cy + ch - 1, Max(s1y, s2y, needR ? ry : s2y) + margin)
    bw := maxX - minX + 1
    bh := maxY - minY + 1

    if !Vision_CaptureRect(minX, minY, bw, bh, &pixels, &elapsedMs)
        return ""

    return {
        pixels: pixels,
        bw: bw, bh: bh,
        cx: cx, cy: cy, cw: cw, ch: ch,
        minX: minX, minY: minY,
        s1x: s1x - minX, s1y: s1y - minY,
        s2x: s2x - minX, s2y: s2y - minY,
        hasR: needR,
        rx: rx - minX, ry: ry - minY,
        stepPx: stepPx,
        ms: elapsedMs
    }
}

Vision_GetSlotPatch(cap, slotNum, dx := 0, dy := 0) {
    if (slotNum = 3)
        sx := cap.rx + dx, sy := cap.ry + dy
    else
        sx := (slotNum = 1 ? cap.s1x : cap.s2x) + dx, sy := (slotNum = 1 ? cap.s1y : cap.s2y) + dy
    return Vision_Extract7x7(cap.pixels, cap.bw, cap.bh, sx, sy, cap.stepPx)
}

Vision_Extract7x7(pixels, bw, bh, centerX, centerY, stepPx) {
    out := []
    for dy in [-3, -2, -1, 0, 1, 2, 3] {
        py := Max(0, Min(bh - 1, centerY + dy * stepPx))
        for dx in [-3, -2, -1, 0, 1, 2, 3] {
            px := Max(0, Min(bw - 1, centerX + dx * stepPx))
            off := (py * bw + px) * 4
            b := NumGet(pixels, off, "uchar")
            g := NumGet(pixels, off + 1, "uchar")
            r := NumGet(pixels, off + 2, "uchar")
            out.Push(r, g, b)
        }
    }
    return out
}

; Порог 42/45: отличает реально пустой чёрный слот WC3 от тёмных иконок (Ghost Walk/EMP) на 0.35x КД
Vision_IsEmptyPatch(patch) {
    if (patch.Length != 147)
        return true
    maxVal := 0
    sumL := 0.0, sumL2 := 0.0
    Loop 49 {
        idx := (A_Index - 1) * 3 + 1
        r := patch[idx], g := patch[idx + 1], b := patch[idx + 2]
        if (r > maxVal)
            maxVal := r
        if (g > maxVal)
            maxVal := g
        if (b > maxVal)
            maxVal := b
        l := 0.299 * r + 0.587 * g + 0.114 * b
        sumL += l
        sumL2 += l * l
    }
    meanL := sumL / 49.0
    varL := (sumL2 / 49.0) - (meanL * meanL)
    return (maxVal < 42 && varL < 45.0)
}

; Сравнение 7x7 патчей: устойчиво к затемнению, КД-пирогу, синему тинту и курсору; не путает одноцветные иконки
Vision_ComparePatches(p, t) {
    global Vision_CompareCallCount
    Vision_CompareCallCount += 1
    if (p.Length != 147 || t.Length != 147)
        return -1.0

    ; 1. Быстрый путь: глобальный RGB-NCC + Luma-NCC
    meanP := 0.0, meanT := 0.0
    Loop 147 {
        meanP += p[A_Index]
        meanT += t[A_Index]
    }
    meanP /= 147.0
    meanT /= 147.0

    numRGB := 0.0, denP := 0.0, denT := 0.0
    Loop 147 {
        dp := p[A_Index] - meanP
        dt := t[A_Index] - meanT
        numRGB += dp * dt
        denP += dp * dp
        denT += dt * dt
    }
    nccRGB := (denP > 1.0 && denT > 1.0) ? (numRGB / Sqrt(denP * denT)) : -1.0

    lp := [], lt := []
    meanLP := 0.0, meanLT := 0.0
    meanPR := 0.0, meanPG := 0.0, meanPB := 0.0
    meanTR := 0.0, meanTG := 0.0, meanTB := 0.0
    Loop 49 {
        idx := (A_Index - 1) * 3 + 1
        pr := p[idx], pg := p[idx + 1], pb := p[idx + 2]
        tr := t[idx], tg := t[idx + 1], tb := t[idx + 2]
        meanPR += pr, meanPG += pg, meanPB += pb
        meanTR += tr, meanTG += tg, meanTB += tb
        vp := 0.299 * pr + 0.587 * pg + 0.114 * pb
        vt := 0.299 * tr + 0.587 * tg + 0.114 * tb
        lp.Push(vp), lt.Push(vt)
        meanLP += vp, meanLT += vt
    }
    meanLP /= 49.0, meanLT /= 49.0
    meanPR /= 49.0, meanPG /= 49.0, meanPB /= 49.0
    meanTR /= 49.0, meanTG /= 49.0, meanTB /= 49.0

    numL := 0.0, denLP := 0.0, denLT := 0.0
    Loop 49 {
        dp := lp[A_Index] - meanLP
        dt := lt[A_Index] - meanLT
        numL += dp * dt
        denLP += dp * dp
        denLT += dt * dt
    }
    nccLuma := (denLP > 1.0 && denLT > 1.0) ? (numL / Sqrt(denLP * denLT)) : -1.0
    scoreFull := 0.65 * nccRGB + 0.35 * nccLuma
    if (scoreFull >= 0.88)
        return scoreFull

    bestScore := scoreFull

    ; 2. Поканальный NCC с защитой от смены цвета (синий тинт «нет маны» без путаницы Красный vs Синий)
    ratioR := (meanTR > 4.0) ? (meanPR / meanTR) : 1.0
    ratioG := (meanTG > 4.0) ? (meanPG / meanTG) : 1.0
    ratioB := (meanTB > 4.0) ? (meanPB / meanTB) : 1.0
    isPlausibleBlueShift := (ratioR <= 1.25 && ratioG <= 1.25
        && ratioB >= ratioR * 0.90
        && ratioB <= Max(0.10, ratioR) * 5.2
        && ratioR <= Max(0.10, ratioB) * 1.45)

    if (isPlausibleBlueShift) {
        chanSum := 0.0, chanCnt := 0
        for chOff in [0, 1, 2] {
            mP := (chOff = 0) ? meanPR : (chOff = 1 ? meanPG : meanPB)
            mT := (chOff = 0) ? meanTR : (chOff = 1 ? meanTG : meanTB)
            nC := 0.0, dPC := 0.0, dTC := 0.0
            Loop 49 {
                idx := (A_Index - 1) * 3 + 1 + chOff
                dp := p[idx] - mP
                dt := t[idx] - mT
                nC += dp * dt, dPC += dp * dp, dTC += dt * dt
            }
            if (dTC > 25.0) {
                chanSum += (dPC > 4.0) ? (nC / Sqrt(dPC * dTC)) : -1.0
                chanCnt += 1
            }
        }
        if (chanCnt >= 2) {
            scorePerChan := (chanSum / chanCnt) * 0.96
            if (scorePerChan > bestScore)
                bestScore := scorePerChan
        }
    }

    ; 3. Усечённая поканальная хроматичность (36 из 49) — устойчива к КД-пирогу
    crP := [], cgP := [], cbP := []
    crT := [], cgT := [], cbT := []
    cOrder := [], cErrs := []
    Loop 49 {
        i := A_Index
        idx := (i - 1) * 3 + 1
        pr := p[idx], pg := p[idx + 1], pb := p[idx + 2]
        tr := t[idx], tg := t[idx + 1], tb := t[idx + 2]
        sp := pr + pg + pb
        st := tr + tg + tb
        rp := (sp >= 18) ? (pr / sp) : 0.3333
        gp := (sp >= 18) ? (pg / sp) : 0.3333
        bp := (sp >= 18) ? (pb / sp) : 0.3333
        rt := (st >= 18) ? (tr / st) : 0.3333
        gt := (st >= 18) ? (tg / st) : 0.3333
        bt := (st >= 18) ? (tb / st) : 0.3333
        crP.Push(rp), cgP.Push(gp), cbP.Push(bp)
        crT.Push(rt), cgT.Push(gt), cbT.Push(bt)
        cErrs.Push((Abs(rp - rt) + Abs(gp - gt) + Abs(bp - bt)) * 0.5)
        cOrder.Push(i)
    }

    Loop 48 {
        i := A_Index + 1
        keyIdx := cOrder[i]
        keyErr := cErrs[keyIdx]
        j := i - 1
        while (j >= 1 && cErrs[cOrder[j]] > keyErr) {
            cOrder[j + 1] := cOrder[j]
            j -= 1
        }
        cOrder[j + 1] := keyIdx
    }

    keepN := 36
    sumErr36 := 0.0
    mCrP := 0.0, mCgP := 0.0, mCbP := 0.0
    mCrT := 0.0, mCgT := 0.0, mCbT := 0.0
    Loop keepN {
        k := cOrder[A_Index]
        sumErr36 += cErrs[k]
        mCrP += crP[k], mCgP += cgP[k], mCbP += cbP[k]
        mCrT += crT[k], mCgT += cgT[k], mCbT += cbT[k]
    }
    mCrP /= keepN, mCgP /= keepN, mCbP /= keepN
    mCrT /= keepN, mCgT /= keepN, mCbT /= keepN

    nCr := 0.0, dCrP := 0.0, dCrT := 0.0
    nCg := 0.0, dCgP := 0.0, dCgT := 0.0
    nCb := 0.0, dCbP := 0.0, dCbT := 0.0
    Loop keepN {
        k := cOrder[A_Index]
        dp := crP[k] - mCrP, dt := crT[k] - mCrT, nCr += dp * dt, dCrP += dp * dp, dCrT += dt * dt
        dp := cgP[k] - mCgP, dt := cgT[k] - mCgT, nCg += dp * dt, dCgP += dp * dp, dCgT += dt * dt
        dp := cbP[k] - mCbP, dt := cbT[k] - mCbT, nCb += dp * dt, dCbP += dp * dp, dCbT += dt * dt
    }
    cSum := 0.0, cCnt := 0
    if (dCrT > 0.002) {
        cSum += (dCrP > 0.0005) ? (nCr / Sqrt(dCrP * dCrT)) : -1.0
        cCnt += 1
    }
    if (dCgT > 0.002) {
        cSum += (dCgP > 0.0005) ? (nCg / Sqrt(dCgP * dCgT)) : -1.0
        cCnt += 1
    }
    if (dCbT > 0.002) {
        cSum += (dCbP > 0.0005) ? (nCb / Sqrt(dCbP * dCbT)) : -1.0
        cCnt += 1
    }
    meanChromaSim36 := 1.0 - (sumErr36 / keepN)
    if (cCnt >= 1 && meanChromaSim36 >= 0.72) {
        nccChroma36 := cSum / cCnt
        scorePie := (0.70 * nccChroma36 + 0.30 * meanChromaSim36) * 0.94
        if (scorePie > bestScore)
            bestScore := scorePie
    }

    ; 4. Усечённый поканальный RGB-NCC + Luma-NCC (36 из 49) — устойчив к 20% курсору
    gain := (meanLP > 4.0) ? (meanLT / meanLP) : 1.0
    rOrder := [], rErrs := []
    Loop 49 {
        i := A_Index
        idx := (i - 1) * 3 + 1
        err := (Abs(p[idx] * gain - t[idx]) + Abs(p[idx + 1] * gain - t[idx + 1]) + Abs(p[idx + 2] * gain - t[idx + 2])) / 765.0
        rErrs.Push(err)
        rOrder.Push(i)
    }
    Loop 48 {
        i := A_Index + 1
        keyIdx := rOrder[i]
        keyErr := rErrs[keyIdx]
        j := i - 1
        while (j >= 1 && rErrs[rOrder[j]] > keyErr) {
            rOrder[j + 1] := rOrder[j]
            j -= 1
        }
        rOrder[j + 1] := keyIdx
    }

    sumRErr36 := 0.0
    mR_P := 0.0, mG_P := 0.0, mB_P := 0.0
    mR_T := 0.0, mG_T := 0.0, mB_T := 0.0
    mL_P := 0.0, mL_T := 0.0
    Loop keepN {
        k := rOrder[A_Index]
        sumRErr36 += rErrs[k]
        idx := (k - 1) * 3 + 1
        mR_P += p[idx], mG_P += p[idx + 1], mB_P += p[idx + 2]
        mR_T += t[idx], mG_T += t[idx + 1], mB_T += t[idx + 2]
        mL_P += lp[k],  mL_T += lt[k]
    }
    mR_P /= keepN, mG_P /= keepN, mB_P /= keepN
    mR_T /= keepN, mG_T /= keepN, mB_T /= keepN
    mL_P /= keepN, mL_T /= keepN

    nR := 0.0, dRP := 0.0, dRT := 0.0
    nG := 0.0, dGP := 0.0, dGT := 0.0
    nB := 0.0, dBP := 0.0, dBT := 0.0
    nL36 := 0.0, dLP36 := 0.0, dLT36 := 0.0
    Loop keepN {
        k := rOrder[A_Index]
        idx := (k - 1) * 3 + 1
        dp := p[idx]     - mR_P, dt := t[idx]     - mR_T, nR += dp * dt, dRP += dp * dp, dRT += dt * dt
        dp := p[idx + 1] - mG_P, dt := t[idx + 1] - mG_T, nG += dp * dt, dGP += dp * dp, dGT += dt * dt
        dp := p[idx + 2] - mB_P, dt := t[idx + 2] - mB_T, nB += dp * dt, dBP += dp * dp, dBT += dt * dt
        dp := lp[k]      - mL_P, dt := lt[k]      - mL_T, nL36 += dp * dt, dLP36 += dp * dp, dLT36 += dt * dt
    }
    meanRGBSim36 := 1.0 - (sumRErr36 / keepN)
    if (dLP36 > 20.0 && dLT36 > 20.0 && meanRGBSim36 >= 0.78) {
        nccL36 := nL36 / Sqrt(dLP36 * dLT36)
        rSum := 0.0, rCnt := 0
        if (dRT > 20.0) {
            rSum += (dRP > 4.0) ? (nR / Sqrt(dRP * dRT)) : -1.0
            rCnt += 1
        }
        if (dGT > 20.0) {
            rSum += (dGP > 4.0) ? (nG / Sqrt(dGP * dGT)) : -1.0
            rCnt += 1
        }
        if (dBT > 20.0) {
            rSum += (dBP > 4.0) ? (nB / Sqrt(dBP * dBT)) : -1.0
            rCnt += 1
        }
        nccC36 := (rCnt > 0) ? (rSum / rCnt) : nccL36
        scoreCursor := (0.55 * nccC36 + 0.45 * nccL36) * 0.93
        if (scoreCursor > bestScore)
            bestScore := scoreCursor
    }

    return Max(-1.0, Min(1.0, bestScore))
}

Vision_MatchPatch(patch, &bestScore := 0.0, &isEmpty := false) {
    global Vision_Templates
    bestScore := -1.0
    secondScore := -1.0
    bestKey := ""

    isEmpty := Vision_IsEmptyPatch(patch)
    if (isEmpty || Vision_Templates.Count = 0)
        return ""

    for gameKey, tmpl in Vision_Templates {
        sc := Vision_ComparePatches(patch, tmpl)
        if (sc > bestScore) {
            secondScore := bestScore
            bestScore := sc
            bestKey := gameKey
        } else if (sc > secondScore) {
            secondScore := sc
        }
    }

    if (bestScore >= 0.78 || (bestScore >= 0.65 && (bestScore - secondScore) >= 0.07))
        return bestKey
    return ""
}

Vision_MatchSlotInCap(cap, slotNum, &bestScore := 0.0, &isEmpty := false, centerOnly := false, &matchDx := 0, &matchDy := 0, skipCenter := false) {
    global Vision_Aligned
    matchDx := 0, matchDy := 0
    if (!skipCenter) {
        p0 := Vision_GetSlotPatch(cap, slotNum, 0, 0)
        k := Vision_MatchPatch(p0, &bestScore, &isEmpty)
        if (k != "" || isEmpty || centerOnly)
            return k
    } else {
        if (centerOnly || isEmpty)
            return ""
    }

    rad := cap.stepPx * 3
    baseX := (slotNum = 1) ? cap.s1x : cap.s2x
    baseY := (slotNum = 1) ? cap.s1y : cap.s2y
    bestKey := ""
    bestSc := bestScore
    bestOffX := 0, bestOffY := 0

    offsets := Vision_Aligned
        ? [[-4, 0], [4, 0], [0, -4], [0, 4]]
        : [[-8, 0], [-4, 0], [4, 0], [8, 0], [0, -4], [0, 4], [-4, -4], [4, 4]]

    for off in offsets {
        px := baseX + off[1]
        py := baseY + off[2]
        if (px < rad || px > cap.bw - 1 - rad || py < rad || py > cap.bh - 1 - rad)
            continue
        cand := Vision_Extract7x7(cap.pixels, cap.bw, cap.bh, px, py, cap.stepPx)
        ck := Vision_MatchPatch(cand, &sc, &emp)
        if (!emp && ck != "" && sc >= 0.82 && sc > bestSc) {
            bestSc := sc
            bestKey := ck
            bestOffX := off[1]
            bestOffY := off[2]
        }
    }

    if (bestKey != "") {
        bestScore := bestSc
        matchDx := bestOffX
        matchDy := bestOffY
        return bestKey
    }
    return ""
}

Vision_CheckSingleSpellAtSlot(cap, slotNum, expectedKey, &matchDx := 0, &matchDy := 0) {
    global Vision_Templates, Vision_Aligned
    matchDx := 0, matchDy := 0
    if !Vision_Templates.Has(expectedKey)
        return false

    tmpl := Vision_Templates[expectedKey]
    p0 := Vision_GetSlotPatch(cap, slotNum, 0, 0)
    if !Vision_IsEmptyPatch(p0) {
        sc0 := Vision_ComparePatches(p0, tmpl)
        if (sc0 >= 0.78)
            return true
        if (sc0 >= 0.65 && Vision_MatchPatch(p0) = expectedKey)
            return true
    }

    rad := cap.stepPx * 3
    baseX := (slotNum = 1) ? cap.s1x : cap.s2x
    baseY := (slotNum = 1) ? cap.s1y : cap.s2y
    offsets := Vision_Aligned
        ? [[-4, 0], [4, 0], [0, -4], [0, 4], [-4, -4], [4, 4]]
        : [[-4, 0], [4, 0], [0, -4], [0, 4], [-4, -4], [4, 4], [-8, 0], [8, 0]]

    for off in offsets {
        px := baseX + off[1]
        py := baseY + off[2]
        if (px < rad || px > cap.bw - 1 - rad || py < rad || py > cap.bh - 1 - rad)
            continue
        cand := Vision_Extract7x7(cap.pixels, cap.bw, cap.bh, px, py, cap.stepPx)
        if (!Vision_IsEmptyPatch(cand) && Vision_ComparePatches(cand, tmpl) >= 0.82) {
            matchDx := off[1]
            matchDy := off[2]
            return true
        }
    }
    return false
}

; Проверка готовности магии по Vision v3.2: 4 квадранта (иммунитет к сдвигу 1-2 px) + общая яркость + OOM + глубокий КД
Vision_IsSpellReadyInCap(cap, gameKey, knownSlotNum := 0, knownDx := 0, knownDy := 0) {
    global Vision_Templates, Vision_PrimarySlot, Slots
    if (!IsObject(cap) || !Vision_Templates.Has(gameKey))
        return true

    t := Vision_Templates[gameKey]
    if (t.Length != 147)
        return true

    slotNum := 0, mdx := 0, mdy := 0
    if (knownSlotNum = 1 || knownSlotNum = 2) {
        slotNum := knownSlotNum, mdx := knownDx, mdy := knownDy
    } else if Vision_CheckSingleSpellAtSlot(cap, 1, gameKey, &mdx, &mdy) {
        slotNum := 1
    } else if Vision_CheckSingleSpellAtSlot(cap, 2, gameKey, &mdx, &mdy) {
        slotNum := 2
    }

    ; Если шаблон не опознан (например, >85% КД-пирога), проверяем затемнение на ожидаемом слоте (не ломая кейс с курсором)
    if (slotNum = 0) {
        if !HasSpell(gameKey)
            return true
        memPos := (Slots.Length >= 1 && Slots[1] = gameKey) ? 1 : 2
        physSlot := (Vision_PrimarySlot = 2) ? (memPos = 1 ? 2 : 1) : memPos
        pFb := Vision_GetSlotPatch(cap, physSlot, 0, 0)
        if (pFb.Length != 147 || Vision_IsEmptyPatch(pFb))
            return true
        mLP := 0.0, mLT := 0.0
        Loop 49 {
            idx := (A_Index - 1) * 3 + 1
            mLP += 0.299 * pFb[idx] + 0.587 * pFb[idx + 1] + 0.114 * pFb[idx + 2]
            mLT += 0.299 * t[idx]   + 0.587 * t[idx + 1]   + 0.114 * t[idx + 2]
        }
        mLP /= 49.0, mLT /= 49.0
        if (mLT >= 30.0 && mLP < mLT * 0.72)
            return false
        return true
    }

    p := Vision_GetSlotPatch(cap, slotNum, mdx, mdy)
    if (p.Length != 147)
        return true

    meanLP := 0.0, meanLT := 0.0
    meanPR := 0.0, meanTR := 0.0, meanPB := 0.0, meanTB := 0.0
    qP := [0.0, 0.0, 0.0, 0.0]
    qT := [0.0, 0.0, 0.0, 0.0]

    Loop 49 {
        i := A_Index
        row := (i - 1) // 7
        col := Mod(i - 1, 7)
        idx := (i - 1) * 3 + 1
        pr := p[idx], pg := p[idx + 1], pb := p[idx + 2]
        tr := t[idx], tg := t[idx + 1], tb := t[idx + 2]
        lp := 0.299 * pr + 0.587 * pg + 0.114 * pb
        lt := 0.299 * tr + 0.587 * tg + 0.114 * tb
        meanLP += lp, meanLT += lt
        meanPR += pr, meanTR += tr
        meanPB += pb, meanTB += tb

        if (row <= 2 && col <= 2) {
            qP[1] += lp, qT[1] += lt
        } else if (row <= 2 && col >= 4) {
            qP[2] += lp, qT[2] += lt
        } else if (row >= 4 && col <= 2) {
            qP[3] += lp, qT[3] += lt
        } else if (row >= 4 && col >= 4) {
            qP[4] += lp, qT[4] += lt
        }
    }
    meanLP /= 49.0, meanLT /= 49.0
    meanPR /= 49.0, meanTR /= 49.0
    meanPB /= 49.0, meanTB /= 49.0

    ; 1. Общее затемнение КД
    if (meanLT >= 30.0 && meanLP < meanLT * 0.80)
        return false

    ; 2. Сектор КД-пирога по 4 квадрантам (9 точек на квадрант -> устойчиво к сдвигу 1-2 px)
    Loop 4 {
        avgP := qP[A_Index] / 9.0
        avgT := qT[A_Index] / 9.0
        if (avgT >= 45.0 && avgP < avgT * 0.68)
            return false
    }

    ; 3. Нет маны: синий тинт WC3 (красный резко упал, синий остался/вырос)
    if (meanTR >= 40.0 && meanTB >= 10.0) {
        ratioR := meanPR / meanTR
        ratioB := meanPB / meanTB
        if (ratioR < 0.72 && ratioB >= ratioR * 1.30)
            return false
    }

    return true
}
Vision_IsSpellReadyForCap(cap, gameKey) {
    if !IsObject(cap)
        return true
    sNum := 0, sDx := 0, sDy := 0
    if (cap.HasOwnProp("foundSlotNum") && cap.foundSlotNum > 0)
        sNum := cap.foundSlotNum, sDx := cap.foundDx, sDy := cap.foundDy
    else if (cap.HasOwnProp("matchedS1") && cap.matchedS1 = gameKey)
        sNum := 1, sDx := cap.s1dx, sDy := cap.s1dy
    else if (cap.HasOwnProp("matchedS2") && cap.matchedS2 = gameKey)
        sNum := 2, sDx := cap.s2dx, sDy := cap.s2dy
    return Vision_IsSpellReadyInCap(cap, gameKey, sNum, sDx, sDy)
}
; Проверка контекста Инвокера по иконке Invoke (R) с 4 малыми сдвигами (макс. +4 сравнения, Тест 43 <= 25 сохранён)
Vision_IsInvokerSelected(cap, k1 := "", k2 := "", &invokeScore := 0.0) {
    global Vision_InvokeCalibrated, Vision_InvokeTemplate
    invokeScore := -1.0

    if (k1 != "" || k2 != "")
        return true

    if (!Vision_InvokeCalibrated || Vision_InvokeTemplate.Length != 147 || !cap.HasOwnProp("hasR") || !cap.hasR)
        return true

    rPatch := Vision_GetSlotPatch(cap, 3, 0, 0)
    if !Vision_IsEmptyPatch(rPatch) {
        invokeScore := Vision_ComparePatches(rPatch, Vision_InvokeTemplate)
        if (invokeScore >= 0.64)
            return true
    }

    rad := cap.stepPx * 3
    for off in [[-4, 0], [4, 0], [0, -4], [0, 4]] {
        px := cap.rx + off[1]
        py := cap.ry + off[2]
        if (px < rad || px > cap.bw - 1 - rad || py < rad || py > cap.bh - 1 - rad)
            continue
        cand := Vision_Extract7x7(cap.pixels, cap.bw, cap.bh, px, py, cap.stepPx)
        if Vision_IsEmptyPatch(cand)
            continue
        sc := Vision_ComparePatches(cand, Vision_InvokeTemplate)
        if (sc > invokeScore)
            invokeScore := sc
        if (sc >= 0.64)
            return true
    }
    return false
}

; Быстрая проверка для ручного трекинга Q/W/E/R (~1 мс): защищает Orbs/Slots при открытом магазине/курьере
Vision_QuickIsInvoker() {
    global Vision_AutoPassthrough, LastInvokerSeenTick, GroupRecallFailCooldownUntil
    if (!Vision_CanRun(false) || !Vision_AutoPassthrough)
        return true
    now := NowTick()
    if (LastInvokerSeenTick > 0 && (now - LastInvokerSeenTick <= 250))
        return true
    cap := Vision_CaptureSlotsEx(6, true)
    if (!IsObject(cap) || Vision_IsBufferAllBlack(cap.pixels, cap.bw, cap.bh))
        return true
    k1 := Vision_MatchSlotInCap(cap, 1, &sc1, &e1, true)
    k2 := Vision_MatchSlotInCap(cap, 2, &sc2, &e2, true)
    if (k1 != "" || k2 != "") {
        LastInvokerSeenTick := now
        GroupRecallFailCooldownUntil := 0
        return true
    }
    ok := Vision_IsInvokerSelected(cap, "", "")
    if (ok) {
        LastInvokerSeenTick := now
        GroupRecallFailCooldownUntil := 0
    } else {
        LastInvokerSeenTick := 0
    }
    return ok
}

Vision_FindPatchNearSlot(cap, slotNum, templatePatch, searchRange := 32) {
    baseX := (slotNum = 1) ? cap.s1x : cap.s2x
    baseY := (slotNum = 1) ? cap.s1y : cap.s2y
    rad := cap.stepPx * 3

    bestScore := -1.0
    bestDx := 0
    bestDy := 0

    step := 4
    lim := (searchRange // step) * step
    dy := -lim
    while (dy <= lim) {
        py := baseY + dy
        if (py >= rad && py <= cap.bh - 1 - rad) {
            dx := -lim
            while (dx <= lim) {
                px := baseX + dx
                if (px >= rad && px <= cap.bw - 1 - rad) {
                    cand := Vision_Extract7x7(cap.pixels, cap.bw, cap.bh, px, py, cap.stepPx)
                    sc := Vision_ComparePatches(cand, templatePatch)
                    if (sc > bestScore) {
                        bestScore := sc
                        bestDx := dx
                        bestDy := dy
                    }
                }
                dx += step
            }
        }
        dy += step
    }

    cDx := bestDx, cDy := bestDy
    Loop 7 {
        dy := cDy - 4 + A_Index
        if (Abs(dy) > searchRange)
            continue
        py := baseY + dy
        if (py < rad || py > cap.bh - 1 - rad)
            continue
        Loop 7 {
            dx := cDx - 4 + A_Index
            if (Abs(dx) > searchRange)
                continue
            px := baseX + dx
            if (px < rad || px > cap.bw - 1 - rad)
                continue
            cand := Vision_Extract7x7(cap.pixels, cap.bw, cap.bh, px, py, cap.stepPx)
            sc := Vision_ComparePatches(cand, templatePatch)
            if (sc > bestScore) {
                bestScore := sc
                bestDx := dx
                bestDy := dy
            }
        }
    }

    return {score: bestScore, dx: bestDx, dy: bestDy}
}

Vision_SameSpellSet(arrA, arrB) {
    if (arrA.Length != arrB.Length)
        return false
    for a in arrA {
        if !ArrayContains(arrB, a)
            return false
    }
    return true
}

Vision_SameSpellOrder(arrA, arrB) {
    if (arrA.Length != arrB.Length)
        return false
    for idx, a in arrA {
        if (a != arrB[idx])
            return false
    }
    return true
}

Vision_MergeVisibleSlots(curSlots, k1, empty1, k2, empty2, maxSlots, primarySlot := 1, matchedMemKey := "", &preservedKey := "") {
    preservedKey := ""
    if (k1 = "" && k2 = "")
        return curSlots.Clone()

    kNew := (primarySlot = 2) ? k2 : k1
    eNew := (primarySlot = 2) ? empty2 : empty1
    kOld := (primarySlot = 2) ? k1 : k2
    eOld := (primarySlot = 2) ? empty1 : empty2

    if (kNew != "" && kOld != "" && kNew != kOld) {
        res := [kNew]
        if (maxSlots >= 2)
            res.Push(kOld)
        return res
    }

    if (kNew != "") {
        res := [kNew]
        if (maxSlots >= 2 && !eOld) {
            if (matchedMemKey != "" && matchedMemKey != kNew) {
                res.Push(matchedMemKey)
            } else {
                for oldKey in curSlots {
                    if (oldKey != kNew) {
                        res.Push(oldKey)
                        preservedKey := oldKey
                        break
                    }
                }
            }
        }
        return res
    }

    if (!eNew) {
        newKey := ""
        if (matchedMemKey != "" && matchedMemKey != kOld) {
            newKey := matchedMemKey
        } else {
            for oldKey in curSlots {
                if (oldKey != kOld) {
                    newKey := oldKey
                    preservedKey := oldKey
                    break
                }
            }
        }
        if (newKey != "") {
            res := [newKey]
            if (maxSlots >= 2)
                res.Push(kOld)
            return res
        }
    }

    return [kOld]
}

Vision_InspectAndSync(&invokerSelected := true, &ms := 0, dryRun := false, &wasBlackFrame := false, &lastCap := "") {
    global Vision_AutoPassthrough, Vision_PrimarySlot, Vision_Templates, Slots, Orbs, MaxSlots, UseTurboFIFO
    global LastInvokerSeenTick, LastInvokerAbsentTick, GroupRecallFailCooldownUntil
    global TestGui, TestGuiVisible

    invokerSelected := true
    wasBlackFrame := false
    lastCap := ""
    ms := 0

    if !Vision_CanRun(dryRun)
        return false
    if (!dryRun && TestGuiVisible && IsObject(TestGui) && WinActive("ahk_id " TestGui.Hwnd))
        return false

    cap := Vision_CaptureSlotsEx(10, true)
    if !IsObject(cap)
        return false
    ms := cap.ms

    if Vision_IsBufferAllBlack(cap.pixels, cap.bw, cap.bh) {
        wasBlackFrame := true
        LogSandbox("[VISION] Чёрный кадр BitBlt (эксклюзивный Fullscreen?) — работа по памяти")
        return false
    }

    lastCap := cap
    dx1 := 0, dy1 := 0, dx2 := 0, dy2 := 0
    k1 := Vision_MatchSlotInCap(cap, 1, &sc1, &empty1, true, &dx1, &dy1)
    k2 := Vision_MatchSlotInCap(cap, 2, &sc2, &empty2, true, &dx2, &dy2)

    if (Vision_AutoPassthrough && k1 = "" && k2 = "") {
        invokerSelected := Vision_IsInvokerSelected(cap, "", "", &rScore)
        if (!invokerSelected) {
            LastInvokerSeenTick := 0
            if (!dryRun && LastInvokerAbsentTick = 0)
                LastInvokerAbsentTick := NowTick()
            LogSandbox("[VISION] Выделен НЕ Инвокер (магазин/курьер/форж, R=" Round(rScore * 100) "%) -> Passthrough")
            return true
        }
    }

    ; Инвокер подтверждён: сбрасываем кулдаун авто-Tab и (в Turbo-FIFO после долгого отсутствия/смерти) чистим Orbs
    GroupRecallFailCooldownUntil := 0
    if (!dryRun) {
        if (UseTurboFIFO && LastInvokerAbsentTick > 0 && (NowTick() - LastInvokerAbsentTick >= 5000)) {
            Orbs := []
            LogSandbox("[VISION] Возврат к Инвокеру после паузы/смерти -> сброс Orbs для Turbo-FIFO")
        }
        LastInvokerAbsentTick := 0
        LastInvokerSeenTick := NowTick()
    }

    if (k1 = "" && !empty1)
        k1 := Vision_MatchSlotInCap(cap, 1, &sc1, &empty1, false, &dx1, &dy1, true)
    if (k2 = "" && !empty2)
        k2 := Vision_MatchSlotInCap(cap, 2, &sc2, &empty2, false, &dx2, &dy2, true)

    cap.matchedS1 := k1, cap.s1dx := dx1, cap.s1dy := dy1
    cap.matchedS2 := k2, cap.s2dx := dx2, cap.s2dy := dy2

    if (k1 = "" && k2 = "") {
        LogSandbox("[VISION] Не узнаны оба слота (" ms " мс): S1=" Round(sc1 * 100) "% | S2=" Round(sc2 * 100) "%")
        return false
    }

    matchedMemKey := ""
    if (MaxSlots >= 2 && ((k1 != "" && k2 = "") || (k2 != "" && k1 = ""))) {
        knownKey := (k1 != "") ? k1 : k2
        unknownSlot := (k1 = "") ? 1 : 2
        unknownEmpty := (k1 = "") ? empty1 : empty2
        if (!unknownEmpty) {
            unkPatch := Vision_GetSlotPatch(cap, unknownSlot, 0, 0)
            bestMemSc := 0.50
            for oldKey in Slots {
                if (oldKey != knownKey && Vision_Templates.Has(oldKey)) {
                    sc := Vision_ComparePatches(unkPatch, Vision_Templates[oldKey])
                    if (sc > bestMemSc) {
                        bestMemSc := sc
                        matchedMemKey := oldKey
                    }
                }
            }
        }
    }

    prevStr := FormatSlots()
    merged := Vision_MergeVisibleSlots(Slots, k1, empty1, k2, empty2, MaxSlots, Vision_PrimarySlot, matchedMemKey, &preservedKey)
    if (preservedKey != "")
        LogSandbox("[VISION] Слот временно закрыт (КД/курсор), сохранён из памяти: " GetSpellLabel(preservedKey))

    if !Vision_SameSpellOrder(Slots, merged) {
        Slots := merged
        LogSandbox("[VISION] Синхронизация (" ms " мс): " prevStr " -> " FormatSlots())
    }
    return true
}

Vision_WaitForSpellInSlots(expectedKey, maxWaitMs, dryRun := false, fallbackWaitMs := 0, &lastCap := "") {
    global IsRunning, ScriptPaused, ChatMode, Vision_PrimarySlot, Slots, MaxSlots, LastDryRunEvents
    lastCap := ""
    if !Vision_CanRun(dryRun)
        return true

    if (dryRun) {
        Loop 6 {
            cap := Vision_CaptureSlotsEx(8, false)
            if !IsObject(cap)
                return false
            if Vision_IsBufferAllBlack(cap.pixels, cap.bw, cap.bh) {
                LastDryRunEvents.Push("FALLBACK_BLACK_FRAME:" expectedKey)
                if (fallbackWaitMs > 0)
                    LastDryRunEvents.Push("SLEEP:" fallbackWaitMs)
                return true
            }
            mdx := 0, mdy := 0
            found1 := Vision_CheckSingleSpellAtSlot(cap, 1, expectedKey, &mdx, &mdy)
            found2 := (!found1) && Vision_CheckSingleSpellAtSlot(cap, 2, expectedKey, &mdx, &mdy)
            if (found1 || found2) {
                cap.foundSlotNum := found1 ? 1 : 2
                cap.foundDx := mdx
                cap.foundDy := mdy
                lastCap := cap
                k1 := found1 ? expectedKey : Vision_MatchSlotInCap(cap, 1, &sc1, &e1, true)
                k2 := found2 ? expectedKey : Vision_MatchSlotInCap(cap, 2, &sc2, &e2, true)
                e1 := found1 ? false : e1
                e2 := found2 ? false : e2
                Slots := Vision_MergeVisibleSlots(Slots, k1, e1, k2, e2, MaxSlots, Vision_PrimarySlot)
                return true
            }
        }
        return false
    }

    deadline := A_TickCount + Max(160, maxWaitMs)
    while (A_TickCount <= deadline) {
        if (!IsRunning || ScriptPaused || ChatMode || !IsGameActive())
            return false

        cap := Vision_CaptureSlotsEx(8, false)
        if IsObject(cap) {
            if Vision_IsBufferAllBlack(cap.pixels, cap.bw, cap.bh) {
                LogSandbox("[VISION] Чёрный кадр BitBlt в Closed-Loop -> откат к таймеру Release")
                if (fallbackWaitMs > 0)
                    Sleep(fallbackWaitMs)
                return (IsRunning && !ScriptPaused && !ChatMode && IsGameActive())
            }
            mdx := 0, mdy := 0
            found1 := Vision_CheckSingleSpellAtSlot(cap, 1, expectedKey, &mdx, &mdy)
            found2 := (!found1) && Vision_CheckSingleSpellAtSlot(cap, 2, expectedKey, &mdx, &mdy)
            if (found1 || found2) {
                cap.foundSlotNum := found1 ? 1 : 2
                cap.foundDx := mdx
                cap.foundDy := mdy
                lastCap := cap
                k1 := found1 ? expectedKey : Vision_MatchSlotInCap(cap, 1, &sc1, &e1, true)
                k2 := found2 ? expectedKey : Vision_MatchSlotInCap(cap, 2, &sc2, &e2, true)
                e1 := found1 ? false : e1
                e2 := found2 ? false : e2
                Slots := Vision_MergeVisibleSlots(Slots, k1, e1, k2, e2, MaxSlots, Vision_PrimarySlot)
                return true
            }
        }
        Sleep(15)
    }
    return false
}

Vision_SendComboSlow(combo) {
    global KeyToCode
    SetKeyDelay(-1, -1)
    Loop Parse combo {
        ch := StrLower(A_LoopField)
        if KeyToCode.Has(ch) {
            SendEvent("{Blind}{" KeyToCode[ch] " down}")
            Sleep(35)
            SendEvent("{Blind}{" KeyToCode[ch] " up}")
            Sleep(55)
        }
    }
}

; Автопоиск точных границ кнопки WC3 по периодической сетке чёрных канавок (cellW x cellH)
Vision_DetectIconBounds(samples, cellW, estCellH, ch) {
    fbW := Max(14, Round(cellW * 0.385))
    fbH := Max(14, Round(estCellH * 0.385))
    fallback := {
        left: -fbW, top: -fbH, right: fbW, bottom: fbH,
        grooveL: -Round(cellW / 2), grooveR: Round(cellW / 2),
        grooveT: -Round(estCellH / 2), grooveB: Round(estCellH / 2),
        cellW: cellW, cellH: estCellH, detected: false
    }
    if (!IsObject(samples) || samples.Length = 0 || cellW < 24 || estCellH < 20)
        return fallback

    MaxValAt(ox, oy) {
        mv := 0
        valid := false
        for s in samples {
            px := s.cx + ox
            py := s.cy + oy
            if (px < 0 || px >= s.bw || py < 0 || py >= s.bh)
                continue
            valid := true
            off := (py * s.bw + px) * 4
            b := NumGet(s.pixels, off, "uchar")
            g := NumGet(s.pixels, off + 1, "uchar")
            r := NumGet(s.pixels, off + 2, "uchar")
            v := (r > g) ? (r > b ? r : b) : (g > b ? g : b)
            if (v > mv)
                mv := v
        }
        return valid ? mv : 255
    }

    FindHorizGroove(y1, y2, &minPairScore) {
        xLo := -(cellW + 2)
        xHi := cellW + 2
        yStep := Max(2, (y2 - y1) // 8)
        cArr := []
        x := xLo
        while (x <= xHi) {
            sVal := 0, cnt := 0, yy := y1
            while (yy <= y2) {
                sVal += MaxValAt(x, yy), cnt += 1, yy += yStep
            }
            cArr.Push(cnt > 0 ? (sVal / cnt) : 255.0)
            x += 1
        }
        GetCSm(xx) {
            i := xx - xLo + 1
            return (cArr[i - 1] + cArr[i] + cArr[i + 1]) / 3.0
        }

        bestXL := -Round(cellW / 2)
        minPairScore := 999999.0
        xL := -(cellW - 2)
        while (xL <= -2) {
            sc := GetCSm(xL) + GetCSm(xL + cellW)
            if (sc < minPairScore) {
                minPairScore := sc
                bestXL := xL
            }
            xL += 1
        }
        sumXL := 0, cntXL := 0
        xL := Max(-(cellW - 2), bestXL - 6)
        xEnd := Min(-2, bestXL + 6)
        while (xL <= xEnd) {
            if (GetCSm(xL) + GetCSm(xL + cellW) <= minPairScore + 18.0) {
                sumXL += xL, cntXL += 1
            }
            xL += 1
        }
        return (cntXL > 0) ? Round(sumXL / cntXL) : bestXL
    }

    ; 1) Первичный поиск левой/правой канавки с шагом cellW
    minH := 999999.0
    grooveL := FindHorizGroove(-6, 6, &minH)
    grooveR := grooveL + cellW

    ; 2) Поиск верхней/нижней канавки по всей внутренней ширине кнопки
    xIn1 := grooveL + Max(4, Round(cellW * 0.16))
    xIn2 := grooveR - Max(4, Round(cellW * 0.16))
    xStep := Max(2, (xIn2 - xIn1) // 10)

    hMin := Max(24, Round(Min(estCellH * 0.78, ch * 0.052)))
    hMax := Max(hMin + 8, Round(Max(estCellH * 1.24, ch * 0.095)))
    yLo := -(hMax + 2)
    yHi := hMax + 2
    rArr := []
    y := yLo
    while (y <= yHi) {
        sVal := 0, cnt := 0, xx := xIn1
        while (xx <= xIn2) {
            sVal += MaxValAt(xx, y), cnt += 1, xx += xStep
        }
        rArr.Push(cnt > 0 ? (sVal / cnt) : 255.0)
        y += 1
    }
    GetRSm(yy) {
        i := yy - yLo + 1
        return (rArr[i - 1] + rArr[i] + rArr[i + 1]) / 3.0
    }

    bestYT := -Round(estCellH / 2)
    bestYB := Round(estCellH / 2)
    minV := 999999.0
    yT := -(hMax - 2)
    while (yT <= -2) {
        sT := GetRSm(yT)
        yB := Max(2, yT + hMin)
        yBEnd := Min(hMax - 2, yT + hMax)
        while (yB <= yBEnd) {
            sc := sT + GetRSm(yB)
            if (sc < minV) {
                minV := sc
                bestYT := yT
                bestYB := yB
            }
            yB += 1
        }
        yT += 1
    }

    minT := GetRSm(bestYT), sumT := 0, cntT := 0
    y := Max(-(hMax - 2), bestYT - 5), yEnd := Min(-2, bestYT + 5)
    while (y <= yEnd) {
        if (GetRSm(y) <= minT + 12.0) {
            sumT += y, cntT += 1
        }
        y += 1
    }
    grooveT := (cntT > 0) ? Round(sumT / cntT) : bestYT

    minB := GetRSm(bestYB), sumB := 0, cntB := 0
    y := Max(2, bestYB - 5), yEnd := Min(hMax - 2, bestYB + 5)
    while (y <= yEnd) {
        if (GetRSm(y) <= minB + 12.0) {
            sumB += y, cntB += 1
        }
        y += 1
    }
    grooveB := (cntB > 0) ? Round(sumB / cntB) : bestYB
    cellH := grooveB - grooveT

    ; 3) Уточнение левой/правой канавки уже по полной высоте кнопки
    yIn1 := grooveT + Max(4, Round(cellH * 0.16))
    yIn2 := grooveB - Max(4, Round(cellH * 0.16))
    if (yIn2 > yIn1) {
        grooveL := FindHorizGroove(yIn1, yIn2, &minH)
        grooveR := grooveL + cellW
    }

    intSum := 0.0, intCnt := 0
    y := yIn1
    while (y <= yIn2) {
        intSum += rArr[y - yLo + 1], intCnt += 1, y += 2
    }
    interiorAvg := (intCnt > 0) ? (intSum / intCnt) : 0.0

    if (interiorAvg >= 70.0 && cellH >= hMin && cellH <= hMax
        && (minH / 2.0) < interiorAvg * 0.58 && (minV / 2.0) < interiorAvg * 0.58) {
        padX := Max(2, Round(cellW * 0.115))
        padY := Max(2, Round(cellH * 0.115))
        return {
            left: grooveL + padX, top: grooveT + padY,
            right: grooveR - padX, bottom: grooveB - padY,
            grooveL: grooveL, grooveR: grooveR,
            grooveT: grooveT, grooveB: grooveB,
            cellW: cellW, cellH: cellH, detected: true
        }
    }
    return fallback
}

; Захват иконок сфер Q / W / E из строки ровно на 1 ячейку ниже заклинаний
Vision_CaptureOrbIcons(cx, cy, cw, ch, iconBox) {
    global Vision_Slot1RelX, Vision_Slot1RelY, Vision_Slot2RelX, Vision_Slot2RelY
    if (!IsObject(iconBox) || iconBox.cellW < 24 || iconBox.cellH < 20)
        return

    if (Vision_Slot1RelX <= Vision_Slot2RelX) {
        wx := cx + Round(cw * Vision_Slot1RelX), wy := cy + Round(ch * Vision_Slot1RelY)
        ex := cx + Round(cw * Vision_Slot2RelX), ey := cy + Round(ch * Vision_Slot2RelY)
    } else {
        wx := cx + Round(cw * Vision_Slot2RelX), wy := cy + Round(ch * Vision_Slot2RelY)
        ex := cx + Round(cw * Vision_Slot1RelX), ey := cy + Round(ch * Vision_Slot1RelY)
    }
    qx := wx - iconBox.cellW
    qy := wy

    orbTopOff := iconBox.top + iconBox.cellH
    orbBotOff := iconBox.bottom + iconBox.cellH

    minX := Max(cx, qx + iconBox.left - 8)
    minY := Max(cy, Min(wy, ey) + orbTopOff - 8)
    maxX := Min(cx + cw - 1, ex + iconBox.right + 8)
    maxY := Min(cy + ch - 1, Max(wy, ey) + orbBotOff + 8)
    bw := maxX - minX + 1
    bh := maxY - minY + 1
    if (bw < 32 || bh < 16 || !Vision_CaptureRect(minX, minY, bw, bh, &pixels))
        return
    if Vision_IsBufferAllBlack(pixels, bw, bh)
        return

    stepPx := Max(2, Round(ch * 0.0050))
    midDx := (iconBox.left + iconBox.right) // 2
    midDy := (orbTopOff + orbBotOff) // 2
    for orb in [{name: "Quas", x: qx, y: qy}, {name: "Wex", x: wx, y: wy}, {name: "Exort", x: ex, y: ey}] {
        ox := orb.x - minX
        oy := orb.y - minY
        probe := Vision_Extract7x7(pixels, bw, bh, ox + midDx, oy + midDy, stepPx)
        if !Vision_IsEmptyPatch(probe)
            UI_SaveIconRectBMP(pixels, bw, bh, ox + iconBox.left, oy + orbTopOff, ox + iconBox.right, oy + orbBotOff, A_ScriptDir "\icons\" orb.name ".bmp")
    }
}

Vision_AutoLearnAll(*) {
    global Spells, Vision_Calibrated, Vision_Aligned, Vision_Templates, Vision_PrimarySlot
    global Vision_InvokeCalibrated, Vision_InvokeTemplate, Vision_InvokeRelX, Vision_InvokeRelY
    global Vision_Slot1RelX, Vision_Slot1RelY, Vision_Slot2RelX, Vision_Slot2RelY
    global IsBusy, Slots, PendingSpell, PendingSpellDrainMaxMs, IsRunning, ScriptPaused, ChatMode, TestGui, TestGuiVisible

   if (IsBusy || ScriptPaused || ChatMode)
        return
    if (TestGuiVisible && IsObject(TestGui) && WinActive("ahk_id " TestGui.Hwnd)) {
        ShowTip("Автообучение Ctrl+Shift+3 запускай внутри Warcraft III (-wtf)")
        return
    }
    if (!Vision_Calibrated) {
        ShowTip("Сначала откалибруй Слот 1 (Ctrl+Shift+1 над Wex) и Слот 2 (Ctrl+Shift+2 над Exort)!", 3200)
        return
    }

    hwnd := WinActive("A")
    if (!hwnd)
        return

    CoordMode("Mouse", "Screen")
    oldX := 0, oldY := 0, cx := 0, cy := 0, cw := 0, ch := 0
    movedMouse := false
    try {
        MouseGetPos(&oldX, &oldY)
        WinGetClientPos(&cx, &cy, &cw, &ch, "ahk_id " hwnd)
    }
    if (cw <= 0 || ch <= 0)
        return

    estCellW := Max(48, Round(Abs(Vision_Slot2RelX - Vision_Slot1RelX) * cw))
    estCellH := Vision_InvokeCalibrated
        ? Max(36, Min(Round(ch * 0.095), Round(Abs(Vision_InvokeRelY - (Vision_Slot1RelY + Vision_Slot2RelY) / 2.0) * ch)))
        : Max(36, Round(ch * 0.068))
    alignRange := Max(24, Round(ch * 0.032))
    alignPad := alignRange + Max(estCellW, estCellH) + 16

    ; Сохраняем координаты для чистого отката при обрыве/ошибке
    savedS2X := Vision_Slot2RelX
    savedS2Y := Vision_Slot2RelY
    savedAligned := Vision_Aligned
    learnSucceeded := false

    IsBusy := true
    releasedMods := ReleaseHeldModifiers()
    releasedSh := []
    try {
        SetTimer(HideTip, 0)
        ToolTip()
        KeyWait("LCtrl", "T1.5")
        KeyWait("RCtrl", "T1.5")
        KeyWait("LShift", "T1.5")
        KeyWait("RShift", "T1.5")
        ReleaseHeldModifiers(releasedMods)
        releasedSh := ReleaseShiftModifiers()

        MouseMove(cx + cw // 2, cy + ch // 2, 0)
        movedMouse := true
        Sleep(250)

        Vision_SendComboSlow("eewr")
        Sleep(420)
        w1 := Vision_CaptureSlotsEx(alignPad, "force")
        if (IsObject(w1) && Vision_IsBufferAllBlack(w1.pixels, w1.bw, w1.bh)) {
            ShowTip("ОШИБКА: BitBlt получил ЧЁРНЫЙ экран! Включи оконный режим без рамки (Borderless / -window).", 4500)
            return
        }

        Vision_SendComboSlow("qwer")
        Sleep(420)
        prevCap := Vision_CaptureSlotsEx(alignPad, "force")

        if (IsObject(w1) && IsObject(prevCap)) {
            w1p1 := Vision_GetSlotPatch(w1, 1), w1p2 := Vision_GetSlotPatch(w1, 2)
            w2p1 := Vision_GetSlotPatch(prevCap, 1), w2p2 := Vision_GetSlotPatch(prevCap, 2)
            same1 := (Vision_IsEmptyPatch(w1p1) && Vision_IsEmptyPatch(w2p1))
                || (!Vision_IsEmptyPatch(w1p1) && !Vision_IsEmptyPatch(w2p1) && Vision_ComparePatches(w1p1, w2p1) >= 0.94)
            same2 := (Vision_IsEmptyPatch(w1p2) && Vision_IsEmptyPatch(w2p2))
                || (!Vision_IsEmptyPatch(w1p2) && !Vision_IsEmptyPatch(w2p2) && Vision_ComparePatches(w1p2, w2p2) >= 0.94)
            if (same1 && same2) {
                Sleep(1800)
                if (!IsRunning || ScriptPaused || ChatMode || !IsGameActive())
                    return
                Vision_SendComboSlow("qwer")
                Sleep(420)
                prevCap := Vision_CaptureSlotsEx(alignPad, "force")
            }
        }

        if !IsObject(prevCap) {
            ShowTip("Не удалось захватить экран Warcraft III", 2500)
            return
        }
        if (Vision_IsEmptyPatch(Vision_GetSlotPatch(prevCap, 1)) && Vision_IsEmptyPatch(Vision_GetSlotPatch(prevCap, 2))) {
            msg := "ОШИБКА: оба слота пустые! Выдели Инвокера (с прокачанными Q/W/E/R) и проверь Ctrl+Shift+1/2."
            ShowTip(msg, 4500)
            LogSandbox("[VISION] " msg)
            return
        }

        learnedRecs := Map()
        alignedOk := false
        slot2ShiftDx := 0
        slot2ShiftDy := 0
        slotSummary := ""
        votes1 := 0, votes2 := 0

        for idx, sp in Spells {
            if (!IsRunning || ScriptPaused || ChatMode || !IsGameActive()) {
                LogSandbox("[VISION] Обучение прервано пользователем")
                return
            }

            prevP1 := Vision_GetSlotPatch(prevCap, 1)
            prevP2 := Vision_GetSlotPatch(prevCap, 2)
            prevE1 := Vision_IsEmptyPatch(prevP1)
            prevE2 := Vision_IsEmptyPatch(prevP2)

            foundSlot := 0
            curCap := ""
            lastDiag := ""

            for waitBefore in [0, 450, 1800] {
                if (waitBefore > 0) {
                    LogSandbox("[VISION] Повтор вызова " sp.name " (пауза " waitBefore " мс)...")
                    Sleep(waitBefore)
                    if (!IsRunning || ScriptPaused || ChatMode || !IsGameActive())
                        return
                }

                Vision_SendComboSlow(sp.combo)
                Sleep(420)

                curCap := Vision_CaptureSlotsEx(alignPad, "force")
                if !IsObject(curCap)
                    continue

                curP1 := Vision_GetSlotPatch(curCap, 1)
                curP2 := Vision_GetSlotPatch(curCap, 2)
                curE1 := Vision_IsEmptyPatch(curP1)
                curE2 := Vision_IsEmptyPatch(curP2)
                if (curE1 && curE2) {
                    lastDiag := "оба слота пусты"
                    continue
                }

                sim11 := (!prevE1 && !curE1) ? Vision_ComparePatches(curP1, prevP1) : -1.0
                sim22 := (!prevE2 && !curE2) ? Vision_ComparePatches(curP2, prevP2) : -1.0

                same1 := (prevE1 && curE1) || (!prevE1 && !curE1 && sim11 >= 0.92)
                same2 := (prevE2 && curE2) || (!prevE2 && !curE2 && sim22 >= 0.92)

                if (same1 && same2) {
                    lastDiag := "слоты не изменились (S1=" Round(sim11 * 100) "%, S2=" Round(sim22 * 100) "%)"
                    continue
                }

                if (!prevE1 && !curE1 && sim11 >= 0.92 && !curE2 && !same2) {
                    foundSlot := 2
                    break
                }
                if (!prevE2 && !curE2 && sim22 >= 0.92 && !curE1 && !same1) {
                    foundSlot := 1
                    break
                }
                if (prevE2 && curE2 && !curE1 && !same1) {
                    foundSlot := 1
                    break
                }

                searchR := alignedOk ? 6 : alignRange
                m12 := (!prevE1 && !curE2) ? Vision_FindPatchNearSlot(curCap, 2, prevP1, searchR) : {score: -1.0, dx: 0, dy: 0}
                m21 := (!prevE2 && !curE1) ? Vision_FindPatchNearSlot(curCap, 1, prevP2, searchR) : {score: -1.0, dx: 0, dy: 0}

                if (m12.score >= m21.score && m12.score >= 0.84 && !curE1) {
                    foundSlot := 1
                    if (!alignedOk && m12.score >= 0.88) {
                        slot2ShiftDx := m12.dx
                        slot2ShiftDy := m12.dy
                        Vision_Slot2RelX := Max(0.50, Min(0.99, Vision_Slot2RelX + slot2ShiftDx / curCap.cw))
                        Vision_Slot2RelY := Max(0.50, Min(0.99, Vision_Slot2RelY + slot2ShiftDy / curCap.ch))
                        curCap.s2x += slot2ShiftDx
                        curCap.s2y += slot2ShiftDy
                        alignedOk := true
                        Vision_Aligned := true
                        LogSandbox("[VISION] Слот 2 автовыровнен (1->2, сдвиг " slot2ShiftDx "," slot2ShiftDy " px)")
                    }
                    break
                } else if (m21.score > m12.score && m21.score >= 0.84 && !curE2) {
                    foundSlot := 2
                    if (!alignedOk && m21.score >= 0.88) {
                        slot2ShiftDx := -m21.dx
                        slot2ShiftDy := -m21.dy
                        Vision_Slot2RelX := Max(0.50, Min(0.99, Vision_Slot2RelX + slot2ShiftDx / curCap.cw))
                        Vision_Slot2RelY := Max(0.50, Min(0.99, Vision_Slot2RelY + slot2ShiftDy / curCap.ch))
                        curCap.s2x += slot2ShiftDx
                        curCap.s2y += slot2ShiftDy
                        alignedOk := true
                        Vision_Aligned := true
                        LogSandbox("[VISION] Слот 2 автовыровнен (2->1, сдвиг " slot2ShiftDx "," slot2ShiftDy " px)")
                    }
                    break
                }

                lastDiag := "неясный переход (S1=" Round(sim11 * 100) "%, S2=" Round(sim22 * 100) "%)"
            }

            if (foundSlot = 0) {
                msg := "ОШИБКА на " sp.name ": " lastDiag "! Проверь Ctrl+Shift+1 (над Wex) и Ctrl+Shift+2 (над Exort)."
                ShowTip(msg, 4500)
                LogSandbox("[VISION] " msg)
                return
            }

            if (foundSlot = 1)
                votes1 += 1
            else
                votes2 += 1

            learnedRecs[sp.gameKey] := {cap: curCap, slotNum: foundSlot, wasAligned: alignedOk}
            slotSummary .= (slotSummary != "" ? " " : "") StrUpper(sp.gameKey) ":S" foundSlot
            prevCap := curCap
            Sleep(70)
        }

        tmpTemplates := Map()
        for sp in Spells {
            rec := learnedRecs[sp.gameKey]
            if (rec.slotNum = 1) {
                tmpTemplates[sp.gameKey] := Vision_GetSlotPatch(rec.cap, 1, 0, 0)
            } else {
                dx := rec.wasAligned ? 0 : slot2ShiftDx
                dy := rec.wasAligned ? 0 : slot2ShiftDy
                tmpTemplates[sp.gameKey] := Vision_GetSlotPatch(rec.cap, 2, dx, dy)
            }
        }

        dupPair := ""
        for i, spA in Spells {
            pA := tmpTemplates[spA.gameKey]
            for j, spB in Spells {
                if (j <= i)
                    continue
                simAB := Vision_ComparePatches(pA, tmpTemplates[spB.gameKey])
                if (simAB >= 0.96) {
                    dupPair := spA.name " ≈ " spB.name " (" Round(simAB * 100) "%)"
                    break 2
                }
            }
        }
        if (dupPair != "") {
            msg := "ОШИБКА: совпали 2 иконки (" dupPair "). Проверь Ctrl+Shift+1 и Ctrl+Shift+2!"
            ShowTip(msg, 4500)
            LogSandbox("[VISION] " msg)
            return
        }

        ; Сначала измеряем реальную сетку ячеек (cellW x cellH), затем используем её для точного автозахвата R
        spellSamples := []
        for sp in Spells {
            rec := learnedRecs[sp.gameKey]
            if (rec.slotNum = 1) {
                cxIc := rec.cap.s1x, cyIc := rec.cap.s1y
            } else {
                dx := rec.wasAligned ? 0 : slot2ShiftDx
                dy := rec.wasAligned ? 0 : slot2ShiftDy
                cxIc := rec.cap.s2x + dx, cyIc := rec.cap.s2y + dy
            }
            spellSamples.Push({sp: sp, pixels: rec.cap.pixels, bw: rec.cap.bw, bh: rec.cap.bh, cx: cxIc, cy: cyIc})
        }
        cellW := Max(36, Round(Abs(Vision_Slot2RelX - Vision_Slot1RelX) * cw))
        estCellH := Vision_InvokeCalibrated
            ? Max(36, Min(Round(ch * 0.095), Round(Abs(Vision_InvokeRelY - (Vision_Slot1RelY + Vision_Slot2RelY) / 2.0) * ch)))
            : Max(36, Round(ch * 0.068))
        iconBox := Vision_DetectIconBounds(spellSamples, cellW, estCellH, ch)

        if (!Vision_InvokeCalibrated) {
            dx := Abs(Vision_Slot2RelX - Vision_Slot1RelX)
            dyStep := iconBox.detected ? (iconBox.cellH / ch) : 0.068
            Vision_InvokeRelX := Min(0.990, Max(Vision_Slot1RelX, Vision_Slot2RelX) + dx)
            Vision_InvokeRelY := Min(0.990, ((Vision_Slot1RelY + Vision_Slot2RelY) / 2.0) + dyStep)
            rCap := Vision_CaptureSlotsEx(6, "force")
            if IsObject(rCap) {
                rPatch := Vision_GetSlotPatch(rCap, 3, 0, 0)
                if !Vision_IsEmptyPatch(rPatch) {
                    Vision_InvokeTemplate := rPatch
                    Vision_InvokeCalibrated := true
                    LogSandbox("[VISION] Invoke (R) автозахвачен на " Round(Vision_InvokeRelX * 100, 1) "% / " Round(Vision_InvokeRelY * 100, 1) "% (cellH=" iconBox.cellH " px)")
                }
            }
        }

        Vision_PrimarySlot := (votes2 > votes1) ? 2 : 1
        Vision_Templates := tmpTemplates
        learnSucceeded := true
        Vision_SaveCalibration()
        Vision_SaveTemplates()

        for s in spellSamples
            UI_SaveIconRectBMP(s.pixels, s.bw, s.bh, s.cx + iconBox.left, s.cy + iconBox.top, s.cx + iconBox.right, s.cy + iconBox.bottom, A_ScriptDir "\icons\" s.sp.id ".bmp")

        Vision_CaptureOrbIcons(cx, cy, cw, ch, iconBox)
        UI_RefreshSpellIcons()
        iconDiag := (iconBox.detected ? "автоцентр " : "фоллбэк ") (iconBox.right - iconBox.left + 1) "x" (iconBox.bottom - iconBox.top + 1)
        Slots := []
        UpdateCalibrationLabels()
        UpdateStatus()
        msg := "Обучено 10/10 (7x7)! Главный слот: S" Vision_PrimarySlot " | Invoke(R): " (Vision_InvokeCalibrated ? "ОК" : "жми Ctrl+Shift+5") "`nИконки: " iconDiag
        ShowTip(msg, 3800)
        LogSandbox("[VISION] " msg " | ячейка " iconBox.cellW "x" iconBox.cellH " | " slotSummary)
    } finally {
        if (!learnSucceeded) {
            Vision_Slot2RelX := savedS2X
            Vision_Slot2RelY := savedS2Y
            Vision_Aligned := savedAligned
        }
        if (movedMouse)
            try MouseMove(oldX, oldY, 0)
        RestoreHeldModifiers(releasedSh)
        RestoreHeldModifiers(releasedMods)
        PendingSpell := ""
        PendingSpellDrainMaxMs := 0
        IsBusy := false
    }
}

Vision_TestNow(*) {
    global Vision_Calibrated, Vision_Templates, Vision_InvokeCalibrated, TestGui, TestGuiVisible

    if (TestGuiVisible && IsObject(TestGui) && WinActive("ahk_id " TestGui.Hwnd)) {
        ShowTip("Проверку Ctrl+Shift+4 нажимай внутри Warcraft III")
        return
    }
    if (!Vision_Calibrated || Vision_Templates.Count = 0) {
        ShowTip("Сначала сделай калибровку (Ctrl+Shift+1/2) и обучение (Ctrl+Shift+3)!", 3000)
        return
    }
    SetTimer(HideTip, 0)
    ToolTip()
    cap := Vision_CaptureSlotsEx(10, true)
    if !IsObject(cap) {
        ShowTip("Не удалось захватить экран", 2000)
        return
    }
    if Vision_IsBufferAllBlack(cap.pixels, cap.bw, cap.bh) {
        ShowTip("BitBlt получил ЧЁРНЫЙ экран! Переключи WC3 в Borderless / -window.", 4000)
        return
    }
    dx1 := 0, dy1 := 0, dx2 := 0, dy2 := 0
    k1 := Vision_MatchSlotInCap(cap, 1, &sc1, &e1, false, &dx1, &dy1)
    k2 := Vision_MatchSlotInCap(cap, 2, &sc2, &e2, false, &dx2, &dy2)
    invOk := Vision_IsInvokerSelected(cap, k1, k2, &rSc)
    t1 := (k1 != "") ? (GetSpellLabel(k1) " (" Round(sc1 * 100) "%)" (Vision_IsSpellReadyInCap(cap, k1, 1, dx1, dy1) ? " [ГОТОВ]" : " [КД/МАНА]")) : (e1 ? "Пусто" : "Неизвестно (" Round(sc1 * 100) "%)")
    t2 := (k2 != "") ? (GetSpellLabel(k2) " (" Round(sc2 * 100) "%)" (Vision_IsSpellReadyInCap(cap, k2, 2, dx2, dy2) ? " [ГОТОВ]" : " [КД/МАНА]")) : (e2 ? "Пусто" : "Неизвестно (" Round(sc2 * 100) "%)")
    tR := Vision_InvokeCalibrated ? ((invOk ? "ИНВОКЕР" : "ЧУЖОЙ ЮНИТ") " (R=" Round(rSc * 100) "%)") : "не калибр. (Ctrl+Shift+5)"
    msg := "Слот 1: " t1 "`nСлот 2: " t2 "`nКонтекст: " tR "`nЗахват: " cap.ms " мс"
    ShowTip(msg, 3800)
    LogSandbox("[VISION TEST] S1=" t1 " | S2=" t2 " | " tR " | " cap.ms " мс")
}

; === БОЕВАЯ ЛОГИКА, ОРБЫ, FIFO И TURBO-FIFO ===
ResolveTargetOrbFromAction(actionText, preferredStance := "") {
    if InStr(actionText, "Авто-стойка")
        return preferredStance
    if InStr(actionText, "3 Quas")
        return "q"
    if InStr(actionText, "3 Wex")
        return "w"
    if InStr(actionText, "3 Exort")
        return "e"
    return ""
}

ComputeOrbsNeededToFill(curOrbs, targetOrb) {
    if (targetOrb = "")
        return ""
    if (!IsObject(curOrbs) || curOrbs.Length < 3)
        return targetOrb targetOrb targetOrb

    o1 := curOrbs[curOrbs.Length - 2]
    o2 := curOrbs[curOrbs.Length - 1]
    o3 := curOrbs[curOrbs.Length]

    if (o1 = targetOrb && o2 = targetOrb && o3 = targetOrb)
        return ""
    if (o2 = targetOrb && o3 = targetOrb)
        return targetOrb
    if (o3 = targetOrb)
        return targetOrb targetOrb
    return targetOrb targetOrb targetOrb
}

SimulateOrbPush(startOrbs, seq) {
    res := startOrbs.Clone()
    Loop Parse seq {
        ch := A_LoopField
        if (ch = "q" || ch = "w" || ch = "e") {
            res.Push(ch)
            if (res.Length > 3)
                res.RemoveAt(1)
        }
    }
    return res
}

ComputeSpellPlan(gameKey, combo, actionText, preferredStance := "", curOrbs := "", useTurboFIFO := false) {
    global SpellByKey
    doQuickcast := InStr(actionText, "quickcast") > 0
    doRelease := doQuickcast || (InStr(actionText, "release") > 0)
    isTargeted := SpellByKey.Has(gameKey) ? SpellByKey[gameKey].targeted : false
    effectiveQuickcast := doQuickcast && isTargeted
    targetOrb := ResolveTargetOrbFromAction(actionText, preferredStance)

    if (useTurboFIFO && IsObject(curOrbs) && curOrbs.Length >= 3) {
        orbChars := ["q", "w", "e"]
        bestPrefix := ""
        bestExtra := ""
        bestAfter := ""
        bestExtraLen := 99
        foundAtK := false

        if (ResolveSpellFromOrbs(curOrbs) = gameKey) {
            bestPrefix := ""
            bestAfter := [curOrbs[curOrbs.Length - 2], curOrbs[curOrbs.Length - 1], curOrbs[curOrbs.Length]]
            bestExtra := ComputeOrbsNeededToFill(bestAfter, targetOrb)
            foundAtK := true
        }

        if (!foundAtK) {
            for k in [1, 2, 3] {
                totalCand := 3 ** k
                Loop totalCand {
                    n := A_Index - 1
                    pref := ""
                    Loop k {
                        pref .= orbChars[Mod(n, 3) + 1]
                        n //= 3
                    }
                    stAfter := SimulateOrbPush(curOrbs, pref)
                    if (ResolveSpellFromOrbs(stAfter) = gameKey) {
                        ex := ComputeOrbsNeededToFill(stAfter, targetOrb)
                        exLen := StrLen(ex)
                        if (!foundAtK || exLen < bestExtraLen) {
                            foundAtK := true
                            bestPrefix := pref
                            bestAfter := stAfter
                            bestExtra := ex
                            bestExtraLen := exLen
                        }
                    }
                }
                if (foundAtK)
                    break
            }
        }

        if (foundAtK) {
            optCombo := bestPrefix "r"
            finalOrbs := (targetOrb != "") ? (targetOrb targetOrb targetOrb) : (bestAfter[1] bestAfter[2] bestAfter[3])
            return {
                doRelease: doRelease,
                doQuickcast: effectiveQuickcast,
                targetOrb: targetOrb,
                afterOrbs: bestExtra,
                optCombo: optCombo,
                preSequence: optCombo bestExtra,
                finalOrbs: finalOrbs,
                gameKey: gameKey
            }
        }
    }

    baseOrbs := SubStr(combo, 1, 3)
    if (targetOrb = "") {
        optCombo := combo
        extraOrbs := ""
        finalOrbs := baseOrbs
    } else {
        others := ""
        matching := ""
        Loop Parse baseOrbs {
            if (A_LoopField = targetOrb)
                matching .= A_LoopField
            else
                others .= A_LoopField
        }
        optCombo := others matching "r"
        extraOrbs := ""
        Loop StrLen(others)
            extraOrbs .= targetOrb
        finalOrbs := targetOrb targetOrb targetOrb
    }

    return {
        doRelease: doRelease,
        doQuickcast: effectiveQuickcast,
        targetOrb: targetOrb,
        afterOrbs: extraOrbs,
        optCombo: optCombo,
        preSequence: optCombo extraOrbs,
        finalOrbs: finalOrbs,
        gameKey: gameKey
    }
}

ShouldRepeatSelfAlacrity(visionSynced, isSelfAlac, useRec, hasSpellInSlots, lastSlotTick, nowTick) {
    return (!visionSynced && isSelfAlac && useRec && hasSpellInSlots && lastSlotTick > 0 && (nowTick - lastSlotTick <= 1800))
}

GetInvokeCDRemaining() {
    global InvokeCDMs, LastInvokeTick
    if (InvokeCDMs <= 0 || LastInvokeTick <= 0)
        return 0
    rem := InvokeCDMs - (NowTick() - LastInvokeTick)
    return (rem > 0) ? rem : 0
}

GetForgeBindCDRemaining() {
    global ForgeBindCooldownMs, LastForgeBindTick
    if (ForgeBindCooldownMs <= 0 || LastForgeBindTick <= 0)
        return 0
    rem := ForgeBindCooldownMs - (NowTick() - LastForgeBindTick)
    return (rem > 0) ? rem : 0
}

CancelPendingForgeBind() {
    global ForgeBindPending, ForgeBindAttempt, ForgeBindForceBlind, ForgeBindRetries, LastForgeBindTick
    wasPending := ForgeBindPending
    ForgeBindPending := false
    ForgeBindAttempt := 1
    ForgeBindForceBlind := false
    ForgeBindRetries := 0
    SetTimer(ForgeBindTimerTick, 0)
    SetTimer(EnsureInvokerAfterGroupRecall, 0)
    if (wasPending)
        LastForgeBindTick := 0
}

QuickCastClick(dryRun := false) {
    global LastDryRunEvents, TestGui, TestGuiVisible
    global IsRunning, ScriptPaused, ChatMode

    if (dryRun) {
        LastDryRunEvents.Push("QUICKCAST_CLICK")
        return
    }
    if (TestGuiVisible && IsObject(TestGui) && WinActive("ahk_id " TestGui.Hwnd)) {
        LogSandbox("[TEST] Quickcast ЛКМ в точку курсора имитирован")
        return
    }
    Sleep(20)
    if (!IsRunning || ScriptPaused || ChatMode || !IsGameActive())
        return

    SetKeyDelay(-1, -1)
    lbtnDown := false
    try {
        if (GetKeyState("RButton") || GetKeyState("RButton", "P"))
            SendEvent("{Blind}{RButton up}")
        if (GetKeyState("LButton") || GetKeyState("LButton", "P"))
            SendEvent("{Blind}{LButton up}")
        lbtnDown := true
        SendEvent("{Blind}{LButton down}")
        Sleep(18)
        SendEvent("{Blind}{LButton up}")
        lbtnDown := false
    } finally {
        if (lbtnDown)
            try SendEvent("{Blind}{LButton up}")
    }
}

ClickHeroPortrait(dryRun := false) {
    global PortraitRelX, PortraitRelY, LastDryRunEvents, TestGui, TestGuiVisible
    global IsRunning, ScriptPaused, ChatMode

    if (dryRun) {
        LastDryRunEvents.Push("SELF_CLICK")
        return
    }

    if (TestGuiVisible && IsObject(TestGui) && WinActive("ahk_id " TestGui.Hwnd)) {
        LogSandbox("[TEST] Автоклик по портрету имитирован (" Round(PortraitRelX * 100, 1) "% / " Round(PortraitRelY * 100, 1) "%)")
        return
    }

    Sleep(32)
    if (!IsRunning || ScriptPaused || ChatMode || !IsGameActive())
        return

    targetHwnd := WinActive("A")
    if (!targetHwnd)
        return

    CoordMode("Mouse", "Screen")
    try WinGetClientPos(&cx, &cy, &cw, &ch, "ahk_id " targetHwnd)
    catch
        return
    if (cw <= 0 || ch <= 0)
        return

    tx := cx + Round(cw * PortraitRelX)
    ty := cy + Round(ch * PortraitRelY)

    prevMode := A_SendMode
    lbtnDown := false
    SendMode("Event")
    SetKeyDelay(-1, -1)
    SetMouseDelay(8)

    try BlockInput("On")
    try {
        MouseGetPos(&oldX, &oldY)
        if (GetKeyState("RButton") || GetKeyState("RButton", "P"))
            SendEvent("{Blind}{RButton up}")
        if (GetKeyState("LButton") || GetKeyState("LButton", "P"))
            SendEvent("{Blind}{LButton up}")

        MouseMove(tx, ty, 0)
        Sleep(12)
        lbtnDown := true
        SendEvent("{Blind}{LButton down}")
        Sleep(18)
        SendEvent("{Blind}{LButton up}")
        lbtnDown := false
        Sleep(8)
        MouseMove(oldX, oldY, 0)
    } finally {
        if (lbtnDown)
            try SendEvent("{Blind}{LButton up}")
        try BlockInput("Off")
        try SendMode(prevMode)
    }
}

; === SMART-ПРОВЕРКА ХП-БАРА 2-ГО СЛОТА ЧЕРЕЗ BITBLT (13x3 ДЛЯ УСТОЙЧИВОСТИ К ±1 PX) ===
IsGreenHPColorRGB(r, g, b) {
    return (g >= 115 && g > r + 35 && g > b + 35 && b <= 110)
}

IsGreenHPColor(hexStr) {
    try c := Integer(hexStr)
    catch
        return false
    r := (c >> 16) & 0xFF
    g := (c >> 8) & 0xFF
    b := c & 0xFF
    return IsGreenHPColorRGB(r, g, b)
}

IsHealthBarPresentInBuf(pixels, bw, bh, centerX, rowY) {
    if (!IsObject(pixels) || rowY < 0 || rowY >= bh)
        return false
    hits := 0
    for dx in [-6, -3, 0, 3, 6] {
        px := centerX + dx
        if (px < 0 || px >= bw)
            continue
        off := (rowY * bw + px) * 4
        b := NumGet(pixels, off, "uchar")
        g := NumGet(pixels, off + 1, "uchar")
        r := NumGet(pixels, off + 2, "uchar")
        if IsGreenHPColorRGB(r, g, b)
            hits += 1
    }
    return (hits >= 4)
}

IsHealthBarPresentInStrip3(pixels, bw, bh, centerX) {
    if (!IsObject(pixels) || bh <= 0)
        return false
    Loop bh {
        if IsHealthBarPresentInBuf(pixels, bw, bh, centerX, A_Index - 1)
            return true
    }
    return false
}

IsHealthBarPresent(bx, by) {
    if !Vision_CaptureRect(bx - 6, by - 1, 13, 3, &pixels)
        return false
    return IsHealthBarPresentInStrip3(pixels, 13, 3, 6)
}

GetForgePostSelectCode(postMode, allGrp := "Выкл", forgeGrp := "Выкл") {
    global KeyToCode
    if (postMode = "Форжи")
        return ""
    if (postMode = "Все (All)") {
        if (allGrp != "Выкл" && allGrp != forgeGrp && KeyToCode.Has(allGrp))
            return KeyToCode[allGrp]
        return ""
    }
    return "vk70sc03B"
}

TapEventKey(vksc, holdMs := 20, afterMs := 8) {
    SendEvent("{Blind}{" vksc " down}")
    Sleep(holdMs)
    SendEvent("{Blind}{" vksc " up}")
    if (afterMs > 0)
        Sleep(afterMs)
}

TapSpellKey(gameKey, dryRun := false) {
    global CurrentSendMode, CurrentPressDuration, KeyToCode, LastDryRunEvents
    if (dryRun) {
        LastDryRunEvents.Push("SEND:" gameKey)
        return
    }
    if KeyToCode.Has(gameKey) {
        holdMs := Max(22, CurrentPressDuration)
        if (CurrentSendMode = "Input") {
            SendInput("{Blind}{" KeyToCode[gameKey] " down}")
            Sleep(holdMs)
            SendInput("{Blind}{" KeyToCode[gameKey] " up}")
        } else {
            SetKeyDelay(-1, -1)
            SendEvent("{Blind}{" KeyToCode[gameKey] " down}")
            Sleep(holdMs)
            SendEvent("{Blind}{" KeyToCode[gameKey] " up}")
        }
    } else {
        SendKeys(gameKey, false)
    }
}

ResolvePassthroughSpec(baseKey) {
    global KeyToCode, KeyToSC
    low := StrLower(Trim(baseKey))
    if (low = "")
        return ""
    if KeyToCode.Has(low)
        return KeyToCode[low]
    if KeyToSC.Has(low)
        return KeyToSC[low]
    return low
}

SendPassthroughKey(baseKey, dryRun := false) {
    global CurrentPressDuration, LastDryRunEvents
    low := StrLower(Trim(baseKey))
    if (low = "")
        return
    if (dryRun) {
        LastDryRunEvents.Push("PASSTHROUGH:" low)
        return
    }
    spec := ResolvePassthroughSpec(low)
    if (spec != "") {
        SetKeyDelay(-1, -1)
        SendEvent("{Blind}{" spec " down}")
        Sleep(Max(18, CurrentPressDuration))
        SendEvent("{Blind}{" spec " up}")
    }
}

BindCurrentSelection(grpCode, &lctrlDown) {
    lctrlDown := true
    try {
        SendEvent("{Blind}{vkA2sc01D down}")
        Sleep(20)
        SendEvent("{Blind}{" grpCode " down}")
        Sleep(24)
        SendEvent("{Blind}{" grpCode " up}")
        Sleep(16)
    } finally {
        SendEvent("{Blind}{vkA2sc01D up}")
        lctrlDown := false
    }
}

SafeReleaseAllMods(releasedMods := "", shiftedMods := "") {
    if IsObject(releasedMods)
        ReleaseHeldModifiers(releasedMods)
    else
        ReleaseHeldModifiers()
    sh := ReleaseShiftModifiers()
    if IsObject(shiftedMods) {
        for m in sh {
            if !ArrayContains(shiftedMods, m)
                shiftedMods.Push(m)
        }
    }
}

ScheduleDrainPendingSpell(overrideMaxMs := 0) {
    global PendingSpell, InputBufferMaxMs, PendingSpellDrainMaxMs, IsRunning, ScriptPaused, ChatMode
    global DryRunSilent, LastDryRunEvents

    maxAge := (overrideMaxMs > 0) ? overrideMaxMs : InputBufferMaxMs
    if (IsObject(PendingSpell) && (NowTick() - PendingSpell.tick <= maxAge)
        && !ScriptPaused && !ChatMode && (DryRunSilent || (IsRunning && IsGameActive()))) {
        if (DryRunSilent) {
            item := PendingSpell
            PendingSpell := ""
            PendingSpellDrainMaxMs := 0
            LastDryRunEvents.Push("DRAIN_PENDING:" item.gameKey)
            CastSpell(item.gameKey, item.combo, item.actionText, item.triggerBase, item.allyAlt ? 1 : 0, item.shiftQueued ? 1 : 0)
            return
        }
        PendingSpellDrainMaxMs := maxAge
        SetTimer(DrainPendingSpellTimer, -1)
    } else {
        PendingSpell := ""
        PendingSpellDrainMaxMs := 0
    }
}

DrainPendingSpellTimer() {
    global PendingSpell, InputBufferMaxMs, PendingSpellDrainMaxMs, IsBusy, IsRunning, ScriptPaused, ChatMode
    if (IsBusy || !IsObject(PendingSpell))
        return
    item := PendingSpell
    maxAge := (PendingSpellDrainMaxMs > 0) ? PendingSpellDrainMaxMs : InputBufferMaxMs
    PendingSpell := ""
    PendingSpellDrainMaxMs := 0
    if ((NowTick() - item.tick > maxAge) || !IsRunning || ScriptPaused || ChatMode || !IsGameActive())
        return
    CastSpell(item.gameKey, item.combo, item.actionText, item.triggerBase, item.allyAlt ? 1 : 0, item.shiftQueued ? 1 : 0)
}

CanVerifyInvokerVision() {
    global Vision_Enabled, Vision_Calibrated, Vision_Templates
    return (Vision_Enabled && Vision_Calibrated && Vision_Templates.Count > 0)
}

IsInvokerActiveSubgroup(&wasBlack := false) {
    global Vision_InvokeCalibrated
    wasBlack := false
    if !CanVerifyInvokerVision()
        return false
    cap := Vision_CaptureSlotsEx(6, true)
    if (!IsObject(cap) || Vision_IsBufferAllBlack(cap.pixels, cap.bw, cap.bh)) {
        wasBlack := true
        return false
    }
    k1 := Vision_MatchSlotInCap(cap, 1, &sc1, &e1, true)
    k2 := Vision_MatchSlotInCap(cap, 2, &sc2, &e2, true)
    if (k1 != "" || k2 != "")
        return true
    if (Vision_InvokeCalibrated)
        return Vision_IsInvokerSelected(cap, "", "")
    return false
}

EnsureInvokerMainSubgroup(maxTabs := 2, releasedMods := "", shiftedMods := "", useBlockPerTab := false) {
    SetKeyDelay(-1, -1)
    if !CanVerifyInvokerVision()
        return false
    if IsInvokerActiveSubgroup(&wasBlack)
        return true
    if (wasBlack)
        return false
    Loop maxTabs {
        if (useBlockPerTab) {
            try BlockInput("On")
            try {
                SafeReleaseAllMods(releasedMods, shiftedMods)
                TapEventKey("vk09sc00F", 18, 0)
            } finally {
                try BlockInput("Off")
            }
            Sleep(38)
        } else {
            SafeReleaseAllMods(releasedMods, shiftedMods)
            TapEventKey("vk09sc00F", 18, 38)
        }
        if IsInvokerActiveSubgroup(&wasBlack)
            return true
        if (wasBlack)
            return false
    }
    return false
}

OnGroupKeyPressed(grpKey, *) {
    global ForgeGroup, AllGroup, ForgePostSelect, IsBusy, LastInvokerSeenTick
    global LastGroupRecallKey, LastGroupRecallTick, GroupRecallFailCooldownUntil
    LastInvokerSeenTick := 0
    if (IsBusy || !CanVerifyInvokerVision())
        return
    isAllRecall := (grpKey = AllGroup) || (grpKey = ForgeGroup && AllGroup = "Выкл" && ForgePostSelect = "Все (All)")
    if (!isAllRecall)
        return
    now := NowTick()
    if (now < GroupRecallFailCooldownUntil)
        return
    delayMs := (grpKey = LastGroupRecallKey && (now - LastGroupRecallTick <= 250)) ? 80 : 45
    LastGroupRecallKey := grpKey
    LastGroupRecallTick := now
    SetTimer(EnsureInvokerAfterGroupRecall, -delayMs)
}

EnsureInvokerAfterGroupRecall() {
    global IsRunning, ScriptPaused, ChatMode, IsBusy, GroupRecallFailCooldownUntil
    if (IsBusy || !IsRunning || ScriptPaused || ChatMode || !IsGameActive())
        return
    if (NowTick() < GroupRecallFailCooldownUntil)
        return
    if (GetKeyState("LAlt") || GetKeyState("RAlt") || GetKeyState("LAlt", "P") || GetKeyState("RAlt", "P")
        || GetKeyState("LCtrl") || GetKeyState("RCtrl") || GetKeyState("LCtrl", "P") || GetKeyState("RCtrl", "P")
        || GetKeyState("LShift") || GetKeyState("RShift") || GetKeyState("LShift", "P") || GetKeyState("RShift", "P"))
        return
    if IsInvokerActiveSubgroup(&wasBlack) {
        GroupRecallFailCooldownUntil := 0
        return
    }
    if (wasBlack)
        return

    IsBusy := true
    relMods := []
    shMods := []
    try {
        foundInv := EnsureInvokerMainSubgroup(2, relMods, shMods, true)
        if (!foundInv) {
            GroupRecallFailCooldownUntil := NowTick() + 1800
            LogSandbox("[GROUP] Инвокер не найден в группе (мёртв?) — пауза авто-Tab на 1.8с")
        } else {
            GroupRecallFailCooldownUntil := 0
        }
    } finally {
        RestoreHeldModifiers(shMods)
        RestoreHeldModifiers(relMods)
        IsBusy := false
        ScheduleDrainPendingSpell()
    }
}

ResetRButtonTrack() {
    global LastRButtonTick, LastRButtonX, LastRButtonY
    LastRButtonTick := 0
    LastRButtonX := 0
    LastRButtonY := 0
}

OnResetMoveKeyDown(*) {
    global LastInvokerSeenTick
    LastInvokerSeenTick := 0
    ResetRButtonTrack()
}

OnGameRButtonDown(*) {
    global LastRButtonTick, LastRButtonX, LastRButtonY
    global LCtrlDownTick, LCtrlTapClean, TestSimulatePriorKey
    if (LCtrlDownTick > 0) {
        prior := StrLower(Trim((TestSimulatePriorKey != "") ? TestSimulatePriorKey : A_PriorKey))
        if (prior != "lcontrol" && prior != "lctrl" && prior != "rbutton")
            LCtrlTapClean := false
    }
    CoordMode("Mouse", "Screen")
    try {
        MouseGetPos(&mx, &my)
        LastRButtonX := mx
        LastRButtonY := my
        LastRButtonTick := NowTick()
    }
}
OnGameRButtonUp(*) {
    global LCtrlDownTick, LCtrlTapClean, TestSimulatePriorKey
    if (LCtrlDownTick > 0) {
        prior := StrLower(Trim((TestSimulatePriorKey != "") ? TestSimulatePriorKey : A_PriorKey))
        if (prior != "lcontrol" && prior != "lctrl" && prior != "rbutton")
            LCtrlTapClean := false
    }
}
IsInPlayfieldRel(rx, ry) {
    return (rx >= 0.06 && rx <= 0.98 && ry >= 0.07 && ry <= 0.74)
}

ShouldResumeMoveAfterForge(cx, cy, cw, ch, &targetX := 0, &targetY := 0, simRHeld := "") {
    global LastRButtonTick, LastRButtonX, LastRButtonY, ForgeSummonTick, CurrentForgeDelay, PendingSpell
    targetX := 0, targetY := 0
    if IsObject(PendingSpell)
        return false

    rHeld := IsInteger(simRHeld) ? !!simRHeld : GetKeyState("RButton", "P")
    winMs := Max(350, CurrentForgeDelay + 150)
    recentClick := (LastRButtonTick > 0 && LastRButtonTick >= ForgeSummonTick && (NowTick() - LastRButtonTick <= winMs))
    if (!rHeld && !recentClick)
        return false

    if (rHeld) {
        try MouseGetPos(&mx, &my)
        catch
            return false
        if !IsInPlayfieldRel((mx - cx) / cw, (my - cy) / ch)
            return false
        targetX := mx, targetY := my
        return true
    }

    if !IsInPlayfieldRel((LastRButtonX - cx) / cw, (LastRButtonY - cy) / ch)
        return false
    targetX := LastRButtonX, targetY := LastRButtonY
    return true
}

ResumeMoveAtPoint(tx, ty, releasedMods := "", shiftedMods := "") {
    try BlockInput("On")
    try {
        SafeReleaseAllMods(releasedMods, shiftedMods)
        MouseGetPos(&oldX, &oldY)
        moved := (Abs(oldX - tx) > 3 || Abs(oldY - ty) > 3)
        if (GetKeyState("RButton") || GetKeyState("RButton", "P")) {
            SendEvent("{Blind}{RButton up}")
            Sleep(6)
        }
        if (GetKeyState("LButton") || GetKeyState("LButton", "P"))
            SendEvent("{Blind}{LButton up}")
        if (moved) {
            MouseMove(tx, ty, 0)
            Sleep(8)
        }
        SendEvent("{Blind}{RButton down}")
        Sleep(16)
        SendEvent("{Blind}{RButton up}")
        Sleep(6)
        if (moved)
            MouseMove(oldX, oldY, 0)
    } finally {
        try BlockInput("Off")
    }
}

CtrlClickAt(tx, ty, &lbtnDown, &lctrlDown, releasedMods := "", shiftedMods := "") {
    try BlockInput("On")
    try {
        SafeReleaseAllMods(releasedMods, shiftedMods)
        MouseGetPos(&oldX, &oldY)
        if (GetKeyState("RButton") || GetKeyState("RButton", "P"))
            SendEvent("{Blind}{RButton up}")
        if (GetKeyState("LButton") || GetKeyState("LButton", "P"))
            SendEvent("{Blind}{LButton up}")

        MouseMove(tx, ty, 0)
        Sleep(12)
        lctrlDown := true
        SendEvent("{Blind}{vkA2sc01D down}")
        Sleep(16)
        lbtnDown := true
        SendEvent("{Blind}{LButton down}")
        Sleep(20)
        SendEvent("{Blind}{LButton up}")
        lbtnDown := false
        Sleep(12)
        SendEvent("{Blind}{vkA2sc01D up}")
        lctrlDown := false
        MouseMove(oldX, oldY, 0)
    } finally {
        if (lbtnDown) {
            try SendEvent("{Blind}{LButton up}")
            lbtnDown := false
        }
        if (lctrlDown) {
            try SendEvent("{Blind}{vkA2sc01D up}")
            lctrlDown := false
        }
        try BlockInput("Off")
    }
}

IsOnlyForgesSelected(wasInvokerActiveBefore := false, releasedMods := "", shiftedMods := "") {
    global SmartCheckReady
    if !CanVerifyInvokerVision()
        return true
    if IsInvokerActiveSubgroup(&wasBlack)
        return false
    if (wasBlack)
        return true
    if (wasInvokerActiveBefore && SmartCheckReady)
        return true
    Loop 2 {
        try BlockInput("On")
        try {
            SafeReleaseAllMods(releasedMods, shiftedMods)
            TapEventKey("vk09sc00F", 18, 0)
        } finally {
            try BlockInput("Off")
        }
        Sleep(38)
        if IsInvokerActiveSubgroup(&wasBlack)
            return false
        if (wasBlack)
            return true
    }
    return true
}

ScheduleAutoBindForges(dryRun := false) {
    global ForgeGroup, AllGroup, ForgePostSelect, CurrentForgeDelay, KeyToCode, LastForgeBindTick, ForgeSummonTick
    global ForgeBindPending, ForgeBindAttempt, ForgeBindForceBlind, ForgeBindRetries, ForgeBindDeadline
    global BarRelX, BarRelY, SmartCheckReady, LastDryRunEvents, TestGui, TestGuiVisible

    hasForge := (ForgeGroup != "Выкл" && KeyToCode.Has(ForgeGroup))
    hasAll := (AllGroup != "Выкл" && KeyToCode.Has(AllGroup))
    if (!hasForge && !hasAll)
        return false

    rem := GetForgeBindCDRemaining()
    if (rem > 0) {
        if (dryRun)
            LastDryRunEvents.Push("SKIP_BIND_FORGES_CD")
        LogSandbox("[FORGE] Автобинд пропущен (антидребезг: " Format("{:.1f}", rem / 1000.0) "с)")
        return false
    }

    now := NowTick()
    LastForgeBindTick := now
    ForgeSummonTick := now
    targetLabel := hasForge ? ForgeGroup : ("ALL:" AllGroup)

    if (dryRun) {
        LastDryRunEvents.Push("BIND_FORGES:" targetLabel)
        return true
    }

    if (TestGuiVisible && IsObject(TestGui) && WinActive("ahk_id " TestGui.Hwnd)) {
        LogSandbox("[TEST] Микроклик-бинд форжей на группу [" targetLabel "] (после: " ForgePostSelect ") имитирован")
        return true
    }

    ForgeBindPending := true
    ForgeBindAttempt := 1
    ForgeBindForceBlind := false
    ForgeBindRetries := 0

    hadOldForge := false
    if (SmartCheckReady) {
        hwnd := WinActive("A")
        if (hwnd) {
            try {
                WinGetClientPos(&cx, &cy, &cw, &ch, "ahk_id " hwnd)
                if (cw > 0 && ch > 0)
                    hadOldForge := IsHealthBarPresent(cx + Round(cw * BarRelX), cy + Round(ch * BarRelY))
            }
        }
    }

    if (SmartCheckReady && !hadOldForge) {
        initDelay := Min(CurrentForgeDelay, 95)
        ForgeBindDeadline := A_TickCount + Max(450, CurrentForgeDelay + 250)
    } else if (SmartCheckReady && hadOldForge) {
        initDelay := Max(CurrentForgeDelay, 220)
        ForgeBindDeadline := A_TickCount + initDelay + 300
    } else {
        initDelay := CurrentForgeDelay
        ForgeBindDeadline := A_TickCount + initDelay + 200
    }

    SetTimer(ForgeBindTimerTick, -initDelay)
    return true
}

ManualBindForges(*) {
    global IsBusy, ForgeGroup, AllGroup, KeyToCode, TestGui, TestGuiVisible
    hasForge := (ForgeGroup != "Выкл" && KeyToCode.Has(ForgeGroup))
    hasAll := (AllGroup != "Выкл" && KeyToCode.Has(AllGroup))
    if (IsBusy || (!hasForge && !hasAll))
        return
    CancelPendingForgeBind()
    if (TestGuiVisible && IsObject(TestGui) && WinActive("ahk_id " TestGui.Hwnd)) {
        LogSandbox("[F2] Ручной микроклик-бинд форжей на группу [" (hasForge ? ForgeGroup : AllGroup) "] имитирован")
        return
    }
    ExecuteAutoBindForges(1, true)
    LogSandbox("[F2] Ручной микроклик-бинд выполнен -> группа [" (hasForge ? ForgeGroup : AllGroup) "]")
}

ForgeBindTimerTick() {
    global ForgeBindPending, ForgeBindAttempt, ForgeBindForceBlind, ForgeBindRetries
    global IsRunning, ScriptPaused, ChatMode, IsBusy

    if (!ForgeBindPending || !IsRunning || ScriptPaused || ChatMode || !IsGameActive()) {
        ForgeBindPending := false
        return
    }

    if (IsBusy) {
        ForgeBindRetries += 1
        if (ForgeBindRetries <= 12)
            SetTimer(ForgeBindTimerTick, -50)
        else
            ForgeBindPending := false
        return
    }

    attempt := ForgeBindAttempt
    forceBlind := ForgeBindForceBlind
    ForgeBindPending := false
    ExecuteAutoBindForges(attempt, forceBlind)
}

ExecuteAutoBindForges(attempt := 1, forceBlind := false) {
    global ForgeGroup, AllGroup, ForgePostSelect, Slot2RelX, Slot2RelY, BarRelX, BarRelY, SmartCheckReady
    global ForgeBindPending, ForgeBindAttempt, ForgeBindForceBlind, ForgeBindRetries, ForgeBindDeadline, LastForgeBindTick
    global KeyToCode, IsBusy, IsRunning, ScriptPaused, ChatMode
    global LastRButtonTick, PendingSpell, LastInvokerSeenTick

    grpCode := (ForgeGroup != "Выкл" && KeyToCode.Has(ForgeGroup)) ? KeyToCode[ForgeGroup] : ""
    allCode := (AllGroup != "Выкл" && AllGroup != ForgeGroup && KeyToCode.Has(AllGroup)) ? KeyToCode[AllGroup] : ""
    if (grpCode = "" && allCode = "")
        return
    bindAllOnForgeKey := (grpCode != "" && allCode = "" && ForgePostSelect = "Все (All)")
    if (!IsRunning || ScriptPaused || ChatMode || !IsGameActive())
        return

    targetHwnd := WinActive("A")
    if (!targetHwnd)
        return

    CoordMode("Mouse", "Screen")
    try WinGetClientPos(&cx, &cy, &cw, &ch, "ahk_id " targetHwnd)
    catch
        return
    if (cw <= 0 || ch <= 0)
        return

    s2x  := cx + Round(cw * Slot2RelX)
    s2y  := cy + Round(ch * Slot2RelY)
    barX := cx + Round(cw * BarRelX)
    barY := cy + Round(ch * BarRelY)

    if (SmartCheckReady && !forceBlind && !IsHealthBarPresent(barX, barY)) {
        if (A_TickCount < ForgeBindDeadline) {
            ForgeBindPending := true
            ForgeBindAttempt := attempt + 1
            ForgeBindForceBlind := false
            ForgeBindRetries := 0
            SetTimer(ForgeBindTimerTick, -20)
        } else {
            LastForgeBindTick := 0
            LogSandbox("[FORGE] Smart-ХП: форжи не появились в выделении — группа сохранена, мышь не тронута")
        }
        return
    }

    IsBusy := true
    prevMode := A_SendMode
    releasedMods := ReleaseHeldModifiers()
    shiftedMods := ReleaseShiftModifiers()
    if (releasedMods.Length > 0 || shiftedMods.Length > 0)
        Sleep(8)

    lbtnDown := false
    lctrlDown := false
    forgesOnlySelected := false

    SendMode("Event")
    SetKeyDelay(-1, -1)
    SetMouseDelay(4)

    rTickAtStart := LastRButtonTick
    wantResume := (!forceBlind && ShouldResumeMoveAfterForge(cx, cy, cw, ch, &moveX, &moveY))
    resumeAfterHero := (wantResume && !bindAllOnForgeKey && ForgePostSelect = "Герой (F1)")

    try {
        if (wantResume && !resumeAfterHero)
            ResumeMoveAtPoint(moveX, moveY, releasedMods, shiftedMods)

        if (bindAllOnForgeKey) {
            try BlockInput("On")
            try {
                SafeReleaseAllMods(releasedMods, shiftedMods)
                if (GetKeyState("RButton") || GetKeyState("RButton", "P"))
                    SendEvent("{Blind}{RButton up}")
                if (GetKeyState("LButton") || GetKeyState("LButton", "P"))
                    SendEvent("{Blind}{LButton up}")
                Sleep(6)
                EnsureInvokerMainSubgroup(2, releasedMods, shiftedMods)
                SafeReleaseAllMods(releasedMods, shiftedMods)
                BindCurrentSelection(grpCode, &lctrlDown)
            } finally {
                if (lctrlDown) {
                    try SendEvent("{Blind}{vkA2sc01D up}")
                    lctrlDown := false
                }
                try BlockInput("Off")
            }
            return
        }

        ; 1) Общая группа «Все: 1..9»
        if (allCode != "") {
            try BlockInput("On")
            try {
                SafeReleaseAllMods(releasedMods, shiftedMods)
                if (GetKeyState("RButton") || GetKeyState("RButton", "P"))
                    SendEvent("{Blind}{RButton up}")
                if (GetKeyState("LButton") || GetKeyState("LButton", "P"))
                    SendEvent("{Blind}{LButton up}")
                Sleep(6)
                EnsureInvokerMainSubgroup(2, releasedMods, shiftedMods)
                SafeReleaseAllMods(releasedMods, shiftedMods)
                BindCurrentSelection(allCode, &lctrlDown)
            } finally {
                if (lctrlDown) {
                    try SendEvent("{Blind}{vkA2sc01D up}")
                    lctrlDown := false
                }
                try BlockInput("Off")
            }
            Sleep(28)
        }

        if (!IsRunning || ScriptPaused || ChatMode || !IsGameActive())
            return

        ; 2) Отделяем только форжей (Ctrl+ЛКМ по 2-му слоту) с проверкой по Vision
        if (grpCode != "") {
            canVerify := CanVerifyInvokerVision()
            dxPlan := canVerify ? [0, -10, 10] : [0]
            separated := !canVerify

            for tryIdx, dxOff in dxPlan {
                if (tryIdx > 1) {
                    Sleep(50)
                    if (!IsRunning || ScriptPaused || ChatMode || !IsGameActive())
                        return
                }
                wasInv := canVerify ? IsInvokerActiveSubgroup() : false
                CtrlClickAt(s2x + dxOff, s2y, &lbtnDown, &lctrlDown, releasedMods, shiftedMods)
                if (!IsRunning || ScriptPaused || ChatMode || !IsGameActive())
                    return
                Sleep(32)
                if IsOnlyForgesSelected(wasInv, releasedMods, shiftedMods) {
                    separated := true
                    break
                }
                LogSandbox("[FORGE] Попытка отделения " tryIdx "/" dxPlan.Length ": Инвокер ещё в выделении -> повтор")
            }

            if (canVerify && !separated) {
                LastForgeBindTick := 0
                LogSandbox("[FORGE] Не удалось отделить форжей — Ctrl+" ForgeGroup " отменён (проверь F3)")
                ; Восстанавливаем фокус на Инвокере (чтобы Tab из IsOnlyForgesSelected не оставил форжей)
                if (ForgePostSelect = "Герой (F1)") {
                    try BlockInput("On")
                    try {
                        SafeReleaseAllMods(releasedMods, shiftedMods)
                        TapEventKey("vk70sc03B", 22, 10)
                    } finally {
                        try BlockInput("Off")
                    }
                } else {
                    EnsureInvokerMainSubgroup(2, releasedMods, shiftedMods, true)
                }
                return
            }

            try BlockInput("On")
            try {
                SafeReleaseAllMods(releasedMods, shiftedMods)
                BindCurrentSelection(grpCode, &lctrlDown)
            } finally {
                if (lctrlDown) {
                    try SendEvent("{Blind}{vkA2sc01D up}")
                    lctrlDown := false
                }
                try BlockInput("Off")
            }
            forgesOnlySelected := true
        }

        if (!IsRunning || ScriptPaused || ChatMode || !IsGameActive())
            return

        ; 3) Пост-выделение (38 мс пауза перед BitBlt, чтобы WC3 успел перерисовать панель!)
        postCode := GetForgePostSelectCode(ForgePostSelect, AllGroup, ForgeGroup)
        if (postCode != "" && !(grpCode = "" && ForgePostSelect = "Все (All)")) {
            Sleep(28)
            try BlockInput("On")
            try {
                SafeReleaseAllMods(releasedMods, shiftedMods)
                TapEventKey(postCode, 22, 0)
            } finally {
                try BlockInput("Off")
            }
            forgesOnlySelected := false
          if (ForgePostSelect = "Все (All)") {
                Sleep(38)
                EnsureInvokerMainSubgroup(2, releasedMods, shiftedMods, true)
            } else {
                Sleep(14)
                if (IsObject(PendingSpell))
                    Sleep(24)
            }
        }

        if (resumeAfterHero && !IsObject(PendingSpell) && LastRButtonTick = rTickAtStart
            && IsRunning && !ScriptPaused && !ChatMode && IsGameActive()) {
            Sleep(12)
            ResumeMoveAtPoint(moveX, moveY, releasedMods, shiftedMods)
        }
    } finally {
        if (lbtnDown)
            try SendEvent("{Blind}{LButton up}")
        if (lctrlDown)
            try SendEvent("{Blind}{vkA2sc01D up}")
        try BlockInput("Off")

        ; Если «После: Форжи», но игрок уже нажал заклинание во время бинда — возвращаем F1 перед дренированием!
        if (forgesOnlySelected && IsObject(PendingSpell) && (NowTick() - PendingSpell.tick <= 450)
            && IsRunning && !ScriptPaused && !ChatMode && IsGameActive()) {
            try BlockInput("On")
            try {
                SafeReleaseAllMods(releasedMods, shiftedMods)
                TapEventKey("vk70sc03B", 22, 0)
            } finally {
                try BlockInput("Off")
            }
            Sleep(38)
        } else if (forgesOnlySelected) {
            LastInvokerSeenTick := 0
        }
        try SendMode(prevMode)
        RestoreHeldModifiers(shiftedMods)
        RestoreHeldModifiers(releasedMods)
        IsBusy := false
        ScheduleDrainPendingSpell(450)
    }
}

; === НЕБЛОКИРУЮЩАЯ АКТИВАЦИЯ ПРЕДМЕТОВ ЧЕРЕЗ POSTMESSAGE + SETTIMER ===
ClearItemPendingTimers() {
    global ItemPendingUpTimers
    for vk, rec in ItemPendingUpTimers {
        try SetTimer(rec.fn, 0)
        try PostMessage(0x0101, vk, rec.lParamUp, , "ahk_id " rec.hwnd)
    }
    ItemPendingUpTimers := Map()
}

OnLCtrlTapDown(*) {
    global LCtrlDownTick, LCtrlTapClean
    if (LCtrlDownTick = 0) {
        LCtrlDownTick := NowTick()
        LCtrlTapClean := true
    }
}

ShouldTriggerLCtrlTap(downTick, nowTick, priorKey, maxMs := 260, tapClean := true) {
    lowPrior := StrLower(Trim(priorKey))
    validPrior := (lowPrior = "lcontrol" || lowPrior = "lctrl" || (lowPrior = "rbutton" && tapClean))
    return (downTick > 0 && (nowTick - downTick <= maxMs) && validPrior)
}

OnLCtrlTapUp(vkCode, scCode, numKey, itemName, *) {
    global LCtrlDownTick, LCtrlTapClean, LCtrlTapMaxMs, TestSimulatePriorKey
    dt := LCtrlDownTick
    clean := LCtrlTapClean
    LCtrlDownTick := 0
    LCtrlTapClean := false
    dryRun := IsSandboxDryRun()
    if (!dryRun && !CondSpellActive())
        return
    prior := (TestSimulatePriorKey != "") ? TestSimulatePriorKey : A_PriorKey
    if ShouldTriggerLCtrlTap(dt, NowTick(), prior, LCtrlTapMaxMs, clean)
        CastItem(vkCode, scCode, numKey, itemName)
}

CastItem(vkCode, scCode, numKey, itemName, *) {
    global CurrentPressDuration, LastDryRunEvents, ItemPendingUpTimers
    dryRun := IsSandboxDryRun()

    if (dryRun) {
        LastDryRunEvents.Push("ITEM:" numKey)
        LogSandbox("[SIM] " itemName " -> " numKey)
        return
    }

    hwnd := WinActive("A")
    if (!hwnd)
        return
    ResetRButtonTrack()
    if ItemPendingUpTimers.Has(vkCode) {
        prev := ItemPendingUpTimers[vkCode]
        try SetTimer(prev.fn, 0)
        ItemPendingUpTimers.Delete(vkCode)
        try PostMessage(0x0101, vkCode, prev.lParamUp, , "ahk_id " prev.hwnd)
    }

    holdMs := Max(20, CurrentPressDuration)
    lParamDown := (scCode << 16) | 1
    lParamUp   := 0xC0000000 | (scCode << 16) | 1

    PostMessage(0x0100, vkCode, lParamDown, , "ahk_id " hwnd)

    upFn := SendItemKeyUp.Bind(hwnd, vkCode, lParamUp)
    ItemPendingUpTimers[vkCode] := {fn: upFn, hwnd: hwnd, lParamUp: lParamUp}
    SetTimer(upFn, -holdMs)
    LogSandbox("[ITEM] " itemName " -> " numKey " (PostMessage 0мс)")
}

SendItemKeyUp(hwnd, vkCode, lParamUp) {
    global ItemPendingUpTimers
    if ItemPendingUpTimers.Has(vkCode)
        ItemPendingUpTimers.Delete(vkCode)
    try PostMessage(0x0101, vkCode, lParamUp, , "ahk_id " hwnd)
}

; Асинхронная проверка Invoke для скиллов без release (откатывает ложный КД и Orbs после стана/сайленса без задержки каста)
AsyncVerifyNoReleaseInvoke() {
    global AsyncVerifyPending, IsBusy, IsRunning, ScriptPaused, ChatMode
    global Slots, Orbs, LastInvokeTick, MaxSlots, Vision_PrimarySlot, Vision_InvokeCalibrated

    if (!IsObject(AsyncVerifyPending))
        return
    rec := AsyncVerifyPending
    AsyncVerifyPending := ""

    if (IsBusy || !IsRunning || ScriptPaused || ChatMode || !IsGameActive())
        return
    if !Vision_CanRun(false)
        return

    cap := Vision_CaptureSlotsEx(8, true)
    if (!IsObject(cap) || Vision_IsBufferAllBlack(cap.pixels, cap.bw, cap.bh))
        return

    if (Vision_CheckSingleSpellAtSlot(cap, 1, rec.key) || Vision_CheckSingleSpellAtSlot(cap, 2, rec.key))
        return

    k1 := Vision_MatchSlotInCap(cap, 1, &sc1, &e1, true)
    k2 := Vision_MatchSlotInCap(cap, 2, &sc2, &e2, true)
    if (k1 = rec.key || k2 = rec.key)
        return
    if (!Vision_InvokeCalibrated && k1 = "" && k2 = "")
        return
    if !Vision_IsInvokerSelected(cap, k1, k2)
        return

    ; Инвокер действительно выделен, но спелл не появился (стан/сайленс/КД/нет маны) -> откатываем КД и Orbs
    Orbs := []
    if (rec.invokeTickSet > 0 && LastInvokeTick = rec.invokeTickSet)
        LastInvokeTick := rec.prevInvokeTick
    if (k1 != "" || k2 != "")
        Slots := Vision_MergeVisibleSlots(rec.prevSlots, k1, e1, k2, e2, MaxSlots, Vision_PrimarySlot)
    else
        Slots := rec.prevSlots.Clone()
    LogSandbox("[VISION] Асинхронная проверка: " GetSpellLabel(rec.key) " не появился (стан/КД) -> откат КД и Orbs")
}

; === ГЛАВНЫЙ КАСТЕР ЗАКЛИНАНИЙ ===
CastSpell(gameKey, combo, actionText, triggerBase := "", forcedAllyAlt := "", forcedShiftQueued := "", *) {
    global IsBusy, IsRunning, ScriptPaused, ChatMode
    global UseRecordMode, UseTurboFIFO, PreferredStance, ReOrderNoCD
    global CurrentReleaseDelay, Slots, Orbs, LastInvokeTick, LastOrbActivityTick, LastDryRunEvents
    global SelfCastAlacrity, LastSelfAlacSlotTick, ForgeGroup, AllGroup
    global PendingSpell, PendingSpellDrainMaxMs, AbortAfterOrbs, InputBufferMaxMs, AsyncVerifyPending
    global DryRunOnStepFn, TestSimulateAltHeld

    dryRun := IsSandboxDryRun()
    trig := (triggerBase != "") ? triggerBase : gameKey
    if (!dryRun && gameKey != "f")
        ResetRButtonTrack()
    allyAltNow := IsInteger(forcedAllyAlt) ? !!forcedAllyAlt : (gameKey = "z" && (TestSimulateAltHeld || (!dryRun && (GetKeyState("LAlt", "P") || GetKeyState("RAlt", "P")))))
    shiftQueuedNow := IsInteger(forcedShiftQueued) ? !!forcedShiftQueued : (!dryRun && (GetKeyState("LShift", "P") || GetKeyState("RShift", "P")))

    if (IsBusy) {
        PendingSpell := {
            gameKey: gameKey,
            combo: combo,
            actionText: actionText,
            triggerBase: trig,
            allyAlt: allyAltNow,
            shiftQueued: shiftQueuedNow,
            tick: NowTick()
        }
        AbortAfterOrbs := true
        return
    }

    IsBusy := true
    AsyncVerifyPending := ""
    SetTimer(AsyncVerifyNoReleaseInvoke, 0)

    curKey := gameKey
    curCombo := combo
    curAct := actionText
    curTrig := trig
    curAllyAlt := allyAltNow
    curShiftQueued := shiftQueuedNow

    try {
        while (true) {
            AbortAfterOrbs := false
            spellName := GetSpellLabel(curKey)
            isSelfAlacrity := (SelfCastAlacrity && curKey = "z" && !curAllyAlt)
            isForgeAutoBind := (!curShiftQueued && (ForgeGroup != "Выкл" || AllGroup != "Выкл") && curKey = "f")
            forgeTag := (ForgeGroup != "Выкл") ? ForgeGroup : AllGroup

            invokerSelected := true
            visionSynced := false
            wasBlackFrame := false
            syncCap := ""
            waitCap := ""
            if Vision_CanRun(dryRun) {
                visionSynced := Vision_InspectAndSync(&invokerSelected, &vMs, dryRun, &wasBlackFrame, &syncCap)
                if (!invokerSelected) {
                    SendPassthroughKey(curTrig, dryRun)
                    goto DrainNext
                }
            }

            ; Защита Turbo-FIFO после долгой паузы/смерти без Vision (>=25с без активности сфер)
            if (!dryRun && UseTurboFIFO && Orbs.Length > 0 && LastOrbActivityTick > 0 && (NowTick() - LastOrbActivityTick >= 25000)) {
                Orbs := []
                LogSandbox("[TURBO] Длительная пауза сфер (>=25с) -> сброс Orbs для надёжного Invoke")
            }

            isRepeatSelfAlac := ShouldRepeatSelfAlacrity(visionSynced, isSelfAlacrity, UseRecordMode, HasSpell(curKey), LastSelfAlacSlotTick, NowTick())
            isSlotCast := (UseRecordMode && HasSpell(curKey) && !isRepeatSelfAlac)

            releasedMods := dryRun ? [] : ReleaseHeldModifiers()
            if (!dryRun && releasedMods.Length > 0)
                Sleep(10)

            try {
                if (isSlotCast) {
                    if (curKey = "v") {
                        gwTarget := ResolveTargetOrbFromAction(curAct, PreferredStance)
                        gwPreOrbs := ComputeOrbsNeededToFill(Orbs, gwTarget)
                        if (gwPreOrbs != "") {
                            if (dryRun) {
                                SendKeys(gwPreOrbs, true)
                            } else {
                                shMods := ReleaseShiftModifiers()
                                if (shMods.Length > 0)
                                    Sleep(10)
                                try SendKeys(gwPreOrbs, false)
                                finally RestoreHeldModifiers(shMods)
                                Sleep(14)
                            }
                            Orbs := SimulateOrbPush(Orbs, gwPreOrbs)
                            LastOrbActivityTick := NowTick()
                        }
                    }

                    TapSpellKey(curKey, dryRun)
                    slotPlan := ComputeSpellPlan(curKey, curCombo, curAct, PreferredStance, Orbs, false)
                   forgeBound := false
                    didSelfClick := false
                    didQuickCast := false
                    spellReady := (!visionSynced || !IsObject(syncCap)) ? true : Vision_IsSpellReadyForCap(syncCap, curKey)
                    if (isSelfAlacrity) {
                        if (spellReady) {
                            LastSelfAlacSlotTick := NowTick()
                            ClickHeroPortrait(dryRun)
                            didSelfClick := true
                        } else {
                            LogSandbox("[VISION] Alacrity на КД или нет маны — клик по портрету пропущен")
                        }
                    } else if (slotPlan.doQuickcast) {
                        if (spellReady) {
                            QuickCastClick(dryRun)
                            didQuickCast := true
                        } else {
                            LogSandbox("[VISION] " spellName " на КД или нет маны — Quickcast ЛКМ пропущен")
                        }
                    } else if (isForgeAutoBind) {
                        if (spellReady)
                            forgeBound := ScheduleAutoBindForges(dryRun)
                        else
                            LogSandbox("[VISION] Forge Spirit на КД или нет маны — автобинд пропущен (мышь не тронута)")
                    }

                  extraTxt := didSelfClick ? " + на себя" : (curAllyAlt ? " (союзник)" : (didQuickCast ? " + Quickcast" : (forgeBound ? " + бинд на " forgeTag : "")))
                    LogSandbox((dryRun ? "[SIM] " : "[CAST] ") spellName " уже в слоте -> '" curKey "'" extraTxt " | Слоты: " FormatSlots())
                } else {
                    if (isRepeatSelfAlac) {
                        LastSelfAlacSlotTick := 0
                        LogSandbox((dryRun ? "[SIM] " : "[FIX] ") "Повтор Z -> принудительный реинвок Alacrity (сброс рассинхрона)")
                    }

                    isSlot1 := (Slots.Length >= 1 && Slots[1] = curKey)
                    isSlot2Free := (ReOrderNoCD && Slots.Length >= 2 && Slots[2] = curKey)
                    isFreeInvoke := isSlot1 || isSlot2Free
                    remCD := GetInvokeCDRemaining()
                    if (!isFreeInvoke && !isRepeatSelfAlac && remCD > 0) {
                        secStr := Format("{:.1f}", remCD / 1000.0)
                        ShowTip("Invoke на КД: " secStr "с")
                        if (dryRun)
                            LastDryRunEvents.Push("BLOCKED_CD:" curKey)
                        LogSandbox((dryRun ? "[SIM] " : "[CD] ") spellName " заблокирован: КД Invoke " secStr "с")
                        goto DrainFinally
                    }

                    plan := ComputeSpellPlan(curKey, curCombo, curAct, PreferredStance, Orbs, UseTurboFIFO)
                    tAfterR := NowTick()

                    if (dryRun) {
                        SendKeys(plan.optCombo, true)
                    } else {
                        shiftedMods := ReleaseShiftModifiers()
                        if (shiftedMods.Length > 0)
                            Sleep(10)
                        try {
                            SendKeys(plan.optCombo, false)
                            tAfterR := NowTick()
                        } finally {
                            RestoreHeldModifiers(shiftedMods)
                        }
                    }

                    comboOrbsOnly := SubStr(plan.optCombo, 1, StrLen(plan.optCombo) - 1)
                    if (comboOrbsOnly != "") {
                        Orbs := SimulateOrbPush(Orbs, comboOrbsOnly)
                        LastOrbActivityTick := NowTick()
                    }

                    if (dryRun && IsObject(DryRunOnStepFn))
                        DryRunOnStepFn.Call("after_combo", curKey)

                    if (plan.afterOrbs != "") {
                        if (!dryRun) {
                            Sleep(20)
                            shMods2 := ReleaseShiftModifiers()
                            if (shMods2.Length > 0)
                                Sleep(8)
                        }
                        sentAfter := ""
                        try {
                            totalAfter := StrLen(plan.afterOrbs)
                            Loop Parse plan.afterOrbs {
                                if (dryRun && IsObject(DryRunOnStepFn))
                                    DryRunOnStepFn.Call("before_after_orb", A_Index)
                                if (AbortAfterOrbs) {
                                    if (dryRun)
                                        LastDryRunEvents.Push("ABORT_AFTER_ORBS")
                                    LogSandbox("[FAST] Докрутка сфер прервана новым заклинанием")
                                    break
                                }
                                orbCh := A_LoopField
                                if (!dryRun)
                                    SendSingleOrb(orbCh, A_Index < totalAfter)
                                sentAfter .= orbCh
                                PushOrb(orbCh)
                            }
                        } finally {
                            if (!dryRun)
                                RestoreHeldModifiers(shMods2)
                        }
                        if (dryRun && sentAfter != "")
                            LastDryRunEvents.Push("SEND:" sentAfter)
                    }

                  doRelease := plan.doRelease || isSelfAlacrity
                    forgeBound := false
                    didSelfClick := false
                    didQuickCast := false

                    if (doRelease) {
                        if (Vision_CanRun(dryRun) && !wasBlackFrame) {
                            maxWait := Max(220, CurrentReleaseDelay + 120)
                            remFallback := dryRun ? CurrentReleaseDelay : Max(0, CurrentReleaseDelay - (NowTick() - tAfterR))
                            if !Vision_WaitForSpellInSlots(curKey, maxWait, dryRun, remFallback, &waitCap) {
                                Orbs := []
                                if (dryRun)
                                    LastDryRunEvents.Push("ABORT_NOT_INVOKED:" curKey)
                                LogSandbox("[VISION] " spellName " не появился в слотах (стан/сайленс/КД/нет маны) — автокаст отменён")
                                goto DrainFinally
                            }
                        } else {
                            if (wasBlackFrame && dryRun)
                                LastDryRunEvents.Push("FALLBACK_BLACK_FRAME:" curKey)
                            if (CurrentReleaseDelay > 0) {
                                if (dryRun) {
                                    LastDryRunEvents.Push("SLEEP:" CurrentReleaseDelay)
                                    if IsObject(DryRunOnStepFn)
                                        DryRunOnStepFn.Call("during_release_sleep", curKey)
                                } else {
                                    remWait := CurrentReleaseDelay - (NowTick() - tAfterR)
                                    waitMs := (plan.afterOrbs != "") ? Max(25, remWait) : Max(0, remWait)
                                    if (waitMs > 0)
                                        Sleep(waitMs)
                                }
                            }
                            if (ChatMode || ScriptPaused || (!dryRun && (!IsRunning || !IsGameActive()))) {
                                Orbs := []
                                if (dryRun)
                                    LastDryRunEvents.Push("ABORT_RELEASE:" curKey)
                                LogSandbox("[ABORT] " spellName ": автокаст отменён (чат / пауза / смена окна)")
                                goto DrainFinally
                            }
                        }

                        if (!isFreeInvoke || isRepeatSelfAlac)
                            LastInvokeTick := NowTick()
                        RegisterSpell(curKey)

                        if (!dryRun) {
                            didRel := false
                            ReleaseHeldModifiers(releasedMods, &didRel)
                            if (didRel)
                                Sleep(10)
                        }

                        TapSpellKey(curKey, dryRun)
                        spellReady := !IsObject(waitCap) ? true : Vision_IsSpellReadyForCap(waitCap, curKey)
                        if (isSelfAlacrity) {
                            if (spellReady) {
                                LastSelfAlacSlotTick := 0
                                ClickHeroPortrait(dryRun)
                                didSelfClick := true
                            } else {
                                LogSandbox("[VISION] Alacrity на КД или нет маны — клик по портрету пропущен")
                            }
                        } else if (plan.doQuickcast) {
                            if (spellReady) {
                                QuickCastClick(dryRun)
                                didQuickCast := true
                            } else {
                                LogSandbox("[VISION] " spellName " на КД или нет маны — Quickcast ЛКМ пропущен")
                            }
                        } else if (isForgeAutoBind) {
                            if (spellReady)
                                forgeBound := ScheduleAutoBindForges(dryRun)
                            else
                                LogSandbox("[VISION] Forge Spirit на КД или нет маны — автобинд пропущен (мышь не тронута)")
                        }
                    } else {
                        prevSlotsSnap := Slots.Clone()
                        prevInvokeSnap := LastInvokeTick
                        if (!isFreeInvoke || isRepeatSelfAlac)
                            LastInvokeTick := NowTick()
                        RegisterSpell(curKey)
                        if (!dryRun && Vision_CanRun(false) && !wasBlackFrame) {
                            AsyncVerifyPending := {
                                key: curKey,
                                prevSlots: prevSlotsSnap,
                                prevInvokeTick: prevInvokeSnap,
                                invokeTickSet: LastInvokeTick
                            }
                            SetTimer(AsyncVerifyNoReleaseInvoke, -Max(240, CurrentReleaseDelay + 100))
                        }
                    }

                    extraTxt := didSelfClick ? " + на себя" : (curAllyAlt ? " (союзник)" : (didQuickCast ? " + Quickcast" : (forgeBound ? " + бинд на " forgeTag : "")))
                    relInfo := doRelease ? (" + '" curKey "'" extraTxt) : ""
                    LogSandbox((dryRun ? "[SIM] " : "[CAST] ") spellName ": '" plan.preSequence "'" relInfo " | Сферы: " FormatOrbs() " | Слоты: " FormatSlots())
                }
                DrainFinally:
            } finally {
                if (!dryRun) {
                    toRestore := FilterRestorableModifiers(releasedMods, curAllyAlt)
                    RestoreHeldModifiers(toRestore)
                }
            }

            DrainNext:
            if (IsObject(PendingSpell) && (NowTick() - PendingSpell.tick <= InputBufferMaxMs)
                && !ChatMode && !ScriptPaused && (dryRun || (IsRunning && IsGameActive()))) {
                nextItem := PendingSpell
                PendingSpell := ""
                PendingSpellDrainMaxMs := 0
                AbortAfterOrbs := false
                curKey := nextItem.gameKey
                curCombo := nextItem.combo
                curAct := nextItem.actionText
                curTrig := nextItem.triggerBase
                curAllyAlt := nextItem.allyAlt
                curShiftQueued := nextItem.HasOwnProp("shiftQueued") ? nextItem.shiftQueued : false
            } else {
                PendingSpell := ""
                PendingSpellDrainMaxMs := 0
                AbortAfterOrbs := false
                break
            }
        }
    } finally {
        PendingSpell := ""
        PendingSpellDrainMaxMs := 0
        AbortAfterOrbs := false
        IsBusy := false
    }
}

CastOrbs(orbsStr, triggerBase := "", *) {
    global IsBusy, PreferredStance, CtrlStance, DryRunSilent, LastOrbActivityTick, AsyncVerifyPending
    if (IsBusy)
        return
    IsBusy := true
    AsyncVerifyPending := ""
    SetTimer(AsyncVerifyNoReleaseInvoke, 0)
    dryRun := IsSandboxDryRun()

    ; Проверка контекста Vision v3.2: на магазине/курьере пропускаем клавишу без мутации Orbs/Стойки
    if Vision_CanRun(dryRun) {
        invokerSelected := true
        Vision_InspectAndSync(&invokerSelected, &vMs, dryRun)
        if (!invokerSelected) {
            SendPassthroughKey(triggerBase, dryRun)
            IsBusy := false
            ScheduleDrainPendingSpell()
            return
        }
    }

    releasedMods := dryRun ? [] : ReleaseHeldModifiers()
    if (!dryRun && releasedMods.Length > 0)
        Sleep(10)
    try {
        if (dryRun) {
            SendKeys(orbsStr, true)
        } else {
            shiftedMods := ReleaseShiftModifiers()
            if (shiftedMods.Length > 0)
                Sleep(10)
            try SendKeys(orbsStr, false)
            finally RestoreHeldModifiers(shiftedMods)
        }
        SetOrbsFromString(orbsStr)
        LastOrbActivityTick := NowTick()
        low := StrLower(orbsStr)
        if (low = "qqq" || low = "www" || low = "eee") {
            PreferredStance := SubStr(low, 1, 1)
            if (!DryRunSilent) {
                try CtrlStance.Choose(StanceOrbToText(PreferredStance))
                UpdateStatus()
            }
        }
        LogSandbox((dryRun ? "[SIM] " : "[ORBS] ") "Быстрые сферы: '" orbsStr "' | Авто-стойка: " StanceOrbToText(PreferredStance) " | Сферы: " FormatOrbs())
    } finally {
        if (!dryRun)
            RestoreHeldModifiers(releasedMods)
        IsBusy := false
        ScheduleDrainPendingSpell()
    }
}

SendModKey(keySpec) {
    global CurrentSendMode
    static modMap := Map(
        "LCtrl",  "vkA2sc01D", "RCtrl",  "vkA3sc11D",
        "LAlt",   "vkA4sc038", "RAlt",   "vkA5sc138",
        "LShift", "vkA0sc02A", "RShift", "vkA1sc136"
    )
    parts := StrSplit(keySpec, " ")
    spec := (parts.Length = 2 && modMap.Has(parts[1])) ? (modMap[parts[1]] " " parts[2]) : keySpec

    if (CurrentSendMode = "Input") {
        SendInput("{Blind}{" spec "}")
    } else {
        SetKeyDelay(-1, -1)
        SendEvent("{Blind}{" spec "}")
    }
}

ReleaseHeldModifiers(released := "", &didRelease := false) {
    didRelease := false
    if !IsObject(released)
        released := []
    for mod in ["LCtrl", "RCtrl", "LAlt", "RAlt"] {
        if GetKeyState(mod) {
            SendModKey(mod " up")
            didRelease := true
            if !ArrayContains(released, mod)
                released.Push(mod)
        }
    }
    return released
}

ReleaseShiftModifiers() {
    released := []
    for mod in ["LShift", "RShift"] {
        if GetKeyState(mod) {
            SendModKey(mod " up")
            released.Push(mod)
        }
    }
    return released
}

FilterRestorableModifiers(released, skipAlt := false) {
    out := []
    for mod in released {
        if (skipAlt && (mod = "LAlt" || mod = "RAlt"))
            continue
        out.Push(mod)
    }
    return out
}

RestoreHeldModifiers(released) {
    for mod in released {
        if GetKeyState(mod, "P")
            SendModKey(mod " down")
    }
}

ToSendCode(ch) {
    global KeyToCode
    low := StrLower(ch)
    return KeyToCode.Has(low) ? KeyToCode[low] : ""
}

BuildSendSequence(str) {
    out := ""
    Loop Parse str {
        code := ToSendCode(A_LoopField)
        out .= (code != "") ? ("{" code "}") : A_LoopField
    }
    return out
}

SendSingleOrb(ch, withDelay := true) {
    global CurrentSendMode, CurrentSkillsDelay, CurrentPressDuration
    code := ToSendCode(ch)
    if (CurrentSendMode = "Input") {
        if (code != "" && CurrentPressDuration > 0) {
            SendInput("{Blind}{" code " down}")
            Sleep(CurrentPressDuration)
            SendInput("{Blind}{" code " up}")
        } else {
            SendInput("{Blind}" (code != "" ? "{" code "}" : ch))
        }
        if (withDelay && CurrentSkillsDelay > 0)
            Sleep(CurrentSkillsDelay)
    } else {
        SetKeyDelay(withDelay ? CurrentSkillsDelay : -1, CurrentPressDuration)
        SendEvent("{Blind}" (code != "" ? "{" code "}" : ch))
    }
}

SendKeys(str, dryRun := false) {
    global CurrentSendMode, CurrentSkillsDelay, CurrentPressDuration, LastDryRunEvents

    if (dryRun) {
        LastDryRunEvents.Push("SEND:" str)
        return
    }

    if (CurrentSendMode = "Input") {
        if (CurrentSkillsDelay <= 0 && CurrentPressDuration <= 0) {
            SendInput("{Blind}" BuildSendSequence(str))
        } else {
            len := StrLen(str)
            Loop Parse str {
                code := ToSendCode(A_LoopField)
                if (code != "" && CurrentPressDuration > 0) {
                    SendInput("{Blind}{" code " down}")
                    Sleep(CurrentPressDuration)
                    SendInput("{Blind}{" code " up}")
                } else {
                    SendInput("{Blind}" (code != "" ? "{" code "}" : A_LoopField))
                }
                if (A_Index < len && CurrentSkillsDelay > 0)
                    Sleep(CurrentSkillsDelay)
            }
        }
    } else {
        SetKeyDelay(CurrentSkillsDelay, CurrentPressDuration)
        SendEvent("{Blind}" BuildSendSequence(str))
    }
}

HasSpell(gameKey) {
    global Slots
    for s in Slots {
        if (s = gameKey)
            return true
    }
    return false
}

RegisterSpell(gameKey) {
    global Slots, MaxSlots
    for idx, s in Slots {
        if (s = gameKey) {
            Slots.RemoveAt(idx)
            break
        }
    }
    Slots.InsertAt(1, gameKey)
    while (Slots.Length > MaxSlots)
        Slots.Pop()
}

PushOrb(orb) {
    global Orbs, LastOrbActivityTick
    ch := StrLower(orb)
    if (ch = "q" || ch = "w" || ch = "e") {
        Orbs.Push(ch)
        if (Orbs.Length > 3)
            Orbs.RemoveAt(1)
        LastOrbActivityTick := NowTick()
    }
}

TrackOrb(orb, *) {
    global IsBusy, DryRunSilent
    if (!DryRunSilent)
        Critical("On")
    if (IsBusy)
        return
    if (!DryRunSilent && !Vision_QuickIsInvoker())
        return
    PushOrb(orb)
    LogSandbox("[MANUAL] Сфера " StrUpper(orb) " -> " FormatOrbs())
}

SetOrbsFromString(str) {
    global Orbs
    Orbs := []
    Loop Parse str
        PushOrb(A_LoopField)
}

ResolveSpellFromOrbs(orbList) {
    global SpellByOrbs
    if (orbList.Length < 3)
        return ""

    eCount := 0, qCount := 0, wCount := 0
    for orb in orbList {
        if (orb = "e")
            eCount += 1
        else if (orb = "q")
            qCount += 1
        else if (orb = "w")
            wCount += 1
    }

    key := ""
    Loop eCount
        key .= "e"
    Loop qCount
        key .= "q"
    Loop wCount
        key .= "w"

    return SpellByOrbs.Has(key) ? SpellByOrbs[key] : ""
}

TrackManualInvoke(*) {
    global Orbs, Slots, IsBusy, LastInvokeTick, ReOrderNoCD, DryRunSilent, AsyncVerifyPending
    if (!DryRunSilent)
        Critical("On")
    if (IsBusy)
        return
    if (!DryRunSilent && !Vision_QuickIsInvoker())
        return
    AsyncVerifyPending := ""
    SetTimer(AsyncVerifyNoReleaseInvoke, 0)

    spellKey := ResolveSpellFromOrbs(Orbs)
    if (spellKey = "")
        return

    isSlot1 := (Slots.Length >= 1 && Slots[1] = spellKey)
    isSlot2Free := (ReOrderNoCD && Slots.Length >= 2 && Slots[2] = spellKey)
    isFree := isSlot1 || isSlot2Free

    if (!isFree && GetInvokeCDRemaining() > 0) {
        LogSandbox("[MANUAL] Invoke (R) проигнорирован — КД ещё идёт")
        return
    }

    if (!isFree)
        LastInvokeTick := NowTick()
    RegisterSpell(spellKey)
    LogSandbox("[MANUAL] Invoke (R) -> " GetSpellLabel(spellKey) " | Слоты: " FormatSlots())
}

; === МОДУЛЬ ТЕСТИРОВАНИЯ И ИСЧЕРПЫВАЮЩЕЙ ДИАГНОСТИКИ (ТЁМНАЯ ТЕМА + 60 АВТОТЕСТОВ) ===
OpenTestWindow(*) {
    global AppVersion, TestGui, TestGuiVisible, SandboxMode
    global UI_BG, UI_CARD, UI_BORDER, UI_INPUT, UI_INPUT_BRD, UI_BTN, UI_BTN_HOV, UI_TEXT, UI_MUTED, UI_QUAS, UI_WEX, UI_EXORT, UI_GREEN, UI_GREEN_HOV
    global CtrlMonStatus, CtrlMonSlots, CtrlMonChat
    global CtrlSbOff, CtrlSbSim, CtrlSbReal, CtrlTestInput, CtrlTestLog

    if IsObject(TestGui) {
        TestGuiVisible := true
        TestGui.Show()
        SetTimer(UpdateTestMonitor, 150)
        UpdateTestMonitor()
        return
    }

    TestGui := Gui("+Owner" MainGui.Hwnd, "MyKaelKey " AppVersion " — Тест и песочница")
    TestGui.BackColor := UI_BG
    TestGui.SetFont("s8.5", "Segoe UI")
    UI_ApplyDarkWindow(TestGui)

    UI_AddCard(TestGui, 12, 12, 606, 94, "ЖИВОЕ СОСТОЯНИЕ (МОНИТОР)", UI_QUAS)
    CtrlMonStatus := TestGui.AddText("x24 y38 w582 h18 Background" UI_CARD " cF1F5F9", "Статус: —")
    CtrlMonSlots  := TestGui.AddText("x24 y60 w582 h18 Background" UI_CARD " c38BDF8", "Слоты: —")
    CtrlMonChat   := TestGui.AddText("x24 y82 w582 h18 Background" UI_CARD " c94A3B8", "Чат: —")

    UI_AddCard(TestGui, 12, 116, 606, 152, "ИНТЕРАКТИВНАЯ ПЕСОЧНИЦА (ПРОВЕРКА ХОТКЕЕВ БЕЗ WARCRAFT III)", UI_WEX)
    sbGroup := []
    CtrlSbOff  := DarkRadio(TestGui, 24,  144, 130, "Выключена", sbGroup, true, UI_CARD, UI_WEX)
    CtrlSbSim  := DarkRadio(TestGui, 166, 144, 200, "Симуляция (только лог)", sbGroup, false, UI_CARD, UI_WEX)
    CtrlSbReal := DarkRadio(TestGui, 378, 144, 224, "Реальный ввод в поле ниже", sbGroup, false, UI_CARD, UI_WEX)

    CtrlSbOff.OnEvent("Click", (*) => SetSandboxMode(0))
    CtrlSbSim.OnEvent("Click", (*) => SetSandboxMode(1))
    CtrlSbReal.OnEvent("Click", (*) => SetSandboxMode(2))

    BtnTestStart := DarkButton(TestGui, 24,  172, 126, 24, "Start / Stop",       UI_BTN, UI_TEXT,  UI_INPUT_BRD, UI_BTN_HOV, "s8 Bold")
    BtnTestReset := DarkButton(TestGui, 158, 172, 144, 24, "Сброс памяти (F7)",  UI_BTN, UI_TEXT,  UI_INPUT_BRD, UI_BTN_HOV, "s8 Bold")
    BtnTestClear := DarkButton(TestGui, 310, 172, 144, 24, "Очистить поле/лог",  UI_BTN, UI_MUTED, UI_INPUT_BRD, UI_BTN_HOV, "s8 Bold")

    BtnTestStart.OnEvent("Click", ToggleRun)
    BtnTestReset.OnEvent("Click", ResetMemory)
    BtnTestClear.OnEvent("Click", ClearTestFields)

    TestGui.SetFont("s7.5 Norm", "Segoe UI")
    TestGui.AddText("x24 y203 w582 h15 Background" UI_CARD " c94A3B8", "Поле реального ввода (переключи раскладку на RU и нажимай бинды):")
    TestGui.SetFont("s8.5 Norm", "Segoe UI")

    TestGui.AddText("x24 y220 w582 h38 Background" UI_INPUT_BRD " +0x4000000 Disabled")
    CtrlTestInput := TestGui.AddEdit("x25 y221 w580 h36 Multi VScroll -E0x200 Background" UI_INPUT " cF8FAFC")
    UI_ApplyDarkControl(CtrlTestInput, "DarkMode_Explorer")

    UI_AddCard(TestGui, 12, 278, 606, 326, "ПОЛНАЯ АВТОПРОВЕРКА КОДА И МЕХАНИК DOTA (60 ТЕСТОВ / 8 КАТЕГОРИЙ)", UI_EXORT)

    BtnAutoTest := DarkButton(TestGui, 24,  306, 342, 26, "▶  Запустить полный автотест ВСЕГО (60 тестов)", UI_GREEN, "FFFFFF", "10B981", UI_GREEN_HOV, "s8.5 Bold")
    BtnCopyLog  := DarkButton(TestGui, 374, 306, 124, 26, "Скопировать лог", UI_BTN, UI_TEXT, UI_INPUT_BRD, UI_BTN_HOV, "s8 Bold")
    BtnCloseTst := DarkButton(TestGui, 506, 306, 100, 26, "Закрыть", "281620", "FCA5A5", "7F1D1D", "451A25", "s8 Bold")

    BtnAutoTest.OnEvent("Click", RunAllSelfTests)
    BtnCopyLog.OnEvent("Click", CopyTestLog)
    BtnCloseTst.OnEvent("Click", CloseTestWindow)

    TestGui.AddText("x24 y340 w582 h252 Background" UI_BORDER " +0x4000000 Disabled")
    TestGui.SetFont("s8.5", "Consolas")
    CtrlTestLog := TestGui.AddEdit("x25 y341 w580 h250 ReadOnly Multi VScroll -E0x200 Background090D15 cCBD5E1")
    UI_ApplyDarkControl(CtrlTestLog, "DarkMode_Explorer")
    TestGui.SetFont("s8.5", "Segoe UI")

    TestGui.OnEvent("Close", CloseTestWindow)
    SandboxMode := 0
    TestGuiVisible := true
    TestGui.Show("w630 h616")
    SetTimer(UpdateTestMonitor, 150)
    UpdateTestMonitor()
}

CloseTestWindow(*) {
    global TestGui, TestGuiVisible, SandboxMode, CtrlSbOff
    SetTimer(UpdateTestMonitor, 0)
    SandboxMode := 0
    TestGuiVisible := false
    if IsObject(TestGui) {
        try CtrlSbOff.Value := 1
        TestGui.Hide()
    }
}

SetSandboxMode(mode) {
    global SandboxMode, IsRunning, CtrlTestInput
    SandboxMode := mode
    if (mode > 0 && !IsRunning) {
        if StartRunning()
            LogSandbox("Перехват автоматически запущен для песочницы.")
    }
    if (mode = 2 && IsObject(CtrlTestInput))
        CtrlTestInput.Focus()
    UpdateTestMonitor()
}

ClearTestFields(*) {
    global CtrlTestInput, CtrlTestLog
    if IsObject(CtrlTestInput)
        CtrlTestInput.Value := ""
    if IsObject(CtrlTestLog)
        CtrlTestLog.Value := ""
}

CopyTestLog(*) {
    global CtrlTestLog
    if IsObject(CtrlTestLog) {
        A_Clipboard := CtrlTestLog.Value
        ShowTip("Лог скопирован в буфер обмена")
    }
}

LogSandbox(line) {
    global TestGuiVisible, CtrlTestLog, DryRunSilent
    if (DryRunSilent || !TestGuiVisible || !IsObject(CtrlTestLog))
        return
    stamp := FormatTime(, "HH:mm:ss")
    cur := CtrlTestLog.Value
    if (StrLen(cur) > 24000)
        cur := SubStr(cur, -12000)
    CtrlTestLog.Value := cur "[" stamp "] " line "`r`n"
    SendMessage(0x0115, 7, 0, CtrlTestLog.Hwnd)
}

UpdateTestMonitor() {
    global TestGuiVisible, IsRunning, ScriptPaused, ChatMode, MaxSlots, IgnoreWindowCheck, SandboxMode
    global InvokeCDMs, PreferredStance, UseTurboFIFO, ForgeGroup, AllGroup, ForgePostSelect, SmartCheckReady
    global Vision_Enabled, Vision_Calibrated, Vision_Templates, Vision_InvokeCalibrated
    global CtrlMonStatus, CtrlMonSlots, CtrlMonChat

    if (!TestGuiVisible)
        return

    st := !IsRunning ? "ОСТАНОВЛЕН" : (ScriptPaused ? "ПАУЗА" : "РАБОТАЕТ")
    rem := GetInvokeCDRemaining()
    cdTxt := (InvokeCDMs = 0) ? "выкл" : (rem > 0 ? Format("{:.1f}с", rem / 1000.0) : "готов")
    sbTxt := (SandboxMode = 0) ? "Выкл" : (SandboxMode = 1 ? "Симуляция" : "Реальный ввод")
    fgTxt := ForgeGroup (AllGroup != "Выкл" ? "/" AllGroup : "") "->" ForgePostSelect (SmartCheckReady ? " [Smart]" : "")
    visTxt := (Vision_Enabled && Vision_Calibrated && Vision_Templates.Count > 0) ? (Vision_Templates.Count "/10 R:" (Vision_InvokeCalibrated ? "ОК" : "—")) : "выкл"

    CtrlMonStatus.Value := "Статус: " st "  |  Сферы: " FormatOrbs() "  |  Стойка: " StanceOrbToText(PreferredStance) (UseTurboFIFO ? " [Turbo]" : "") "  |  КД: " cdTxt
    CtrlMonSlots.Value  := "Слоты (" MaxSlots "): " FormatSlots() "  |  Vision: " visTxt "  |  Форжи: " fgTxt
    CtrlMonChat.Value   := "Чат: " (ChatMode ? "ВКЛ (стоп)" : "ВЫКЛ") "  |  Окно: " (IgnoreWindowCheck ? "Везде" : "Wc3") "  |  Песочница: " sbTxt
}

; === ГЕНЕРАТОРЫ СИНТЕТИЧЕСКИХ ИКОНОК И КАДРОВ BITBLT ДЛЯ ТЕСТОВ ===
Test_MakeIconPatch(variant) {
    p := []
    for dy in [-3, -2, -1, 0, 1, 2, 3] {
        for dx in [-3, -2, -1, 0, 1, 2, 3] {
            d2 := dx * dx + dy * dy
            r := 20, g := 20, b := 20
            switch variant {
                case "t":
                    if (Abs(dx) <= 1)
                        r := 245, g := 205 - Abs(dx) * 45, b := 45
                    else
                        r := 135 - Abs(dx) * 18, g := 35, b := 18
                case "d":
                    if (Abs(dx + dy) <= 1)
                        r := 235, g := 115 + (dx - dy) * 8, b := 35
                    else if (dx + dy > 1)
                        r := 70, g := 65, b := 68
                    else
                        r := 145, g := 45, b := 25
                case "y":
                    if (d2 >= 7)
                        r := 45, g := 195, b := 248
                    else
                        r := 18, g := 52 + d2 * 12, b := 130 + d2 * 14
                case "g":
                    if (Abs(dy) <= 1)
                        r := 165, g := 230, b := 250
                    else
                        r := 22, g := 75, b := 105
                case "v":
                    if (d2 >= 4 && d2 <= 10)
                        r := 125, g := 55, b := 225
                    else
                        r := 28, g := 22, b := 65
                case "z":
                    if (Abs(dx - dy) <= 1)
                        r := 240, g := 70, b := 215
                    else
                        r := 55, g := 20, b := 88
                case "x":
                    if (Mod(dx + dy + 8, 2) = 0)
                        r := 120, g := 235, b := 215
                    else
                        r := 30, g := 95, b := 115
                case "c":
                    if (d2 <= 4)
                        r := 245, g := 120, b := 250
                    else
                        r := 35, g := 38, b := 135
                case "f":
                    if (dy >= 0)
                        r := 240, g := 135 - dy * 15, b := 28
                    else
                        r := 48, g := 82, b := 38
                case "b":
                    if (dx >= Abs(dy) - 1)
                        r := 245, g := 215, b := 90
                    else
                        r := 42, g := 58, b := 95
                case "invoke_r":
                    if (d2 <= 2)
                        r := 250, g := 240, b := 190
                    else if (dy < 0 && dx < 0)
                        r := 40, g := 175, b := 245
                    else if (dy < 0 && dx >= 0)
                        r := 210, g := 70, b := 235
                    else
                        r := 240, g := 115, b := 30
                case "foreign":
                    if (Mod(dy + 4, 2) = 0)
                        r := 65, g := 175, b := 60
                    else
                        r := 125, g := 90, b := 45
                case "red_circle":
                    I := Max(25, 235 - d2 * 18)
                    r := I, g := Round(I * 0.18), b := Round(I * 0.10)
                case "blue_circle":
                    I := Max(25, 235 - d2 * 18)
                    r := Round(I * 0.10), g := Round(I * 0.18), b := I
            }
            p.Push(Max(0, Min(255, Round(r))), Max(0, Min(255, Round(g))), Max(0, Min(255, Round(b))))
        }
    }
    return p
}

Test_MakeSyntheticCap(patchS1, patchS2, patchR := "", rOffX := 0, rOffY := 0, blockFill := false) {
    bw := 76, bh := 60, stepPx := 2
    s1x := 14, s1y := 14
    s2x := 36, s2y := 14
    rx  := 56, ry  := 38
    buf := Buffer(bw * bh * 4, 0)

    WriteFn := blockFill ? Test_WriteBlockPatchToBuf : Test_WritePatchToBuf
    if (IsObject(patchS1) && patchS1.Length = 147)
        WriteFn(buf, bw, bh, patchS1, s1x, s1y, stepPx)
    if (IsObject(patchS2) && patchS2.Length = 147)
        WriteFn(buf, bw, bh, patchS2, s2x, s2y, stepPx)
    if (IsObject(patchR) && patchR.Length = 147)
        WriteFn(buf, bw, bh, patchR, rx + rOffX, ry + rOffY, stepPx)

    return {
        pixels: buf, bw: bw, bh: bh,
        cx: 0, cy: 0, cw: 1920, ch: 1080,
        minX: 0, minY: 0,
        s1x: s1x, s1y: s1y,
        s2x: s2x, s2y: s2y,
        hasR: IsObject(patchR),
        rx: rx, ry: ry,
        stepPx: stepPx,
        ms: 0.8
    }
}

Test_WritePatchToBuf(buf, bw, bh, patch, cx, cy, stepPx) {
    idx := 1
    for dy in [-3, -2, -1, 0, 1, 2, 3] {
        py := cy + dy * stepPx
        for dx in [-3, -2, -1, 0, 1, 2, 3] {
            px := cx + dx * stepPx
            r := patch[idx], g := patch[idx + 1], b := patch[idx + 2]
            idx += 3
            if (px >= 0 && px < bw && py >= 0 && py < bh) {
                off := (py * bw + px) * 4
                NumPut("uchar", b, "uchar", g, "uchar", r, "uchar", 255, buf, off)
            }
        }
    }
}

Test_WriteBlockPatchToBuf(buf, bw, bh, patch, cx, cy, stepPx) {
    for dy in [-4, -3, -2, -1, 0, 1, 2, 3, 4] {
        cdy := Max(-3, Min(3, dy))
        by := cy + dy * stepPx
        for dx in [-4, -3, -2, -1, 0, 1, 2, 3, 4] {
            cdx := Max(-3, Min(3, dx))
            bx := cx + dx * stepPx
            idx := ((cdy + 3) * 7 + (cdx + 3)) * 3 + 1
            r := patch[idx], g := patch[idx + 1], b := patch[idx + 2]
            Loop stepPx {
                py := by + (A_Index - 1)
                if (py < 0 || py >= bh)
                    continue
                Loop stepPx {
                    px := bx + (A_Index - 1)
                    if (px < 0 || px >= bw)
                        continue
                    off := (py * bw + px) * 4
                    NumPut("uchar", b, "uchar", g, "uchar", r, "uchar", 255, buf, off)
                }
            }
        }
    }
}

; === ПОЛНЫЙ АВТОТЕСТ ВСЕГО КОДА И ВСЕХ МЕХАНИК DOTA (60 ТЕСТОВ / 8 КАТЕГОРИЙ) ===
RunAllSelfTests(*) {
    global AppVersion, Spells, SpellByKey, KeyToCode, ActionList, InvokeCDPresets
    global Slots, Orbs, MaxSlots, UseRecordMode, UseTurboFIFO, PreferredStance, ReOrderNoCD
    global InvokeCDMs, LastInvokeTick, CurrentReleaseDelay, CurrentSendMode, ShowTooltips
    global ChatMode, ScriptPaused, IsBusy, ItemCaptureGen
    global SelfCastAlacrity, LastSelfAlacSlotTick, PortraitRelX, PortraitRelY
    global ForgeGroup, AllGroup, ForgePostSelect, CurrentForgeDelay
    global LastForgeBindTick, ForgeSummonTick, ForgeBindPending, SmartCheckReady
    global LastRButtonTick, LastRButtonX, LastRButtonY
    global LastGroupRecallKey, LastGroupRecallTick, GroupRecallFailCooldownUntil
    global LastInvokerSeenTick, LastInvokerAbsentTick, LastOrbActivityTick, AsyncVerifyPending
    global LCtrlTapOnly, LCtrlDownTick, LCtrlTapClean, PendingSpell, PendingSpellDrainMaxMs, AbortAfterOrbs
    global Vision_Enabled, Vision_AutoPassthrough, Vision_Calib1, Vision_Calib2, Vision_Calibrated, Vision_Aligned
    global Vision_Slot1RelX, Vision_Slot1RelY, Vision_Slot2RelX, Vision_Slot2RelY
    global Vision_InvokeRelX, Vision_InvokeRelY, Vision_PrimarySlot
    global Vision_InvokeCalibrated, Vision_Templates, Vision_InvokeTemplate, Vision_MockCaptureFn, Vision_CompareCallCount
    global CtrlInvokeCD, CtrlRecordNum, CtrlShowTips, CtrlStance, CtrlForgePost
    global DryRunSilent, LastDryRunEvents, DryRunOnStepFn
    global TestOverrideNowTick, TestSimulateAltHeld, TestSimulatePriorKey, CtrlTestLog

    saved := {
        Slots: Slots.Clone(), Orbs: Orbs.Clone(), MaxSlots: MaxSlots,
        UseRecordMode: UseRecordMode, UseTurboFIFO: UseTurboFIFO,
        PreferredStance: PreferredStance, ReOrderNoCD: ReOrderNoCD,
        InvokeCDMs: InvokeCDMs, LastInvokeTick: LastInvokeTick,
        CurrentReleaseDelay: CurrentReleaseDelay, CurrentSendMode: CurrentSendMode, ShowTooltips: ShowTooltips,
        ChatMode: ChatMode, ScriptPaused: ScriptPaused, IsBusy: IsBusy, ItemCaptureGen: ItemCaptureGen,
        SelfCastAlacrity: SelfCastAlacrity, LastSelfAlacSlotTick: LastSelfAlacSlotTick,
        PortraitRelX: PortraitRelX, PortraitRelY: PortraitRelY,
        ForgeGroup: ForgeGroup, AllGroup: AllGroup, ForgePostSelect: ForgePostSelect,
        CurrentForgeDelay: CurrentForgeDelay,
        LastForgeBindTick: LastForgeBindTick, ForgeSummonTick: ForgeSummonTick,
        ForgeBindPending: ForgeBindPending, SmartCheckReady: SmartCheckReady,
        LastRButtonTick: LastRButtonTick, LastRButtonX: LastRButtonX, LastRButtonY: LastRButtonY,
        LastGroupRecallKey: LastGroupRecallKey, LastGroupRecallTick: LastGroupRecallTick,
        GroupRecallFailCooldownUntil: GroupRecallFailCooldownUntil,
        LastInvokerSeenTick: LastInvokerSeenTick, LastInvokerAbsentTick: LastInvokerAbsentTick,
        LastOrbActivityTick: LastOrbActivityTick, AsyncVerifyPending: AsyncVerifyPending,
        LCtrlTapOnly: LCtrlTapOnly, LCtrlDownTick: LCtrlDownTick, LCtrlTapClean: LCtrlTapClean,
        PendingSpell: PendingSpell, PendingSpellDrainMaxMs: PendingSpellDrainMaxMs, AbortAfterOrbs: AbortAfterOrbs,
        Vision_Enabled: Vision_Enabled, Vision_AutoPassthrough: Vision_AutoPassthrough,
        Vision_Calib1: Vision_Calib1, Vision_Calib2: Vision_Calib2,
        Vision_Calibrated: Vision_Calibrated, Vision_Aligned: Vision_Aligned,
        Vision_Slot1RelX: Vision_Slot1RelX, Vision_Slot1RelY: Vision_Slot1RelY,
        Vision_Slot2RelX: Vision_Slot2RelX, Vision_Slot2RelY: Vision_Slot2RelY,
        Vision_InvokeRelX: Vision_InvokeRelX, Vision_InvokeRelY: Vision_InvokeRelY,
        Vision_PrimarySlot: Vision_PrimarySlot, Vision_InvokeCalibrated: Vision_InvokeCalibrated,
        Vision_Templates: Vision_Templates.Clone(),
        Vision_InvokeTemplate: Vision_InvokeTemplate.Clone(),
        Vision_CompareCallCount: Vision_CompareCallCount
    }

    CancelPendingForgeBind()
    SetTimer(AsyncVerifyNoReleaseInvoke, 0)
    DryRunSilent := true
    Vision_MockCaptureFn := ""
    DryRunOnStepFn := ""
    TestOverrideNowTick := 0
    TestSimulateAltHeld := false
    TestSimulatePriorKey := ""
    IsBusy := false
    ChatMode := false
    ScriptPaused := false
    PendingSpell := ""
    PendingSpellDrainMaxMs := 0
    AbortAfterOrbs := false
    AsyncVerifyPending := ""

    tStart := A_TickCount
    passed := 0
    total := 0
    report := "=== ПОЛНЫЙ АВТОТЕСТ MYKAELKEY " AppVersion " (" FormatTime(, "HH:mm:ss") ") ===`r`n"

    AddCat := (title) => (report .= "`r`n--- " title " ---`r`n")
    AssertTest := (name, cond, details := "") => (
        total += 1,
        cond ? (passed += 1, report .= "[ OK ] " Format("{:02}", total) ". " name "`r`n")
             : (report .= "[FAIL] " Format("{:02}", total) ". " name (details != "" ? " -> " details : "") "`r`n")
    )

    try {
        ; =====================================================================
        ; КАТЕГОРИЯ 1: БАЗА, РАСКЛАДКИ, ВАЛИДАТОР И УТИЛИТЫ (01–06)
        ; =====================================================================
        AddCat("1. База заклинаний, раскладки, конфликты и утилиты")

        ; 01
        t01 := (Spells.Length = 10)
        t01Msg := ""
        nonTargeted := 0
        for sp in Spells {
            if (StrLen(sp.combo) != 4 || SubStr(sp.combo, 4, 1) != "r" || !KeyToCode.Has(sp.gameKey)) {
                t01 := false, t01Msg := "Сбой данных у " sp.name
                break
            }
            orbArr := [SubStr(sp.combo, 1, 1), SubStr(sp.combo, 2, 1), SubStr(sp.combo, 3, 1)]
            if (ResolveSpellFromOrbs(orbArr) != sp.gameKey) {
                t01 := false, t01Msg := "SpellByOrbs у " sp.name
                break
            }
            if (!sp.targeted)
                nonTargeted += 1
        }
        t01 := t01 && (nonTargeted = 3) && !SpellByKey["g"].targeted && !SpellByKey["v"].targeted && !SpellByKey["f"].targeted && SpellByKey["t"].targeted
        AssertTest("База 10 заклинаний, SpellByOrbs и флаги targeted (3 non-target)", t01, t01Msg)

        ; 02
        t02 := (BuildHotkeyName("y", false) = "$sc015")
            && (BuildHotkeyName("н", false) = "$sc015")
            && (BuildHotkeyName("f", true)  = "$^sc021")
            && (BuildHotkeyName("а", true)  = "$^sc021")
            && (BuildHotkeyName("^!d", false) = "$^!sc020")
            && (BuildHotkeyName("!^в", false) = "$^!sc020")
            && (BuildHotkeyName("Space", false) = "$sc039")
            && (BuildHotkeyName("Tab", false) = "$sc00F")
            && (BuildHotkeyName("CapsLock", false) = "$sc03A")
            && (ExtractBaseKey("^!а") = "f")
        AssertTest("Скан-коды EN/RU, нормализация ^!+, Space/Tab/CapsLock", t02)

        ; 03
        t03 := (NormalizeCapturedKey("Space") = "Space")
            && (NormalizeCapturedKey("LControl") = "LCtrl")
            && (NormalizeCapturedKey("Tab") = "Tab")
            && (NormalizeCapturedKey("CapsLock") = "CapsLock")
            && (NormalizeCapturedKey("ф") = "A")
            && (NormalizeCapturedKey("XButton1") = "XButton1")
            && (NormalizeCapturedKey("MButton") = "MButton")
            && (NormalizeCapturedKey("LWin") = "")
            && (NormalizeCapturedKey("RWin") = "")
        AssertTest("NormalizeCapturedKey (EN/RU/LCtrl/Tab/CapsLock/мышь/блок Win)", t03)

        ; 04
        eDup := ValidateBindings([{name: "A", rawKey: "y"}, {name: "B", rawKey: "н"}], false)
        eModDup := ValidateBindings([{name: "A", rawKey: "^!a"}, {name: "B", rawKey: "!^ф"}], false)
        eOrb := ValidateBindings([{name: "A", rawKey: "q"}], false)
        eOrbCtrl := ValidateBindings([{name: "A", rawKey: "q"}], true)
        eSrv := ValidateBindings([{name: "A", rawKey: "F1"}, {name: "B", rawKey: "Enter"}, {name: "C", rawKey: "Esc"}], false)
        eForge := ValidateBindings([{name: "A", rawKey: "7"}, {name: "B", rawKey: "8"}], true, "7", "8")
        eLCtrlBad := ValidateBindings([{name: "Item1", rawKey: "LCtrl", applyUseCtrl: false}], true, "2", "Выкл", false)
        eLCtrlTapOk := ValidateBindings([{name: "Item1", rawKey: "LCtrl", applyUseCtrl: false}], true, "2", "Выкл", true)
        t04 := (eDup.Length = 1 && eModDup.Length = 1 && eOrb.Length = 1 && eOrbCtrl.Length = 0
            && eSrv.Length = 3 && eForge.Length = 2 && eLCtrlBad.Length = 1 && eLCtrlTapOk.Length = 0)
        AssertTest("Валидатор конфликтов (EN/RU дубли, QWER, F1/Enter/Esc, LCtrl+UseCtrl)", t04)

        ; 05
        t05 := (AddShiftModifier("$sc02D") = "$+sc02D")
            && (AddShiftModifier("$^sc02D") = "$^+sc02D")
            && (AddShiftModifier("$LCtrl") = "$+LCtrl")
            && (AddShiftModifier("$LShift") = "")
            && (AddModifierToHotkey("$sc039", "!") = "$!sc039")
            && (AddShiftModifier("$!sc039") = "$!+sc039")
            && (AddModifierToHotkey("$sc00F", "!") = "")
            && (AddModifierToHotkey("$Tab", "!") = "")
            && (AddModifierToHotkey("$F4", "!") = "")
            && IsDangerousSystemCombo("$!sc00F")
        AssertTest("Shift/Alt очередь и защита системных Alt+Tab / Alt+F4", t05)

        ; 06
        seq := BuildSendSequence("qwer9")
        t06 := (seq = "{vk51sc010}{vk57sc011}{vk45sc012}{vk52sc013}{vk39sc00A}")
            && (ResolvePassthroughSpec("f") = "vk46sc021")
            && (ResolvePassthroughSpec("``") = "sc029")
            && (ResolvePassthroughSpec("[") = "sc01A")
            && (ResolvePassthroughSpec("Numpad7") = "numpad7")
            && (FormatKeyDisplay("^d") = "Ctrl+D") && (FormatKeyDisplay("!z") = "Alt+Z") && (FormatKeyDisplay("") = "—")
            && (ParseInt("999", 10, 0, 200) = 200) && (ParseInt("abc", 15, 0, 100) = 15)
            && (ParseFloat("0,855", 0.5, 0.1, 0.99) = 0.855)
            && (ValidateGroup("5") = "5") && (ValidateGroup("99", "2") = "2")
            && IsEmptyKey("Пусто") && IsEmptyKey("") && !IsEmptyKey("Space")
            && ArrayContains(["a", "b"], "b") && !ArrayContains(["a", "b"], "c")
        AssertTest("BuildSendSequence, ResolvePassthroughSpec, FormatKeyDisplay и утилиты", t06)

        ; =====================================================================
        ; КАТЕГОРИЯ 2: ОРБЫ, FIFO, TURBO-FIFO И АВТО-СТОЙКА (07–12)
        ; =====================================================================
        AddCat("2. Орбы, классический FIFO, Turbo-FIFO (1080 комб.) и Авто-стойка")

        ; 07
        t07 := (ActionList.Length = 15)
        for act in ActionList {
            p := ComputeSpellPlan("t", "eeer", act, "w", [], false)
            wantRel := (InStr(act, "release") > 0 || InStr(act, "quickcast") > 0)
            wantQc := (InStr(act, "quickcast") > 0)
            if (p.doRelease != wantRel || p.doQuickcast != wantQc) {
                t07 := false
                break
            }
        }
        pAutoW := ComputeSpellPlan("y", "qqqr", "release + Авто-стойка", "w", [], false)
        t07 := t07 && (pAutoW.preSequence = "qqqrwww" && pAutoW.finalOrbs = "www" && pAutoW.doRelease)
        AssertTest("Все 15 режимов ActionList (Авто-стойка / release / quickcast)", t07)

        ; 08
        t08 := true
        for sp in Spells {
            for stanceAct in ["3 Quas", "3 Wex", "3 Exort"] {
                p := ComputeSpellPlan(sp.gameKey, sp.combo, stanceAct, "", [], false)
                rOrbs := [SubStr(p.optCombo, 1, 1), SubStr(p.optCombo, 2, 1), SubStr(p.optCombo, 3, 1)]
                seqOrbs := StrReplace(p.preSequence, "r", "")
                if (ResolveSpellFromOrbs(rOrbs) != sp.gameKey || SubStr(p.optCombo, 4, 1) != "r" || SubStr(seqOrbs, -3) != p.finalOrbs) {
                    t08 := false
                    break 2
                }
            }
        }
        pSS := ComputeSpellPlan("t", "eeer", "3 Exort")
        pMet := ComputeSpellPlan("d", "eewr", "3 Exort")
        pGWq := ComputeSpellPlan("v", "qqwr", "3 Quas")
        t08 := t08 && (pSS.preSequence = "eeer") && (pMet.preSequence = "weere") && (pGWq.preSequence = "wqqrq")
        AssertTest("Классический FIFO: 30 комбинаций (10 скиллов × 3 стойки)", t08)

        ; 09
        t09 := true
        t09Msg := ""
        orbSet := ["q", "w", "e"]
        checked1080 := 0
        for o1 in orbSet {
            for o2 in orbSet {
                for o3 in orbSet {
                    startArr := [o1, o2, o3]
                    for sp in Spells {
                        for st in ["", "q", "w", "e"] {
                            act := (st = "") ? "Ничего" : ("3 " (st = "q" ? "Quas" : (st = "w" ? "Wex" : "Exort")))
                            p := ComputeSpellPlan(sp.gameKey, sp.combo, act, "", startArr, true)
                            checked1080 += 1
                            rPos := InStr(p.optCombo, "r")
                            if (rPos != StrLen(p.optCombo)) {
                                t09 := false, t09Msg := "Нет R в конце: " p.optCombo
                                break 5
                            }
                            preOrbs := SubStr(p.optCombo, 1, rPos - 1)
                            atInvoke := SimulateOrbPush(startArr, preOrbs)
                            if (ResolveSpellFromOrbs(atInvoke) != sp.gameKey) {
                                t09 := false, t09Msg := "Неверный спелл при " o1 o2 o3 " -> " sp.gameKey " (" p.optCombo ")"
                                break 5
                            }
                            atEnd := SimulateOrbPush(atInvoke, p.afterOrbs)
                            endStr := atEnd[1] atEnd[2] atEnd[3]
                            if (st != "" && endStr != (st st st)) {
                                t09 := false, t09Msg := "Неверные конечные шары: " endStr " != " st st st
                                break 5
                            }
                        }
                    }
                }
            }
        }
        pTurboSS := ComputeSpellPlan("t", "eeer", "3 Exort", "", ["e", "e", "e"], true)
        pTurboFS := ComputeSpellPlan("f", "eeqr", "3 Exort", "", ["e", "e", "e"], true)
        pTurboGW := ComputeSpellPlan("v", "qqwr", "3 Wex", "", ["q", "q", "q"], true)
        t09 := t09 && (checked1080 = 1080) && (pTurboSS.optCombo = "r" && pTurboSS.afterOrbs = "")
            && (pTurboFS.optCombo = "qr" && pTurboFS.afterOrbs = "eee")
            && (pTurboGW.optCombo = "wr" && pTurboGW.afterOrbs = "ww")
        AssertTest("Turbo-FIFO: математический перебор ВСЕХ 1080 комбинаций", t09, t09Msg)

        ; 10
        t10 := (ComputeOrbsNeededToFill([], "w") = "www")
            && (ComputeOrbsNeededToFill(["w"], "w") = "www")
            && (ComputeOrbsNeededToFill(["w", "w", "w"], "w") = "")
            && (ComputeOrbsNeededToFill(["q", "w", "w"], "w") = "w")
            && (ComputeOrbsNeededToFill(["w", "q", "w"], "w") = "ww")
            && (ComputeOrbsNeededToFill(["w", "w", "q"], "w") = "www")
            && (ComputeOrbsNeededToFill(["e", "e", "e"], "") = "")
        AssertTest("ComputeOrbsNeededToFill (0/1/2/3 недостающих шара)", t10)

        ; 11
        Slots := [], Orbs := [], MaxSlots := 2, UseRecordMode := true, UseTurboFIFO := false
        InvokeCDMs := 0, PreferredStance := "e"
        CastOrbs("www")
        stW := (PreferredStance = "w" && FormatOrbs() = "[W][W][W]")
        LastDryRunEvents := []
        CastSpell("x", "wwqr", "Авто-стойка")
        castW := (LastDryRunEvents.Length = 2 && LastDryRunEvents[1] = "SEND:qwwr" && LastDryRunEvents[2] = "SEND:w" && FormatOrbs() = "[W][W][W]")
        CastOrbs("qqq")
        LastDryRunEvents := []
        CastSpell("y", "qqqr", "Авто-стойка")
        castQ := (PreferredStance = "q" && LastDryRunEvents.Length = 1 && LastDryRunEvents[1] = "SEND:qqqr" && FormatOrbs() = "[Q][Q][Q]")
        AssertTest("Динамическая Авто-стойка (QQQ/WWW/EEE переключают стойку скиллов)", stW && castW && castQ)

        ; 12
        Slots := [], Orbs := [], MaxSlots := 2, InvokeCDMs := 5000, LastInvokeTick := 0, ReOrderNoCD := false
        TestOverrideNowTick := 10000
        TrackOrb("w"), TrackOrb("e"), TrackManualInvoke()
        noEarly := (Slots.Length = 0)
        TrackOrb("q"), TrackManualInvoke()
        gotB := (Slots.Length = 1 && Slots[1] = "b")
        TrackOrb("q"), TrackOrb("e"), TrackOrb("q"), TrackManualInvoke()
        blockedCD := (Slots.Length = 1 && Slots[1] = "b")
        TestOverrideNowTick := 16000
        TrackManualInvoke()
        gotG := (Slots.Length = 2 && Slots[1] = "g" && Slots[2] = "b")
        TestOverrideNowTick := 0
        AssertTest("Ручной трекинг Q/W/E и R (<3 сфер, любой порядок, защита от КД)", noEarly && gotB && blockedCD && gotG)

        ; =====================================================================
        ; КАТЕГОРИЯ 3: СЛОТЫ, КД INVOKE, GHOST WALK И QUICKCAST (13–21)
        ; =====================================================================
        AddCat("3. Слоты, КД Invoke (6.83d / 6.85+), Ghost Walk и Quickcast")

        ; 13
        Slots := [], Orbs := [], MaxSlots := 1, UseRecordMode := true, InvokeCDMs := 0
        CastSpell("y", "qqqr", "Ничего")
        CastSpell("x", "wwqr", "Ничего")
        AssertTest("Record Mode: режим 1 слота (вытеснение)", Slots.Length = 1 && Slots[1] = "x" && !HasSpell("y"))

        ; 14
        Slots := [], Orbs := [], MaxSlots := 2, UseRecordMode := true, InvokeCDMs := 0
        CastSpell("y", "qqqr", "Ничего")
        CastSpell("x", "wwqr", "Ничего")
        CastSpell("t", "eeer", "Ничего")
        LastDryRunEvents := []
        CastSpell("x", "wwqr", "Ничего")
        AssertTest("Record Mode: 2 слота FIFO и мгновенный каст из 2-го слота",
            Slots.Length = 2 && Slots[1] = "t" && Slots[2] = "x" && LastDryRunEvents.Length = 1 && LastDryRunEvents[1] = "SEND:x")

        ; 15
        Slots := ["y"], Orbs := [], MaxSlots := 2, UseRecordMode := false, InvokeCDMs := 0
        LastDryRunEvents := []
        CastSpell("y", "qqqr", "Ничего")
        AssertTest("Record Mode = ВЫКЛ (принудительный реинвок даже из слота)", LastDryRunEvents.Length = 1 && LastDryRunEvents[1] = "SEND:qqqr")

        ; 16
        Slots := [], Orbs := [], MaxSlots := 2, UseRecordMode := true, InvokeCDMs := 0, CurrentReleaseDelay := 140
        LastDryRunEvents := []
        CastSpell("v", "qqwr", "release + 3 Wex")
        AssertTest("Ghost Walk свежий (qqwr -> ww -> wait -> v, шары [W][W][W])",
            LastDryRunEvents.Length = 4 && LastDryRunEvents[1] = "SEND:qqwr" && LastDryRunEvents[2] = "SEND:ww"
            && LastDryRunEvents[3] = "SLEEP:140" && LastDryRunEvents[4] = "SEND:v" && FormatOrbs() = "[W][W][W]")

        ; 17
        Slots := ["v", "t"], MaxSlots := 2, UseRecordMode := true, InvokeCDMs := 0
        SetOrbsFromString("eee")
        LastDryRunEvents := []
        CastSpell("v", "qqwr", "3 Wex")
        gwFromE := (LastDryRunEvents.Length = 2 && LastDryRunEvents[1] = "SEND:www" && LastDryRunEvents[2] = "SEND:v" && FormatOrbs() = "[W][W][W]")
        SetOrbsFromString("qww")
        LastDryRunEvents := []
        CastSpell("v", "qqwr", "3 Wex")
        gwFromQWW := (LastDryRunEvents.Length = 2 && LastDryRunEvents[1] = "SEND:w" && LastDryRunEvents[2] = "SEND:v" && FormatOrbs() = "[W][W][W]")
        LastDryRunEvents := []
        CastSpell("v", "qqwr", "3 Wex")
        gwFromWWW := (LastDryRunEvents.Length = 1 && LastDryRunEvents[1] = "SEND:v")
        AssertTest("Ghost Walk ИЗ СЛОТА (EEE->www+v, QWW->w+v, WWW->v — инвиз не ломается!)", gwFromE && gwFromQWW && gwFromWWW)

        ; 18
        Slots := [], Orbs := [], MaxSlots := 2, UseRecordMode := false, ReOrderNoCD := false
        InvokeCDMs := 5000, LastInvokeTick := 0, TestOverrideNowTick := 20000
        CastSpell("y", "qqqr", "Ничего")
        firstTick := LastInvokeTick
        LastDryRunEvents := []
        CastSpell("x", "wwqr", "Ничего")
        blk := (LastDryRunEvents.Length = 1 && LastDryRunEvents[1] = "BLOCKED_CD:x" && Slots.Length = 1)
        LastDryRunEvents := []
        CastSpell("y", "qqqr", "Ничего")
        s1Free := (LastDryRunEvents.Length = 1 && LastDryRunEvents[1] = "SEND:qqqr" && LastInvokeTick = firstTick)
        InvokeCDMs := 0
        seqCD := []
        Loop InvokeCDPresets.Length {
            CycleInvokeCD()
            seqCD.Push(InvokeCDMs // 1000)
        }
        presetsOk := (seqCD.Length = 9 && seqCD[1] = 22 && seqCD[3] = 16 && seqCD[5] = 8 && seqCD[7] = 4 && seqCD[8] = 2 && seqCD[9] = 0)
        TestOverrideNowTick := 0
        AssertTest("КД Invoke 6.83d + цикл пресетов F6 с Аганимом (22/17/16/12/8/5/4/2)", blk && s1Free && presetsOk)

        ; 19
        Slots := ["t", "x"], Orbs := [], MaxSlots := 2, UseRecordMode := false, ReOrderNoCD := true
        InvokeCDMs := 5000, LastInvokeTick := 30000, TestOverrideNowTick := 31000
        LastDryRunEvents := []
        CastSpell("x", "wwqr", "Ничего")
        roOk := (LastDryRunEvents.Length = 1 && LastDryRunEvents[1] = "SEND:wwqr" && Slots[1] = "x" && Slots[2] = "t" && LastInvokeTick = 30000)
        ReOrderNoCD := false, TestOverrideNowTick := 0
        AssertTest("Режим 6.85+ Re-order (перекладка 2-го слота в 1-й без КД Invoke)", roOk)

        ; 20
        Slots := ["t", "x"], Orbs := ["e", "e", "e"], MaxSlots := 2, InvokeCDMs := 5000, LastInvokeTick := 999
        ChatMode := true, LastSelfAlacSlotTick := 555, LCtrlDownTick := 12345
        ToggleSlots()
        f9Ok := (MaxSlots = 1 && Slots.Length = 1 && Slots[1] = "t")
        ToggleSlots()
        ResetMemory()
        f7Ok := (MaxSlots = 2 && Slots.Length = 0 && Orbs.Length = 0 && LastInvokeTick = 0 && LastSelfAlacSlotTick = 0 && LCtrlDownTick = 0 && !ChatMode)
        AssertTest("ToggleSlots (F9: 2->1->2) и ResetMemory (F7: полный сброс)", f9Ok && f7Ok)

        ; 21
        Slots := [], Orbs := [], MaxSlots := 2, UseRecordMode := true, InvokeCDMs := 0, CurrentReleaseDelay := 140
        ForgeGroup := "Выкл", AllGroup := "Выкл"
        LastDryRunEvents := []
        CastSpell("t", "eeer", "quickcast + 3 Exort")
        qcTarget := (LastDryRunEvents.Length = 4 && LastDryRunEvents[3] = "SEND:t" && LastDryRunEvents[4] = "QUICKCAST_CLICK")
        LastDryRunEvents := []
        CastSpell("t", "eeer", "quickcast + 3 Exort")
        qcSlotTarget := (LastDryRunEvents.Length = 2 && LastDryRunEvents[1] = "SEND:t" && LastDryRunEvents[2] = "QUICKCAST_CLICK")
        LastDryRunEvents := []
        CastSpell("g", "qqer", "quickcast + 3 Exort")
        qcNonTarget := (LastDryRunEvents.Length = 4 && LastDryRunEvents[4] = "SEND:g")
        AssertTest("Quickcast: авто-ЛКМ для таргетных и запрет клика для IceWall/GW/Forge", qcTarget && qcSlotTarget && qcNonTarget)

        ; =====================================================================
        ; КАТЕГОРИЯ 4: ALACRITY (F4/F5/Alt+Z), ФОРЖИ (13x3) И ИНВЕНТАРЬ (22–29)
        ; =====================================================================
        AddCat("4. Alacrity (себе/союзнику + защита F5), Форжи (13x3) и Инвентарь")

        ; 22
        Slots := [], Orbs := [], MaxSlots := 2, UseRecordMode := true, InvokeCDMs := 0
        CurrentReleaseDelay := 140, SelfCastAlacrity := true, LastSelfAlacSlotTick := 0
        LastDryRunEvents := []
        CastSpell("z", "wwer", "3 Exort")
        alacOn := (LastDryRunEvents.Length = 5 && LastDryRunEvents[1] = "SEND:wwer" && LastDryRunEvents[2] = "SEND:ee"
            && LastDryRunEvents[3] = "SLEEP:140" && LastDryRunEvents[4] = "SEND:z" && LastDryRunEvents[5] = "SELF_CLICK")
        ToggleSelfAlacrity()
        LastDryRunEvents := []
        CastSpell("z", "wwer", "3 Exort")
        alacOff := (!SelfCastAlacrity && LastDryRunEvents.Length = 1 && LastDryRunEvents[1] = "SEND:z")
        portGuard := IsValidPortraitCoords(0.032, 0.055) && !IsValidPortraitCoords(0.547, 0.337) && !IsValidPortraitCoords(0.85, 0.90)
        AssertTest("Alacrity на себя (F4 ВКЛ/ВЫКЛ) + защита F5 от центра карты (54.7%/33.7%)", alacOn && alacOff && portGuard)

        ; 23
        Slots := [], Orbs := [], MaxSlots := 2, UseRecordMode := true, InvokeCDMs := 0
        CurrentReleaseDelay := 140, SelfCastAlacrity := true, LastSelfAlacSlotTick := 0
        TestSimulateAltHeld := true
        LastDryRunEvents := []
        CastSpell("z", "wwer", "release + 3 Exort")
        allyFresh := (LastDryRunEvents.Length = 4 && LastDryRunEvents[4] = "SEND:z")
        LastDryRunEvents := []
        CastSpell("z", "wwer", "release + 3 Exort")
        allySlot := (LastDryRunEvents.Length = 1 && LastDryRunEvents[1] = "SEND:z")
        TestSimulateAltHeld := false
        restSkip := FilterRestorableModifiers(["LCtrl", "LAlt", "RAlt"], true)
        restKeep := FilterRestorableModifiers(["LCtrl", "LAlt"], false)
        noPingOk := (restSkip.Length = 1 && restSkip[1] = "LCtrl" && restKeep.Length = 2)
        AssertTest("Alt+Z (Alacrity союзнику без клика портрета и без рестора Alt-пинга)", allyFresh && allySlot && noPingOk)

        ; 24
        t24 := !ShouldRepeatSelfAlacrity(true, true, true, true, 1000, 1500)
            && ShouldRepeatSelfAlacrity(false, true, true, true, 1000, 1500)
            && !ShouldRepeatSelfAlacrity(false, true, true, true, 1000, 3500)
        Slots := ["z"], SelfCastAlacrity := true, LastSelfAlacSlotTick := 0, TestOverrideNowTick := 50000
        LastDryRunEvents := []
        CastSpell("z", "wwer", "release + 3 Exort")
        z1 := (LastDryRunEvents.Length = 2 && LastDryRunEvents[1] = "SEND:z" && LastDryRunEvents[2] = "SELF_CLICK")
        TestOverrideNowTick := 50600
        LastDryRunEvents := []
        CastSpell("z", "wwer", "release + 3 Exort")
        z2 := (LastDryRunEvents.Length = 5 && LastDryRunEvents[1] = "SEND:wwer" && LastDryRunEvents[4] = "SEND:z" && LastDryRunEvents[5] = "SELF_CLICK")
        TestOverrideNowTick := 0
        AssertTest("Повтор Z: реинвок без Vision (<1.8с) и защита КД при Vision", t24 && z1 && z2)

        ; 25
        Slots := [], Orbs := [], MaxSlots := 2, UseRecordMode := true, InvokeCDMs := 0
        CurrentReleaseDelay := 140, ForgeGroup := "5", AllGroup := "Выкл", LastForgeBindTick := 0
        LastDryRunEvents := []
        CastSpell("f", "eeqr", "release + 3 Exort")
        f1 := (LastDryRunEvents.Length = 5 && LastDryRunEvents[1] = "SEND:qeer" && LastDryRunEvents[2] = "SEND:e"
            && LastDryRunEvents[4] = "SEND:f" && LastDryRunEvents[5] = "BIND_FORGES:5")
        LastDryRunEvents := []
        CastSpell("f", "eeqr", "release + 3 Exort")
        f2 := (LastDryRunEvents.Length = 2 && LastDryRunEvents[2] = "SKIP_BIND_FORGES_CD")
        ResetMemory()
        Slots := ["f"], ForgeGroup := "Выкл", AllGroup := "3"
        LastDryRunEvents := []
        CastSpell("f", "eeqr", "release + 3 Exort")
        f3 := (LastDryRunEvents.Length = 2 && LastDryRunEvents[2] = "BIND_FORGES:ALL:3")
        ForgeGroup := "Выкл", AllGroup := "Выкл", LastForgeBindTick := 0
        LastDryRunEvents := []
        CastSpell("f", "eeqr", "release + 3 Exort")
        f4 := (LastDryRunEvents.Length = 1 && LastDryRunEvents[1] = "SEND:f")
        AssertTest("Автобинд форжей (qeer+e, антидребезг, F7, Все, ВЫКЛ)", f1 && f2 && f3 && f4)

        ; 26
        t26 := (GetForgePostSelectCode("Герой (F1)", "3", "2") = "vk70sc03B")
            && (GetForgePostSelectCode("Все (All)", "3", "2") = KeyToCode["3"])
            && (GetForgePostSelectCode("Все (All)", "Выкл", "2") = "")
            && (GetForgePostSelectCode("Все (All)", "2", "2") = "")
            && (GetForgePostSelectCode("Форжи", "3", "2") = "")
            && (ValidateForgePost("Форжи") = "Форжи")
            && (ValidateForgePost("Мусор") = "Герой (F1)")
        AssertTest("Выбор пост-выделения форжей (Герой F1 / Все All / Форжи)", t26)

        ; 27
        hpStrip := Buffer(13 * 3 * 4, 0)
        for px in [0, 3, 6, 9, 12]
            NumPut("uchar", 20, "uchar", 230, "uchar", 30, "uchar", 255, hpStrip, (2 * 13 + px) * 4)
        goldStrip := Buffer(13 * 3 * 4, 0)
        for px in [0, 3, 6, 9, 12]
            NumPut("uchar", 10, "uchar", 215, "uchar", 255, "uchar", 255, goldStrip, (1 * 13 + px) * 4)
        t27 := !IsValidSlot2Coords(0.561, 0.586) && IsValidSlot2Coords(0.440, 0.855)
            && IsGreenHPColor("0x00FF00") && IsGreenHPColor("0x28E018")
            && !IsGreenHPColor("0xFFD700") && !IsGreenHPColor("0xFFFF00") && !IsGreenHPColor("0xFFAA00")
            && IsHealthBarPresentInStrip3(hpStrip, 13, 3, 6)
            && !IsHealthBarPresentInStrip3(goldStrip, 13, 3, 6)
        AssertTest("Smart-ХП BitBlt 13x3: ±1 px по вертикали = ОК, золотой UI = отказ", t27)

        ; 28
        IsBusy := true
        LastDryRunEvents := []
        CastItem(0x67, 0x47, "Numpad7", "Предмет 1 (Num7)")
        CastItem(0x68, 0x48, "Numpad8", "Предмет 2 (Num8)")
        t28 := (LastDryRunEvents.Length = 2 && LastDryRunEvents[1] = "ITEM:Numpad7" && LastDryRunEvents[2] = "ITEM:Numpad8" && IsBusy = true)
        IsBusy := false
        AssertTest("Инвентарь PostMessage: мгновенный двойной прожим при IsBusy=true", t28)

        ; 29
        LCtrlDownTick := 0, TestOverrideNowTick := 70000, LastDryRunEvents := []
        OnLCtrlTapDown()
        TestOverrideNowTick := 70120, TestSimulatePriorKey := "LControl"
        OnLCtrlTapUp(0x67, 0x47, "Numpad7", "Предмет 1 (Num7)")
        tapFire := (LastDryRunEvents.Length = 1 && LastDryRunEvents[1] = "ITEM:Numpad7")
        LastDryRunEvents := [], TestOverrideNowTick := 71000
        OnLCtrlTapDown()
        TestOverrideNowTick := 71120, TestSimulatePriorKey := "2"
        OnLCtrlTapUp(0x67, 0x47, "Numpad7", "Предмет 1 (Num7)")
        ctrlGroupSafe := (LastDryRunEvents.Length = 0)
        TestOverrideNowTick := 72000
        OnLCtrlTapDown()
        TestOverrideNowTick := 72400, TestSimulatePriorKey := "LControl"
        OnLCtrlTapUp(0x67, 0x47, "Numpad7", "Предмет 1 (Num7)")
        longHoldSafe := (LastDryRunEvents.Length = 0)
        TestOverrideNowTick := 75000, LastDryRunEvents := []
        OnLCtrlTapDown()
        ToggleChatMode()
        clearedInChat := (LCtrlDownTick = 0)
        ToggleChatMode()
        TestOverrideNowTick := 76000
        OnLCtrlTapDown()
        TestOverrideNowTick := 76090, TestSimulatePriorKey := "LControl"
        OnLCtrlTapUp(0x67, 0x47, "Numpad7", "Предмет 1 (Num7)")
        afterChatOk := (LastDryRunEvents.Length = 1 && LastDryRunEvents[1] = "ITEM:Numpad7")
        TestOverrideNowTick := 0, TestSimulatePriorKey := ""
        AssertTest("LCtrl Tap-only: тап, Ctrl+2, удержание и сброс в чате (без залипания)",
            tapFire && ctrlGroupSafe && longHoldSafe && clearedInChat && afterChatOk)

        ; =====================================================================
        ; КАТЕГОРИЯ 5: БУФЕР ВВОДА, ПРЕРЫВАНИЕ AFTERORBS И ЧАТ/ПАУЗА (30–34)
        ; =====================================================================
        AddCat("5. Буфер ввода, прерывание afterOrbs и защита состояний")

        ; 30
        Slots := [], Orbs := [], MaxSlots := 2, UseRecordMode := true, InvokeCDMs := 0, CurrentReleaseDelay := 140
        LastDryRunEvents := []
        DryRunOnStepFn := (phase, arg) => (
            (phase = "after_combo" && arg = "d") ? (
                CastSpell("y", "qqqr", "Ничего"),
                CastSpell("b", "qwer", "release")
            ) : 0
        )
        CastSpell("d", "eewr", "release")
        DryRunOnStepFn := ""
        t30 := (LastDryRunEvents.Length = 6
            && LastDryRunEvents[1] = "SEND:eewr" && LastDryRunEvents[3] = "SEND:d"
            && LastDryRunEvents[4] = "SEND:qwer" && LastDryRunEvents[6] = "SEND:b"
            && Slots[1] = "b" && Slots[2] = "d")
        AssertTest("1-слотовый буфер ввода (не теряет комбо D->B и сжимает спам)", t30)

        ; 31
        Slots := [], Orbs := [], MaxSlots := 2, UseRecordMode := true, InvokeCDMs := 0
        LastDryRunEvents := []
        DryRunOnStepFn := (phase, arg) => (
            (phase = "before_after_orb" && arg = 2) ? CastSpell("c", "wwwr", "Ничего") : 0
        )
        CastSpell("x", "wwqr", "3 Exort")
        DryRunOnStepFn := ""
        t31 := (LastDryRunEvents.Length = 4
            && LastDryRunEvents[1] = "SEND:wwqr"
            && LastDryRunEvents[2] = "ABORT_AFTER_ORBS"
            && LastDryRunEvents[3] = "SEND:e"
            && LastDryRunEvents[4] = "SEND:wwwr"
            && Slots[1] = "c" && Slots[2] = "x")
        AssertTest("Прерывание afterOrbs на лету (Tornado->EMP экономит ~90 мс)", t31)

        ; 32
        Slots := [], Orbs := [], MaxSlots := 2, InvokeCDMs := 0, TestOverrideNowTick := 80000
        LastDryRunEvents := []
        DryRunOnStepFn := (phase, arg) => (
            (phase = "after_combo" && arg = "t") ? (
                CastSpell("c", "wwwr", "Ничего"),
                TestOverrideNowTick := 80500
            ) : 0
        )
        CastSpell("t", "eeer", "Ничего")
        DryRunOnStepFn := "", TestOverrideNowTick := 0
        AssertTest("Таймаут буфера ввода (>260 мс устаревший клик не срабатывает)",
            LastDryRunEvents.Length = 1 && LastDryRunEvents[1] = "SEND:eeer" && Slots.Length = 1)

        ; 33
        ChatMode := false
        ToggleChatMode(), c1 := ChatMode
        ToggleChatMode(), c2 := !ChatMode
        ToggleChatMode(), ResetChatMode(), c3 := !ChatMode
        Slots := [], Orbs := ["e", "e", "e"], InvokeCDMs := 0, CurrentReleaseDelay := 140
        LastDryRunEvents := []
        DryRunOnStepFn := (phase, arg) => (
            (phase = "during_release_sleep") ? (ChatMode := true) : 0
        )
        CastSpell("d", "eewr", "release")
        DryRunOnStepFn := "", ChatMode := false
        abortOk := (LastDryRunEvents.Length = 3 && LastDryRunEvents[3] = "ABORT_RELEASE:d" && Orbs.Length = 0)
        ScriptPaused := false, PendingSpell := {gameKey: "b"}, AbortAfterOrbs := false, LCtrlDownTick := 99999
        TogglePause()
        pauseOk := (ScriptPaused && PendingSpell = "" && AbortAfterOrbs && LCtrlDownTick = 0)
        TogglePause()
        AssertTest("Чат (Enter/Esc), отмена release (+ сброс Orbs) и сброс на паузе F12", c1 && c2 && c3 && abortOk && pauseOk && !ScriptPaused)

        ; 34
        Orbs := ["q", "q", "q"], IsBusy := true, LastDryRunEvents := []
        CastOrbs("eee")
        busySkip := (LastDryRunEvents.Length = 0 && FormatOrbs() = "[Q][Q][Q]")
        IsBusy := false
        CastOrbs("eee")
        okOrbs := (LastDryRunEvents.Length = 1 && LastDryRunEvents[1] = "SEND:eee" && FormatOrbs() = "[E][E][E]")
        AssertTest("CastOrbs: отправка, обновление Orbs и защита от IsBusy", busySkip && okOrbs)

        ; =====================================================================
        ; КАТЕГОРИЯ 6: МОДУЛЬ SPELLVISION v3.2 (35–46)
        ; =====================================================================
        AddCat("6. Модуль SpellVision v3.2 (7x7 BitBlt, Passthrough, Closed-Loop, Black-Frame)")

        synthIcons := Map()
        for sp in Spells
            synthIcons[sp.gameKey] := Test_MakeIconPatch(sp.gameKey)
        pInvokeR := Test_MakeIconPatch("invoke_r")
        pForeign := Test_MakeIconPatch("foreign")
        pEmpty := []
        Loop 49
            pEmpty.Push(4, 5, 4)

        Vision_Templates := synthIcons.Clone()
        Vision_InvokeTemplate := pInvokeR.Clone()
        Vision_Enabled := true, Vision_AutoPassthrough := true
        Vision_Calibrated := true, Vision_Calib1 := true, Vision_Calib2 := true
        Vision_InvokeCalibrated := true, Vision_PrimarySlot := 1

        ; 35
        hex7 := Vision_PatchToHex(synthIcons["t"])
        back7 := Vision_HexToPatch(hex7)
        t35 := (StrLen(hex7) = 294 && back7.Length = 147 && back7[1] = synthIcons["t"][1] && back7[147] = synthIcons["t"][147]
            && Vision_IsEmptyPatch(pEmpty) && !Vision_IsEmptyPatch(synthIcons["t"]))
        AssertTest("SpellVision 7x7: HEX (294 симв.) и детектор пустой ячейки", t35)

        ; 36
        pDimT := []
        for v in synthIcons["t"]
            pDimT.Push(Round(v * 0.40))
        mDim := Vision_MatchPatch(pDimT, &scDim, &eDim)
        AssertTest("SpellVision: равномерное затемнение (0.40x) -> точный матч", mDim = "t" && scDim > 0.95 && !eDim)

        ; 37
        pPieD := []
        Loop 49 {
            i := A_Index
            row := (i - 1) // 7
            idx := (i - 1) * 3 + 1
            r := synthIcons["d"][idx], g := synthIcons["d"][idx + 1], b := synthIcons["d"][idx + 2]
            if (row < 3) {
                pPieD.Push(Round(r * 0.35), Round(g * 0.35), Round(b * 0.35))
            } else if (row = 3) {
                pPieD.Push(245, 245, 245)
            } else {
                pPieD.Push(r, g, b)
            }
        }
        mPie := Vision_MatchPatch(pPieD, &scPie, &ePie)
        AssertTest("SpellVision: 50% КД-пирог + белая полоса среза -> узнаёт Meteor", mPie = "d" && scPie >= 0.80 && !ePie, "got=" mPie " sc=" Round(scPie, 3))

        ; 38
        pOomF := []
        Loop 49 {
            idx := (A_Index - 1) * 3 + 1
            r := Min(255, Round(synthIcons["f"][idx] * 0.45))
            g := Min(255, Round(synthIcons["f"][idx + 1] * 0.55))
            b := Min(255, Round(synthIcons["f"][idx + 2] * 1.35) + 18)
            pOomF.Push(r, g, b)
        }
        mOom := Vision_MatchPatch(pOomF, &scOom, &eOom)

        pCurY := synthIcons["y"].Clone()
        Loop 10 {
            idx := (A_Index - 1) * 3 + 1
            pCurY[idx] := 250, pCurY[idx + 1] := 220, pCurY[idx + 2] := 35
        }
        mCur := Vision_MatchPatch(pCurY, &scCur, &eCur)
        AssertTest("SpellVision: синий тинт «нет маны» и перекрытие 20% курсором",
            mOom = "f" && scOom >= 0.82 && mCur = "y" && scCur >= 0.82,
            "oom=" mOom "(" Round(scOom, 2) ") cur=" mCur "(" Round(scCur, 2) ")")

        ; 39
        t39 := true
        for sp in Spells {
            mk := Vision_MatchPatch(synthIcons[sp.gameKey], &scSelf)
            if (mk != sp.gameKey || scSelf < 0.99) {
                t39 := false
                break
            }
        }
        scRedBlue := Vision_ComparePatches(Test_MakeIconPatch("blue_circle"), Test_MakeIconPatch("red_circle"))
        scFirePair := Vision_ComparePatches(synthIcons["t"], synthIcons["d"])
        mForeign := Vision_MatchPatch(pForeign, &scFor)
        t39 := t39 && (scRedBlue < 0.55) && (scFirePair < 0.65) && (mForeign = "")
        AssertTest("SpellVision: анти-путаница (10/10, SunStrike≠Meteor, Red≠Blue, чужая=∅)", t39,
            "RB=" Round(scRedBlue, 2) " TD=" Round(scFirePair, 2) " for=" mForeign)

        ; 40
        ord1 := Vision_MergeVisibleSlots(["y", "x"], "t", false, "d", false, 2, 1)
        ord2 := Vision_MergeVisibleSlots(["y", "x"], "t", false, "d", false, 2, 2)
        t40 := (ord1.Length = 2 && ord1[1] = "t" && ord1[2] = "d"
            && ord2.Length = 2 && ord2[1] = "d" && ord2[2] = "t"
            && !Vision_SameSpellOrder(["t", "d"], ["d", "t"])
            && Vision_SameSpellSet(["t", "d"], ["d", "t"]))
        AssertTest("SpellVision: сохранение точного порядка [Новый, Старый] (PrimarySlot 1/2)", t40)

        ; 41
        mKeep := Vision_MergeVisibleSlots(["y", "x"], "y", false, "", false, 2, 1, "", &pk1)
        mDrop := Vision_MergeVisibleSlots(["y", "x"], "y", false, "", true, 2, 1, "", &pk2)
        mNew := Vision_MergeVisibleSlots(["y", "x"], "t", false, "", false, 2, 1, "", &pk3)
        t41 := (mKeep.Length = 2 && mKeep[1] = "y" && mKeep[2] = "x" && pk1 = "x")
            && (mDrop.Length = 1 && mDrop[1] = "y" && pk2 = "")
            && (mNew.Length = 2 && mNew[1] = "t" && mNew[2] = "y" && pk3 = "y")
        AssertTest("SpellVision: защита закрытого слота и сброс реально пустого", t41)

        ; 42
        capInvEmptySlots := Test_MakeSyntheticCap(pEmpty, pEmpty, pInvokeR)
        capInvRHidden := Test_MakeSyntheticCap(synthIcons["t"], pEmpty, pForeign)
        capShop := Test_MakeSyntheticCap(pForeign, pForeign, pForeign)
        t42 := Vision_IsInvokerSelected(capInvEmptySlots, "", "")
            && Vision_IsInvokerSelected(capInvRHidden, "t", "")
            && !Vision_IsInvokerSelected(capShop, "", "")
        AssertTest("SpellVision: контекст-детект Инвокера vs Магазин/Курьер/Форжи", t42)

        ; 43
        Slots := ["y", "x"], Orbs := ["e", "e", "e"], MaxSlots := 2, InvokeCDMs := 5000, LastInvokeTick := 0
        SelfCastAlacrity := true, ForgeGroup := "2", LastForgeBindTick := 0
        Vision_MockCaptureFn := (pad, incR) => Test_MakeSyntheticCap(pForeign, pForeign, pForeign)
        LastDryRunEvents := []
        Vision_CompareCallCount := 0
        CastSpell("f", "eeqr", "release + 3 Exort", "``")
        callsOnShop := Vision_CompareCallCount
        CastSpell("z", "wwer", "release + 3 Exort", "z")
        Vision_MockCaptureFn := ""
        t43 := (callsOnShop <= 25
            && LastDryRunEvents.Length = 2
            && LastDryRunEvents[1] = "PASSTHROUGH:``"
            && LastDryRunEvents[2] = "PASSTHROUGH:z"
            && Slots[1] = "y" && Slots[2] = "x" && LastInvokeTick = 0 && LastForgeBindTick = 0)
        AssertTest("Быстрый Passthrough на магазине (<=25 сравнений, спецклавиши, без КД)", t43, "calls=" callsOnShop)

        ; 44
        Slots := ["y", "x"], Orbs := [], MaxSlots := 2, UseRecordMode := true, InvokeCDMs := 0
        SelfCastAlacrity := true, LastSelfAlacSlotTick := 0, pollCount := 0
        Vision_MockCaptureFn := (pad, incR) => (
            pollCount += 1,
            (pollCount <= 2) ? Test_MakeSyntheticCap(synthIcons["y"], synthIcons["x"], pInvokeR)
                             : Test_MakeSyntheticCap(synthIcons["z"], synthIcons["y"], pInvokeR)
        )
        LastDryRunEvents := []
        CastSpell("z", "wwer", "release + 3 Exort")
        Vision_MockCaptureFn := ""
        t44 := (pollCount = 3
            && LastDryRunEvents.Length = 4
            && LastDryRunEvents[1] = "SEND:wwer" && LastDryRunEvents[2] = "SEND:ee"
            && LastDryRunEvents[3] = "SEND:z" && LastDryRunEvents[4] = "SELF_CLICK"
            && Slots[1] = "z" && Slots[2] = "y")
        AssertTest("Closed-Loop Adaptive Release: быстрый 1-шаблонный каст при появлении", t44)

        ; 45
        Slots := ["y", "x"], Orbs := ["e", "e", "e"], MaxSlots := 2, UseRecordMode := true, InvokeCDMs := 5000, LastInvokeTick := 0
        SelfCastAlacrity := true, ForgeGroup := "2", LastForgeBindTick := 0
        Vision_MockCaptureFn := (pad, incR) => Test_MakeSyntheticCap(synthIcons["y"], synthIcons["x"], pInvokeR)
        LastDryRunEvents := []
        CastSpell("z", "wwer", "release + 3 Exort")
        Vision_MockCaptureFn := ""
        t45 := (LastDryRunEvents.Length = 3
            && LastDryRunEvents[3] = "ABORT_NOT_INVOKED:z"
            && Slots[1] = "y" && Slots[2] = "x"
            && LastInvokeTick = 0
            && Orbs.Length = 0)
        AssertTest("Closed-Loop стан/сайленс: отмена релиза, нет ложного КД и сброс Orbs", t45)

        ; 46
        blackCap := {pixels: Buffer(72 * 56 * 4, 0), bw: 72, bh: 56, cx: 0, cy: 0, cw: 1920, ch: 1080,
            minX: 0, minY: 0, s1x: 14, s1y: 14, s2x: 36, s2y: 14, hasR: true, rx: 56, ry: 38, stepPx: 2, ms: 0.5}
        Slots := [], Orbs := [], InvokeCDMs := 0, CurrentReleaseDelay := 140, SelfCastAlacrity := true
        Vision_MockCaptureFn := (pad, incR) => blackCap
        LastDryRunEvents := []
        CastSpell("d", "eewr", "release + 3 Exort")
        bfSyncOk := (ArrayContains(LastDryRunEvents, "FALLBACK_BLACK_FRAME:d")
            && ArrayContains(LastDryRunEvents, "SLEEP:140")
            && LastDryRunEvents[LastDryRunEvents.Length] = "SEND:d")
        bfCall := 0, Slots := ["y", "x"]
        Vision_MockCaptureFn := (pad, incR) => ((bfCall += 1) = 1 ? Test_MakeSyntheticCap(synthIcons["y"], synthIcons["x"], pInvokeR) : blackCap)
        LastDryRunEvents := []
        CastSpell("z", "wwer", "release + 3 Exort")
        bfWaitOk := (ArrayContains(LastDryRunEvents, "FALLBACK_BLACK_FRAME:z")
            && ArrayContains(LastDryRunEvents, "SLEEP:140")
            && ArrayContains(LastDryRunEvents, "SEND:z")
            && LastDryRunEvents[LastDryRunEvents.Length] = "SELF_CLICK")
        Vision_MockCaptureFn := ""
        Vision_Slot1RelX := 0.83, Vision_Slot1RelY := 0.88, Vision_Slot2RelX := 0.90, Vision_Slot2RelY := 0.88
        Vision_Calib1 := true, Vision_Calib2 := true, Vision_InvokeCalibrated := true
        Vision_InvokeRelX := 0.9511, Vision_InvokeRelY := 0.9322
        ov1 := (Vision_ApplySlotCalibration(1, 0.90, 0.88) = "OVERLAP")
        ov2 := (Vision_ApplySlotCalibration(2, 0.83, 0.88) = "OVERLAP")
        calOk := (Vision_ApplySlotCalibration(1, 0.835, 0.875) = "OK" && Vision_InvokeRelX = 0.9511 && Vision_InvokeRelY = 0.9322)
        AssertTest("Чёрный кадр BitBlt (откат к Release) + защита ручной калибровки R", bfSyncOk && bfWaitOk && ov1 && ov2 && calOk)

        Vision_MockCaptureFn := ""
        Vision_Enabled := false

        ; =====================================================================
        ; КАТЕГОРИЯ 7: БОЕВЫЕ СЦЕНАРИИ DOTA И INI-ЗАПИСЬ (47–50)
        ; =====================================================================
        AddCat("7. Интеграционные боевые сценарии DotA и базовая INI-запись")

        ; 47
        Slots := [], Orbs := [], MaxSlots := 2, UseRecordMode := true, UseTurboFIFO := true
        PreferredStance := "e", InvokeCDMs := 0, CurrentReleaseDelay := 140
        CastOrbs("eee")
        LastDryRunEvents := []
        CastItem(0x67, 0x47, "Numpad7", "Eul")
        CastSpell("t", "eeer", "quickcast + Авто-стойка")
        CastSpell("d", "eewr", "quickcast + Авто-стойка")
        CastSpell("b", "qwer", "quickcast + Авто-стойка")
        t47 := (LastDryRunEvents[1] = "ITEM:Numpad7"
            && LastDryRunEvents[2] = "SEND:r" && LastDryRunEvents[4] = "SEND:t" && LastDryRunEvents[5] = "QUICKCAST_CLICK"
            && LastDryRunEvents[6] = "SEND:wr" && LastDryRunEvents[9] = "SEND:d" && LastDryRunEvents[10] = "QUICKCAST_CLICK"
            && (LastDryRunEvents[11] = "SEND:qwr" || LastDryRunEvents[11] = "SEND:wqr") && LastDryRunEvents[14] = "SEND:b" && LastDryRunEvents[15] = "QUICKCAST_CLICK"
            && Slots[1] = "b" && Slots[2] = "d" && FormatOrbs() = "[E][E][E]")
        AssertTest("Сценарий QE: Eul -> Sun Strike (R) -> Meteor (WR) -> Blast (QWR/WQR) Quickcast", t47)

        ; 48
        Slots := ["v"], Orbs := [], MaxSlots := 2, UseRecordMode := true, UseTurboFIFO := false
        PreferredStance := "w", InvokeCDMs := 0, CurrentReleaseDelay := 140
        CastOrbs("www")
        LastDryRunEvents := []
        CastSpell("x", "wwqr", "Авто-стойка")
        CastSpell("c", "wwwr", "Авто-стойка")
        CastSpell("v", "qqwr", "3 Wex")
        Slots := ["v", "c"], SetOrbsFromString("qqq")
        CastSpell("v", "qqwr", "3 Wex")
        hasExort := false
        for ev in LastDryRunEvents {
            if (InStr(ev, "SEND:") = 1 && InStr(SubStr(ev, 6), "e") > 0)
                hasExort := true
        }
        t48 := !hasExort && (LastDryRunEvents[LastDryRunEvents.Length - 1] = "SEND:www")
            && (LastDryRunEvents[LastDryRunEvents.Length] = "SEND:v")
            && (FormatOrbs() = "[W][W][W]")
        AssertTest("Сценарий QW: Авто-стойка W -> Tornado/EMP/GW (0 Exort + GW из слота на 3W)", t48)

        ; 49
        Slots := [], Orbs := [], MaxSlots := 2, UseRecordMode := true, UseTurboFIFO := false
        InvokeCDMs := 0, CurrentReleaseDelay := 140, SelfCastAlacrity := true
        ForgeGroup := "2", AllGroup := "3", LastForgeBindTick := 0
        LastDryRunEvents := []
        DryRunOnStepFn := (phase, arg) => (
            (phase = "after_combo" && arg = "f") ? (
                CastItem(0x67, 0x47, "Numpad7", "Blink"),
                CastItem(0x68, 0x48, "Numpad8", "BKB")
            ) : 0
        )
        CastSpell("f", "eeqr", "release + 3 Exort")
        DryRunOnStepFn := ""
        TestSimulateAltHeld := true
        CastSpell("z", "wwer", "release + 3 Exort")
        TestSimulateAltHeld := false
        t49 := ArrayContains(LastDryRunEvents, "ITEM:Numpad7")
            && ArrayContains(LastDryRunEvents, "ITEM:Numpad8")
            && ArrayContains(LastDryRunEvents, "BIND_FORGES:2")
            && !ArrayContains(LastDryRunEvents, "SELF_CLICK")
            && (Slots[1] = "z" && Slots[2] = "f")
        AssertTest("Сценарий «Замес»: Форжи + Blink/BKB во время IsBusy + Alt+Z союзнику", t49)

        ; 50
        Vision_Templates := synthIcons.Clone()
        Vision_InvokeTemplate := pInvokeR.Clone()
        Vision_PrimarySlot := 2
        Vision_Calibrated := true
        Vision_InvokeCalibrated := true
        PreferredStance := "w"
        tmpIni := A_Temp "\MyKaelKey32_selftest.ini"
        t50 := false
        try {
            SaveSettings(tmpIni)
            rdSt := IniRead(tmpIni, "Options", "PreferredStance", "")
            rdPost := IniRead(tmpIni, "Options", "ForgePostSelect", "")
            rdTap := IniRead(tmpIni, "Options", "LCtrlTapOnly", "")
            rdRe := IniRead(tmpIni, "Options", "ReOrderNoCD", "")
            rdHud := IniRead(tmpIni, "Options", "HudEnabled", "")
            rdAlac := IniRead(tmpIni, "Options", "SelfCastAlacrity", "")
            rdPort := IniRead(tmpIni, "Options", "PortraitRelX", "")
            rdPass := IniRead(tmpIni, "SpellVision", "AutoPassthrough", "")
            rdPrim := IniRead(tmpIni, "SpellVision", "PrimarySlot", "")
            rdInvC := IniRead(tmpIni, "SpellVision", "InvokeCalibrated", "")
            rdIconT := IniRead(tmpIni, "SpellIcons7", "t", "")
            rdIconR := IniRead(tmpIni, "SpellIcons7", "invoke_r", "")
            t50 := FileExist(tmpIni)
                && (rdSt = "w") && (rdPost != "") && (rdTap != "") && (rdRe != "") && (rdHud != "")
                && (rdAlac != "") && (rdPort != "")
                && (rdPass != "") && (rdPrim = "2") && (rdInvC = "1")
                && (StrLen(rdIconT) = 294) && (StrLen(rdIconR) = 294)
        } finally {
            try FileDelete(tmpIni)
        }
        AssertTest("Базовая INI-запись v3.2 (стойка, Alacrity, форжи, LCtrlTap, Vision 7x7 + R)", t50)

        ; =====================================================================
        ; КАТЕГОРИЯ 8: РЕГРЕССИОННЫЕ ТЕСТЫ v3.2 (51–60)
        ; =====================================================================
        AddCat("8. Регрессионные тесты исправлений v3.2")

        ; 51. Защита CaptureItemKey от гонки с ClearItemSlot / ResetDefaults
        ItemCaptureGen := 10
        g1 := ItemCaptureGen
        okSame := ShouldRestoreItemAfterCapture(g1, ItemCaptureGen)
        ItemCaptureGen += 1 ; имитация «×» или «По умолчанию» во время Wait()
        noOverwrite := !ShouldRestoreItemAfterCapture(g1, ItemCaptureGen)
        AssertTest("Защита CaptureItemKey от отката prevKey после ClearItemSlot/ResetDefaults", okSame && noOverwrite)

        ; 52. Vision_IsInvokerSelected: спасение при сдвиге R на +4 px
        Vision_InvokeTemplate := pInvokeR.Clone(), Vision_InvokeCalibrated := true
        capRShift := Test_MakeSyntheticCap(pEmpty, pEmpty, pInvokeR, 0, 4)
        rFoundShift := Vision_IsInvokerSelected(capRShift, "", "", &rShiftSc)
        AssertTest("Vision_IsInvokerSelected: узнаёт Invoke (R) при сдвиге на +4 px", rFoundShift && rShiftSc >= 0.90, "sc=" Round(rShiftSc, 2))

        ; 53. Vision_IsSpellReadyInCap (готов, сдвиг 1px, квадрант КД, dim, OOM, глубокий КД vs курсор)
        Vision_Templates := synthIcons.Clone(), Vision_PrimarySlot := 1, Slots := ["f"]
        capFReady := Test_MakeSyntheticCap(synthIcons["f"], pEmpty, pInvokeR, 0, 0, true)
        rdyClean := Vision_IsSpellReadyInCap(capFReady, "f", 1)

        ; Сдвиг на 1 px в сплошном блочном буфере (иммунитет 4 квадрантов!)
        capFShift := Test_MakeSyntheticCap(pEmpty, pEmpty, pInvokeR, 0, 0, true)
        Test_WriteBlockPatchToBuf(capFShift.pixels, capFShift.bw, capFShift.bh, synthIcons["f"], capFShift.s1x + 1, capFShift.s1y, capFShift.stepPx)
        rdyShift1 := Vision_IsSpellReadyInCap(capFShift, "f", 1)

        ; КД-пирог только в 1-м квадранте (row<=2, col<=2 -> 0.35x)
        pFPieQ1 := synthIcons["f"].Clone()
        Loop 49 {
            i := A_Index, r0 := (i - 1) // 7, c0 := Mod(i - 1, 7), idx := (i - 1) * 3 + 1
            if (r0 <= 2 && c0 <= 2) {
                pFPieQ1[idx] := Round(pFPieQ1[idx] * 0.35)
                pFPieQ1[idx + 1] := Round(pFPieQ1[idx + 1] * 0.35)
                pFPieQ1[idx + 2] := Round(pFPieQ1[idx + 2] * 0.35)
            }
        }
        cdPieQ1 := !Vision_IsSpellReadyInCap(Test_MakeSyntheticCap(pFPieQ1, pEmpty, pInvokeR), "f", 1)

        ; Равномерное затемнение 0.40x и синий тинт OOM
        pFDim := []
        for v in synthIcons["f"]
            pFDim.Push(Round(v * 0.40))
        cdDim := !Vision_IsSpellReadyInCap(Test_MakeSyntheticCap(pFDim, pEmpty, pInvokeR), "f", 1)
        cdOom := !Vision_IsSpellReadyInCap(Test_MakeSyntheticCap(pOomF, pEmpty, pInvokeR), "f", 1)

        ; Глубокий КД при slotNum=0 (тусклый патч, не опознан шаблоном) vs яркий курсор
        pFDeep := []
        Loop 49
            pFDeep.Push(55, 32, 12) ; maxVal=55 >= 42 (не пустой), meanL ≈ 37 < meanLT*0.72
        cdDeep := !Vision_IsSpellReadyInCap(Test_MakeSyntheticCap(pFDeep, pEmpty, pInvokeR), "f")

        pBrightCursor := []
        Loop 49
            pBrightCursor.Push(245, 225, 60) ; яркий курсор поверх готовой иконки
        rdyCursor := Vision_IsSpellReadyInCap(Test_MakeSyntheticCap(pBrightCursor, pEmpty, pInvokeR), "f")

        AssertTest("Vision_IsSpellReadyInCap (готов, сдвиг 1px, квадрант КД, dim, OOM, глубокий КД/курсор)",
            rdyClean && rdyShift1 && cdPieQ1 && cdDim && cdOom && cdDeep && rdyCursor,
            "c=" rdyClean " s1=" rdyShift1 " q1=" cdPieQ1 " d=" cdDim " o=" cdOom " dp=" cdDeep " cur=" rdyCursor)

        ; 54. Vision_IsEmptyPatch: тёмная иконка на 0.35x КД не удаляется как «пустая»
        pDarkIconCD := []
        Loop 49 {
            i := A_Index
            if (Mod(i, 3) = 0)
                pDarkIconCD.Push(Round(145 * 0.35), Round(95 * 0.35), Round(150 * 0.35))
            else
                pDarkIconCD.Push(Round(28 * 0.35), Round(22 * 0.35), Round(45 * 0.35))
        }
        pRealEmpty := []
        Loop 49
            pRealEmpty.Push(14, 16, 15)
        AssertTest("Vision_IsEmptyPatch (порог 42/45): тёмная иконка на 0.35x КД ≠ пусто",
            !Vision_IsEmptyPatch(pDarkIconCD) && Vision_IsEmptyPatch(pRealEmpty))

        ; 55. CastOrbs v3.2: Vision Passthrough на магазине + дренирование PendingSpell
        Vision_Enabled := true, Vision_AutoPassthrough := true, Vision_Calibrated := true
        Vision_Templates := synthIcons.Clone(), Vision_InvokeTemplate := pInvokeR.Clone(), Vision_InvokeCalibrated := true
        Vision_MockCaptureFn := (pad, incR) => Test_MakeSyntheticCap(pForeign, pForeign, pForeign)
        PreferredStance := "e", Orbs := ["e", "e", "e"], LastDryRunEvents := []
        CastOrbs("www", "1")
        orbsPassOk := (LastDryRunEvents.Length = 1 && LastDryRunEvents[1] = "PASSTHROUGH:1"
            && PreferredStance = "e" && FormatOrbs() = "[E][E][E]")
        Vision_MockCaptureFn := "", Vision_Enabled := false

        Slots := [], Orbs := [], InvokeCDMs := 0, UseTurboFIFO := false, LastDryRunEvents := []
        TestOverrideNowTick := 90000
        PendingSpell := {gameKey: "t", combo: "eeer", actionText: "Ничего", triggerBase: "t", allyAlt: false, shiftQueued: false, tick: 89950}
        CastOrbs("eee")
        orbsDrainOk := (ArrayContains(LastDryRunEvents, "SEND:eee")
            && ArrayContains(LastDryRunEvents, "DRAIN_PENDING:t")
            && ArrayContains(LastDryRunEvents, "SEND:eeer")
            && Slots.Length = 1 && Slots[1] = "t")
        TestOverrideNowTick := 0
        AssertTest("CastOrbs v3.2: Vision Passthrough на магазине + дренирование PendingSpell", orbsPassOk && orbsDrainOk)

        ; 56. ValidateBindings v3.2: Ctrl+Shift+1..5, голая цифра Форжей/Все, Alt+Z Alacrity
        eVis := ValidateBindings([{name: "Spell1", rawKey: "1"}], true)
        eVisDirect := ValidateBindings([{name: "Item1", rawKey: "^+3", applyUseCtrl: false}], false)
        eBareGrp := ValidateBindings([{name: "I1", rawKey: "2", applyUseCtrl: false}, {name: "I2", rawKey: "3", applyUseCtrl: false}], false, "2", "3")
        eAlacAltOn  := ValidateBindings([{name: "Alacrity", rawKey: "z"}, {name: "Item1", rawKey: "!z", applyUseCtrl: false}], false, "Выкл", "Выкл", false, true, "z")
        eAlacAltOff := ValidateBindings([{name: "Alacrity", rawKey: "z"}, {name: "Item1", rawKey: "!z", applyUseCtrl: false}], false, "Выкл", "Выкл", false, false, "z")
        AssertTest("ValidateBindings v3.2 (Ctrl+Shift+1..5, голые группы форжей, Alt+Z Alacrity)",
            eVis.Length = 1 && eVisDirect.Length = 1 && eBareGrp.Length = 2 && eAlacAltOn.Length = 1 && eAlacAltOff.Length = 0)

        ; 57. LCtrl Tap-only + спам ПКМ в бою (чистый тап проходит, Ctrl+2+ПКМ блокируется)
        LCtrlDownTick := 0, LCtrlTapClean := false, LastDryRunEvents := []
        TestOverrideNowTick := 92000
        OnLCtrlTapDown()
        TestSimulatePriorKey := "LControl"
        OnGameRButtonDown()
        TestOverrideNowTick := 92090, TestSimulatePriorKey := "RButton"
        OnLCtrlTapUp(0x67, 0x47, "Numpad7", "Предмет 1 (Num7)")
        cleanRmbTap := (LastDryRunEvents.Length = 1 && LastDryRunEvents[1] = "ITEM:Numpad7")

        LastDryRunEvents := [], TestOverrideNowTick := 93000
        OnLCtrlTapDown()
        TestSimulatePriorKey := "2" ; Ctrl+2 перед ПКМ!
        OnGameRButtonDown()
        TestOverrideNowTick := 93100, TestSimulatePriorKey := "RButton"
        OnLCtrlTapUp(0x67, 0x47, "Numpad7", "Предмет 1 (Num7)")
        dirtyRmbBlocked := (LastDryRunEvents.Length = 0)
        TestOverrideNowTick := 0, TestSimulatePriorKey := ""
        AssertTest("LCtrl Tap-only + спам ПКМ: чистый тап+ПКМ=ОК, Ctrl+2+ПКМ=блок", cleanRmbTap && dirtyRmbBlocked)

        ; 58. CancelPendingForgeBind (условный сброс КД) + ShouldResumeMoveAfterForge (после F и отмена S/H/A)
        LastForgeBindTick := 50000, ForgeBindPending := false
        CancelPendingForgeBind()
        keepTick := (LastForgeBindTick = 50000)
        ForgeBindPending := true
        CancelPendingForgeBind()
        resetTick := (LastForgeBindTick = 0)

        TestOverrideNowTick := 60000, ForgeSummonTick := 60000, CurrentForgeDelay := 400
        PendingSpell := "", LastRButtonX := 500, LastRButtonY := 400
        LastRButtonTick := 59900 ; клик ДО F -> не возвращать назад!
        noPreF := !ShouldResumeMoveAfterForge(0, 0, 1920, 1080, &rx1, &ry1, 0)
        LastRButtonTick := 60060, TestOverrideNowTick := 60460 ; 400 мс после F (<= 400+150) -> должен добежать!
        okPostF := ShouldResumeMoveAfterForge(0, 0, 1920, 1080, &rx2, &ry2, 0) && (rx2 = 500 && ry2 = 400)
        OnResetMoveKeyDown() ; нажали S/H/A/LButton -> отмена!
        okCancelMove := !ShouldResumeMoveAfterForge(0, 0, 1920, 1080, &rx3, &ry3, 0)
        TestOverrideNowTick := 0
        AssertTest("Форжи v3.2: условный сброс CancelPendingForgeBind + ResumeMove (после F / отмена S-H-A)",
            keepTick && resetTick && noPreF && okPostF && okCancelMove)

        ; 59. Vision_DetectIconBounds: точный поиск канавок и высоты ячейки cellH
        gw := 160, gh := 140
        gBuf := Buffer(gw * gh * 4, 0)
        Loop gh {
            py := A_Index - 1
           inGrooveY := (Mod(py + 5, 50) <= 2 || Mod(py + 5, 50) >= 48)
            Loop gw {
                px := A_Index - 1
                inGrooveX := (Mod(px + 45, 50) <= 2 || Mod(px + 45, 50) >= 48)
                val := (inGrooveX || inGrooveY) ? 12 : 195
                off := (py * gw + px) * 4
                NumPut("uchar", val, "uchar", val, "uchar", val, "uchar", 255, gBuf, off)
            }
        }
        iconBoxT := Vision_DetectIconBounds([{pixels: gBuf, bw: gw, bh: gh, cx: 80, cy: 70}], 50, 50, 1080)
        AssertTest("Vision_DetectIconBounds: автопоиск сетки канавок (cellH≈50)",
            iconBoxT.detected && Abs(iconBoxT.cellH - 50) <= 2 && iconBoxT.left < 0 && iconBoxT.right > 0 && iconBoxT.top < 0 && iconBoxT.bottom > 0,
            "det=" iconBoxT.detected " cellH=" iconBoxT.cellH)

     ; 60. Полный round-trip SaveSettings -> LoadSettings + SyncGlobalsFromUI (с сохранением UI пользователя)
        origBackupIni := A_Temp "\MyKaelKey32_origbackup.ini"
        rtIni := A_Temp "\MyKaelKey32_roundtrip.ini"
        t60 := false
        try {
            ; Возвращаем исходные не-контрольные глобалы перед снимком, чтобы не затереть стойку/Vision пользователя
            PreferredStance := saved.PreferredStance
            PortraitRelX := saved.PortraitRelX, PortraitRelY := saved.PortraitRelY
            SmartCheckReady := saved.SmartCheckReady
            Vision_Slot1RelX := saved.Vision_Slot1RelX, Vision_Slot1RelY := saved.Vision_Slot1RelY
            Vision_Slot2RelX := saved.Vision_Slot2RelX, Vision_Slot2RelY := saved.Vision_Slot2RelY
            Vision_InvokeRelX := saved.Vision_InvokeRelX, Vision_InvokeRelY := saved.Vision_InvokeRelY
            Vision_PrimarySlot := saved.Vision_PrimarySlot
            Vision_Calibrated := saved.Vision_Calibrated, Vision_Aligned := saved.Vision_Aligned
            Vision_InvokeCalibrated := saved.Vision_InvokeCalibrated
            Vision_Templates := saved.Vision_Templates.Clone()
            Vision_InvokeTemplate := saved.Vision_InvokeTemplate.Clone()
            SaveSettings(origBackupIni)

            ; Выставляем тестовые значения и сохраняем во временный rtIni
            CtrlInvokeCD.Value := 12
            CtrlRecordNum.Value := 1
            CtrlShowTips.Value := 0
            PreferredStance := "w"
            try CtrlStance.Choose("3 Wex")
            try CtrlForgePost.Choose("Форжи")
            Vision_PrimarySlot := 2
            Vision_Calibrated := true
            Vision_InvokeCalibrated := true
            Vision_Templates := synthIcons.Clone()
            Vision_InvokeTemplate := pInvokeR.Clone()
            SaveSettings(rtIni)

            ; Портим UI и глобалы перед загрузкой
            CtrlInvokeCD.Value := 0
            CtrlRecordNum.Value := 2
            CtrlShowTips.Value := 1
            InvokeCDMs := 0
            MaxSlots := 2
            ShowTooltips := true
            PreferredStance := "e"
            ForgePostSelect := "Герой (F1)"
            Vision_PrimarySlot := 1
            Vision_Templates := Map()
            Vision_InvokeTemplate := []

            LoadSettings(rtIni)
            t60 := (InvokeCDMs = 12000 && MaxSlots = 1 && ShowTooltips = false
                && PreferredStance = "w" && ForgePostSelect = "Форжи"
                && Vision_PrimarySlot = 2 && Vision_Templates.Count = 10 && Vision_InvokeTemplate.Length = 147)
        } finally {
            if FileExist(origBackupIni)
                try LoadSettings(origBackupIni)
            try FileDelete(rtIni)
            try FileDelete(origBackupIni)
        }
        AssertTest("Полный round-trip SaveSettings -> LoadSettings + SyncGlobalsFromUI", t60)

    } finally {
        CancelPendingForgeBind()
        SetTimer(AsyncVerifyNoReleaseInvoke, 0)
        DryRunOnStepFn := ""
        Vision_MockCaptureFn := ""
        TestOverrideNowTick := 0
        TestSimulateAltHeld := false
        TestSimulatePriorKey := ""

        Slots := saved.Slots, Orbs := saved.Orbs, MaxSlots := saved.MaxSlots
        UseRecordMode := saved.UseRecordMode, UseTurboFIFO := saved.UseTurboFIFO
        PreferredStance := saved.PreferredStance, ReOrderNoCD := saved.ReOrderNoCD
        InvokeCDMs := saved.InvokeCDMs, LastInvokeTick := saved.LastInvokeTick
        CurrentReleaseDelay := saved.CurrentReleaseDelay, CurrentSendMode := saved.CurrentSendMode, ShowTooltips := saved.ShowTooltips
        ChatMode := saved.ChatMode, ScriptPaused := saved.ScriptPaused, IsBusy := saved.IsBusy, ItemCaptureGen := saved.ItemCaptureGen
        SelfCastAlacrity := saved.SelfCastAlacrity, LastSelfAlacSlotTick := saved.LastSelfAlacSlotTick
        PortraitRelX := saved.PortraitRelX, PortraitRelY := saved.PortraitRelY
        ForgeGroup := saved.ForgeGroup, AllGroup := saved.AllGroup, ForgePostSelect := saved.ForgePostSelect
        CurrentForgeDelay := saved.CurrentForgeDelay
        LastForgeBindTick := saved.LastForgeBindTick, ForgeSummonTick := saved.ForgeSummonTick
        ForgeBindPending := saved.ForgeBindPending, SmartCheckReady := saved.SmartCheckReady
        LastRButtonTick := saved.LastRButtonTick, LastRButtonX := saved.LastRButtonX, LastRButtonY := saved.LastRButtonY
        LastGroupRecallKey := saved.LastGroupRecallKey, LastGroupRecallTick := saved.LastGroupRecallTick
        GroupRecallFailCooldownUntil := saved.GroupRecallFailCooldownUntil
        LastInvokerSeenTick := saved.LastInvokerSeenTick, LastInvokerAbsentTick := saved.LastInvokerAbsentTick
        LastOrbActivityTick := saved.LastOrbActivityTick, AsyncVerifyPending := saved.AsyncVerifyPending
        LCtrlTapOnly := saved.LCtrlTapOnly, LCtrlDownTick := saved.LCtrlDownTick, LCtrlTapClean := saved.LCtrlTapClean
        PendingSpell := saved.PendingSpell, PendingSpellDrainMaxMs := saved.PendingSpellDrainMaxMs, AbortAfterOrbs := saved.AbortAfterOrbs
        Vision_Enabled := saved.Vision_Enabled, Vision_AutoPassthrough := saved.Vision_AutoPassthrough
        Vision_Calib1 := saved.Vision_Calib1, Vision_Calib2 := saved.Vision_Calib2
        Vision_Calibrated := saved.Vision_Calibrated, Vision_Aligned := saved.Vision_Aligned
        Vision_Slot1RelX := saved.Vision_Slot1RelX, Vision_Slot1RelY := saved.Vision_Slot1RelY
        Vision_Slot2RelX := saved.Vision_Slot2RelX, Vision_Slot2RelY := saved.Vision_Slot2RelY
        Vision_InvokeRelX := saved.Vision_InvokeRelX, Vision_InvokeRelY := saved.Vision_InvokeRelY
        Vision_PrimarySlot := saved.Vision_PrimarySlot, Vision_InvokeCalibrated := saved.Vision_InvokeCalibrated
        Vision_Templates := saved.Vision_Templates, Vision_InvokeTemplate := saved.Vision_InvokeTemplate
        Vision_CompareCallCount := saved.Vision_CompareCallCount
        DryRunSilent := false
        try CtrlStance.Choose(StanceOrbToText(saved.PreferredStance))
    }

    elapsed := A_TickCount - tStart
    report .= "`r`n=== ИТОГО: пройдено " passed " из " total " (за " elapsed " мс) ===`r`n`r`n"
    if IsObject(CtrlTestLog)
        CtrlTestLog.Value := report CtrlTestLog.Value
    UpdateCalibrationLabels()
    UpdateStatus()
}

; === ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ===
ArrayContains(arr, val) {
    for item in arr {
        if (item = val)
            return true
    }
    return false
}

UpdateCalibrationLabels() {
    global CtrlPortraitInfo, PortraitRelX, PortraitRelY
    global CtrlSlot2Info, Slot2RelX, Slot2RelY, SmartCheckReady
    global CtrlVisionInfo, Vision_Templates, Vision_InvokeCalibrated

    CtrlPortraitInfo.Value := "F5: " Round(PortraitRelX * 100, 1) "% / " Round(PortraitRelY * 100, 1) "%"
    CtrlSlot2Info.Value := "F3: " Round(Slot2RelX * 100, 1) "%/" Round(Slot2RelY * 100, 1) "% | Smart: " (SmartCheckReady ? "ВКЛ" : "выкл")
    CtrlSlot2Info.Opt("c" (SmartCheckReady ? "10B981" : "94A3B8"))
    CtrlSlot2Info.Redraw()

    rTag := Vision_InvokeCalibrated ? "ОК" : "—"
    CtrlVisionInfo.Value := "Иконки: " Vision_Templates.Count "/10  |  R: " rTag
    CtrlVisionInfo.Opt("c" (Vision_Templates.Count = 10 ? "10B981" : "38BDF8"))
    CtrlVisionInfo.Redraw()
}

GetSpellLabel(gameKey) {
    global SpellNameByKey
    return SpellNameByKey.Has(gameKey) ? SpellNameByKey[gameKey] : StrUpper(gameKey)
}

FormatSlots() {
    global Slots
    if (Slots.Length = 0)
        return "[пусто]"
    out := ""
    for idx, k in Slots
        out .= (idx > 1 ? " | " : "") idx ": " GetSpellLabel(k)
    return out
}

FormatOrbs() {
    global Orbs
    out := ""
    Loop 3 {
        out .= "[" (A_Index <= Orbs.Length ? StrUpper(Orbs[A_Index]) : "-") "]"
    }
    return out
}

UpdateStatus() {
    global IsRunning, ScriptPaused, IgnoreWindowCheck, MaxSlots, InvokeCDMs, PreferredStance
    global ForgeGroup, AllGroup, CtrlStatus, CtrlHeaderBadge, CtrlHeaderBadgeBrd
    global Vision_Enabled, Vision_Calibrated, Vision_Templates

    admWarn := A_IsAdmin ? "" : " [НЕТ ПРАВ АДМИНА!]"
    fgTxt := ForgeGroup (AllGroup != "Выкл" ? "+" AllGroup : "")
    stTxt := StanceOrbToText(PreferredStance)
    visTxt := (Vision_Enabled && Vision_Calibrated && Vision_Templates.Count > 0) ? ("Vision:7x7") : "Слоты:память"

    if (!IsRunning) {
        CtrlStatus.Value := "Статус: Остановлен  |  " visTxt "  |  Стойка: " stTxt "  |  Форжи: " fgTxt admWarn
        CtrlHeaderBadge.Value := "●  ОСТАНОВЛЕН"
        CtrlHeaderBadge.Opt("Background1E293B c94A3B8")
        CtrlHeaderBadgeBrd.Opt("Background334155")
    } else if (ScriptPaused) {
        CtrlStatus.Value := "Статус: НА ПАУЗЕ (F12 — продолжить)" admWarn
        CtrlHeaderBadge.Value := "●  ПАУЗА (F12)"
        CtrlHeaderBadge.Opt("Background451A20 cFCA5A5")
        CtrlHeaderBadgeBrd.Opt("BackgroundEF4444")
    } else {
        winTxt := IgnoreWindowCheck ? "Везде" : "Warcraft III"
        cdTxt := (InvokeCDMs = 0) ? "выкл" : (InvokeCDMs // 1000) "с"
        CtrlStatus.Value := "Статус: Работает  |  " winTxt "  |  " visTxt "  |  Стойка: " stTxt "  |  КД: " cdTxt admWarn
        CtrlHeaderBadge.Value := "●  РАБОТАЕТ"
        CtrlHeaderBadge.Opt("Background064E3B c34D399")
        CtrlHeaderBadgeBrd.Opt("Background10B981")
    }
    CtrlHeaderBadgeBrd.Redraw()
    CtrlHeaderBadge.Redraw()
    UpdateTestMonitor()
}

ParseInt(val, defaultVal, minVal, maxVal) {
    try {
        n := Integer(Trim(val))
    } catch {
        n := defaultVal
    }
    return Max(minVal, Min(maxVal, n))
}

ParseFloat(val, defaultVal, minVal, maxVal) {
    try {
        n := Float(StrReplace(Trim(val), ",", "."))
    } catch {
        n := defaultVal
    }
    return Max(minVal, Min(maxVal, n))
}

ShowTip(text, duration := 1500) {
    global ShowTooltips, DryRunSilent
    if (!ShowTooltips || DryRunSilent)
        return
    ToolTip(text)
    SetTimer(HideTip, -duration)
}

HideTip() {
    ToolTip()
}
; === [КОНЕЦ ЧАСТИ 4/4 — MYKAELKEY 3.2] ===
