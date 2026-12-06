package modding;

import brain.assetRepository.SwfAsset;
import facade.DBFacade;
import flash.display.DisplayObjectContainer;
import flash.display.MovieClip;
import flash.display.Sprite;
import flash.events.Event;
import flash.events.FocusEvent;
import flash.events.MouseEvent;
import flash.text.TextField;
import flash.text.TextFieldType;
import flash.text.TextFormat;
import flash.text.TextFormatAlign;
import settings.view.SettingsList;
import settings.view.rows.SettingRow;

/**
 * The MODS tab of the settings, laid out for many mods: a search line on top, then one header per mod,
 * favorites first, then by name, each folded until opened. The player's open mods and favorites are kept
 * in `settings-menu.json` in the mods folder, by the mod's name.
 *
 * The game builds every row of the tab (`SettingsList.showCategory`), then this lays them out: it keeps them
 * all, shows those of open mods (or, while searching, those that match) and leaves the others off the list,
 * then gives the list what is shown, so its scrolling and the controller's links go through that only.
 * The rows left off are given back to the game when it destroys the list's rows.
 *
 * On a header, select (or a click) opens or folds the mod and right (or a click on the star) makes it a
 * favorite, as right changes the value of the other rows. On the search line, right (or a click on the
 * button at its end) opens every mod, or folds them all.
 */
@:access(modding.Host)
@:access(modding.ModSettings)
@:access(settings.view.SettingsList)
@:access(settings.view.rows.SettingRow)
class ModsTab {
	static inline final FILE = "settings-menu.json";

	/** The list laid out now, and what it holds: one settings popup is open at a time. */
	static var list:Null<SettingsList>;

	static var search:Null<SearchRow>;

	static var notice:Null<HeaderRow>;

	static var groups:Array<ModGroup> = [];

	static var query:String = "";

	/** The player's choices: read once, written when they change. */
	static var open:Null<Map<String, Bool>>;

	static var favorites:Map<String, Bool> = new Map();

	/** The game has built the MODS tab's rows: lays them out under the search line and the headers. */
	public static function lay(target:SettingsList):Void {
		load();
		list = target;
		groups = [];
		var byName:Map<String, ModGroup> = new Map();
		for (row in target.mRows) {
			var setting = ModSettings.find(row.definition);
			var name = setting == null ? "" : setting.group;
			var group = byName.get(name);
			if (group == null) {
				group = new ModGroup(name);
				byName.set(name, group);
				groups.push(group);
			}
			group.rows.push(row);
			ModSettings.fit(row.mNameLabel);
		}
		var facade = target.mDBFacade;
		var swf = target.mSwfAsset;
		search = new SearchRow(facade, swf, target);
		search.build();
		search.changed = function(text) {
			query = text;
			arrange(null);
		};
		search.setText(query);
		search.allToggled = toggleAll;
		for (group in groups) {
			group.header = new HeaderRow(facade, swf, group.name, false);
			group.header.build();
			var header = group.header;
			header.toggled = function() toggle(group, header);
			header.starred = function() star(group);
		}
		notice = new HeaderRow(facade, swf, "NO MOD OR OPTION MATCHES", true);
		notice.build();
		arrange(null);
	}

	/** The game is about to destroy the list's rows: the ones left off it go too. */
	public static function clearing(target:SettingsList):Void {
		if (target != list)
			return;
		var shown = target.mRows;
		var all:Array<SettingRow> = [];
		if (search != null)
			all.push(search);
		if (notice != null)
			all.push(notice);
		for (group in groups) {
			if (group.header != null)
				all.push(group.header);
			for (row in group.rows)
				all.push(row);
		}
		for (row in all)
			if (shown.indexOf(row) < 0)
				shown.push(row);
		list = null;
		search = null;
		notice = null;
		groups = [];
		// A search lasts while its tab is shown.
		query = "";
	}

