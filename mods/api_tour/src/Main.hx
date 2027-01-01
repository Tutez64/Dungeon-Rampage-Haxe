package mods.api_tour;

import dBGlobals.DBGlobal;
import distributedObjects.DistributedDungeonFloor;
import distributedObjects.NPCGameObject;
import facade.DBFacade;
import gameMasterDictionary.GMHero;
import gameMasterDictionary.GMMap;
import mods.api.Mod;
import mods.api.Context;
import mods.api.Dictionaries;
import mods.api.MenuButton;
import mods.api.Subscription;
import mods.api.account.Account;
import mods.api.account.OwnedHero;
import mods.api.dungeon.ChatMessage;
import mods.api.dungeon.Dungeon;
import mods.api.dungeon.Floor;
import mods.api.dungeon.Hero;
import mods.api.dungeon.Monster;
import mods.api.dungeon.Tile;
import mods.api.settings.KeyAction;
import mods.api_tour.ui.Panel;
import openfl.display.MovieClip;
import openfl.display.Sprite;
import openfl.events.KeyboardEvent;
import settings.model.KeyBindingValue;

/**
 * Touches every member of the modding API and checks what docs/modding.md promises.
 * Each check logs `ok` or `FAIL`; the panel shows the totals and the last check.
 */
class Main extends Mod {
	static inline final TOWN_SWF = "Resources/Art2D/UI/db_UI_town.swf";

	var ctx:Context;

	var panel:Panel;

	var passed:Int = 0;

	var failed:Int = 0;

	var last:String = "";

	var tablesSeen:Bool = false;

	var readySeen:Bool = false;

	var cancelledCalls:Int = 0;

	var floorsEntered:Map<String, Bool> = new Map();

	var heroesSpawned:Int = 0;

	/** Heroes gone since the last check: they must read empty once their handlers are over. */
	var despawned:Array<Hero> = [];

	var keySeen:Bool = false;

	/** Monsters told as spawned and not as despawned since, by id. */
	var monstersTold:Map<String, Bool> = new Map();

	var monstersSpawned:Int = 0;

	var monstersHurt:Int = 0;

	var monstersDespawned:Int = 0;

	/** Events that broke a rule on the floor in progress, the first one kept to be logged. */
	var monsterFaults:Int = 0;

	var monsterFault:String = "";

	/** Times the floor's monsters were set against the game's actors and the events, and times they differed. */
	var looks:Int = 0;

	var lookFaults:Int = 0;

	var watch:Null<haxe.Timer>;

	/** The dungeon of the last floor entered. */
	var toured:Null<Dungeon>;

	/** The dungeon whose end was told. */
	var finished:Null<Dungeon>;

	/** Each hero's hit points when last told, and the events about them: all, and off their rules. */
	var told:Map<String, UInt> = new Map();

	/** When each hero spawned, in `haxe.Timer.stamp` seconds. */
	var spawnedAt:Map<String, Float> = new Map();

	var heroHurts:Int = 0;

	var heroHurtFaults:Int = 0;

	var placed:Bool = false;

	/** When the floor was entered, in `haxe.Timer.stamp` seconds. */
	var floorAt:Float = 0;

	var tourKey:KeyAction;

	/** The same key with Ctrl and Shift. */
	var tourCombo:KeyAction;

	var comboPresses:Int = 0;

	var keyPresses:Int = 0;

	var pressSeen:Bool = false;

	/** Times the tour's round button had its icon drawn. */
	var iconsDrawn:Int = 0;

