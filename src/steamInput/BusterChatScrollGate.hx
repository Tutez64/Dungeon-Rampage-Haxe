package steamInput;

class BusterChatScrollGate {
	var mWasDown:Bool = false;

	var mPressGoesToChat:Bool = false;

	public function new() {}

	public function isPressStart(isDown:Bool):Bool {
		return isDown && !mWasDown;
	}

	public function filter(isDown:Bool, chatTakesPress:Bool):Bool {
		if (isDown && !mWasDown) {
			mPressGoesToChat = chatTakesPress;
		}
		mWasDown = isDown;
		if (!isDown) {
			mPressGoesToChat = false;
		}
		return isDown && !mPressGoesToChat;
	}

	public function reset() {
		mWasDown = false;
		mPressGoesToChat = false;
	}
}
