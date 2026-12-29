package discord;

import haxe.io.Bytes;

/**
 * The bytes to and from the Discord client running on this computer: a named pipe on Windows, a Unix
 * socket elsewhere. One connection at a time, and no call waits for the other side.
 *
 * It only ever opens Discord's own names, so there is nothing here to point elsewhere.
 */
@:allow(discord.DiscordClient)
@:cppFileCode('
#ifdef HX_WINDOWS

#include <windows.h>

static HANDLE drhPipe = INVALID_HANDLE_VALUE;

static void drhPipeClose() {
	if (drhPipe != INVALID_HANDLE_VALUE) CloseHandle(drhPipe);
	drhPipe = INVALID_HANDLE_VALUE;
}

static bool drhPipeOpen(const char *path) {
	drhPipeClose();
	drhPipe = CreateFileA(path, GENERIC_READ | GENERIC_WRITE, 0, NULL, OPEN_EXISTING, SECURITY_SQOS_PRESENT | SECURITY_IDENTIFICATION, NULL);
	return drhPipe != INVALID_HANDLE_VALUE;
}

static int drhPipeRead(char *to, int size) {
	DWORD ready = 0;
	DWORD got = 0;
	if (!PeekNamedPipe(drhPipe, NULL, 0, NULL, &ready, NULL)) return -1;
	if (ready == 0) return 0;
	if (!ReadFile(drhPipe, to, ready < (DWORD)size ? ready : (DWORD)size, &got, NULL)) return -1;
	return (int)got;
}

static bool drhPipeWrite(const char *from, int size) {
	DWORD sent = 0;
	return WriteFile(drhPipe, from, (DWORD)size, &sent, NULL) && sent == (DWORD)size;
}

#else

#include <errno.h>
#include <fcntl.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <unistd.h>

static int drhPipe = -1;

static void drhPipeClose() {
	if (drhPipe >= 0) close(drhPipe);
	drhPipe = -1;
}

static bool drhPipeOpen(const char *path) {
	drhPipeClose();
	struct sockaddr_un address;
	memset(&address, 0, sizeof(address));
	address.sun_family = AF_UNIX;
	if (strlen(path) >= sizeof(address.sun_path)) return false;
	strcpy(address.sun_path, path);
	drhPipe = socket(AF_UNIX, SOCK_STREAM, 0);
	if (drhPipe < 0) return false;
	fcntl(drhPipe, F_SETFD, FD_CLOEXEC);
	fcntl(drhPipe, F_SETFL, O_NONBLOCK);
	#ifdef SO_NOSIGPIPE
	int on = 1;
	setsockopt(drhPipe, SOL_SOCKET, SO_NOSIGPIPE, &on, sizeof(on));
	#endif
	if (connect(drhPipe, (struct sockaddr *)&address, sizeof(address)) == 0) return true;
	drhPipeClose();
	return false;
}

static int drhPipeRead(char *to, int size) {
	ssize_t got = recv(drhPipe, to, size, 0);
	if (got > 0) return (int)got;
	if (got < 0 && (errno == EAGAIN || errno == EWOULDBLOCK || errno == EINTR)) return 0;
	return -1;
}

static bool drhPipeWrite(const char *from, int size) {
	#ifdef MSG_NOSIGNAL
	return send(drhPipe, from, size, MSG_NOSIGNAL) == size;
	#else
	return send(drhPipe, from, size, 0) == size;
	#endif
}

#endif
')
class DiscordPipe {
	/** Discord takes the first free number: a second client running (Canary, PTB) has the next. */
	static inline final NUMBERS = 10;

	/** Where Discord's sandboxed packages put theirs, inside the user's runtime folder. */
	static final SANDBOXES = ["", "app/com.discordapp.Discord/", "snap.discord/"];

	/** Connects to the first client that answers; false when none runs. */
	static function open():Bool {
		for (folder in folders())
			for (number in 0...NUMBERS) {
				var path = folder + "discord-ipc-" + number;
				if (untyped __cpp__("drhPipeOpen({0}.utf8_str())", path))
					return true;
			}
		return false;
	}

	static function folders():Array<String> {
		if (Sys.systemName() == "Windows")
			return ["\\\\.\\pipe\\"];
		// Discord's own order.
		for (name in ["XDG_RUNTIME_DIR", "TMPDIR", "TMP", "TEMP"]) {
			var folder = Sys.getEnv(name);
			if (folder != null && folder != "")
				return [for (sandbox in SANDBOXES) haxe.io.Path.addTrailingSlash(folder) + sandbox];
		}
		return ["/tmp/"];
	}

	/** How many bytes came into `into`: 0 when none waits, -1 when Discord closed the connection. */
	static function read(into:Bytes):Int {
		return untyped __cpp__("drhPipeRead((char *)&{0}[0], {1})", into.getData(), into.length);
	}

	/** False when Discord did not take it all, which ends the connection. */
	static function write(bytes:Bytes):Bool {
		return untyped __cpp__("drhPipeWrite((const char *)&{0}[0], {1})", bytes.getData(), bytes.length);
	}

	static function close():Void {
		untyped __cpp__("drhPipeClose()");
	}
}