	override public function init(ctx:Context):Void {
		this.ctx = ctx;
		panel = new Panel();
		ctx.overlay.addChild(panel);

		check("init: account empty", ctx.state.account == null);
		check("init: no floor", ctx.state.floor == null);
		check("init: no dungeon", ctx.state.dungeon == null);
		check("init: no heroes", ctx.state.heroes.length == 0);
		check("init: not in town", !ctx.state.inTown);
		check("init: reads its own resources", sys.io.File.getContent(ctx.resources + "/tour.txt") == "api_tour\n");
		sys.io.File.saveContent(ctx.data + "/tour.txt", "written");
		check("init: writes in its data folder",
			StringTools.endsWith(ctx.data, "/data/api_tour") && sys.io.File.getContent(ctx.data + "/tour.txt") == "written");

		var cancelled:Subscription = ctx.onTownEnter(function() cancelledCalls++);
		check("subscription starts active", cancelled.active);
		cancelled.cancel();
		cancelled.cancel();
		check("cancel deactivates, twice is harmless", !cancelled.active);

		var threw = false;
		try {
			ctx.onTownExit(null);
		} catch (e:Dynamic) {
			threw = true;
		}
		check("null handler is refused", threw);

		ctx.onTablesLoaded(function() {
			tablesSeen = true;
			check("tablesLoaded before ready", !readySeen);
		});
		ctx.onTownEnter(function() {
			check("townEnter after ready", readySeen);
			check("cancelled handler never ran", cancelledCalls == 0);
			check("town: no floor", ctx.state.floor == null);
			check("town: no dungeon", ctx.state.dungeon == null);
			check("town: no players", ctx.state.players.length == 0);
			check("town: inTown", ctx.state.inTown);
			checkEquipPet();
			checkDespawned();
		});
		ctx.onTownExit(function() {
			check("townExit after ready", readySeen);
			check("townExit: no longer inTown", !ctx.state.inTown);
		});
		// A closure run long after it was made, once per return to town. One made the same way logged
		// a native handle instead of its message after a minute of play: its captures or its literal
		// were read from memory the GC had reused.
		ctx.onTownEnter(function() {
			var literal = "closure literal";
			check("closure keeps its captured argument", ctx == this.ctx);
			check("closure keeps its string literal", literal.length == 15 && literal.charAt(8) == "l");
		});
		checkSettings();
		checkSaved();
		checkMenuButton();
		checkDictionaries();

		ctx.onFloorEnter(onFloorEnter);
		ctx.onFloorExit(onFloorExit);
		ctx.onHeroSpawned(onHeroSpawned);
		ctx.onHeroDespawned(onHeroDespawned);
		ctx.onHeroHurt(onHeroHurt);
		ctx.onChat(onChat);
		ctx.onDungeonEnd(onDungeonEnd);
		ctx.onMonsterSpawned(onMonsterSpawned);
		ctx.onMonsterHurt(onMonsterHurt);
		ctx.onMonsterDespawned(onMonsterDespawned);
		// Never keeps a key: the game's own use of it must still happen.
		ctx.onKeyDown(function(key:UInt):Bool {
			if (!keySeen) {
				keySeen = true;
				check("keyDown: a key code", key > 0);
			}
			return false;
		});
	}

	/** Each option is left as it was found: its value is the player's, kept from one run to the next. */
	function checkSettings():Void {
		var flag = ctx.settings.flag("tourFlag", "Tour flag", "An option of the tour.", false);
		var flags:Array<Bool> = [];
		flag.onChange(function(value:Bool) flags.push(value));
		var found = flag.value;
		flag.value = !found;
		check("settings: a flag set is read back and told once", flag.value == !found && flags.length == 1 && flags[0] == !found);
		flag.value = !found;
		check("settings: the value it has is no change", flags.length == 1);
		flag.value = found;

		var choice = ctx.settings.choice("tourChoice", "Tour choice", "A choice of the tour.", [{value: "a", label: "First"}, {value: "b", label: "Second"}], "a");
		var chosen:Array<String> = [];
		choice.onChange(function(value:String) chosen.push(value));
		var other = choice.value == "a" ? "b" : "a";
		var before = choice.value;
		choice.value = other;
		check("settings: a choice set is read back and told", choice.value == other && chosen.join(",") == other);
		check("settings: a value that is no choice is refused", throws(function() choice.value = "c") && choice.value == other);
		choice.value = before;

		var slider = ctx.settings.slider("tourSlider", "Tour slider", "A number of the tour.", 0, 10, 1, 5);
		var kept = slider.value;
		slider.value = 99;
		check("settings: a slider stays within its range", slider.value == 10);
		slider.value = kept;
		check("settings: kept in the mod's settings.json", sys.io.File.getContent(ctx.data + "/settings.json").indexOf("\"tourFlag\"") > 0);

		check("settings: an id declared twice is refused", throws(function() ctx.settings.flag("tourFlag", "Again", "", false)));
		check("settings: a default that is no choice is refused", throws(function() ctx.settings.choice("bad", "Bad", "", [{value: "a", label: "A"}], "b")));
		check("settings: an empty range is refused", throws(function() ctx.settings.slider("bad", "Bad", "", 1, 1, 1, 1)));

		// Shown by a game that opens its settings to mods, and pressed there by hand.
		var button = ctx.settings.button("tourButton", "Tour button", "Press", "A button of the tour.");
		button.onPress(function() ctx.log("ok   settings: the tour's button pressed"));
		check("settings: a button holds no value in the file", sys.io.File.getContent(ctx.data + "/settings.json").indexOf("tourButton") < 0);
		ctx.log("settings: buttons shown by this game: " + button.shown);

		tourKey = ctx.keys.action("tourKey", "Tour key", "A key action of the tour.", 113);
		check("keys: not held", !tourKey.held);
		check("keys: Escape cannot be bound", throws(function() ctx.keys.action("bad", "Bad", "", 27)));
		tourKey.onPress(function() {
			if (!pressSeen) {
				pressSeen = true;
				check("keys: pressed under the key its label gives", tourKey.label != "");
			}
			keyPresses++;
		});
		tourCombo = ctx.keys.action("tourCombo", "Tour combo", "The tour key with Ctrl and Shift.", 113, true, true);
		tourCombo.onPress(function() comboPresses++);
	}

