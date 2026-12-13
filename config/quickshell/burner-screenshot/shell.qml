// Screenshot-Overlay der Burner-Rice – eigenstaendige Quickshell-Config.
//
// Aufruf ueber config/hypr/scripts/screenshot.sh:
//   BURNER_SHOT_PRESET=copy|save|edit|ocr|qr   (was Enter ausloest)
//   BURNER_SHOT_STATE=<runtime-verzeichnis>    (Standbilder, Abbruch-Marker)
//   BURNER_SHOT_ACCENT=<farbe>                 (Akzent aus der Rice-Palette)
//   RICE_DIR=<repo>                            (fuer rice-record)
//
// Nach jeder Aktion (oder Abbruch) wird <state>/done angelegt; das Launcher-
// Skript beendet daraufhin diese Quickshell-Instanz.
//
// Das Standbild kommt von shot.py (grim pro Monitor), der Ausschnitt wird
// daraus geschnitten – was man sieht, ist was man bekommt.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
	id: root

	property var shots: ({})
	property var monitors: []
	property var windows: []
	property double frozenAt: 0
	property bool active: false
	property bool freezing: true

	// gemeinsamer Ausschnitt (gehoert genau einem Monitor)
	property string selScreen: ""
	property int selX: 0
	property int selY: 0
	property int selW: 0
	property int selH: 0
	readonly property bool hasSel: root.selW >= 1 && root.selH >= 1

	readonly property string preset: Quickshell.env("BURNER_SHOT_PRESET") || "copy"
	readonly property string stateDir: Quickshell.env("BURNER_SHOT_STATE") || "/tmp/burner-shot"
	readonly property color accent: Quickshell.env("BURNER_SHOT_ACCENT") || "#84d6c2"
	readonly property string fontFamily: "JetBrainsMono Nerd Font"

	function monitor(name: string): var {
		for (const m of root.monitors)
			if (m.name === name)
				return m;
		return null;
	}

	function windowsOn(name: string): var {
		const m = root.monitor(name);
		if (!m)
			return [];
		return root.windows.filter(w => w.monitor === name)
			.map(w => ({ x: w.x - m.x, y: w.y - m.y, w: w.w, h: w.h }));
	}

	function shotFor(name: string): string {
		return root.shots[name] ? "file://" + root.shots[name] + "?" + root.frozenAt : "";
	}

	function setSel(screen: string, x: real, y: real, w: real, h: real): void {
		console.log("setSel", screen, Math.round(x), Math.round(y), Math.round(w), Math.round(h));
		root.selScreen = screen;
		root.selX = Math.round(x);
		root.selY = Math.round(y);
		root.selW = Math.round(w);
		root.selH = Math.round(h);
	}

	function clearSel(): void {
		root.selScreen = "";
		root.selW = 0;
		root.selH = 0;
	}

	function parse(text: string): var {
		try {
			return JSON.parse(text.trim().split("\n").pop());
		} catch (e) {
			return { ok: false, error: text.trim() || "shot.py" };
		}
	}

	function finish(): void {
		root.active = false;
		Quickshell.execDetached(["touch", root.stateDir + "/done"]);
	}

	function fail(msg: string): void {
		Quickshell.execDetached(["notify-send", "-a", "Screenshot", "-i", "dialog-error",
			"Screenshot fehlgeschlagen", msg]);
		root.finish();
	}

	function run(action: string): void {
		if (actProc.running)
			return;
		if (action === "record") {
			const m = root.monitor(root.selScreen);
			if (!m || !root.hasSel)
				return;
			const ew = Math.max(2, Math.round(root.selW) & ~1);
			const eh = Math.max(2, Math.round(root.selH) & ~1);
			const rec = (Quickshell.env("RICE_DIR") || "") + "/scripts/rice-record";
			const geom = `${ew}x${eh}+${Math.round(m.x + root.selX)}+${Math.round(m.y + root.selY)}`;
			// Erst das Overlay verschwinden lassen, dann aufnehmen.
			Quickshell.execDetached(["/bin/sh", "-c", `sleep 0.4; exec '${rec}' --region '${geom}'`]);
			root.finish();
			return;
		}
		const m = root.monitor(root.selScreen);
		const shot = root.shots[root.selScreen];
		if (!m || !shot || !root.hasSel)
			return;
		root.active = false;
		actProc.action = action;
		actProc.command = ["python3", "-I", Quickshell.shellPath("shot.py"), "act", action, shot,
			String(root.selX), String(root.selY), String(root.selW), String(root.selH),
			String(m.w), String(m.h)];
		actProc.running = true;
	}

	Process {
		id: freezeProc

		command: ["python3", "-I", Quickshell.shellPath("shot.py"), "freeze", root.stateDir + "/freeze"]
		stdout: StdioCollector {
			id: freezeOut
		}
		onExited: {
			root.freezing = false;
			const r = root.parse(freezeOut.text);
			if (!r.ok) {
				console.warn("screenshot:", r.error);
				root.fail(r.error);
				return;
			}
			root.shots = r.shots;
			root.monitors = r.monitors;
			root.windows = r.windows;
			root.frozenAt = Date.now();
			root.active = true;
		}
	}

	Process {
		id: actProc

		property string action: ""
		stdout: StdioCollector {
			id: actOut
		}
		onExited: {
			const r = root.parse(actOut.text);
			if (!r.ok) {
				console.warn("screenshot:", r.error);
				Quickshell.execDetached(["notify-send", "-a", "Screenshot", "-i", "dialog-error",
					"Screenshot fehlgeschlagen", r.error]);
			}
			root.finish();
		}
	}

	Component.onCompleted: freezeProc.running = true

	Variants {
		model: Quickshell.screens

		LazyLoader {
			id: loader

			required property ShellScreen modelData

			active: root.active

			PanelWindow {
				id: win

				readonly property string monitorName: loader.modelData.name

				screen: loader.modelData
				anchors {
					top: true
					bottom: true
					left: true
					right: true
				}
				exclusiveZone: -1
				WlrLayershell.layer: WlrLayer.Overlay
				WlrLayershell.namespace: "burner-screenshot"
				WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
				color: "black"

				ScreenshotView {
					anchors.fill: parent
					screenName: win.monitorName
					shot: root.shotFor(win.monitorName)
					windows: root.windowsOn(win.monitorName)
				}
				Text {
					z: 9999
					x: 20; y: 80
					color: "red"; font.pixelSize: 18
					text: "win=" + win.width + "x" + win.height + " active=" + root.active
				}
			}
		}
	}

	// Das Overlay eines Monitors.
	component ScreenshotView: Item {
		id: view

		required property string screenName
		property string shot: ""
		// [{x,y,w,h}] in Monitor-Koordinaten, obenliegende zuerst
		property var windows: []

		readonly property bool owner: root.hasSel && root.selScreen === view.screenName
		readonly property rect sel: Qt.rect(root.selX, root.selY, root.selW, root.selH)
		readonly property bool instant: root.preset === "ocr" || root.preset === "qr"
		readonly property bool editable: view.owner && !view.instant

		// "idle" | "pending" | "draw" | "move" | "resize"
		property string mode: "idle"
		property real pressX: 0
		property real pressY: 0
		property rect startRect: Qt.rect(0, 0, 0, 0)
		property int edges: 0
		property var hoverWin: null
		property bool shown: false

		readonly property real grip: 12
		readonly property real dragThreshold: 4
		readonly property bool dragging: view.mode === "draw" || view.mode === "resize"

		focus: true
		Component.onCompleted: {
			view.shown = true;
			view.forceActiveFocus();
			if (Quickshell.env("BURNER_SHOT_TEST") === "full")
				testTimer.start();
		}

		function clamp(v: real, lo: real, hi: real): real {
			return Math.max(lo, Math.min(hi, v));
		}

		function windowAt(px: real, py: real): var {
			for (const w of view.windows)
				if (px >= w.x && px < w.x + w.w && py >= w.y && py < w.y + w.h)
					return w;
			return null;
		}

		function inside(r: rect, px: real, py: real): bool {
			return px >= r.x && px < r.x + r.width && py >= r.y && py < r.y + r.height;
		}

		function hitEdges(px: real, py: real): int {
			if (!view.editable)
				return 0;
			const r = view.sel, g = view.grip;
			if (px < r.x - g || px > r.x + r.width + g || py < r.y - g || py > r.y + r.height + g)
				return 0;
			let e = 0;
			if (Math.abs(px - r.x) <= g)
				e |= 1;
			else if (Math.abs(px - (r.x + r.width)) <= g)
				e |= 2;
			if (Math.abs(py - r.y) <= g)
				e |= 4;
			else if (Math.abs(py - (r.y + r.height)) <= g)
				e |= 8;
			return e;
		}

		function cursorFor(e: int): int {
			switch (e) {
			case 1:
			case 2:
				return Qt.SizeHorCursor;
			case 4:
			case 8:
				return Qt.SizeVerCursor;
			case 5:
			case 10:
				return Qt.SizeFDiagCursor;
			case 6:
			case 9:
				return Qt.SizeBDiagCursor;
			}
			return Qt.CrossCursor;
		}

		// Fenster unter dem Punkt waehlen, sonst den ganzen Monitor.
		function pick(px: real, py: real): void {
			const w = view.windowAt(px, py);
			if (w) {
				const x0 = view.clamp(w.x, 0, view.width), y0 = view.clamp(w.y, 0, view.height);
				const x1 = view.clamp(w.x + w.w, 0, view.width), y1 = view.clamp(w.y + w.h, 0, view.height);
				if (x1 - x0 >= 1 && y1 - y0 >= 1) {
					root.setSel(view.screenName, x0, y0, x1 - x0, y1 - y0);
					return;
				}
			}
			root.setSel(view.screenName, 0, 0, view.width, view.height);
		}

		function draw(mx: real, my: real, square: bool): void {
			const x0 = view.pressX, y0 = view.pressY;
			let x1 = view.clamp(mx, 0, view.width), y1 = view.clamp(my, 0, view.height);
			if (square) {
				const side = Math.min(Math.abs(x1 - x0), Math.abs(y1 - y0));
				x1 = x0 + Math.sign(x1 - x0) * side;
				y1 = y0 + Math.sign(y1 - y0) * side;
			}
			root.setSel(view.screenName, Math.min(x0, x1), Math.min(y0, y1),
				Math.abs(x1 - x0), Math.abs(y1 - y0));
		}

		function move(mx: real, my: real): void {
			const r = view.startRect;
			root.setSel(view.screenName,
				view.clamp(r.x + mx - view.pressX, 0, view.width - r.width),
				view.clamp(r.y + my - view.pressY, 0, view.height - r.height),
				r.width, r.height);
		}

		function resize(mx: real, my: real): void {
			const r = view.startRect, dx = mx - view.pressX, dy = my - view.pressY;
			let l = r.x, t = r.y, rt = r.x + r.width, b = r.y + r.height;
			if (view.edges & 1)
				l = view.clamp(l + dx, 0, rt - 1);
			if (view.edges & 2)
				rt = view.clamp(rt + dx, l + 1, view.width);
			if (view.edges & 4)
				t = view.clamp(t + dy, 0, b - 1);
			if (view.edges & 8)
				b = view.clamp(b + dy, t + 1, view.height);
			root.setSel(view.screenName, l, t, rt - l, b - t);
		}

		// Nach einem neuen Ausschnitt per Zeiger: ocr/qr laufen sofort.
		function settled(fresh: bool): void {
			if (fresh && view.instant && root.hasSel)
				root.run(root.preset);
		}

		function closeOrClear(): void {
			if (root.hasSel)
				root.clearSel();
			else
				root.finish();
		}

		Keys.onPressed: event => {
			const actions = {
				[Qt.Key_C]: "copy",
				[Qt.Key_S]: "save",
				[Qt.Key_E]: "edit",
				[Qt.Key_T]: "ocr",
				[Qt.Key_Q]: "qr",
				[Qt.Key_R]: "record"
			};
			if (event.key === Qt.Key_Escape)
				view.closeOrClear();
			else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
				root.run(root.preset);
			else if (actions[event.key] !== undefined && event.modifiers === Qt.NoModifier)
				root.run(actions[event.key]);
			else
				return;
			event.accepted = true;
		}

		// ---- Standbild ----
		Image {
			id: shotImage

			anchors.fill: parent
			source: view.shot
			fillMode: Image.Stretch
			asynchronous: false
			cache: false
			smooth: false
		}

		Rectangle {
			anchors.fill: parent
			color: "#0b0c0e"
			visible: view.shot === ""
		}

		// ---- Abdunkelung mit Loch ----
		Item {
			id: shade

			anchors.fill: parent
			opacity: view.shown ? 1 : 0
			Behavior on opacity {
				NumberAnimation { duration: 120 }
			}

			readonly property color tint: "#80ff0000"

			Rectangle {
				width: view.width
				height: view.owner ? view.sel.y : view.height
				color: shade.tint
			}
			Rectangle {
				visible: view.owner
				y: view.sel.y + view.sel.height
				width: view.width
				height: view.height - y
				color: shade.tint
			}
			Rectangle {
				visible: view.owner
				y: view.sel.y
				width: view.sel.x
				height: view.sel.height
				color: shade.tint
			}
			Rectangle {
				visible: view.owner
				x: view.sel.x + view.sel.width
				y: view.sel.y
				width: view.width - x
				height: view.sel.height
				color: shade.tint
			}
		}

		// ---- Fenster unter dem Zeiger ----
		Rectangle {
			readonly property var win: view.hoverWin
			readonly property bool shown: view.mode === "idle" && win !== null && !toolbar.hovered

			visible: opacity > 0
			opacity: shown ? 1 : 0
			x: win ? win.x : 0
			y: win ? win.y : 0
			width: win ? win.w : 0
			height: win ? win.h : 0
			color: Qt.rgba(1, 1, 1, 0.08)
			border.width: 1
			border.color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.85)
			Behavior on opacity {
				NumberAnimation { duration: 100 }
			}
		}

		// ---- Ausschnitt ----
		Rectangle {
			visible: view.owner
			x: view.sel.x - 1
			y: view.sel.y - 1
			width: view.sel.width + 2
			height: view.sel.height + 2
			color: "transparent"
			border.width: 1
			border.color: "#59000000"
		}
		Rectangle {
			visible: view.owner
			x: view.sel.x
			y: view.sel.y
			width: view.sel.width
			height: view.sel.height
			color: "transparent"
			border.width: 1
			border.color: root.accent
		}

		// Griffe an den Ecken
		Repeater {
			model: view.editable && view.mode === "idle" ? 4 : 0

			Rectangle {
				required property int index

				readonly property real size: 7
				x: (index % 2 === 0 ? view.sel.x : view.sel.x + view.sel.width) - size / 2
				y: (index < 2 ? view.sel.y : view.sel.y + view.sel.height) - size / 2
				width: size
				height: size
				radius: 1.5
				color: root.accent
				border.width: 1
				border.color: "#59000000"
			}
		}

		// ---- Groesse beim Ziehen ----
		Rectangle {
			id: readout

			readonly property real gap: 6
			readonly property bool above: view.sel.y >= height + gap + 2

			visible: opacity > 0
			opacity: view.owner && view.dragging ? 1 : 0
			x: view.clamp(view.sel.x, 4, view.width - width - 4)
			y: above ? view.sel.y - gap - height : view.sel.y + gap
			width: readoutText.implicitWidth + 16
			height: 22
			radius: 6
			color: Qt.rgba(0.07, 0.07, 0.08, 0.88)
			border.width: 1
			border.color: Qt.rgba(1, 1, 1, 0.25)
			Behavior on opacity {
				NumberAnimation { duration: 100 }
			}

			Text {
				id: readoutText

				anchors.centerIn: parent
				text: `${view.sel.width} × ${view.sel.height}`
				font.family: root.fontFamily
				font.pixelSize: 11
				color: "#eef1f3"
			}
		}

		// ---- Zeiger ----
		MouseArea {
			id: area

			anchors.fill: parent
			hoverEnabled: true
			acceptedButtons: Qt.LeftButton | Qt.RightButton
			cursorShape: view.mode === "move" ? Qt.SizeAllCursor
				: view.mode === "resize" ? view.cursorFor(view.edges)
				: view.mode !== "idle" ? Qt.CrossCursor
				: view.hitEdges(mouseX, mouseY) ? view.cursorFor(view.hitEdges(mouseX, mouseY))
				: view.editable && view.inside(view.sel, mouseX, mouseY) ? Qt.SizeAllCursor
				: Qt.CrossCursor

			onPressed: mouse => {
				console.log("press", mouse.x, mouse.y, view.mode);
				if (mouse.button === Qt.RightButton) {
					root.finish();
					return;
				}
				view.pressX = mouse.x;
				view.pressY = mouse.y;
				view.hoverWin = null;
				if (view.editable) {
					view.startRect = view.sel;
					view.edges = view.hitEdges(mouse.x, mouse.y);
					if (view.edges) {
						view.mode = "resize";
						return;
					}
					if (view.inside(view.sel, mouse.x, mouse.y)) {
						view.mode = "move";
						return;
					}
				}
				view.mode = "pending";
			}

			onPositionChanged: mouse => {
				console.log("pos", mouse.x, mouse.y, view.mode, mouse.buttons);
				const square = (mouse.modifiers & Qt.ShiftModifier) !== 0;
				switch (view.mode) {
				case "pending":
					if (Math.abs(mouse.x - view.pressX) < view.dragThreshold
						&& Math.abs(mouse.y - view.pressY) < view.dragThreshold)
						return;
					view.mode = "draw";
					view.draw(mouse.x, mouse.y, square);
					break;
				case "draw":
					view.draw(mouse.x, mouse.y, square);
					break;
				case "move":
					view.move(mouse.x, mouse.y);
					break;
				case "resize":
					view.resize(mouse.x, mouse.y);
					break;
				default: {
					const onSel = view.editable
						&& (view.hitEdges(mouse.x, mouse.y) || view.inside(view.sel, mouse.x, mouse.y));
					view.hoverWin = onSel ? null : view.windowAt(mouse.x, mouse.y);
				}
				}
			}

			onReleased: mouse => {
				if (mouse.button !== Qt.LeftButton)
					return;
				const mode = view.mode;
				console.log("release", mode, mouse.x, mouse.y);
				view.mode = "idle";
				if (mode === "pending") {
					view.pick(mouse.x, mouse.y);
					view.settled(true);
				} else if (mode === "draw") {
					if (root.selW < 3 || root.selH < 3)
						view.pick(view.pressX, view.pressY);
					view.settled(true);
				} else {
					view.settled(false);
				}
				view.hoverWin = view.editable && view.inside(view.sel, mouse.x, mouse.y)
					? null : view.windowAt(mouse.x, mouse.y);
			}

			onExited: view.hoverWin = null
		}

		Timer {
			id: testTimer
			interval: 500
			onTriggered: root.setSel(view.screenName, 0, 0, view.width, view.height)
		}

		Text {
			z: 9999
			x: 20; y: 110
			color: "white"; font.pixelSize: 18
			text: "view=" + view.width + "x" + view.height + " shown=" + view.shown
				+ " shot=" + (view.shot ? "yes" : "no") + " owner=" + view.owner
				+ " sel=" + root.selX + "," + root.selY + " " + root.selW + "x" + root.selH
		}

		// ---- Werkzeugleiste ----
		Rectangle {
			id: toolbar

			readonly property real gap: 10
			readonly property real margin: 6
			readonly property bool below: view.sel.y + view.sel.height + gap + height + margin <= view.height
			readonly property bool above: !below && view.sel.y - gap - height >= margin
			readonly property bool shown: view.editable && view.mode === "idle"
			readonly property bool hovered: barHover.hovered

			implicitWidth: row.implicitWidth + 10
			implicitHeight: 36
			visible: opacity > 0
			opacity: shown ? 1 : 0
			x: view.clamp(view.sel.x + view.sel.width / 2 - width / 2, margin, view.width - width - margin)
			y: below ? view.sel.y + view.sel.height + gap
				: above ? view.sel.y - gap - height
				: view.sel.y + view.sel.height - gap - height
			radius: height / 2
			color: Qt.rgba(0.07, 0.07, 0.08, 0.92)
			border.width: 1
			border.color: Qt.rgba(1, 1, 1, 0.18)
			Behavior on opacity {
				NumberAnimation { duration: 100 }
			}

			HoverHandler {
				id: barHover
			}

			Row {
				id: row

				anchors.centerIn: parent
				spacing: 2

				Repeater {
					model: [
						{ id: "copy", icon: "content_copy", label: "Kopieren", key: "C" },
						{ id: "save", icon: "save", label: "Speichern", key: "S" },
						{ id: "edit", icon: "edit", label: "Bearbeiten", key: "E" },
						{ id: "ocr", icon: "document_scanner", label: "Text erkennen", key: "T" },
						{ id: "qr", icon: "qr_code_scanner", label: "QR-Code", key: "Q" },
						{ id: "record", icon: "screen_record", label: "Aufnehmen", key: "R" }
					]

					Item {
						id: slot

						required property var modelData
						readonly property bool last: slot.modelData.id === "record"
						readonly property bool primary: slot.modelData.id === root.preset

						implicitWidth: button.implicitWidth + (slot.last ? 9 : 0)
						implicitHeight: button.implicitHeight

						Rectangle {
							visible: slot.last
							anchors.verticalCenter: parent.verticalCenter
							x: 3
							width: 1
							height: 18
							color: Qt.rgba(1, 1, 1, 0.25)
						}

						Rectangle {
							id: button

							anchors.right: parent.right
							width: 32
							height: 28
							radius: 7
							color: slot.primary ? root.accent
								: buttonArea.containsMouse ? Qt.rgba(1, 1, 1, 0.12)
								: "transparent"

							Text {
								anchors.centerIn: parent
								text: slot.modelData.icon
								font.family: "Material Symbols Outlined"
								font.pixelSize: 20
								color: slot.primary ? Qt.rgba(0, 0, 0, 0.8) : "#eef1f3"
							}

							Text {
								anchors.right: parent.right
								anchors.bottom: parent.bottom
								anchors.margins: 3
								text: slot.modelData.key
								font.family: root.fontFamily
								font.pixelSize: 7
								font.bold: true
								color: slot.primary ? Qt.rgba(0, 0, 0, 0.75) : Qt.rgba(1, 1, 1, 0.55)
							}

							MouseArea {
								id: buttonArea

								anchors.fill: parent
								hoverEnabled: true
								cursorShape: Qt.ArrowCursor
								onClicked: root.run(slot.modelData.id)
							}
						}
					}
				}
			}
		}
	}
}