	/** Groups in their order: favorites first, then by name. */
	static function ordered():Array<ModGroup> {
		var sorted = groups.copy();
		sorted.sort(function(a, b) {
			var fa = favorites.exists(a.name), fb = favorites.exists(b.name);
			if (fa != fb)
				return fa ? -1 : 1;
			var na = a.name.toLowerCase(), nb = b.name.toLowerCase();
			return na < nb ? -1 : (na > nb ? 1 : 0);
		});
		return sorted;
	}

	/** Shows what the choices and the search say, keeping `focus` (a header just used) in view. */
	static function arrange(focus:Null<SettingRow>):Void {
		var target = list;
		if (target == null || target.mScrollPane == null)
			return;
		var holder:DisplayObjectContainer = target.mScrollPane.root;
		var scrolled = target.mScrollPane.root.scrollRect != null ? target.mScrollPane.root.scrollRect.y : 0.0;
		var shown:Array<SettingRow> = [search];
		var words = query.toLowerCase();
		for (group in ordered()) {
			var rows:Array<SettingRow>;
			if (words.length == 0) {
				rows = open.exists(group.name) ? group.rows : [];
			} else if (group.name.toLowerCase().indexOf(words) >= 0) {
				rows = group.rows;
			} else {
				rows = [for (row in group.rows) if (labelOf(row).toLowerCase().indexOf(words) >= 0) row];
				if (rows.length == 0)
					continue;
			}
			group.header.state(words.length > 0 || open.exists(group.name), favorites.exists(group.name));
			shown.push(group.header);
			for (row in rows)
				shown.push(row);
		}
		if (shown.length == 1 && words.length > 0)
			shown.push(notice);
		search.setAll(groups.length > 0 && allOpen(), words.length == 0 && groups.length > 0);

		// What is not shown leaves the list; what is shown takes its place, row after row.
		var every:Array<SettingRow> = [search, notice];
		for (group in groups) {
			every.push(group.header);
			for (row in group.rows)
				every.push(row);
		}
		for (row in every)
			if (shown.indexOf(row) < 0 && row.root != null && row.root.parent != null)
				row.root.parent.removeChild(row.root);
		target.mRows.length = 0;
		var y = 0.0;
		for (i in 0...shown.length) {
			var row = shown[i];
			if (row.root.parent != holder) {
				row.refreshFromModel();
				holder.addChild(row.root);
			}
			row.mRowIndex = i;
			row.applyZebraShading();
			row.root.y = y;
			row.focusedCallback = target.scrollRowIntoView;
			target.mRows.push(row);
			y += row.height + 4;
		}
		target.mContentHeight = y;
		for (row in target.mRows)
			row.clearNavigationAndInteractions();
		target.linkRowNavigation();
		target.updateScrollRange();
		if (focus != null || scrolled > 0) {
			var range = Math.max(0, target.mContentHeight - target.mViewportHeight);
			var back = Math.min(scrolled, range);
			if (target.mScrollable && target.mScrollSlider != null)
				target.mScrollSlider.valueWithCallback = back;
			else
				target.mScrollPane.scrollToY(back);
		}
		if (focus != null)
			target.scrollRowIntoView(focus);
	}

	static function labelOf(row:SettingRow):String {
		var definition = row.definition;
		if (definition == null)
			return "";
		var label = definition.labelText;
		return label != null ? label : (row.mNameLabel != null ? row.mNameLabel.text : "");
	}

	static function toggle(group:ModGroup, header:HeaderRow):Void {
		if (query.length > 0)
			return;
		if (open.exists(group.name))
			open.remove(group.name);
		else
			open.set(group.name, true);
		save();
		arrange(header);
	}

	static function allOpen():Bool {
		for (group in groups)
			if (!open.exists(group.name))
				return false;
		return true;
	}

	/** Opens every mod, or folds them all when they all are open. */
	static function toggleAll():Void {
		if (query.length > 0 || groups.length == 0)
			return;
		var opening = !allOpen();
		for (group in groups)
			if (opening)
				open.set(group.name, true);
			else
				open.remove(group.name);
		save();
		arrange(search);
	}