	/** F2 and Ctrl+Shift+F2 are two actions': pressed here, then moved as the settings menu does. */
	function checkSharedKey(facade:DBFacade):Void {
		check("keys: two actions share a key under different modifiers", tourKey.label == "F2" && tourCombo.label == "CTRL+SHIFT+F2");
		check("keys: the key alone is the plain one's", pressed(facade, false, false) == "key");
		check("keys: with Shift too, which nobody asks for", pressed(facade, true, false) == "key");
		check("keys: with Ctrl and Shift, the other's only", pressed(facade, true, true) == "combo");
		var model = facade.settingsModel;
		var plain = "mods.api_tour.key.tourKey";
		var combo = "mods.api_tour.key.tourCombo";
		model.assignKey(plain, "primary", 114);
		check("keys: one moved leaves the other its key", tourKey.label == "F3" && tourCombo.label == "CTRL+SHIFT+F2");
		model.assignKey(plain, "primary", 113);
		check("keys: moved back, both have it", tourKey.label == "F2" && tourCombo.label == "CTRL+SHIFT+F2");
		model.assignKey(combo, "alternate", 113);
		check("keys: a second slot takes it from its own first one only",
			tourKey.label == "F2" && KeyBindingValue.equals(model.getValue(combo), KeyBindingValue.make(0, 113)));
		model.resetKeyBinding(combo);
		check("keys: reset, both have it", tourKey.label == "F2" && KeyBindingValue.equals(model.getValue(combo), KeyBindingValue.make(113, 0)));
	}

	/** Presses F2 with these modifiers and says whose the press is, and which action is held meanwhile. */
	function pressed(facade:DBFacade, shift:Bool, ctrl:Bool):String {
		var keys = keyPresses;
		var combos = comboPresses;
		facade.stageRef.dispatchEvent(new KeyboardEvent(KeyboardEvent.KEY_DOWN, true, true, 0, 113, 0, ctrl, false, shift));
		var whose = (keyPresses > keys && tourKey.held ? "key" : "") + (comboPresses > combos && tourCombo.held ? "combo" : "");
		if (tourKey.held && tourCombo.held)
			whose += " both held";
		facade.stageRef.dispatchEvent(new KeyboardEvent(KeyboardEvent.KEY_UP, true, true, 0, 113, 0, false, false, false));
		return tourKey.held || tourCombo.held ? whose + " still held" : whose;
	}

	/** The tour's round button, under the settings one: a yellow disc, pressed by hand. */
	function checkMenuButton():Void {
		check("menuButton: no place is refused", throws(function() ctx.menuButton(null, [])));
		check("menuButton: a place that is not one is refused", throws(function() ctx.menuButton(null, [MenuButton.TOWN, "shop"])));
		var button = ctx.menuButton(null, [MenuButton.TOWN, MenuButton.DUNGEONS]);
		check("menuButton: a second one is refused", throws(function() ctx.menuButton(null, [MenuButton.TOWN])));
		check("menuButton: visible at first", button.visible);
		button.icon = function(into:Sprite) {
			iconsDrawn++;
			into.graphics.beginFill(0xFFD23A);
			into.graphics.drawCircle(0, 0, 16);
			into.graphics.endFill();
		};
		check("menuButton: its icon waits for the game", iconsDrawn == 0);
		button.onPress(function() ctx.log("ok   menuButton: the tour's button pressed"));
		var told = false;
		ctx.onTownEnter(function() {
			if (told)
				return;
			told = true;
			// Not when the player hid it, in the settings of the api.
			haxe.Timer.delay(function() check("menuButton: its icon drawn in town", iconsDrawn > 0), 5000);
		});
	}

	/** A value kept from one run to the next, and what the mod finds when its file was damaged or removed. */
	function checkSaved():Void {
		var file = ctx.data + "/tour_saved.json";
		var before:Dynamic = ctx.load("tour_saved");
		check("save: kept since the last run", before == null || before.runs > 0);
		var runs:Int = before == null ? 1 : before.runs + 1;
		check("save: written", ctx.save("tour_saved", {runs: runs, name: "Zoé", list: [1, 2.5, null], on: true}));
		var held:Dynamic = ctx.load("tour_saved");
		check("load: what was saved", held.runs == runs && held.name == "Zoé" && held.list.length == 3 && held.list[1] == 2.5 && held.on == true);
		check("load: nothing under a name never saved", ctx.load("tour_never") == null);
		ctx.save("tour_saved", {runs: runs});
		sys.io.File.saveContent(file, "{\"runs\": ");
		held = ctx.load("tour_saved");
		check("load: a damaged file gives its last content", held != null && held.runs == runs && held.on == true);
		sys.FileSystem.deleteFile(file);
		check("load: nothing once the file is removed", ctx.load("tour_saved") == null);
		ctx.save("tour_saved", {runs: runs});
		check("save: the name of the settings or a path is refused",
			throws(function() ctx.save("Settings", 1)) && throws(function() ctx.load("../tour")) && throws(function() ctx.save("", 1)));
		check("art: none before ready", throws(function() ctx.art(TOWN_SWF, "popup", function(_) {})));
	}

