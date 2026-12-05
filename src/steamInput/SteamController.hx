package steamInput;

import com.amanitadesign.steam.FRESteamWorks;
import com.amanitadesign.steam.InputAnalogActionData;
import flash.geom.Vector3D;

class SteamController {
	public var controllerHandle:String;

	var mIsConnected:Bool = false;

	var mInGameControlsActionSet:SteamInputActionSet;

	var mMenuControlsActionSet:SteamInputActionSet;

	var mAnalogActionsNamesToVector3D:ASDictionary<ASAny, ASAny> = new ASDictionary();

	var mPressedDigitalButtons:ASDictionary<ASAny, ASAny> = new ASDictionary();

	var mReleasedDigitalButtons:ASDictionary<ASAny, ASAny> = new ASDictionary();

	var mHeldDigitalButtons:ASDictionary<ASAny, ASAny> = new ASDictionary();

	public var chatScrollOpen:Bool = false;

	var mBusterGate:BusterChatScrollGate = new BusterChatScrollGate();

	public function new(inControllerHandle:String, inGameControlsActionSet:SteamInputActionSet, inMenuControlsActionSet:SteamInputActionSet) {
		controllerHandle = inControllerHandle;
		mInGameControlsActionSet = inGameControlsActionSet;
		mMenuControlsActionSet = inMenuControlsActionSet;
		mIsConnected = false;
	}

	@:isVar public var analogInputs(get, never):ASDictionary<ASAny, ASAny>;

	public function get_analogInputs():ASDictionary<ASAny, ASAny> {
		return mAnalogActionsNamesToVector3D;
	}

	@:isVar public var pressedDigitalButtons(get, never):ASDictionary<ASAny, ASAny>;

	public function get_pressedDigitalButtons():ASDictionary<ASAny, ASAny> {
		return mPressedDigitalButtons;
	}

	@:isVar public var releasedDigitalButtons(get, never):ASDictionary<ASAny, ASAny>;

	public function get_releasedDigitalButtons():ASDictionary<ASAny, ASAny> {
		return mReleasedDigitalButtons;
	}

	@:isVar public var heldDigitalButtons(get, never):ASDictionary<ASAny, ASAny>;

	public function get_heldDigitalButtons():ASDictionary<ASAny, ASAny> {
		return mHeldDigitalButtons;
	}

	@:isVar public var isConnected(get, set):Bool;

	public function set_isConnected(isConnected:Bool):Bool {
		return mIsConnected = isConnected;
	}

	function get_isConnected():Bool {
		return mIsConnected;
	}

	public function flushInput() {
		clearInputDictionary(mAnalogActionsNamesToVector3D);
		clearInputDictionary(mPressedDigitalButtons);
		clearInputDictionary(mReleasedDigitalButtons);
	}

	public function handleDisconnect() {
		flushInput();
		mBusterGate.reset();
	}

	public function readInput(mSteamworks:FRESteamWorks) {
		readAnalogActions(mSteamworks);
		readDigitalActions(mSteamworks);
	}

	function clearInputDictionary(inputDictionary:ASDictionary<ASAny, ASAny>) {
		var _loc2_:ASObject;
		if (checkNullIteratee(inputDictionary))
			for (_tmp_ in inputDictionary.keys()) {
				_loc2_ = _tmp_;
				inputDictionary.remove(_loc2_);
			}
	}

	function readAnalogActions(mSteamworks:FRESteamWorks) {
		var _loc4_:InputAnalogActionData = null;
		var _loc2_ = mInGameControlsActionSet.analogActionHandles;
		var _loc3_:SteamInputAction;
		if (checkNullIteratee(_loc2_))
			for (_tmp_ in _loc2_) {
				_loc3_ = _tmp_;
				_loc4_ = mSteamworks.getAnalogActionData(controllerHandle, _loc3_.actionHandle);
				mAnalogActionsNamesToVector3D[_loc3_.actionName] = new Vector3D(_loc4_.x, _loc4_.y, 0);
			}
	}

	function readDigitalActions(mSteamworks:FRESteamWorks) {
		var _loc6_ = false;
		var _loc5_ = false;
		var _loc3_ = new Vector<SteamInputAction>();
		var _loc7_:SteamInputAction;
		final __ax4_iter_104 = mInGameControlsActionSet.digitalActionHandles;
		if (checkNullIteratee(__ax4_iter_104))
			for (_tmp_ in __ax4_iter_104) {
				_loc7_ = _tmp_;
				_loc3_.push(_loc7_);
			}
		var _loc2_:SteamInputAction;
		final __ax4_iter_105 = mMenuControlsActionSet.digitalActionHandles;
		if (checkNullIteratee(__ax4_iter_105))
			for (_tmp_ in __ax4_iter_105) {
				_loc2_ = _tmp_;
				_loc3_.push(_loc2_);
			}
		var _loc4_:SteamInputAction;
		if (checkNullIteratee(_loc3_))
			for (_tmp_ in _loc3_) {
				_loc4_ = _tmp_;
				_loc6_ = mSteamworks.getDigitalActionButtonState(controllerHandle, _loc4_.actionHandle);
				if (_loc4_.actionName == "use_dungeon_buster") {
					_loc5_ = chatScrollOpen
						&& mBusterGate.isPressStart(_loc6_)
						&& sharesChatScrollDownButton(mSteamworks, _loc4_.actionHandle);
					_loc6_ = mBusterGate.filter(_loc6_, _loc5_);
				}
				writeDigitalActionState(_loc4_.actionName, _loc6_);
			}
	}

	function sharesChatScrollDownButton(mSteamworks:FRESteamWorks, actionHandle:String):Bool {
		var _loc3_:ASObject;
		var _loc8_:String = null;
		var _loc7_:SteamInputAction;
		final __ax4_iter_106 = mInGameControlsActionSet.digitalActionHandles;
		if (checkNullIteratee(__ax4_iter_106))
			for (_tmp_ in __ax4_iter_106) {
				_loc7_ = _tmp_;
				if (_loc7_.actionName == "chat_scroll_down") {
					_loc8_ = _loc7_.actionHandle;
				}
			}
		if (_loc8_ == null) {
			return false;
		}
		if (!mSteamworks.getDigitalActionButtonState(controllerHandle, _loc8_)) {
			return false;
		}
		var _loc4_ = mInGameControlsActionSet.actionSetHandle;
		var _loc9_ = mSteamworks.getDigitalActionOrigins(controllerHandle, _loc4_, _loc8_);
		var _loc5_ = mSteamworks.getDigitalActionOrigins(controllerHandle, _loc4_, actionHandle);
		var _loc6_:ASObject;
		if (checkNullIteratee(_loc5_))
			for (_tmp_ in _loc5_) {
				_loc6_ = _tmp_;
				if (checkNullIteratee(_loc9_))
					for (_tmp_ in _loc9_) {
						_loc3_ = _tmp_;
						if (ASCompat.toString(_loc6_) == ASCompat.toString(_loc3_)) {
							return true;
						}
					}
			}
		return false;
	}

	function writeDigitalActionState(actionName:String, isDown:Bool) {
		if (isDown) {
			if (!mHeldDigitalButtons.exists(actionName)) {
				mPressedDigitalButtons[actionName] = true;
				mHeldDigitalButtons[actionName] = true;
			}
		} else if (mHeldDigitalButtons.exists(actionName)) {
			mReleasedDigitalButtons[actionName] = true;
			mHeldDigitalButtons.remove(actionName);
		}
	}
}
