import QtQuick
import QtQuick.Controls as Controls
import Quickshell
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Model.js" as Model

Flickable {
  id: root

  property var service: null
  property string fontFamily: Style.font.family
  property real uiScale: 1
  signal scaleSaved(real scale)
  signal windowPreferencesSaved(bool alwaysPopout, string popoutMode)
  signal keyboardShortcutsSaved(var shortcuts)
  signal unifiedInboxPreferenceSaved(bool enabled)
  signal emojiSearchPreferenceSaved(bool keepPreviousEmojiSearchText)
  property int whatsappHistoryCacheMB: 128
  function fs(n) { return Math.max(12, Math.round(Number(n) * uiScale)) }

  function focusInitialControl() {
    if (sectionNav.count > 0 && sectionNav.itemAt(0)) sectionNav.itemAt(0).forceActiveFocus()
  }

  function isKeyboardEditing() {
    return keyboardSection.isKeyboardEditing() || tgIdField.activeFocus || tgHashField.activeFocus
  }

  function isCapturingShortcut() { return keyboardSection.captureActive }

  function leaveKeyboardEditor() {
    if (keyboardSection.captureActive) return keyboardSection.cancelRecording()
    if (keyboardSection.isKeyboardEditing() || tgIdField.activeFocus || tgHashField.activeFocus) {
      focusInitialControl()
      return true
    }
    return false
  }

  function readableInk(surface, preferred, minRatio) {
    return Model.readableInk(surface, preferred, minRatio)
  }

  readonly property color popupBg: Commons.Color.popups.background
  property color foreground: readableInk(popupBg, Commons.Color.popups.text, 7)
  readonly property color copyColor: readableInk(popupBg, Commons.Color.popups.text, 7)
  readonly property color mutedColor: readableInk(popupBg, Commons.Color.muted, 7)
  readonly property color accentColor: readableInk(popupBg, Commons.Color.accent, 4.5)
  readonly property color urgentColor: readableInk(popupBg, Commons.Color.urgent, 4.5)

  readonly property string siteUrl: "https://www.onelegdave.dev/"
  readonly property string repoUrl: "https://github.com/onelegdave/omachat"
  readonly property string issuesUrl: "https://github.com/onelegdave/omachat/issues"
  readonly property string githubProfileUrl: "https://github.com/onelegdave"
  readonly property string xProfileUrl: "https://x.com/OneLegDavePDX"
  readonly property string coffeeUrl: "https://buymeacoffee.com/onelegdave"

  property string statusText: ""
  property bool alwaysPopout: false
  property bool keepPreviousEmojiSearchText: false
  property string popoutMode: "floating"
  property string windowStatusText: ""
  property bool savingWindowPreferences: false
  property int windowRequestGeneration: 0
  property int preferenceRevision: 0
  property int emojiPreferenceGeneration: 0
  property int unifiedPreferenceGeneration: 0
  property int historyPreferenceGeneration: 0
  property bool savingHistoryPreference: false
  property bool savingEmojiSearchPreference: false
  property string emojiSearchPreferenceStatusText: ""
  property var keyboardShortcuts: ({})
  property bool unifiedInboxEnabled: false
  property bool savingUnifiedInboxPreference: false
  property string unifiedInboxPreferenceStatusText: ""

  property bool telegramConfigured: false
  property int telegramApiId: 0
  property string telegramIdDraft: ""
  property string telegramHashDraft: ""
  property string telegramStatusText: ""
  property bool savingTelegram: false

  property bool debugLogging: false
  property bool savingDebugLogging: false
  property int debugLoggingGeneration: 0
  property string debugLogPath: "~/.local/state/omachat/auth.log"
  property string debugStatusText: ""
  property bool debugStatusIsError: false
  property bool deleteDebugLogConfirmOpen: false
  property bool deletingDebugLog: false

  clip: true
  boundsBehavior: Flickable.StopAtBounds
  contentWidth: width
  contentHeight: col.implicitHeight + Style.space(32)
  Controls.ScrollBar.vertical: Controls.ScrollBar { policy: Controls.ScrollBar.AsNeeded }

  function showUpdates() { jumpTo(updatesSection) }
  function showNotifications() { jumpTo(notificationsSection) }

  function jumpTo(section) {
    contentY = Math.max(0, Math.min(section.y, contentHeight - height))
  }

  function load() {
    if (!service || service.connected === false || savingWindowPreferences || savingEmojiSearchPreference || savingUnifiedInboxPreference || savingHistoryPreference || savingDebugLogging) return
    var target = service
    var generation = ++windowRequestGeneration
    var revision = preferenceRevision
    service.call("config", null, function(ok, res) {
      if (root.service !== target || generation !== root.windowRequestGeneration || revision !== root.preferenceRevision || !ok || !res) return
      root.telegramConfigured = res.telegramConfigured === true
      root.telegramApiId = Number(res.telegramApiId) || 0
      var s = Number(res.uiScale)
      if (isFinite(s) && s > 0) root.uiScale = s
      root.alwaysPopout = res.alwaysPopout === true
      root.keepPreviousEmojiSearchText = res.keepPreviousEmojiSearchText === true
      root.whatsappHistoryCacheMB = Number(res.whatsappHistoryCacheMB) || 128
      root.popoutMode = res.popoutMode === "tiled" ? "tiled" : "floating"
      root.keyboardShortcuts = res.keyboardShortcuts || ({})
      root.unifiedInboxEnabled = res.unifiedInboxEnabled === true
      root.debugLogging = res.debugLogging === true
      if (typeof res.debugLogPath === "string" && res.debugLogPath !== "") root.debugLogPath = res.debugLogPath
    }, "gmessages")
  }

  function saveDebugLogging(enabled) {
    if (!service || service.connected === false || savingDebugLogging) return
    var target = service
    var generation = ++debugLoggingGeneration
    preferenceRevision++
    savingDebugLogging = true
    debugStatusText = ""
    debugStatusIsError = false
    service.call("setDebugLogging", {enabled: enabled === true}, function(ok, res) {
      if (root.service !== target || generation !== root.debugLoggingGeneration) return
      root.savingDebugLogging = false
      if (!ok || !res || typeof res.debugLogging !== "boolean") {
        root.debugStatusText = String(res || "Could not change sign-in diagnostics.")
        root.debugStatusIsError = true
        root.load()
        return
      }
      root.debugLogging = res.debugLogging === true
      if (typeof res.debugLogPath === "string" && res.debugLogPath !== "") root.debugLogPath = res.debugLogPath
    }, "gmessages")
  }

  function deleteDebugLog() {
    if (!service || service.connected === false || deletingDebugLog) return
    var target = service
    deleteDebugLogConfirmOpen = false
    deletingDebugLog = true
    debugStatusText = ""
    debugStatusIsError = false
    service.call("deleteDebugLog", null, function(ok, res) {
      if (root.service !== target) return
      root.deletingDebugLog = false
      if (!ok) {
        root.debugStatusText = String(res || "Could not delete the log.")
        root.debugStatusIsError = true
        return
      }
      root.debugStatusText = "Log deleted."
      root.debugStatusIsError = false
    }, "gmessages")
  }

  function saveUnifiedInboxPreference(enabled) {
    if (!service || service.connected === false || savingUnifiedInboxPreference) return
    var target = service
    var generation = ++unifiedPreferenceGeneration
    preferenceRevision++
    savingUnifiedInboxPreference = true
    unifiedInboxPreferenceStatusText = ""
    service.call("setUnifiedInboxPreference", {enabled: enabled === true}, function(ok, res) {
      if (root.service !== target || generation !== root.unifiedPreferenceGeneration) return
      root.savingUnifiedInboxPreference = false
      if (!ok || !res || typeof res.unifiedInboxEnabled !== "boolean") {
        root.unifiedInboxPreferenceStatusText = String(res || "Could not save unified inbox preference.")
        root.load()
        return
      }
      root.unifiedInboxEnabled = res.unifiedInboxEnabled === true
      root.unifiedInboxPreferenceSaved(root.unifiedInboxEnabled)
    }, "gmessages")
  }

  function saveHistoryPreference(size) {
    if (!service || service.connected === false || savingHistoryPreference || [64,128,256,512].indexOf(size) < 0) return
    var target = service
    var generation = ++historyPreferenceGeneration
    preferenceRevision++
    savingHistoryPreference = true
    statusText = ""
    service.call("setWhatsAppHistoryCache", {sizeMB: size}, function(ok, res) {
      if (root.service !== target || generation !== root.historyPreferenceGeneration) return
      root.savingHistoryPreference = false
      if (!ok || !res || [64,128,256,512].indexOf(Number(res.whatsappHistoryCacheMB)) < 0) {
        root.statusText = "Could not confirm the WhatsApp history cache size. Refresh Settings before retrying."
        root.load()
        return
      }
      root.whatsappHistoryCacheMB = Number(res.whatsappHistoryCacheMB)
    }, "gmessages")
  }

  function saveWindowPreferences(always, mode) {
    if (!service || service.connected === false || savingWindowPreferences) return
    if (mode !== "floating" && mode !== "tiled") return
    var target = service
    var generation = ++windowRequestGeneration
    preferenceRevision++
    savingWindowPreferences = true
    windowStatusText = ""
    service.call("setWindowPreferences", { alwaysPopout: always, popoutMode: mode }, function(ok, res) {
      if (root.service !== target || generation !== root.windowRequestGeneration) return
      root.savingWindowPreferences = false
      if (!ok) {
        root.windowStatusText = String(res)
        root.load()
        return
      }
      if (!res || typeof res.alwaysPopout !== "boolean"
          || (res.popoutMode !== "floating" && res.popoutMode !== "tiled")) {
        root.windowStatusText = "Window preferences could not be confirmed. Refresh Settings before retrying."
        return
      }
      root.alwaysPopout = res.alwaysPopout === true
      root.popoutMode = res && res.popoutMode === "tiled" ? "tiled" : "floating"
      root.windowPreferencesSaved(root.alwaysPopout, root.popoutMode)
    }, "gmessages")
  }

  function saveEmojiSearchPreference(keep) {
    if (!service || service.connected === false || savingEmojiSearchPreference) return
    var target = service
    var generation = ++emojiPreferenceGeneration
    preferenceRevision++
    savingEmojiSearchPreference = true
    emojiSearchPreferenceStatusText = ""
    service.call("setEmojiSearchPreference", { keepPreviousEmojiSearchText: keep }, function(ok, res) {
      if (root.service !== target || generation !== root.emojiPreferenceGeneration) return
      root.savingEmojiSearchPreference = false
      if (!ok || !res || typeof res.keepPreviousEmojiSearchText !== "boolean") {
        root.emojiSearchPreferenceStatusText = String(res)
        root.load()
        return
      }
      root.keepPreviousEmojiSearchText = res && res.keepPreviousEmojiSearchText === true
      root.emojiSearchPreferenceSaved(root.keepPreviousEmojiSearchText)
    }, "gmessages")
  }

  function saveTelegramCredentials() {
    if (!service) return
    var idStr = telegramIdDraft.trim()
    var hashStr = telegramHashDraft.trim()
    var idNum = parseInt(idStr, 10)
    if ((!idNum || isNaN(idNum) || idNum <= 0) && root.telegramConfigured && root.telegramApiId > 0 && idStr === "") {
      idNum = root.telegramApiId
    }
    if (!idNum || isNaN(idNum) || idNum <= 0) {
      root.telegramStatusText = "Error: api_id must be a positive integer."
      return
    }
    if (!hashStr && root.telegramConfigured) {
      // Keep existing hash
    } else if (hashStr.length !== 32 || !/^[0-9a-fA-F]{32}$/.test(hashStr)) {
      root.telegramStatusText = "Error: api_hash must be a 32-character hexadecimal string."
      return
    }
    savingTelegram = true
    telegramStatusText = ""
    service.call("setTelegramCredentials", { apiId: idNum, apiHash: hashStr }, function(ok, res) {
      root.savingTelegram = false
      if (!ok) {
        root.telegramStatusText = String(res)
        return
      }
      root.telegramConfigured = res && res.telegramConfigured === true
      root.telegramApiId = res && res.telegramApiId ? Number(res.telegramApiId) : idNum
      root.telegramIdDraft = ""
      root.telegramHashDraft = ""
      root.telegramStatusText = "Telegram API credentials saved."
    }, "telegram")
  }

  function clearTelegramCredentials() {
    if (!service) return
    savingTelegram = true
    telegramStatusText = ""
    service.call("setTelegramCredentials", { apiId: 0, apiHash: "" }, function(ok, res) {
      root.savingTelegram = false
      if (!ok) {
        root.telegramStatusText = String(res)
        return
      }
      root.telegramConfigured = false
      root.telegramApiId = 0
      root.telegramIdDraft = ""
      root.telegramHashDraft = ""
      root.telegramStatusText = "Telegram API credentials removed."
    }, "telegram")
  }


  function openUrl(url) {
    Util.execArgv(["xdg-open", url])
  }

  Component.onCompleted: load()
  function retireWindowRequests() {
    windowRequestGeneration++
    preferenceRevision++
    emojiPreferenceGeneration++; unifiedPreferenceGeneration++; historyPreferenceGeneration++; debugLoggingGeneration++
    savingEmojiSearchPreference = false; savingUnifiedInboxPreference = false; savingHistoryPreference = false; savingDebugLogging = false
    deleteDebugLogConfirmOpen = false; deletingDebugLog = false
    savingWindowPreferences = false
    windowStatusText = ""
  }
  onServiceChanged: { retireWindowRequests(); load() }
  Connections {
    target: root.service
    ignoreUnknownSignals: true
    function onConnectedChanged() { root.retireWindowRequests(); root.load() }
  }

  Column {
    id: col
    width: root.width
    spacing: Style.space(16)

    // Section 1: Header
    Column {
      width: parent.width
      spacing: Style.space(4)

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.Wrap
        text: "Settings"
        color: root.copyColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.heading)
        font.bold: true
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.Wrap
        text: "Preferences, dependency guidance, service documentation, and upstream attribution. Use the service tabs above to return to your conversations."
        color: root.mutedColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.body)
        lineHeight: 1.25
      }
    }

    Rectangle {
      width: parent.width
      height: 1
      color: Commons.Color.popups.border
    }

    Flow {
      width: parent.width
      spacing: Style.space(8)
      Repeater {
        id: sectionNav
        model: [
          {label:"Updates", section:updatesSection},
          {label:"Services", section:serviceChoices},
          {label:"Notifications", section:notificationsSection},
          {label:"Inbox", section:unifiedInboxSection},
          {label:"Appearance", section:windowSection},
          {label:"Keyboard", section:keyboardSection},
          {label:"Emoji picker", section:emojiPickerSection},
          {label:"Service guides", section:servicesSection},
          {label:"Tools", section:toolsSection},
          {label:"Telegram API", section:telegramSection},
          {label:"Debug", section:debugSection},
          {label:"Credits", section:creditsSection},
          {label:"About", section:aboutSection}
        ]
        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          required property var modelData
          text: modelData.label
          bordered: true
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.jumpTo(modelData.section)
        }
      }
    }

    UpdateSettings {
      id:updatesSection
      objectName:"updatesSection"
      width:parent.width
      service:root.service
      fontFamily:root.fontFamily
      uiScale:root.uiScale
      foreground:root.foreground
      mutedColor:root.mutedColor
    }

    ServiceOptions {
      id:serviceChoices
      width:parent.width
      service:root.service
      fontFamily:root.fontFamily
      uiScale:root.uiScale
    }

    Column {
      id: unifiedInboxSection
      objectName: "unifiedInboxSection"
      width: parent.width
      spacing: Style.space(8)
      Text {
        textFormat: Text.PlainText
        width: parent.width
        text: "Inbox"
        color: root.copyColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.body)
        font.bold: true
      }
      Item {
        id: unifiedInboxSwitch
        objectName: "unifiedInboxSwitch"
        width: parent.width
        implicitHeight: Math.max(unifiedInboxLabels.implicitHeight, unifiedInboxToggle.implicitHeight)
        enabled: !root.savingUnifiedInboxPreference
        activeFocusOnTab: true
        opacity: enabled ? 1 : 0.45
        Keys.onReturnPressed: root.saveUnifiedInboxPreference(!root.unifiedInboxEnabled)
        Keys.onEnterPressed: root.saveUnifiedInboxPreference(!root.unifiedInboxEnabled)
        Keys.onSpacePressed: root.saveUnifiedInboxPreference(!root.unifiedInboxEnabled)
        Column {
          id: unifiedInboxLabels
          anchors.left: parent.left
          anchors.right: unifiedInboxToggle.left
          anchors.rightMargin: Style.space(12)
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(2)
          Text {
            textFormat: Text.PlainText
            width: parent.width
            text: "Unified inbox"
            color: root.copyColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.body)
          }
          Text {
            textFormat: Text.PlainText
            width: parent.width
            wrapMode: Text.Wrap
            text: "Show all enabled services in one conversation list. Toggle with Ctrl+Shift+A."
            color: root.mutedColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.caption)
          }
        }
        ToggleSwitch {
          id: unifiedInboxToggle
          objectName: "unifiedInboxToggle"
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          checked: root.unifiedInboxEnabled
          busy: root.savingUnifiedInboxPreference
          interactive: unifiedInboxSwitch.enabled
          hasCursor: unifiedInboxSwitch.activeFocus
          foreground: root.foreground
          accent: root.accentColor
          onToggled: root.saveUnifiedInboxPreference(!root.unifiedInboxEnabled)
        }
      }
      Text {
        textFormat: Text.PlainText
        width: parent.width
        visible: root.unifiedInboxPreferenceStatusText !== ""
        wrapMode: Text.Wrap
        text: root.unifiedInboxPreferenceStatusText
        color: root.urgentColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.caption)
      }
    }

    KeyboardShortcutsView {
      id: keyboardSection
      objectName: "keyboardShortcutsSection"
      width: parent.width
      service: root.service
      overrides: root.keyboardShortcuts
      foreground: root.copyColor
      mutedColor: root.mutedColor
      accentColor: root.accentColor
      errorColor: root.urgentColor
      fontFamily: root.fontFamily
      fontSize: fs(Style.font.body)
      onSaved: function(shortcuts) {
        root.keyboardShortcuts = shortcuts
        root.keyboardShortcutsSaved(shortcuts)
      }
    }

    Column {
      id: emojiPickerSection
      objectName: "emojiPickerSection"
      width: parent.width
      spacing: Style.space(8)

      Text {
        textFormat: Text.PlainText
        width: parent.width
        text: "Emoji picker"
        color: root.copyColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.body)
        font.bold: true
      }

      Item {
        id: keepPreviousEmojiSearchTextSwitch
        objectName: "keepPreviousEmojiSearchTextSwitch"
        width: parent.width
        implicitHeight: Math.max(emojiSearchLabels.implicitHeight, emojiSearchToggle.implicitHeight)
        enabled: !root.savingEmojiSearchPreference
        activeFocusOnTab: true
        opacity: enabled ? 1 : 0.45
        Keys.onReturnPressed: root.saveEmojiSearchPreference(!root.keepPreviousEmojiSearchText)
        Keys.onEnterPressed: root.saveEmojiSearchPreference(!root.keepPreviousEmojiSearchText)
        Keys.onSpacePressed: root.saveEmojiSearchPreference(!root.keepPreviousEmojiSearchText)

        Column {
          id: emojiSearchLabels
          anchors.left: parent.left
          anchors.right: emojiSearchToggle.left
          anchors.rightMargin: Style.space(12)
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(2)

          Text {
            textFormat: Text.PlainText
            width: parent.width
            text: "Keep previous emoji search text"
            color: root.copyColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.body)
          }

          Text {
            textFormat: Text.PlainText
            width: parent.width
            wrapMode: Text.Wrap
            text: "Keep and reapply the last emoji search when opening the picker."
            color: root.mutedColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.caption)
          }
        }

        ToggleSwitch {
          id: emojiSearchToggle
          objectName: "keepPreviousEmojiSearchTextToggle"
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          checked: root.keepPreviousEmojiSearchText
          busy: root.savingEmojiSearchPreference
          interactive: keepPreviousEmojiSearchTextSwitch.enabled
          hasCursor: keepPreviousEmojiSearchTextSwitch.activeFocus
          foreground: root.foreground
          accent: root.accentColor
          onToggled: root.saveEmojiSearchPreference(!root.keepPreviousEmojiSearchText)
        }
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        visible: root.emojiSearchPreferenceStatusText !== ""
        wrapMode: Text.Wrap
        text: root.emojiSearchPreferenceStatusText
        color: root.urgentColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.caption)
      }
    }

    Column {
      id: windowSection
      width: parent.width
      spacing: Style.space(8)

      Text {
        textFormat: Text.PlainText
        width: parent.width
        text: "Opening behavior"
        color: root.copyColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.body)
        font.bold: true
      }

      Item {
        id: alwaysPopoutSwitch
        objectName: "alwaysPopoutSwitch"
        width: parent.width
        implicitHeight: Math.max(popoutLabels.implicitHeight, popoutToggle.implicitHeight)
        enabled: !root.savingWindowPreferences
        activeFocusOnTab: true
        opacity: enabled ? 1 : 0.45
        Keys.onReturnPressed: root.saveWindowPreferences(!root.alwaysPopout, root.popoutMode)
        Keys.onEnterPressed: root.saveWindowPreferences(!root.alwaysPopout, root.popoutMode)
        Keys.onSpacePressed: root.saveWindowPreferences(!root.alwaysPopout, root.popoutMode)

        Column {
          id: popoutLabels
          anchors.left: parent.left
          anchors.right: popoutToggle.left
          anchors.rightMargin: Style.space(12)
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(2)

          Text {
            textFormat: Text.PlainText
            width: parent.width
            text: "Always open popped out"
            color: root.copyColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.body)
          }

          Text {
            textFormat: Text.PlainText
            width: parent.width
            wrapMode: Text.Wrap
            text: "Open OmaChat from the bar in its standalone window."
            color: root.mutedColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.caption)
          }
        }

        ToggleSwitch {
          id: popoutToggle
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          checked: root.alwaysPopout
          busy: root.savingWindowPreferences
          interactive: alwaysPopoutSwitch.enabled
          hasCursor: alwaysPopoutSwitch.activeFocus
          foreground: root.foreground
          accent: root.accentColor
          onToggled: root.saveWindowPreferences(!root.alwaysPopout, root.popoutMode)
        }
      }

      Column {
        width: parent.width
        visible: root.alwaysPopout
        spacing: Style.space(6)

        Text {
          textFormat: Text.PlainText
          width: parent.width
          text: "Pop-out layout"
          color: root.copyColor
          font.family: root.fontFamily
          font.pixelSize: fs(Style.font.bodySmall)
          font.bold: true
        }

        ChoiceGroup {
          objectName: "defaultPopoutMode"
          width: parent.width
          options: [
            { value: "floating", label: "Floating" },
            { value: "tiled", label: "Tiled" }
          ]
          value: root.popoutMode
          foreground: root.foreground
          background: root.popupBg
          accent: root.accentColor
          fontFamily: root.fontFamily
          fontSize: fs(Style.font.body)
          focusable: true
          enabled: !root.savingWindowPreferences
          onChanged: function(v) { root.saveWindowPreferences(true, v) }
        }
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        visible: root.windowStatusText !== ""
        wrapMode: Text.Wrap
        text: root.windowStatusText
        color: root.urgentColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.caption)
      }
    }

    Rectangle {
      width: parent.width
      height: 1
      color: Commons.Color.popups.border
    }

    // Section 2: Interface Scale
    Column {
      id: appearanceSection
      width: parent.width
      spacing: Style.space(8)

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.Wrap
        text: "Text size"
        color: root.copyColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.body)
        font.bold: true
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.Wrap
        text: "Choose a comfortable reading size. Setup instructions wrap and scroll at every size."
        color: root.mutedColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.body)
      }

      ChoiceGroup {
        width: parent.width
        options: [
          { value: "0.85", label: "Small" },
          { value: "1", label: "Default" },
          { value: "1.15", label: "Large" },
          { value: "1.3", label: "Extra Large" }
        ]
        value: {
          var s = Number(root.uiScale).toFixed(2)
          if (s === "0.85") return "0.85"
          if (s === "1.15") return "1.15"
          if (s === "1.30" || s === "1.3") return "1.3"
          return "1"
        }
        foreground: root.foreground
        background: Commons.Color.popups.background
        accent: root.accentColor
        fontFamily: root.fontFamily
        fontSize: fs(Style.font.body)
        focusable: true
        onChanged: function(v) {
          var n = Number(v)
          if (!isFinite(n) || !root.service) return
          root.service.call("setUiScale", { scale: n }, function(ok, res) {
            if (!ok) {
              root.statusText = String(res)
              return
            }
            var s = res && res.uiScale ? Number(res.uiScale) : n
            root.uiScale = s
            root.scaleSaved(s)
          }, "gmessages")
        }
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        visible: root.statusText !== ""
        wrapMode: Text.Wrap
        text: root.statusText
        color: root.statusText.indexOf("fail") >= 0 || root.statusText.indexOf("error") >= 0
          ? root.urgentColor : root.accentColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.body)
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.Wrap
        text: "WhatsApp history cache"
        color: root.copyColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.body)
        font.bold: true
      }

      ChoiceGroup {
        width: parent.width
        options: [
          { value: "64", label: "64 MB" },
          { value: "128", label: "128 MB" },
          { value: "256", label: "256 MB" },
          { value: "512", label: "512 MB" }
        ]
        value: String(root.whatsappHistoryCacheMB || 128)
        foreground: root.foreground
        background: Commons.Color.popups.background
        accent: root.accentColor
        fontFamily: root.fontFamily
        fontSize: fs(Style.font.body)
        focusable: true
        enabled: !root.savingHistoryPreference
        onChanged: function(v) { root.saveHistoryPreference(Number(v)) }
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.Wrap
        text: "Older cached messages are removed automatically when space is needed. This does not delete messages from WhatsApp. Photos and videos use the separate media cache."
        color: root.mutedColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.body)
      }
    }

    Rectangle {
      width: parent.width
      height: 1
      color: Commons.Color.popups.border
    }

    NotificationSettings {
      id: notificationsSection
      width: parent.width
      service: root.service
      fontFamily: root.fontFamily
      uiScale: root.uiScale
      foreground: root.copyColor
    }

    // Section 3: Dependencies and User Choice
    Column {
      id: toolsSection
      width: parent.width
      spacing: Style.space(10)

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.Wrap
        text: "Dependencies and User Choice"
        color: root.copyColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.heading)
        font.bold: true
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.Wrap
        text: "OmaChat never installs packages automatically. Check the tools below, review their source, and choose Install only for tools you want. The terminal asks for confirmation before invoking the package manager; the package manager asks again before making changes. Accounts and API credentials remain your choice."
        color: root.copyColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.body)
        lineHeight: 1.25
      }

      DependencyChecklist {
        width: parent.width
        fontFamily: root.fontFamily
        copyColor: root.copyColor
        mutedColor: root.mutedColor
        accentColor: root.accentColor
        urgentColor: root.urgentColor
        foreground: root.foreground
        fs: root.fs
        openUrl: root.openUrl
      }
    }

    Rectangle {
      width: parent.width
      height: 1
      color: Commons.Color.popups.border
    }

    // Section 4: Service Guides
    Column {
      id: servicesSection
      width: parent.width
      spacing: Style.space(12)

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.Wrap
        text: "Service Guides"
        color: root.copyColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.heading)
        font.bold: true
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.Wrap
        text: "OmaChat supports Google Messages, WhatsApp, Telegram, and Messenger with separate credentials, caches, and drafts in one shared helper. Choose enabled services in Settings. Previously paired, enabled services reconnect automatically. Service separation is not a security sandbox."
        color: root.copyColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.body)
        lineHeight: 1.25
      }

      Column {
        width: parent.width
        spacing: Style.space(6)
        Text {
          textFormat: Text.PlainText
          width: parent.width
          wrapMode: Text.Wrap
          text: "Google Messages"
          color: root.copyColor
          font.family: root.fontFamily
          font.pixelSize: fs(Style.font.body)
          font.bold: true
        }
        Text {
          textFormat: Text.PlainText
          width: parent.width
          wrapMode: Text.Wrap
          text: "• Setup: Open Messages for web (messages.google.com/web) in your Chromium browser and sign in. Unlock your desktop keyring, select Pair with Google in OmaChat, and confirm the matching emoji on your phone. Keep your Android phone online.\n• Features: 50-conversation inbox, older history paging, text, photos, captions, reactions, local GIF files, inline GIF playback, and voice notes (with ffmpeg/ffplay).\n• Limitations: Calling is unavailable. The QR pairing fallback only works with older Messages builds that include an in-app scanner; standard camera apps will not pair."
          color: root.mutedColor
          font.family: root.fontFamily
          font.pixelSize: fs(Style.font.body)
          lineHeight: 1.25
        }
      }

      Column {
        width: parent.width
        spacing: Style.space(6)
        Text {
          textFormat: Text.PlainText
          width: parent.width
          wrapMode: Text.Wrap
          text: "WhatsApp"
          color: root.copyColor
          font.family: root.fontFamily
          font.pixelSize: fs(Style.font.body)
          font.bold: true
        }
        Text {
          textFormat: Text.PlainText
          width: parent.width
          wrapMode: Text.Wrap
          text: "• Setup: Select WhatsApp in OmaChat, choose Use a QR code, open WhatsApp on your phone > Linked devices > Link a device, and scan the displayed QR code. Keep your phone online during linking and initial sync.\n• Features: Real-time conversation sync with saved contact names, text, photos, captions, reactions, M4A audio clips (with ffmpeg/ffplay), local GIF files (with ffmpeg), retryable media downloads, and incoming static WebP stickers.\n• Limitations: History reflects initial phone sync and live messages; additional history cannot be requested from the phone, but cached history can be paged. Ephemeral and view-once media are intentionally not saved or reopened. Audio uses standard clips rather than native PTT to avoid the linked-device iPhone playback failure. Calling is currently unavailable."
          color: root.mutedColor
          font.family: root.fontFamily
          font.pixelSize: fs(Style.font.body)
          lineHeight: 1.25
        }
      }

      Column {
        width: parent.width
        spacing: Style.space(6)
        Text {
          textFormat: Text.PlainText
          width: parent.width
          wrapMode: Text.Wrap
          text: "Telegram"
          color: root.copyColor
          font.family: root.fontFamily
          font.pixelSize: fs(Style.font.body)
          font.bold: true
        }
        Text {
          textFormat: Text.PlainText
          width: parent.width
          wrapMode: Text.Wrap
          text: "• Setup: Obtain your api_id and api_hash from my.telegram.org. These are application credentials, not your Telegram login password.\n1. Configure credentials directly in Settings > Telegram API credentials below, or in a terminal run:\npython3 ~/.config/omarchy/plugins/onelegdave.omachat/scripts/configure-telegram.py\n2. In OmaChat, select Telegram > Pair with Telegram. On your phone, open Telegram > Settings > Devices > Link Desktop Device and scan the QR code. Saving credentials alone does not pair your account.\n• Features: Dialog synchronization, older history paging, text, photos, captions, static WebP stickers, mark-as-read, standard emoji reactions (when allowed by the chat), and voice notes (with ffmpeg/ffplay).\n• Limitations: GIF sending, animated TGS and video stickers, and calling are unsupported. Self-destructing/TTL media is not saved."
          color: root.mutedColor
          font.family: root.fontFamily
          font.pixelSize: fs(Style.font.body)
          lineHeight: 1.25
        }
      }

      Column {
        width: parent.width
        spacing: Style.space(6)
        Text {
          textFormat: Text.PlainText
          width: parent.width
          wrapMode: Text.Wrap
          text: "Messenger"
          color: root.copyColor
          font.family: root.fontFamily
          font.pixelSize: fs(Style.font.body)
          font.bold: true
        }
        Text {
          textFormat: Text.PlainText
          width: parent.width
          wrapMode: Text.Wrap
          text: "• Setup: Sign in to facebook.com or messenger.com in Chrome, Chromium, or Brave, unlock the desktop keyring, then select Pair from browser in the Messenger tab. Pairing copies only the required session cookies into Messenger's private session store.\n• Features: Encrypted personal and group conversations, recent history, text, image and file sending, mark-as-read, reactions, and voice notes (with ffmpeg/ffplay).\n• Limitations: Older encrypted history may be unavailable even when recent chats work. Meta does not provide a personal-inbox API, so this uses an unofficial protocol client that may break or require re-pairing when Meta changes its service. Calling is unavailable."
          color: root.mutedColor
          font.family: root.fontFamily
          font.pixelSize: fs(Style.font.body)
          lineHeight: 1.25
        }
      }
    }

    Rectangle {
      width: parent.width
      height: 1
      color: Commons.Color.popups.border
    }

    // Section 5: Telegram API Credentials
    Column {
      id: telegramSection
      objectName: "telegramSection"
      width: parent.width
      spacing: Style.space(10)

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.Wrap
        text: "Telegram API credentials"
        color: root.copyColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.heading)
        font.bold: true
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.Wrap
        text: root.telegramConfigured
          ? "Telegram API credentials are configured (API ID: " + root.telegramApiId + "). Enter replacement values below to update them, or choose Delete credentials to remove them."
          : "Telegram requires your own application credentials from my.telegram.org. Enter your api_id and api_hash below. OmaChat stores them in your private local configuration, does not display the saved api_hash, and uses them only to connect directly to Telegram."
        color: root.copyColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.body)
        lineHeight: 1.25
      }

      Column {
        width: parent.width
        spacing: Style.space(4)

        Text {
          textFormat: Text.PlainText
          width: parent.width
          wrapMode: Text.Wrap
          text: "1. Open my.telegram.org and sign in with your phone number."
          color: root.mutedColor
          font.family: root.fontFamily
          font.pixelSize: fs(Style.font.body)
        }
        Text {
          textFormat: Text.PlainText
          width: parent.width
          wrapMode: Text.Wrap
          text: "2. Choose API development tools to create or view your application."
          color: root.mutedColor
          font.family: root.fontFamily
          font.pixelSize: fs(Style.font.body)
        }
        Text {
          textFormat: Text.PlainText
          width: parent.width
          wrapMode: Text.Wrap
          text: "3. Copy your numeric api_id and 32-character api_hash, paste them below, and select Save. After saving, select Pair with Telegram on the Telegram tab."
          color: root.mutedColor
          font.family: root.fontFamily
          font.pixelSize: fs(Style.font.body)
        }
      }

      Button {
        focusable: true
        Accessible.role: Accessible.Button
        Accessible.name: text
        text: "Open my.telegram.org"
        bordered: true
        foreground: root.foreground
        fontFamily: root.fontFamily
        onClicked: root.openUrl("https://my.telegram.org")
      }

      Column {
        width: parent.width
        spacing: Style.space(8)

        Column {
          width: parent.width
          spacing: Style.space(4)

          Text {
            textFormat: Text.PlainText
            width: parent.width
            wrapMode: Text.Wrap
            text: "Telegram api_id (numeric)"
            color: root.copyColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.body)
          }

          SafeTextField {
            id: tgIdField
            maximumLength: 10
            pasteAllowed: !root.savingTelegram
            objectName: "telegramApiIdField"
            width: parent.width
            placeholderText: root.telegramConfigured ? ("Configured API ID: " + root.telegramApiId) : "Enter numeric api_id (e.g. 1234567)"
            placeholderTextColor: root.mutedColor
            font.pixelSize: fs(Style.font.body)
            foreground: root.foreground
            text: root.telegramIdDraft
            inputMethodHints: Qt.ImhDigitsOnly
            onTextChanged: root.telegramIdDraft = text
          }
        }

        Column {
          width: parent.width
          spacing: Style.space(4)

          Text {
            textFormat: Text.PlainText
            width: parent.width
            wrapMode: Text.Wrap
            text: "Telegram api_hash (32-character hexadecimal string)"
            color: root.copyColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.body)
          }

          SafePasswordField {
            id: tgHashField
            maximumLength: 32
            pasteAllowed: !root.savingTelegram
            objectName: "telegramApiHashField"
            width: parent.width
            placeholderText: root.telegramConfigured ? "Replacement api_hash (leave blank to keep current)" : "Enter 32-character hex api_hash"
            placeholderTextColor: root.mutedColor
            font.pixelSize: fs(Style.font.body)
            foreground: root.foreground
            text: root.telegramHashDraft
            onTextChanged: root.telegramHashDraft = text
            onAccepted: root.saveTelegramCredentials()
          }
        }

        Flow {
          width: parent.width
          spacing: Style.space(8)

          Button {
            focusable: true
            Accessible.role: Accessible.Button
            Accessible.name: text
            id: saveTgBtn
            objectName: "saveTelegramBtn"
            text: root.savingTelegram ? "Saving..." : "Save Telegram credentials"
            bordered: true
            enabled: !root.savingTelegram && (root.telegramIdDraft.trim() !== "" || root.telegramHashDraft.trim() !== "")
            foreground: root.foreground
            fontFamily: root.fontFamily
            onClicked: root.saveTelegramCredentials()
          }

          Button {
            focusable: true
            Accessible.role: Accessible.Button
            Accessible.name: text
            id: deleteTgBtn
            objectName: "deleteTelegramBtn"
            visible: root.telegramConfigured
            text: "Delete credentials"
            foreground: root.urgentColor
            fontFamily: root.fontFamily
            onClicked: root.clearTelegramCredentials()
          }
        }

        Text {
          objectName: "telegramStatusText"
          textFormat: Text.PlainText
          width: parent.width
          visible: root.telegramStatusText !== ""
          wrapMode: Text.Wrap
          text: root.telegramStatusText
          color: root.telegramStatusText.indexOf("Error") >= 0 || root.telegramStatusText.indexOf("fail") >= 0 || root.telegramStatusText.indexOf("error") >= 0
            ? root.urgentColor : root.accentColor
          font.family: root.fontFamily
          font.pixelSize: fs(Style.font.body)
        }
      }
    }

    Rectangle {
      width: parent.width
      height: 1
      color: Commons.Color.popups.border
    }


    // Section 5b: Debug
    Column {
      id: debugSection
      objectName: "debugSection"
      width: parent.width
      spacing: Style.space(10)

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.Wrap
        text: "Debug"
        color: root.copyColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.heading)
        font.bold: true
      }

      Item {
        id: debugLoggingSwitch
        objectName: "debugLoggingSwitch"
        width: parent.width
        implicitHeight: Math.max(debugLoggingLabels.implicitHeight, debugLoggingToggle.implicitHeight)
        enabled: !root.savingDebugLogging
        activeFocusOnTab: true
        opacity: enabled ? 1 : 0.45
        Accessible.role: Accessible.CheckBox
        Accessible.name: "Sign-in diagnostics"
        Accessible.checked: root.debugLogging
        Keys.onReturnPressed: root.saveDebugLogging(!root.debugLogging)
        Keys.onEnterPressed: root.saveDebugLogging(!root.debugLogging)
        Keys.onSpacePressed: root.saveDebugLogging(!root.debugLogging)
        Column {
          id: debugLoggingLabels
          anchors.left: parent.left
          anchors.right: debugLoggingToggle.left
          anchors.rightMargin: Style.space(12)
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(2)
          Text {
            textFormat: Text.PlainText
            width: parent.width
            text: "Sign-in diagnostics"
            color: root.copyColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.body)
            font.bold: true
          }
          Text {
            textFormat: Text.PlainText
            width: parent.width
            wrapMode: Text.Wrap
            text: root.debugLogging ? "On. OmaChat is keeping a Google Messages sign-in log." : "Off. Nothing is being logged."
            color: root.mutedColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.caption)
          }
        }
        ToggleSwitch {
          id: debugLoggingToggle
          objectName: "debugLoggingToggle"
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          checked: root.debugLogging
          busy: root.savingDebugLogging
          interactive: debugLoggingSwitch.enabled
          hasCursor: debugLoggingSwitch.activeFocus
          foreground: root.foreground
          accent: root.accentColor
          onToggled: root.saveDebugLogging(!root.debugLogging)
        }
      }

      Repeater {
        model: [
          {heading: false, text: "Turn this on if Google Messages keeps asking you to pair again. While it's on, OmaChat keeps a log of Google Messages sign-in activity on this computer, so the cause can be found and fixed. It covers Google Messages only, and it's off unless you turn it on."},
          {heading: true, text: "What it records"},
          {heading: false, text: "• When Google rejects a sign-in or request: the time, which part of OmaChat was affected, the error message, the HTTP status, and the size and type of Google's response. Google's full response is not saved.\n• When OmaChat reads Google sign-in cookies from your browser: the browser profile name, and whether it worked.\n• Which Google sign-in cookies changed and when, both in OmaChat and in your browser. It records short fingerprints, not the cookies. A fingerprint is a one-way scramble: it shows when a cookie changes, but the cookie can't be recovered from it.\n• Connection and pairing changes, such as connecting, disconnected or needing to pair again, with the status messages OmaChat shows.\n• Some file locations, which include your user name."},
          {heading: true, text: "It also watches your browser"},
          {heading: false, text: "While this is on and Google Messages is paired, OmaChat checks your selected browser profile every few minutes to see when Google renewed your sign-in cookies. It reads only their dates, sizes and scrambled fingerprints. It doesn't unlock your keyring, doesn't decrypt anything, and doesn't use what it reads."},
          {heading: true, text: "What it never records"},
          {heading: false, text: "Your messages, contacts, phone numbers, passwords, or the cookies themselves."},
          {heading: true, text: "Where it's kept"},
          {heading: false, text: "In the log file shown below. Only your user account can open it, though programs running as you, and the system administrator, can too. It is limited to about 2 MB and replaces its oldest entries as it grows."},
          {heading: true, text: "Before sharing it"},
          {heading: false, text: "The log doesn't save Google's full responses, but error and status messages, browser profile names and file locations can still be personal. Read the log before posting it anywhere public."},
          {heading: false, text: "Turning this off stops logging immediately. Your existing log stays until you choose Delete log."}
        ]
        Text {
          required property var modelData
          textFormat: Text.PlainText
          width: debugSection.width
          wrapMode: Text.Wrap
          text: modelData.text
          color: root.copyColor
          font.family: root.fontFamily
          font.pixelSize: fs(Style.font.body)
          font.bold: modelData.heading === true
          lineHeight: modelData.heading === true ? 1 : 1.25
        }
      }

      Text {
        objectName: "debugLogPath"
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.WrapAnywhere
        text: "Log file: " + root.debugLogPath
        color: root.mutedColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.caption)
      }

      Flow {
        width: parent.width
        spacing: Style.space(8)

        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          objectName: "deleteDebugLogBtn"
          visible: !root.deleteDebugLogConfirmOpen
          enabled: !root.deletingDebugLog
          text: root.deletingDebugLog ? "Deleting..." : "Delete log"
          bordered: true
          foreground: root.urgentColor
          fontFamily: root.fontFamily
          onClicked: { root.debugStatusText = ""; root.deleteDebugLogConfirmOpen = true }
        }

        Text {
          objectName: "deleteDebugLogPrompt"
          visible: root.deleteDebugLogConfirmOpen
          textFormat: Text.PlainText
          text: "Delete the sign-in log? This can't be undone."
          color: root.copyColor
          font.family: root.fontFamily
          font.pixelSize: fs(Style.font.body)
        }

        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          objectName: "confirmDeleteDebugLogBtn"
          visible: root.deleteDebugLogConfirmOpen
          text: "Delete"
          bordered: true
          foreground: root.urgentColor
          fontFamily: root.fontFamily
          onClicked: root.deleteDebugLog()
        }

        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          objectName: "cancelDeleteDebugLogBtn"
          visible: root.deleteDebugLogConfirmOpen
          text: "Cancel"
          bordered: true
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.deleteDebugLogConfirmOpen = false
        }
      }

      Text {
        objectName: "debugStatusText"
        textFormat: Text.PlainText
        width: parent.width
        visible: root.debugStatusText !== ""
        wrapMode: Text.Wrap
        text: root.debugStatusText
        color: root.debugStatusIsError ? root.urgentColor : root.accentColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.body)
      }
    }

    Rectangle {
      width: parent.width
      height: 1
      color: Commons.Color.popups.border
    }

    // Section 6: Upstream Credits and Honest Attribution
    Column {
      id: creditsSection
      objectName: "creditsSection"
      width: parent.width
      spacing: Style.space(10)

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.Wrap
        text: "Contributors, Upstream Credits, and Licenses"
        color: root.copyColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.heading)
        font.bold: true
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.Wrap
        text: "OmaChat v0.4.3 and later is AGPL-3.0-or-later. Earlier releases and Marc Ford's adapted code retain their MIT grants. Included third-party code retains its own terms, including AGPL terms for libgm and mautrix-meta and the MPL-2.0 license for whatsmeow."
        color: root.copyColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.body)
        lineHeight: 1.25
      }

      Column {
        width: parent.width
        spacing: Style.space(8)

        Text {
          textFormat: Text.PlainText
          width: parent.width
          wrapMode: Text.Wrap
          text: "Community Contributors"
          color: root.copyColor
          font.family: root.fontFamily
          font.pixelSize: fs(Style.font.body)
          font.bold: true
        }
        Text {
          textFormat: Text.PlainText
          width: parent.width
          wrapMode: Text.Wrap
          text: "Andrew Birklid (@tumbleweedlabs): unread and Messenger read-state fixes, Git-independent builds, and automatic pop-out. Alex Vlissidis (@alexvlis): chat restoration, sidebar controls, notifications, and Telegram photos. Matthias MB (@Hizoul): keyboard navigation, offline emoji search, WhatsApp history/photos, and the optional unified inbox. @ozz1ee-dev: detailed build-loop reproduction. HANCORE-linux: native clipboard safety report during Marketplace review. @mollymillions2035: Google account pairing fix, pop-out reopen fix, and native test fixes. @BZachHuff and @jotapesse: Google Messages and Telegram sign-in reports. Original authorship and upstream notices are preserved; see All credits and licenses for PR links and review status."
          color: root.mutedColor
          font.family: root.fontFamily
          font.pixelSize: fs(Style.font.body)
          lineHeight: 1.25
        }

        Column {
          width: parent.width
          spacing: Style.space(2)
          Text {
            textFormat: Text.PlainText
            width: parent.width
            wrapMode: Text.Wrap
            text: "Daemon Architecture"
            color: root.copyColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.body)
            font.bold: true
          }
          Text {
            textFormat: Text.PlainText
            width: parent.width
            wrapMode: Text.Wrap
            text: "Helper architecture adapted from Marc Ford's gmessages-omarchy-plugin (MIT)."
            color: root.mutedColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.body)
          }
        }

        Column {
          width: parent.width
          spacing: Style.space(2)
          Text {
            textFormat: Text.PlainText
            width: parent.width
            wrapMode: Text.Wrap
            text: "Google Messages"
            color: root.copyColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.body)
            font.bold: true
          }
          Text {
            textFormat: Text.PlainText
            width: parent.width
            wrapMode: Text.Wrap
            text: "Google Messages uses the mautrix project's libgm client. Its AGPL license and upstream exception notices remain in vendor/go.mau.fi/mautrix-gmessages/."
            color: root.mutedColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.body)
          }
        }

        Column {
          width: parent.width
          spacing: Style.space(2)
          Text {
            textFormat: Text.PlainText
            width: parent.width
            wrapMode: Text.Wrap
            text: "WhatsApp"
            color: root.copyColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.body)
            font.bold: true
          }
          Text {
            textFormat: Text.PlainText
            width: parent.width
            wrapMode: Text.Wrap
            text: "WhatsApp support vendors whatsmeow (go.mau.fi/whatsmeow) under the Mozilla Public License 2.0 (MPL-2.0). WhatsApp session database uses go-sqlite3 (MIT) via CGO."
            color: root.mutedColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.body)
          }
        }

        Column {
          width: parent.width
          spacing: Style.space(2)
          Text {
            textFormat: Text.PlainText
            width: parent.width
            wrapMode: Text.Wrap
            text: "Telegram"
            color: root.copyColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.body)
            font.bold: true
          }
          Text {
            textFormat: Text.PlainText
            width: parent.width
            wrapMode: Text.Wrap
            text: "Telegram uses gotd/td (MIT, Aleksandr Razumov and contributors). Its dependencies retain their own license notices."
            color: root.mutedColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.body)
          }
        }

        Column {
          width: parent.width
          spacing: Style.space(2)
          Text {
            textFormat: Text.PlainText
            width: parent.width
            wrapMode: Text.Wrap
            text: "Messenger"
            color: root.copyColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.body)
            font.bold: true
          }
          Text {
            textFormat: Text.PlainText
            width: parent.width
            wrapMode: Text.Wrap
            text: "Messenger support vendors go.mau.fi/mautrix-meta under the GNU AGPL version 3. Upstream copyright and exceptions are retained in the vendor directory."
            color: root.mutedColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.body)
          }
        }

        Column {
          width: parent.width
          spacing: Style.space(2)
          Text {
            textFormat: Text.PlainText
            width: parent.width
            wrapMode: Text.Wrap
            text: "Signal"
            color: root.copyColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.body)
            font.bold: true
          }
          Text {
            textFormat: Text.PlainText
            width: parent.width
            wrapMode: Text.Wrap
            text: "Experimental Signal support invokes the separately installed signal-cli project (GPL-3.0) over JSON-RPC. It is not bundled with OmaChat and is not an official Signal client."
            color: root.mutedColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.body)
          }
        }

        Column {
          width: parent.width
          spacing: Style.space(2)
          Text {
            textFormat: Text.PlainText
            width: parent.width
            wrapMode: Text.Wrap
            text: "Desktop Environment"
            color: root.copyColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.body)
            font.bold: true
          }
          Text {
            textFormat: Text.PlainText
            width: parent.width
            wrapMode: Text.Wrap
            text: "Native Omarchy desktop plugin kit and Quickshell QtQuick components."
            color: root.mutedColor
            font.family: root.fontFamily
            font.pixelSize: fs(Style.font.body)
          }
        }
      }

      Flow {
        width: parent.width
        spacing: Style.space(8)
        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          text: "Marc Ford"
          bordered: true
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.openUrl("https://github.com/MarcFord/gmessages-omarchy-plugin")
        }
        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          text: "mautrix"
          bordered: true
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.openUrl("https://github.com/mautrix/gmessages")
        }
        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          text: "mautrix-meta"
          bordered: true
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.openUrl("https://github.com/mautrix/meta")
        }
        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          text: "whatsmeow"
          bordered: true
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.openUrl("https://github.com/tulir/whatsmeow")
        }
        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          text: "gotd/td"
          bordered: true
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.openUrl("https://github.com/gotd/td")
        }
        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          text: "Omarchy"
          bordered: true
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.openUrl("https://omarchy.org/")
        }
        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          text: "All credits and licenses"
          bordered: true
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.openUrl(root.repoUrl + "/blob/main/CREDITS.md")
        }
      }
    }

    Rectangle {
      width: parent.width
      height: 1
      color: Commons.Color.popups.border
    }

    // Section 7: About and Maintenance
    Column {
      id: aboutSection
      width: parent.width
      spacing: Style.space(10)

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.Wrap
        text: "About OmaChat"
        color: root.copyColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.heading)
        font.bold: true
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.Wrap
        text: "OmaChat (onelegdave.omachat) is a Native Omarchy Plugin providing unified messaging across Google Messages, WhatsApp, Telegram, and Messenger. Created and maintained by OneLegDave, with AI assistance from Codex."
        color: root.copyColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.body)
        lineHeight: 1.25
      }

      Flow {
        width: parent.width
        spacing: Style.space(8)
        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          text: "onelegdave.dev"
          bordered: true
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.openUrl(root.siteUrl)
        }
        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          text: "GitHub"
          bordered: true
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.openUrl(root.githubProfileUrl)
        }
        Button {
          visible: root.xProfileUrl.length > 0
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          text: "X"
          bordered: true
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.openUrl(root.xProfileUrl)
        }
        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          text: "OmaChat"
          bordered: true
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.openUrl(root.repoUrl)
        }
        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          text: "OmaDroid"
          bordered: true
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.openUrl("https://github.com/onelegdave/omadroid")
        }
        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          text: "System QuikView"
          bordered: true
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.openUrl("https://github.com/onelegdave/system-quikview")
        }
      }

      Column {
        width: parent.width
        visible: root.coffeeUrl.length > 0
        spacing: Style.space(8)

        Text {
          textFormat: Text.PlainText
          width: parent.width
          wrapMode: Text.Wrap
          text: "I build OmaChat as a free, open-source project. Support is entirely optional and never required to use any feature."
          color: root.mutedColor
          font.family: root.fontFamily
          font.pixelSize: fs(Style.font.body)
          lineHeight: 1.25
        }

        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          text: "Buy Me a Coffee"
          bordered: true
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.openUrl(root.coffeeUrl)
        }
      }
    }

    Rectangle {
      width: parent.width
      height: 1
      color: Commons.Color.popups.border
    }

    // Section 8: Feedback and Bug Reports
    Column {
      width: parent.width
      spacing: Style.space(10)

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.Wrap
        text: "Feedback and Bug Reports"
        color: root.copyColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.heading)
        font.bold: true
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.Wrap
        text: "Report issues or submit pull requests on GitHub. Please include your Omarchy version, desktop environment, and helper status."
        color: root.copyColor
        font.family: root.fontFamily
        font.pixelSize: fs(Style.font.body)
        lineHeight: 1.25
      }

      Row {
        spacing: Style.space(8)
        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          text: "Report an issue"
          bordered: true
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.openUrl(root.issuesUrl)
        }
        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          text: "GitHub repository"
          bordered: true
          foreground: root.foreground
          fontFamily: root.fontFamily
          onClicked: root.openUrl(root.repoUrl)
        }
      }
    }
  }
}