	/** The game's popup, twice, then what the game does not have. */
	function checkArt():Void {
		var clips:Array<MovieClip> = [];
		for (i in 0...2)
			ctx.art(TOWN_SWF, "popup", function(clip) {
				clips.push(clip);
				if (clips.length == 2)
					check("art: a new clip of the game's each time", clips[0] != null && clips[0].numChildren > 0 && clips[1] != null && clips[0] != clips[1]);
			});
		ctx.art(TOWN_SWF, "no_such_symbol", function(clip) check("art: null for a symbol the game does not have", clip == null));
		ctx.art("Resources/Art2D/UI/no_such_file.swf", "popup", function(clip) check("art: null for a file the game does not have", clip == null));
	}

	/** On a map of the mod's own, which the game's functions take as one of its dictionaries. */
	function checkDictionaries():Void {
		var dictionary = new haxe.ds.ObjectMap<Dynamic, Dynamic>();
		var object:Dynamic = {};
		Dictionaries.set(dictionary, "panel_1", "text");
		Dictionaries.set(dictionary, 7, "number");
		Dictionaries.set(dictionary, true, "boolean");
		Dictionaries.set(dictionary, object, "object");
		check("dictionaries: a value set is read back, whatever its key",
			Dictionaries.get(dictionary, "panel_1") == "text" && Dictionaries.get(dictionary, 7) == "number"
			&& Dictionaries.get(dictionary, true) == "boolean" && Dictionaries.get(dictionary, object) == "object");
		Dictionaries.set(dictionary, "panel_1", "again");
		check("dictionaries: a key set again keeps one entry",
			Dictionaries.get(dictionary, "panel_1") == "again" && Dictionaries.keys(dictionary).length == 4);
		check("dictionaries: a key without an entry reads null",
			!Dictionaries.exists(dictionary, "panel_2") && Dictionaries.get(dictionary, "panel_2") == null && Dictionaries.exists(dictionary, 7));
		var keys = Dictionaries.keys(dictionary);
		var values = Dictionaries.values(dictionary);
		check("dictionaries: every key and value listed",
			keys.indexOf("panel_1") >= 0 && keys.indexOf(7) >= 0 && keys.indexOf(true) >= 0 && keys.indexOf(object) >= 0 && values.length == 4
			&& values.indexOf("again") >= 0 && values.indexOf("object") >= 0);
		keys.push(null);
		check("dictionaries: keys is a copy", Dictionaries.keys(dictionary).length == keys.length - 1);
		check("dictionaries: an entry removed is gone, twice is false",
			Dictionaries.remove(dictionary, "panel_1") && !Dictionaries.remove(dictionary, "panel_1") && !Dictionaries.exists(dictionary, "panel_1")
			&& Dictionaries.remove(dictionary, object) && Dictionaries.keys(dictionary).length == 2);
		check("dictionaries: what is no dictionary is refused",
			throws(function() Dictionaries.set(null, "a", 1)) && throws(function() Dictionaries.get([], "a")));
	}

	/** The game's own classes around a dictionary, empty ones and then two it filled. */
	function checkGameMaps(facade:DBFacade):Void {
		for (map in ([new collections.Map(), new GMMap()] : Array<Dynamic>)) {
			var name = Type.getClassName(Type.getClass(map)) + ": ";
			Dictionaries.set(map, "panel_1", "text");
			Dictionaries.set(map, 7, "number");
			Dictionaries.set(map, "panel_1", "again");
			Dictionaries.set(map, 7, "eight");
			check(name + "a value set again is read back, as one entry",
				Dictionaries.get(map, "panel_1") == "again" && Dictionaries.get(map, 7) == "eight" && map.size == 2 && map.itemFor(7) == "eight");
			check(name + "a key without an entry reads null", !Dictionaries.exists(map, 8) && Dictionaries.get(map, 8) == null
				&& !Dictionaries.exists(map, "panel_2") && Dictionaries.get(map, "panel_2") == null);
			var keys = Dictionaries.keys(map);
			var values = Dictionaries.values(map);
			check(name + "every key and value listed", keys.length == 2 && keys.indexOf("panel_1") >= 0 && keys.indexOf(7) >= 0 && values.length == 2
				&& values.indexOf("again") >= 0 && values.indexOf("eight") >= 0);
			keys.push(null);
			check(name + "keys is a copy", Dictionaries.keys(map).length == 2);
			check(name + "an entry removed is gone, twice is false", Dictionaries.remove(map, 7) && !Dictionaries.remove(map, 7)
				&& Dictionaries.remove(map, "panel_1") && !Dictionaries.remove(map, "panel_1") && map.size == 0);
		}
		var hero:GMHero = Dictionaries.get(facade.gameMaster.heroById, 101);
		check("the game's heroes: one read by its id, none under another", hero != null && hero.Id == 101
			&& Dictionaries.get(facade.gameMaster.heroById, 7) == null);
		check("the account's friends: none under an id that is not one's",
			Dictionaries.get(facade.dbAccountInfo.friendInfos, 7) == null);
	}