	static function star(group:ModGroup):Void {
		if (favorites.exists(group.name))
			favorites.remove(group.name);
		else
			favorites.set(group.name, true);
		save();
		arrange(group.header);
	}

	static function path():Null<String> {
		return Host.modsRoot == null || Host.modsRoot == "" ? null : Host.modsRoot + "/" + FILE;
	}

	static function load():Void {
		if (open != null)
			return;
		open = new Map();
		favorites = new Map();
		var file = path();
		if (file == null || !sys.FileSystem.exists(file))
			return;
		try {
			var saved:Dynamic = haxe.Json.parse(sys.io.File.getContent(file));
			var opened:Array<Dynamic> = saved.open;
			var starred:Array<Dynamic> = saved.favorites;
			if (opened != null)
				for (name in opened)
					open.set(Std.string(name), true);
			if (starred != null)
				for (name in starred)
					favorites.set(Std.string(name), true);
		} catch (e:Dynamic) {
			Host.logNow("warn", "modding: " + FILE + " unreadable, the MODS tab starts folded: " + Host.errorText(e));
		}
	}

	static function save():Void {
		var file = path();
		if (file == null)
			return;
		var names = function(set:Map<String, Bool>) {
			var list = [for (name in set.keys()) name];
			list.sort(function(a, b) return a < b ? -1 : (a > b ? 1 : 0));
			return list;
		};
		try {
			sys.io.File.saveContent(file, haxe.Json.stringify({open: names(open), favorites: names(favorites)}, null, "\t") + "\n");
		} catch (e:Dynamic) {
			Host.logNow("warn", "modding: could not write " + FILE + ": " + Host.errorText(e));
		}
	}
}

/** One mod's rows in the MODS tab, under its header. */
private class ModGroup {
	public var name:String;

	public var rows:Array<SettingRow> = [];

	public var header:Null<HeaderRow>;

	public function new(name:String) {
		this.name = name;
	}
}

/**
 * A row of the game's art, its name and zebra kept, without what holds a value: a header's and the search
 * line's ground. Shorter than a setting's row.
 */
@:access(settings.view.rows.SettingRow)
private class PlainRow extends SettingRow {
	static inline final LINKAGE = "boolean_option";

	public static inline final HEIGHT = 72.0;

	/** Where the art's bands start: what is drawn is centered under it. */
	static inline final TOP = 6.0;

	var rowHeight:Float;

	public function new(facade:DBFacade, swfAsset:SwfAsset, rowHeight:Float = HEIGHT) {
		super(facade, swfAsset, LINKAGE, null, null, 0);
		this.rowHeight = rowHeight;
	}

	/** The middle of the band, for what is drawn on it. */
	var middle(get, never):Float;

	function get_middle():Float {
		return (TOP + rowHeight) / 2;
	}

	/** Its own height, what its name's field or a hit area may pass. */
	override public function get_height():Float {
		return rowHeight;
	}

	override public function build() {
		mNameLabel = fieldNamed("Name_Label");
		for (name in ["Description_Label", "Value_Label", "boolean_button"]) {
			var part = mRoot.getChildByName(name);
			if (part != null)
				mRoot.removeChild(part);
		}
		// The zebra's bands, as tall as this row: drawn from their middle.
		for (name in ["dark_row_1", "dark_row_2"]) {
			var band = mRoot.getChildByName(name);
			if (band == null)
				continue;
			var full = band.height / band.scaleY;
			var top = band.getBounds(mRoot).top;
			band.scaleY = (rowHeight - top) / full;
			band.y += top - band.getBounds(mRoot).top;
		}
		mRoot.buttonMode = isActivatable;
		applyZebraShading();
		bindControls();
	}

	override public function refreshFromModel() {}

	override function updateDescription() {}

	override function nameText():String {
		return mNameLabel != null ? mNameLabel.text : "";
	}

