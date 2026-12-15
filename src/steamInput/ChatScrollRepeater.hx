package steamInput;

class ChatScrollRepeater {
	public static inline final REPEAT_DELAY_MS = 300;

	public static inline final REPEAT_INTERVAL_MS = 100;

	var mDirection:Int = 0;

	var mNextRepeatAt:Int = 0;

	var mUpWasHeld:Bool = false;

	var mDownWasHeld:Bool = false;

	public function new() {}

	public function update(upHeld:Bool, downHeld:Bool, chatOpen:Bool, now:Int):Int {
		var _loc5_ = upHeld && !mUpWasHeld ? -1 : (downHeld && !mDownWasHeld ? 1 : 0);
		mUpWasHeld = upHeld;
		mDownWasHeld = downHeld;
		if (_loc5_ != 0) {
			mDirection = chatOpen ? _loc5_ : 0;
			mNextRepeatAt = now + 300;
			return mDirection;
		}
		if (mDirection == 0) {
			return 0;
		}
		if (!(mDirection < 0 ? upHeld : downHeld) || !chatOpen) {
			mDirection = 0;
			return 0;
		}
		if (now < mNextRepeatAt) {
			return 0;
		}
		mNextRepeatAt = now + 100;
		return mDirection;
	}
}