	function throws(run:Void->Void):Bool {
		try {
			run();
		} catch (e:Dynamic) {
			return true;
		}
		return false;
	}

	override public function ready(ctx:Context):Void {
		readySeen = true;
		checkGameMaps(ctx.core.facade);
		checkSharedKey(ctx.core.facade);
		checkArt();
		check("ready: tablesLoaded came first", tablesSeen);
		check("isActive: this mod and the api run", ctx.isActive("api_tour") && ctx.isActive("api"));
		check("isActive: a mod that is not there does not, nor a null id", !ctx.isActive("no_such_mod") && !ctx.isActive(null));
		var account = ctx.state.account;
		check("ready: account filled", account != null);
		if (account != null) {
			check("ready: account id set", account.id != 0);
			check("activeAvatarId matches hasActiveAvatar", account.hasActiveAvatar == (account.activeAvatarId != 0));
			ctx.log("account " + account.id + ", active avatar " + account.activeAvatarId);
			checkInventory(account);
		}
		check("ready: no floor", ctx.state.floor == null);
		check("ready: not in town yet", !ctx.state.inTown);
		check("ready: view size set", ctx.viewWidth > 0 && ctx.viewHeight > 0);
		var copy = ctx.state.heroes;
		copy.push(null);
		check("state.heroes is a copy", ctx.state.heroes.length == copy.length - 1);
	}

	function checkInventory(account:Account):Void {
		var inventory = account.inventory;
		var heroes = inventory.heroes;
		var active = activeHero(account);
		check("inventory: active hero listed", !account.hasActiveAvatar || active != null);
		check("inventory: heroes have class and level", Lambda.foreach(heroes, hero -> hero.classId != 0 && hero.className != "" && hero.level > 0));
		check("inventory: equipped weapons in slots 0-2",
			Lambda.foreach(heroes, hero -> Lambda.foreach(hero.weapons, weapon -> weapon.slot >= 0 && weapon.slot <= 2)));
		var stored = inventory.weapons;
		check("inventory: stored weapons have slot -1 and a name", Lambda.foreach(stored, weapon -> weapon.slot == -1 && weapon.name != ""));
		check("inventory: weapon limit set", inventory.weaponLimit > 0);
		check("inventory: consumables have a name and a count", Lambda.foreach(inventory.consumables, stack -> stack.name != "" && stack.count > 0));
		check("inventory: pets have a name", Lambda.foreach(inventory.pets, pet -> pet.name != ""));
		var uids = [for (pet in inventory.pets) pet.uid];
		for (hero in heroes)
			for (pet in hero.pets)
				uids.push(pet.uid);
		check("inventory: pet uids set and unique", uids.indexOf(0) < 0 && Lambda.count([for (uid in uids) Std.string(uid) => true]) == uids.length);
		var weaponUids = [for (weapon in stored) weapon.uid];
		for (hero in heroes)
			for (weapon in hero.weapons)
				weaponUids.push(weapon.uid);
		check("inventory: weapon uids set and unique",
			weaponUids.indexOf(0) < 0 && Lambda.count([for (uid in weaponUids) Std.string(uid) => true]) == weaponUids.length);
		stored.push(null);
		check("inventory.weapons is a copy", inventory.weapons.length == stored.length - 1);
		ctx.log("coins " + account.coins + ", gems " + account.gems + ", trophies " + account.trophies + ", " + heroes.length + " heroes, "
			+ (stored.length - 1) + "/" + inventory.weaponLimit + " weapons stored, " + inventory.pets.length + " pets, "
			+ inventory.consumables.length + " consumables");
	}

	/** Only the calls with nothing to do: one that moved a pet would change the account. */
	function checkEquipPet():Void {
		var account = ctx.state.account;
		var hero = account == null ? null : activeHero(account);
		if (hero == null)
			return;
		check("equipPet: no pet is nothing to do", !hero.equipPet(null));
		if (hero.pets.length > 0)
			check("equipPet: the pet the hero carries is nothing to do", !hero.equipPet(hero.pets[0]));
	}

	function activeHero(account:Account):Null<OwnedHero> {
		for (hero in account.inventory.heroes)
			if (hero.id == account.activeAvatarId)
				return hero;
		return null;
	}

	override public function dispose():Void {
		if (ctx != null)
			ctx.log("dispose: " + passed + " ok, " + failed + " failed");
	}