	/** A text field in the lettering of the row's name. */
	function lettering(size:Float, color:Int):TextField {
		var field = new TextField();
		if (mNameLabel != null) {
			var format:TextFormat = mNameLabel.length > 0 ? mNameLabel.getTextFormat(0, 1) : mNameLabel.defaultTextFormat;
			format.size = Std.int(size);
			format.color = color;
			format.align = TextFormatAlign.LEFT;
			field.embedFonts = mNameLabel.embedFonts;
			field.defaultTextFormat = format;
			field.filters = mNameLabel.filters;
		}
		return field;
	}
}

/**
 * A mod's header: the fold arrow, its name, its favorite star. Or, `notice`, a line that only says something.
 * As tall as one line of its name.
 */
@:access(modding.ModSettings)
@:access(settings.view.rows.SettingRow)
private class HeaderRow extends PlainRow {
	static inline final GOLD = 0xFFC400;

	static inline final ARROW_X = 30.0;

	static inline final NAME_X = 58.0;

	static inline final STAR_X = 730.0;

	static inline final HEADER_HEIGHT = 56.0;

	var title:String;

	var notice:Bool;

	var arrow:Sprite;

	var starShape:Sprite;

	var isOpen:Bool = false;

	var isFavorite:Bool = false;

	public var toggled:Null<Void->Void>;

	public var starred:Null<Void->Void>;

	public function new(facade:DBFacade, swfAsset:SwfAsset, title:String, notice:Bool) {
		super(facade, swfAsset, HEADER_HEIGHT);
		this.title = title;
		this.notice = notice;
	}

	override function bindControls() {
		if (mNameLabel != null) {
			// One line: a name too long is made smaller, then cut, ending in "...".
			mNameLabel.wordWrap = false;
			mNameLabel.multiline = false;
			mNameLabel.text = title.toUpperCase();
			mNameLabel.textColor = notice ? 0xBBBBBB : GOLD;
			mNameLabel.x = notice ? ARROW_X : NAME_X;
			mNameLabel.width = STAR_X - 40 - mNameLabel.x;
			shorten(mNameLabel);
			mNameLabel.height = mNameLabel.textHeight + 4;
			mNameLabel.y = middle - mNameLabel.height / 2 + 1;
		}
		if (notice)
			return;
		arrow = new Sprite();
		arrow.mouseEnabled = false;
		arrow.x = ARROW_X;
		arrow.y = middle;
		mRoot.addChild(arrow);
		starShape = new Sprite();
		starShape.buttonMode = true;
		starShape.x = STAR_X;
		starShape.y = middle;
		starShape.addEventListener(MouseEvent.CLICK, onStarClicked);
		mRoot.addChild(starShape);
		draw();
	}

	/**
	 * A name wider than its field: its letters are made smaller, down to `ModSettings.SMALLEST`, then its end
	 * gives way to "...". Smaller letters, not a scaled field, so that it starts where the other names do.
	 */
	static function shorten(label:TextField):Void {
		var room = label.width - 4;
		if (label.length == 0 || label.textWidth <= room)
			return;
		var format = label.getTextFormat(0, 1);
		var size:Float = format.size;
		format.size = Std.int(Math.max(size * ModSettings.SMALLEST, Math.floor(size * room / label.textWidth)));
		label.defaultTextFormat = format;
		label.setTextFormat(format, 0, label.length);
		var text = label.text;
		var length = text.length;
		while (length > 1 && label.textWidth > room) {
			length--;
			label.text = StringTools.rtrim(text.substr(0, length)) + "...";
		}
	}

	/** Shows whether it is open and a favorite. */
	public function state(isOpen:Bool, isFavorite:Bool):Void {
		this.isOpen = isOpen;
		this.isFavorite = isFavorite;
		draw();
	}

