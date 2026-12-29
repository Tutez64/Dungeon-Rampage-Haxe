package discord;

import haxe.Json;
import haxe.io.Bytes;

/**
 * Keeps one activity on the player's Discord profile, through the client running on this computer:
 * https://docs.discord.com/developers/topics/rpc
 *
 * `update` is called again and again with the activity to show, and does what can be done at once: look
 * for Discord when it is not there, read what it answered, send the activity when it changed. An update
 * is only sent once the last one is answered, so a client that hangs never holds the game.
 *
 * Discord says it takes 5 updates every 20 seconds. In December 2026 its servers take 2 and drop the
 * others without a word, https://github.com/discord/discord-api-docs/issues/8838. So a change is sent at
 * once, and sent again when servers that take 2 have room for it, unless they took it the first time.
 * They always take the activity off.
 */
class DiscordClient {
	static inline final HANDSHAKE = 0;

	static inline final FRAME = 1;

	static inline final CLOSE = 2;

	static inline final PING = 3;

	static inline final PONG = 4;

	static inline final HEADER = 8;

	/** Past any answer to an activity: what claims more is not Discord. */
	static inline final LARGEST = 1 << 20;

	/** Seconds between two looks for a client. */
	static inline final RETRY = 15.0;

	/** Seconds over which Discord counts the updates, and a margin. */
	static inline final WINDOW = 21.0;

	/** The updates it says it takes in that time. */
	static inline final LIMIT = 5;

	/** The ones it takes. */
	static inline final REAL_LIMIT = 2;

	/** Seconds a client has to answer. */
	static inline final PATIENCE = 30.0;

	var application:String;

	var log:String->Void;

	var connected:Bool = false;

	/** Whether the client has accepted the handshake. */
	var ready:Bool = false;

	/** When the client is given up on, unless it answers first; 0 when no answer is due. */
	var deadline:Float = 0;

	var nextLook:Float = 0;

	/** When the updates of the last `WINDOW` went. */
	var updates:Array<Float> = [];

	/** The ones among them that have been taken for sure. */
	var taken:Array<Float> = [];

	/** The activity the client has; null when it has none. */
	var sent:Null<String>;

	/** The last activity that has been taken for sure. */
	var landed:Null<String>;

	var nonce:Int = 0;

	var inbox:Bytes = Bytes.alloc(0);

	var chunk:Bytes = Bytes.alloc(4096);

	/** Said once, not at every update. */
	var refused:Bool = false;

	public function new(application:String, log:String->Void) {
		this.application = application;
		this.log = log;
	}

	/** `activity` is Discord's activity object as JSON text, null to show nothing; `now` is in seconds. */
	public function update(activity:Null<String>, now:Float):Void {
		if (activity == null) {
			// Discord takes the activity off with the connection.
			if (connected)
				close(now);
			nextLook = now;
			return;
		}
		if (!connected && !look(now))
			return;
		if (!receive(now))
			return;
		if (deadline > 0) {
			if (now >= deadline) {
				log("no answer");
				close(now);
			}
			return;
		}
		if (!ready)
			return;
		var room = hasRoom(taken, REAL_LIMIT, now);
		var again = activity == sent;
		if (again ? activity != landed && room : hasRoom(updates, LIMIT, now)) {
			nonce++;
			var command = '{"cmd":"SET_ACTIVITY","args":{"pid":' + cpp.NativeSys.sys_get_pid() + ',"activity":'
				+ (again ? lookalike(activity) : activity) + '},"nonce":"' + nonce + '"}';
			if (send(FRAME, command, now)) {
				sent = activity;
				updates.push(now);
				if (room) {
					taken.push(now);
					landed = activity;
				}
			}
		}
	}

	/** Takes the activity off, for good unless `update` is called again. */
	public function stop():Void {
		if (connected)
			close(0);
	}

	function look(now:Float):Bool {
		if (now < nextLook)
			return false;
		nextLook = now + RETRY;
		if (!DiscordPipe.open())
			return false;
		connected = true;
		return send(HANDSHAKE, Json.stringify({v: 1, client_id: application}), now);
	}

	function close(now:Float):Void {
		DiscordPipe.close();
		if (sent != null) {
			updates.push(now);
			taken.push(now);
		}
		connected = false;
		ready = false;
		deadline = 0;
		sent = null;
		landed = null;
		inbox = Bytes.alloc(0);
		nextLook = now + RETRY;
	}

	static function hasRoom(times:Array<Float>, limit:Int, now:Float):Bool {
		while (times.length > 0 && now >= times[0] + WINDOW)
			times.shift();
		return times.length < limit;
	}

	/** The client does not send again an activity that has not changed: this one shows the same. */
	static function lookalike(activity:String):String {
		var changed:Dynamic = Json.parse(activity);
		if (changed.party == null)
			changed.party = {};
		// Two players with the same id would be shown together.
		changed.party.id = StringTools.hex(Std.random(0x3FFFFFFF)) + StringTools.hex(Std.random(0x3FFFFFFF));
		return Json.stringify(changed);
	}

	/** Sends a frame; all but a `PONG` are answered. */
	function send(opcode:Int, text:String, now:Float):Bool {
		var body = Bytes.ofString(text);
		var frame = Bytes.alloc(HEADER + body.length);
		frame.setInt32(0, opcode);
		frame.setInt32(4, body.length);
		frame.blit(HEADER, body, 0, body.length);
		if (!DiscordPipe.write(frame)) {
			close(now);
			return false;
		}
		if (opcode != PONG)
			deadline = now + PATIENCE;
		return true;
	}

	/** Reads what has come; false when the connection is over. */
	function receive(now:Float):Bool {
		var count = 0;
		while ((count = DiscordPipe.read(chunk)) > 0) {
			var joined = Bytes.alloc(inbox.length + count);
			joined.blit(0, inbox, 0, inbox.length);
			joined.blit(inbox.length, chunk, 0, count);
			inbox = joined;
		}
		while (inbox.length >= HEADER) {
			var size = inbox.getInt32(4);
			if (size < 0 || size > LARGEST) {
				log("unreadable answer");
				close(now);
				return false;
			}
			if (inbox.length < HEADER + size)
				break;
			var opcode = inbox.getInt32(0);
			var text = inbox.getString(HEADER, size);
			inbox = inbox.sub(HEADER + size, inbox.length - HEADER - size);
			if (!answer(opcode, text, now))
				return false;
		}
		// Only now: Discord says why before it closes.
		if (count < 0) {
			close(now);
			return false;
		}
		return true;
	}

	function answer(opcode:Int, text:String, now:Float):Bool {
		switch (opcode) {
			case PING:
				return send(PONG, text, now);
			case CLOSE:
				refuse(text);
				close(now);
				return false;
			case FRAME:
				var message:Dynamic = Json.parse(text);
				if (message.evt == "READY") {
					ready = true;
					deadline = 0;
				} else if (message.cmd == "SET_ACTIVITY") {
					deadline = 0;
					if (message.evt == "ERROR")
						refuse(text);
				}
			default:
		}
		return true;
	}

	function refuse(text:String):Void {
		if (refused)
			return;
		refused = true;
		log("refused: " + text);
	}
}