	function onFloorEnter(floor:Floor):Void {
		floorAt = haxe.Timer.stamp();
		floorsEntered.set(Std.string(floor.id), true);
		check("floorEnter: state.floor is this floor", ctx.state.floor == floor);
		check("floorEnter: number >= 1", floor.number >= 1);
		check("floorEnter: map set", floor.map != "");
		var dungeon = ctx.state.dungeon;
		check("floorEnter: its dungeon there, the same on each floor", dungeon != null && (floor.number == 1) == (dungeon != toured));
		toured = dungeon;
		check("dungeon: name set", dungeon.name != "" && dungeon.name.indexOf("GML:") != 0);
		check("dungeon: as many floors as this one's number at least", dungeon.floorCount >= floor.number);
		check("dungeon: map is its floors'", dungeon.map == floor.map);
		check("floorEnter: not in town", !ctx.state.inTown);
		var tiles = floor.tiles;
		check("floorEnter: tiles set, each with a category", tiles.length > 0 && Lambda.foreach(tiles, tile -> tile.id != "" && tile.category != ""));
		check("floorEnter: tiles on the grid", Lambda.foreach(tiles, tile -> tile.x % Tile.SIZE == 0 && tile.y % Tile.SIZE == 0));
		tiles.push(null);
		check("floor.tiles is a copy", floor.tiles.length == tiles.length - 1);
		var categories:Map<String, Int> = new Map();
		for (tile in floor.tiles)
			categories.set(tile.category, (categories.exists(tile.category) ? categories.get(tile.category) : 0) + 1);
		check("floorEnter: tiles have four sides", Lambda.foreach(floor.tiles, tile -> tile.exits.length == 4));
		ctx.log("floor " + floor.id + " #" + floor.number + " of " + dungeon.floorCount + ", " + floor.map + " " + dungeon.name + ", tiles "
			+ [for (category => count in categories) category + " " + count].join(", ") + ", one-sided exits " + oneSided(floor.tiles));
		// Monsters come after the floor and its heroes.
		haxe.Timer.delay(() -> checkMonsters(floor), 3000);
		if (watch != null)
			watch.stop();
		watch = new haxe.Timer(1000);
		watch.run = () -> lookAtMonsters(floor);
	}

	/** Open sides facing a tile whose own side is closed, or no tile. */
	function oneSided(tiles:Array<Tile>):Int {
		var at:Map<String, Tile> = new Map();
		for (tile in tiles)
			at.set(tile.x + "," + tile.y, tile);
		var dx = [0, 1, 0, -1];
		var dy = [-1, 0, 1, 0];
		var count = 0;
		for (tile in tiles)
			for (side in 0...4) {
				if (!tile.exits[side])
					continue;
				var other = at.get((tile.x + dx[side] * Tile.SIZE) + "," + (tile.y + dy[side] * Tile.SIZE));
				if (other == null || !other.exits[(side + 2) % 4])
					count++;
			}
		return count;
	}

	function checkMonsters(floor:Floor):Void {
		if (ctx.state.floor != floor)
			return;
		var monsters = floor.monsters;
		var tiles = floor.tiles;
		check("monsters: some, a few seconds in", monsters.length > 0);
		check("monsters: each on a tile of its floor", Lambda.foreach(monsters, monster -> Lambda.exists(tiles, tile -> tile.contains(monster.x, monster.y))));
		check("monsters: ids unique", Lambda.count([for (monster in monsters) Std.string(monster.id) => true]) == monsters.length);
		check("monsters: some with hit points", Lambda.exists(monsters, monster -> monster.hp > 0 && monster.hp <= monster.maxHp));
		var big = [for (monster in monsters) if (monster.healthBar) monster.name];
		ctx.log("floor " + floor.id + " monsters " + monsters.length + ", with a health bar: " + big.join(", "));
		monsters.push(null);
		check("floor.monsters is a copy", floor.monsters.indexOf(null) < 0);
	}

	function onFloorExit(floor:Floor):Void {
		check("floorExit: floor was entered", floorsEntered.exists(Std.string(floor.id)));
		check("floorExit: state.floor moved off it", ctx.state.floor != floor);
		check("floorExit: its dungeon still there", ctx.state.dungeon != null && ctx.state.dungeon == toured);
		if (watch != null) {
			watch.stop();
			watch = null;
		}
		check("monsters: each one spawned was despawned before its floor's exit", Lambda.count(monstersTold) == 0);
		check("heroHurt: hit points that changed, of a hero on the floor, at each of " + heroHurts, heroHurtFaults == 0);
		check("monsters: their events kept their rules" + (monsterFaults == 0 ? "" : ", first breach: " + monsterFault), monsterFaults == 0);
		if (looks > 0)
			check("monsters: the list was the game's actors and the events' at each of " + looks + " looks", lookFaults == 0);
		ctx.log("monsters spawned " + monstersSpawned + ", hurt " + monstersHurt + ", despawned " + monstersDespawned);
		monstersTold = new Map();
		monsterFaults = 0;
		monsterFault = "";
		looks = 0;
		lookFaults = 0;
	}

	function monsterBreach(what:String):Void {
		if (monsterFaults == 0)
			monsterFault = what;
		monsterFaults++;
	}