	function draw():Void {
		if (arrow == null || starShape == null)
			return;
		var g = arrow.graphics;
		g.clear();
		g.beginFill(GOLD);
		if (isOpen) {
			g.moveTo(-11, -6);
			g.lineTo(11, -6);
			g.lineTo(0, 8);
		} else {
			g.moveTo(-6, -11);
			g.lineTo(8, 0);
			g.lineTo(-6, 11);
		}
		g.endFill();
		var s = starShape.graphics;
		s.clear();
		// A wider hit area than the star itself.
		s.beginFill(0, 0);
		s.drawRect(-30, PlainRow.TOP - middle, 60, rowHeight - PlainRow.TOP);
		s.endFill();
		s.lineStyle(3, GOLD, 1);
		if (isFavorite)
			s.beginFill(GOLD);
		for (i in 0...11) {
			var angle = -Math.PI / 2 + i * Math.PI / 5;
			var radius = i % 2 == 0 ? 20.0 : 8.5;
			var x = Math.cos(angle) * radius, y = Math.sin(angle) * radius;
			if (i == 0)
				s.moveTo(x, y);
			else
				s.lineTo(x, y);
		}
		if (isFavorite)
			s.endFill();
	}

	override function get_isActivatable():Bool {
		return !notice;
	}

	override function onRowActivated() {
		if (!notice && toggled != null)
			toggled();
	}

	/** Right, as on the other rows: the star. */
	override public function nudgeUp() {
		if (!notice && starred != null)
			starred();
	}

	function onStarClicked(event:MouseEvent) {
		event.stopPropagation();
		if (starred != null)
			starred();
	}

	override public function destroy() {
		if (starShape != null)
			starShape.removeEventListener(MouseEvent.CLICK, onStarClicked);
		starShape = null;
		arrow = null;
		toggled = null;
		starred = null;
		super.destroy();
	}
}

/** The search line: a text box that filters the mods and their options as the player types. */
@:access(modding.ModSettings)
@:access(settings.view.rows.SettingRow)
private class SearchRow extends PlainRow {
	static inline final BOX_X = 250.0;

	static inline final BOX_RIGHT = 690.0;

	/** The button that opens or folds every mod: in the column of the headers' stars. */
	static inline final ALL_X = 730.0;

	static inline final GOLD = 0xFFC400;

	static inline final HINT = "MOD OR OPTION NAME";

	public var list(default, null):SettingsList;

	var field:TextField;

	var hint:TextField;

	var box:Sprite;

	public var changed:Null<String->Void>;

	var allShape:Sprite;

	var allIsOpen:Bool = false;

	var allEnabled:Bool = true;

	public var allToggled:Null<Void->Void>;

	public function new(facade:DBFacade, swfAsset:SwfAsset, list:SettingsList) {
		super(facade, swfAsset);
		this.list = list;
	}

	override function bindControls() {
		var size:Float = 26;
		if (mNameLabel != null) {
			mNameLabel.text = "SEARCH";
			mNameLabel.x = 30;
			mNameLabel.width = BOX_X - 40;
			mNameLabel.y = (PlainRow.HEIGHT - mNameLabel.height) / 2 + 2;
			ModSettings.fit(mNameLabel);
		}
		box = new Sprite();
		box.graphics.lineStyle(2, 0xFFC400, 0.8);
		box.graphics.beginFill(0x000000, 0.45);
		box.graphics.drawRoundRect(BOX_X, 12, BOX_RIGHT - BOX_X, PlainRow.HEIGHT - 18, 12, 12);
		box.graphics.endFill();
		mRoot.addChild(box);
		hint = lettering(size, 0x8A8A8A);
		hint.selectable = false;
		hint.mouseEnabled = false;
		hint.text = HINT;
		field = lettering(size, 0xFFFFFF);
		field.type = TextFieldType.INPUT;
		field.selectable = true;
		field.maxChars = 40;
		for (text in [hint, field]) {
			text.x = BOX_X + 12;
			text.width = BOX_RIGHT - BOX_X - 24;
			text.height = text.textHeight + 10;
			text.y = 12 + (PlainRow.HEIGHT - 18 - text.height) / 2;
			mRoot.addChild(text);
		}
		field.text = "";
		field.height = hint.height;
		field.addEventListener(Event.CHANGE, onChange);
		field.addEventListener(MouseEvent.CLICK, swallow);
		field.addEventListener(FocusEvent.FOCUS_IN, onFocusIn);
		field.addEventListener(FocusEvent.FOCUS_OUT, onFocusOut);
		allShape = new Sprite();
		allShape.buttonMode = true;
		allShape.x = ALL_X;
		allShape.y = middle;
		allShape.addEventListener(MouseEvent.CLICK, onAllClicked);
		mRoot.addChild(allShape);
		drawAll();
	}

