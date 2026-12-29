package discord;

import brain.logger.Logger;
import facade.DBFacade;
import facade.GameMasterLocale;
import haxe.Json;
import haxe.Timer;
import settings.model.LocalSettingsFile;
import settings.model.SettingBuilder;
import settings.model.SettingCategory;
import settings.model.SettingsModel;
import settings.model.bindings.ValueBinding;

/**
 * What the player is doing, on their Discord profile: in town, or the dungeon, its floor and how many
 * play it. No name, theirs or another player's, is sent. The game's INTERFACE settings turn it off.
 *
 * The game is read once a second, so none of its code has to tell what happens here.
 */
@:access(settings.model.SettingsCatalog)
@:access(settings.model.SettingsModel)
@:access(stateMachine.mainStateMachine.MainStateMachine)
class RichPresence {
	/** `Dungeon Rampage Haxe` on https://discord.com/developers: the name and icon Discord shows. */
	static inline final APPLICATION = "1587581852519243808";

	static inline final IMAGE = "https://raw.githubusercontent.com/Tutez64/Dungeon-Rampage-Haxe/master/icon.jpg";

	/** The website's home, under an address of its own so that its visits are counted apart. */
	static inline final WEBSITE = "https://drhlauncher.com/from-discord";

	static inline final SETTING = "discordStatus";

	static inline final PERIOD_MS = 1000;

	static inline final PARTY = 4;

	/**
	 * How many readings in a row, so seconds, without a player before they count as gone, whatever the reason.
	 * Who takes a floor's exit first leaves it up to 5 seconds before it ends, and is on the next one within a second.
	 */
	static inline final ABSENCE = 7;

	static var facade:Null<DBFacade>;

	static var client:Null<DiscordClient>;

	static var timer:Null<Timer>;

	/** What to show; kept while the game goes from one thing to the next. */
	static var shown:Null<String>;

	/** Unix time, in seconds. */
	static var launched:Float = 0;

	static var dungeonEntered:Float = 0;

	static var inDungeon:Bool = false;

	/** How many players the floor had, at the last `ABSENCE` readings. */
	static var players:Array<Int> = [];

	static var lastTick:Float = 0;

	/** Once the account and the settings are loaded. */
	public static function start(facade:DBFacade):Void {
		if (client != null)
			return;
		RichPresence.facade = facade;
		client = new DiscordClient(APPLICATION, function(text) Logger.info("Discord status: " + text));
		launched = unixTime();
		try {
			addSetting(facade.settingsModel);
			timer = new Timer(PERIOD_MS);
			timer.run = tick;
		} catch (e:Dynamic) {
			fail(e);
		}
	}

	static function tick():Void {
		// After a freeze, the timer runs at each frame until it has caught up.
		var now = Timer.stamp();
		if (now - lastTick < 0.9 * PERIOD_MS / 1000)
			return;
		lastTick = now;
		try {
			read();
			client.update(facade.settingsModel.getBoolean(SETTING) ? shown : null, now);
		} catch (e:Dynamic) {
			fail(e);
		}
	}

	/** The game goes on without it. */
	static function fail(e:Dynamic):Void {
		if (timer != null)
			timer.stop();
		client.stop();
		Logger.warn("Discord status stopped: " + Std.string(e));
	}

	static function read():Void {
		switch (facade.mainStateMachine.currentStateName) {
			case "TownState":
				inDungeon = false;
				shown = activity("In town", null, launched, 0);
			case "RunState":
				readDungeon();
			case "LoadingScreenState":
				// Another dungeon may follow without the town.
				inDungeon = false;
			case "SocketErrorState":
				shown = null;
			default:
		}
	}

	static function readDungeon():Void {
		var hero = facade.hud == null ? null : facade.hud.ownedHero;
		var floor = hero == null || hero.isDestroyed ? null : hero.distributedDungeonFloor;
		// Between two floors.
		if (floor == null || floor.isDestroyed || floor.gmMapNode == null)
			return;
		if (!inDungeon) {
			inDungeon = true;
			dungeonEntered = unixTime();
			players = [];
		}
		players.push((floor.numHeroes : Int));
		if (players.length > ABSENCE)
			players.shift();
		var party = 0;
		for (count in players)
			if (count > party)
				party = count;
		var number = (floor.getCurrentFloorNum() : Int);
		// An infinite dungeon takes no one past its first floor, so parties wait there to be full.
		var waiting = floor.isInfiniteDungeon && number == 1 && party < PARTY;
		// Known to who started the dungeon, not to the friends who join it.
		var friendsOnly = facade.mainStateMachine.mLoadingScreenState.friendsOnly;
		var state = waiting ? (friendsOnly ? "Waiting for friends" : "Waiting for players") : "Floor " + number + "/" + (floor.getMaxFloorNum() : Int);
		var dungeon = GameMasterLocale.getGameMasterSubString("DUNGEON_NAME", floor.gmMapNode.Constant);
		// Named like the normal dungeons of the same place.
		if (floor.isInfiniteDungeon)
			dungeon = "Ultimate Rampage: " + dungeon;
		shown = activity(dungeon, state, dungeonEntered, party);
	}

	/** Discord's activity object; `party` is 0 in town. */
	static function activity(details:String, state:Null<String>, since:Float, party:Int):String {
		var activity:Dynamic = {
			details: details,
			timestamps: {start: since},
			assets: {large_image: IMAGE, large_text: "Dungeon Rampage Haxe", large_url: WEBSITE},
			buttons: [{label: "Get Dungeon Rampage Haxe", url: WEBSITE}]
		};
		if (state != null)
			activity.state = state;
		if (party > 0)
			activity.party = {size: [party, PARTY]};
		return Json.stringify(activity);
	}

	static function unixTime():Float {
		return Math.ffloor(Date.now().getTime() / 1000);
	}

	/**
	 * A setting like the game's own, kept in its `settings.json`. The game reads that file before this
	 * runs, so the stored value is read again here.
	 */
	static function addSetting(model:SettingsModel):Void {
		var definition = new SettingBuilder(SETTING, SettingCategory.INTERFACE).literalText("DISCORD STATUS",
			"Shows your dungeon, floor and party size on Discord.")
			.defaultsTo(true)
			.boundTo(new ValueBinding(true))
			.build();
		var file = new LocalSettingsFile().read();
		if (file != null && file.hasOwnProperty(SETTING))
			definition.binding.writeInitial(ASCompat.toBool(file[SETTING]));
		var value:ASAny = definition.binding.read();
		model.mCatalog.mDefinitions.push(definition);
		model.mCatalog.mDefinitionsById[SETTING] = definition;
		model.mStoredValues[SETTING] = value;
		model.mValues[SETTING] = value;
		model.mLoadedValues[SETTING] = value;
	}
}