	function onMonsterSpawned(monster:Monster):Void {
		var key = Std.string(monster.id);
		monstersSpawned++;
		if (ctx.state.floor == null)
			monsterBreach("spawned without a floor");
		if (monstersTold.exists(key))
			monsterBreach("spawned twice, " + monster.name);
		if (monster.name == "")
			monsterBreach("spawned without a name");
		monstersTold.set(key, true);
	}

	function onMonsterHurt(monster:Monster):Void {
		monstersHurt++;
		if (!monstersTold.exists(Std.string(monster.id)))
			monsterBreach("hurt but not spawned, or despawned already, " + monster.name);
	}

	function onMonsterDespawned(monster:Monster):Void {
		var key = Std.string(monster.id);
		monstersDespawned++;
		if (!monstersTold.exists(key))
			monsterBreach("despawned but not spawned, or twice, " + monster.name);
		monstersTold.remove(key);
	}

	/**
	 * Sets `floor.monsters` against the events, and against the floor's actors as the game holds them:
	 * the list is kept from what the game reports ready and gone, which an update of the game could move.
	 */
	function lookAtMonsters(wrapper:Floor):Void {
		if (ctx.state.floor != wrapper)
			return;
		var floor:DistributedDungeonFloor = cast Reflect.field(wrapper, "floor");
		if (floor == null || floor.isDestroyed || floor.remoteActors == null)
			return;
		var listed:Map<String, Bool> = new Map();
		var monsters:Array<Monster> = wrapper.monsters;
		var faults:Array<String> = [];
		for (i in 0...monsters.length) {
			var monster:Monster = monsters[i];
			var key = Std.string(monster.id);
			listed.set(key, true);
			if (!monstersTold.exists(key))
				faults.push("listed but not told as spawned: " + monster.name);
		}
		for (key in monstersTold.keys())
			if (!listed.exists(key))
				faults.push("told as spawned but not listed: " + key);
		var avatar = floor.activeOwnerAvatar;
		var heroes:Int = avatar == null ? (DBGlobal.TEAM_1 : Int) : avatar.team;
		var actors:Int = 0;
		for (actor in floor.remoteActors.toArray()) {
			if (!Std.isOfType(actor, NPCGameObject))
				continue;
			var npc:NPCGameObject = cast actor;
			if (npc.isDestroyed || npc.isDead())
				continue;
			var team = npc.team;
			if (team == heroes || team == (DBGlobal.TEAM_ENVIRONMENT : Int) || team == (DBGlobal.TEAM_3 : Int))
				continue;
			actors++;
			if (!listed.exists(Std.string(npc.id)))
				faults.push("an actor of the game not listed: " + npc.id);
		}
		if (actors != monsters.length)
			faults.push(monsters.length + " listed for " + actors + " actors");
		looks++;
		if (faults.length > 0) {
			lookFaults++;
			if (lookFaults <= 3)
				ctx.log("monsters look " + looks + ": " + faults.join("; "));
		}
		if (looks % 30 == 0)
			ctx.log("monsters after " + looks + " looks: " + monsters.length + " listed, " + lookFaults + " looks that differed, spawned "
				+ monstersSpawned + ", hurt " + monstersHurt + ", despawned " + monstersDespawned + ", " + monsterFaults + " events off their rules");
	}

	function onHeroSpawned(hero:Hero):Void {
		heroesSpawned++;
		checkDespawned();
		check("heroSpawned: after its floorEnter", ctx.state.floor != null);
		check("heroSpawned: in state.heroes", ctx.state.heroes.indexOf(hero) >= 0);
		check("heroSpawned: class and level set", hero.classId != 0 && hero.className != "" && hero.level > 0);
		check("heroSpawned: the most of its hit points and mana set", hero.maxHp > 0 && hero.maxMana > 0);
		check("toOverlay and placeOf: a place", ctx.toOverlay(hero.x, hero.y) != null && ctx.placeOf(hero.id) != null);
		var key = Std.string(hero.id);
		spawnedAt.set(key, haxe.Timer.stamp());
		told.set(key, hero.hp);
		haxe.Timer.delay(function() {
			if (ctx.state.heroes.indexOf(hero) < 0)
				return;
			told.set(key, hero.hp);
			// The server may round up what the game cuts.
			check("heroSpawned: hit points and mana within their most, a moment later", hero.hp <= hero.maxHp + 1 && hero.mana <= hero.maxMana + 1);
		}, 150);
		check("heroSpawned: on a tile of its floor", Lambda.exists(ctx.state.floor.tiles, tile -> tile.contains(hero.x, hero.y)));
		var player = hero.player;
		check("heroSpawned: player set", player != null);
		if (player == null)
			return;
		check("player: account and name set", player.accountId != 0 && player.name != "");
		check("player: its hero is this one", player.hero == hero);
		check("player: local matches its hero", player.local == hero.local);
		check("player: in state.players", ctx.state.players.indexOf(player) >= 0);
		check("player: not left with a hero on the floor", !player.left);
		var weapons = hero.weapons;
		check("heroSpawned: at least one weapon", weapons.length > 0);
		check("heroSpawned: weapons known by their kind only, uid 0", Lambda.foreach(weapons, weapon -> weapon.uid == 0));
		weapons.push(null);
		check("hero.weapons is a copy", hero.weapons.length == weapons.length - 1);
		var account = ctx.state.account;
		var owned = hero.local && account != null ? activeHero(account) : null;
		if (owned != null) {
			check("local hero: class of the active owned hero", hero.classId == owned.classId);
			check("local hero: ascension of the active owned hero", hero.ascension == owned.ascension);
			check("local hero: weapons of the active owned hero",
				owned.weapons.map(weapon -> weapon.slot + ":" + weapon.id).join(",") == hero.weapons.map(weapon -> weapon.slot + ":" + weapon.id).join(","));
		}
		// Social actions are left out on purpose: a test must not send a friend request, a block or a report.
		check("local player is no one to act on", !player.local || !player.addFriend());
		// Art is loaded and released by the sprites themselves; building and dropping them must not throw.
		var portrait = player.createPortrait(32);
		ctx.overlay.addChild(portrait);
		ctx.overlay.removeChild(portrait);
		var star = player.createAscensionStar(32);
		check("ascension star: empty without an ascension", hero.ascension > 0 || star.numChildren == 0);
		ctx.overlay.addChild(star);
		ctx.overlay.removeChild(star);
		if (weapons[0] != null) {
			var icon = weapons[0].createIcon(32);
			ctx.overlay.addChild(icon);
			ctx.overlay.removeChild(icon);
		}
		ctx.log("hero " + hero.id + " of " + player.accountId + " " + player.name + (hero.local ? " (local)" : "") + ", " + hero.className
			+ " lv " + hero.level + ", hp " + hero.hp + "/" + hero.maxHp + ", mana " + hero.mana + "/" + hero.maxMana + ", friend " + player.isFriend);
	}