	/** Shows whether every mod is open, and whether the button can be used (not while searching). */
	public function setAll(isOpen:Bool, enabled:Bool):Void {
		allIsOpen = isOpen;
		allEnabled = enabled;
		drawAll();
	}

	/** Two of the headers' arrows, one over the other: down when every mod is open, right otherwise. */
	function drawAll():Void {
		if (allShape == null)
			return;
		var g = allShape.graphics;
		g.clear();
		// A wider hit area than the arrows themselves.
		g.beginFill(0, 0);
		g.drawRect(-30, PlainRow.TOP - middle, 60, rowHeight - PlainRow.TOP);
		g.endFill();
		// Apart enough that the highlight's glow does not join them.
		for (dy in [-11.0, 11.0]) {
			g.beginFill(GOLD);
			if (allIsOpen) {
				g.moveTo(-9, dy - 5);
				g.lineTo(9, dy - 5);
				g.lineTo(0, dy + 6);
			} else {
				g.moveTo(-5, dy - 7);
				g.lineTo(6, dy);
				g.lineTo(-5, dy + 7);
			}
			g.endFill();
		}
		allShape.alpha = allEnabled ? 1 : 0.35;
		allShape.buttonMode = allEnabled;
	}

	function onAllClicked(event:MouseEvent):Void {
		event.stopPropagation();
		if (allEnabled && allToggled != null)
			allToggled();
	}

	/** Right, as on the headers: open or fold every mod. */
	override public function nudgeUp() {
		if (allEnabled && allToggled != null)
			allToggled();
	}

	/** While the box has the keyboard, the game's own keys (the settings' shortcut among them) do not see it. */
	var typing:Bool = false;

	function onFocusIn(_):Void {
		if (typing || mDBFacade == null || mDBFacade.inputManager == null)
			return;
		typing = true;
		mDBFacade.inputManager.disableControls();
	}

	function onFocusOut(_):Void {
		if (!typing)
			return;
		typing = false;
		if (mDBFacade != null && mDBFacade.inputManager != null)
			mDBFacade.inputManager.enableControls();
	}

	public function setText(text:String):Void {
		if (field == null)
			return;
		field.text = text;
		hint.visible = text.length == 0;
	}

	function onChange(_):Void {
		hint.visible = field.text.length == 0;
		if (changed != null)
			changed(StringTools.trim(field.text));
	}

	static function swallow(event:MouseEvent):Void {
		event.stopPropagation();
	}

	override function get_isActivatable():Bool {
		return true;
	}

	/** Selected (a click on the row, or the controller's select): the box takes the keyboard. */
	override function onRowActivated() {
		if (mDBFacade != null && mDBFacade.stageRef != null && field != null) {
			mDBFacade.stageRef.focus = field;
			field.setSelection(field.text.length, field.text.length);
		}
	}

	override public function destroy() {
		if (field != null) {
			field.removeEventListener(Event.CHANGE, onChange);
			field.removeEventListener(MouseEvent.CLICK, swallow);
			field.removeEventListener(FocusEvent.FOCUS_IN, onFocusIn);
			field.removeEventListener(FocusEvent.FOCUS_OUT, onFocusOut);
			onFocusOut(null);
			if (mDBFacade != null && mDBFacade.stageRef != null && mDBFacade.stageRef.focus == field)
				mDBFacade.stageRef.focus = null;
		}
		if (allShape != null)
			allShape.removeEventListener(MouseEvent.CLICK, onAllClicked);
		allShape = null;
		allToggled = null;
		field = null;
		hint = null;
		box = null;
		changed = null;
		list = null;
		super.destroy();
	}
}