	function onHeroHurt(hero:Hero):Void {
		var key = Std.string(hero.id);
		heroHurts++;
		if (ctx.state.heroes.indexOf(hero) < 0 || told.get(key) == hero.hp || haxe.Timer.stamp() - spawnedAt.get(key) < 0.1)
			heroHurtFaults++;
		told.set(key, hero.hp);
		// Once the camera is on it, a while after the floor starts.
		if (hero.local && !placed && haxe.Timer.stamp() - floorAt > 4) {
			placed = true;
			var place = ctx.placeOf(hero.id);
			check("placeOf: the local hero in the view",
				place != null && place.x > 0 && place.y > 0 && place.x < ctx.viewWidth && place.y < ctx.viewHeight);
		}
	}

	function onChat(message:ChatMessage):Void {
		check("chat: an account, a name and a text", message.accountId != 0 && message.name != "" && message.text != "");
		check("chat: its text without the name", !StringTools.startsWith(message.text, message.name + ":"));
		check("chat: its player is its account's", message.player == null || message.player.accountId == message.accountId);
		check("chat: local for the local account only", message.local == (ctx.state.account != null && message.accountId == ctx.state.account.id));
	}

	function onDungeonEnd(dungeon:Dungeon):Void {
		check("dungeonEnd: the dungeon in progress", dungeon == ctx.state.dungeon && dungeon == toured);
		check("dungeonEnd: ended, told once", dungeon.ended && dungeon != finished);
		check("dungeonEnd: its players still there", ctx.state.players.length > 0);
		finished = dungeon;
		ctx.log("dungeon ended, won " + dungeon.won + ", floor " + (ctx.state.floor != null) + ", heroes " + ctx.state.heroes.length);
	}

	function onHeroDespawned(hero:Hero):Void {
		check("heroDespawned: out of state.heroes", ctx.state.heroes.indexOf(hero) < 0);
		check("heroDespawned: still read in its handlers", hero.classId != 0 && hero.className != "" && hero.level > 0);
		despawned.push(hero);
		var player = hero.player;
		if (player != null) {
			check("heroDespawned: player no longer on it", player.hero != hero);
			check("heroDespawned: player kept, name too", ctx.state.players.indexOf(player) >= 0 && player.name != "");
		}
	}

	function checkDespawned():Void {
		if (despawned.length == 0)
			return;
		check("heroDespawned: read empty after its handlers",
			Lambda.foreach(despawned, hero -> hero.classId == 0 && hero.className == "" && hero.level == 0 && hero.weapons.length == 0 && hero.x == 0
				&& hero.y == 0 && hero.hp == 0 && hero.maxHp == 0 && hero.mana == 0 && hero.maxMana == 0));
		despawned = [];
	}

	function check(label:String, ok:Bool):Void {
		if (ok)
			passed++;
		else
			failed++;
		last = (ok ? "ok   " : "FAIL ") + label;
		ctx.log(last);
		panel.show([
			"api_tour: " + passed + " ok, " + failed + " failed",
			"heroes seen: " + heroesSpawned + ", on floor now: " + ctx.state.heroes.length,
			last
		]);
	}
}
