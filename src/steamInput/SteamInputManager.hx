package steamInput;

import brain.assetRepository.AssetLoader;
import brain.event.EventComponent;
import brain.event.EventListeners;
import brain.logger.Logger;
import facade.DBFacade;
import com.amanitadesign.steam.FRESteamWorks;
import com.amanitadesign.steam.SteamEvent;
import flash.display.DisplayObject;
import flash.display.Stage;
import flash.events.Event;
import flash.events.FocusEvent;
import flash.events.KeyboardEvent;
import flash.events.MouseEvent;
import flash.geom.Vector3D;

class SteamInputManager {
	static inline final STEAM_KEYBOARD_CLOSE_MOUSE_GUARD_MS = 300;

	static inline final MOUSE_GUARD_PRIORITY = 100000;

	static inline final GAMEPAD_DEADZONE_TOLERANCE:Float = 0.05;

	var mDBFacade:DBFacade;

	var mSteamworks:FRESteamWorks;

	var mEventComponent:EventComponent;

	var mKeyboardEventSpoofer:KeyboardEventSpoofer;

	var mControllerRumble:ControllerRumble;

	var mLocalGlyphs:LocalSteamInputGlyphs = new LocalSteamInputGlyphs();

	var mLoggedGlyphOrigins:ASDictionary<ASAny, ASAny> = new ASDictionary();

	var mGlyphFilePathsByOrigin:Map<String, String> = new Map();

	var mActionOriginsUpdateTime:Float = -250;

	var mIsInitialized:Bool = false;

	var mIsSteamInputManagerEnabled:Bool = false;

	var mControllerWasConnectedLastUpdate:Bool = false;

	var mLastInputWasController:Bool = false;

	var mControllerPromptsWereWanted:Bool = false;

	var mIsSpoofingKeyboardEvents:Bool = false;

	var mSteamKeyboardField:DisplayObject;

	var mMouseGuardUntil:Int = ASCompat.floatToInt(-2147483648);

	var mSwallowingMousePress:Bool = false;

	var mSwallowingMouseClick:Bool = false;

	var mMouseFocusTarget:ASObject;

	var mStageRef:Stage;

	var mHandlesToSteamControllers:ASDictionary<ASAny, ASAny> = new ASDictionary();

	var mConnectedSteamControllers:Vector<SteamController> = new Vector();

	var mLastActiveSteamController:SteamController;

	var mIsRunningOnSteamDeck:Bool = false;

	var mInGameControlsActionSet:SteamInputActionSet;

	var mMenuControlsActionSet:SteamInputActionSet;

	var mUseMenuControlsInsteadOfInGameControls:Bool = true;

	var mHasLoggedActionSetLoadFailure:Bool = false;

	var mActionManifestSetupHasRun:Bool = false;

	var mInputActionNameToControllerGlyphFilePath:ASDictionary<ASAny, ASAny> = new ASDictionary();

	final ZERO_VECTOR:Vector3D = new Vector3D(0, 0, 0);

	var mIsInActionSetWarningState:Bool = false;

	var mChatScrollTargets:ASDictionary<ASAny, ASAny> = new ASDictionary(true);

	var mChatScrollRepeater:ChatScrollRepeater = new ChatScrollRepeater();

	public function new(inDBFacade:DBFacade, inSteamworks:FRESteamWorks, stageRef:Stage, isSteamInputManagerEnabled:Bool = true) {
		mDBFacade = inDBFacade;
		mSteamworks = inSteamworks;
		mIsSteamInputManagerEnabled = isSteamInputManagerEnabled;
		mEventComponent = new EventComponent(inDBFacade);
		mControllerRumble = new ControllerRumble(inDBFacade, inSteamworks);
		mKeyboardEventSpoofer = new KeyboardEventSpoofer(stageRef, inDBFacade.keyBindings);
		mStageRef = stageRef;
		if (mStageRef != null) {
			EventListeners.add(mStageRef, "keyDown", onKeyboardOrMouseInput, true);
			EventListeners.add(mStageRef, "mouseDown", onKeyboardOrMouseInput, true);
			EventListeners.add(mStageRef, "mouseWheel", onKeyboardOrMouseInput, true);
			EventListeners.add(mStageRef, "mouseDown", guardMouseAfterSteamKeyboard, true, 100000);
			EventListeners.add(mStageRef, "mouseUp", guardMouseAfterSteamKeyboard, true, 100000);
			EventListeners.add(mStageRef, "click", guardMouseAfterSteamKeyboard, true, 100000);
			EventListeners.add(mStageRef, "mouseFocusChange", guardMouseFocusAfterSteamKeyboard, true, 100000);
			EventListeners.add(mStageRef, "focusOut", onFocusOut, true);
		}
		if (mSteamworks != null) {
			EventListeners.add(mSteamworks, SteamEvent.STEAM_RESPONSE, onSteamResponse);
		}
	}

	static function controllerHasActiveInput(steamController:SteamController):Bool {
		var _loc5_ = 0;
		var _loc4_ = steamController.heldDigitalButtons;
		var _loc2_:ASObject;
		if (checkNullIteratee(_loc4_))
			for (_tmp_ in _loc4_.keys()) {
				_loc2_ = _tmp_;
				return true;
			}
		var _loc3_:Vector3D;
		final __ax4_iter_107 = steamController.analogInputs;
		if (checkNullIteratee(__ax4_iter_107))
			for (_tmp_ in __ax4_iter_107) {
				_loc3_ = ASCompat.coerce(_tmp_, flash.geom.Vector3D);
				if (_loc3_ != null && _loc3_.lengthSquared > 0.05) {
					return true;
				}
			}
		return false;
	}

	static function pushActionOrigins(digitalActionOrigins:Vector<String>, origins:Array<ASAny>) {
		var _loc3_:ASObject;
		if (checkNullIteratee(origins))
			for (_tmp_ in origins) {
				_loc3_ = _tmp_;
				digitalActionOrigins.push(ASCompat.toString(_loc3_));
			}
	}

	function onKeyboardOrMouseInput(event:Event) {
		if (mIsSpoofingKeyboardEvents || !mLastInputWasController) {
			return;
		}
		if (Std.isOfType(event, KeyboardEvent) && isSteamKeyboardTyping) {
			return;
		}
		mLastInputWasController = false;
		notifyIfControllerPromptsChanged();
	}

	function notifyIfControllerPromptsChanged() {
		if (mEventComponent == null || mControllerPromptsWereWanted == wantsControllerPrompts) {
			return;
		}
		mControllerPromptsWereWanted = wantsControllerPrompts;
		mEventComponent.dispatchEvent(new ControllerConnectionChangedEvent(mControllerPromptsWereWanted));
	}

	public function openBindingPanel() {
		var _loc1_ = glyphController;
		if (_loc1_ == null || !mSteamworks.isReady) {
			Logger.warn("Connect a controller and enable Steam Input to edit controller bindings.");
			return;
		}
		try {
			mSteamworks.showBindingPanel(_loc1_.controllerHandle);
		} catch (error:Dynamic) {
			Logger.warn("Could not open controller bindings: " + ASCompat.asError(error).message);
		}
	}

	public function destroy() {
		if (mStageRef != null) {
			EventListeners.remove(mStageRef, "keyDown", onKeyboardOrMouseInput, true);
			EventListeners.remove(mStageRef, "mouseDown", onKeyboardOrMouseInput, true);
			EventListeners.remove(mStageRef, "mouseWheel", onKeyboardOrMouseInput, true);
			EventListeners.remove(mStageRef, "mouseDown", guardMouseAfterSteamKeyboard, true);
			EventListeners.remove(mStageRef, "mouseUp", guardMouseAfterSteamKeyboard, true);
			EventListeners.remove(mStageRef, "click", guardMouseAfterSteamKeyboard, true);
			EventListeners.remove(mStageRef, "mouseFocusChange", guardMouseFocusAfterSteamKeyboard, true);
			EventListeners.remove(mStageRef, "focusOut", onFocusOut, true);
			mStageRef = null;
		}
		if (mSteamworks != null) {
			EventListeners.remove(mSteamworks, SteamEvent.STEAM_RESPONSE, onSteamResponse);
		}
		mSteamKeyboardField = null;
		mControllerRumble.stopAll();
		mControllerRumble.update(mConnectedSteamControllers);
		mControllerRumble = null;
		mConnectedSteamControllers.length = 0;
		var _loc1_:ASObject;
		final __ax4_iter_108 = mHandlesToSteamControllers;
		if (checkNullIteratee(__ax4_iter_108))
			for (_tmp_ in __ax4_iter_108.keys()) {
				_loc1_ = _tmp_;
				mHandlesToSteamControllers.remove(_loc1_);
			}
		mHandlesToSteamControllers = null;
		if (mEventComponent != null) {
			mEventComponent.destroy();
			mEventComponent = null;
		}
		mSteamworks.steamInputShutdown();
	}

	public function runFrame() {
		if (!mIsSteamInputManagerEnabled) {
			return;
		}
		if (!mIsInitialized) {
			initSteamInput();
			return;
		}
		mSteamworks.runFrame();
		reconcileControllerStateAndNotify();
		updateControllers();
		var _loc1_ = updateLastActiveController();
		if (_loc1_) {
			mLastInputWasController = true;
		}
		// Steam is asked for the origins of every action: 0.2 ms on each frame
		if (flash.Lib.getTimer() - mActionOriginsUpdateTime >= 250) {
			mActionOriginsUpdateTime = flash.Lib.getTimer();
			updateActionOrigins();
		}
		notifyIfControllerPromptsChanged();
		mControllerRumble.update(mConnectedSteamControllers);
		mIsSpoofingKeyboardEvents = true;
		{
			try {
				mKeyboardEventSpoofer.update(this);
			} catch (__finallyError0:Dynamic) {
				{
					mIsSpoofingKeyboardEvents = false;
				};
				ASCompat.rethrowKeepingStack(__finallyError0);
				throw __finallyError0;
			};
			{
				mIsSpoofingKeyboardEvents = false;
			};
		}
		if (_loc1_) {
			mDBFacade.mouseCursorManager.hideMouseCursor();
		}
		updateChatScroll(flash.Lib.getTimer());
		fireButtonEvents();
	}

	public function registerChatScrollTarget(target:IChatScrollTarget) {
		mChatScrollTargets[target] = true;
	}

	public function unregisterChatScrollTarget(target:IChatScrollTarget) {
		mChatScrollTargets.remove(target);
	}

	@:isVar public var chatScrollTargetCount(get, never):Int;

	public function get_chatScrollTargetCount():Int {
		var _loc1_ = 0;
		var _loc2_:ASObject;
		final __ax4_iter_109 = mChatScrollTargets;
		if (checkNullIteratee(__ax4_iter_109))
			for (_tmp_ in __ax4_iter_109.keys()) {
				_loc2_ = _tmp_;
				_loc1_++;
			}
		return _loc1_;
	}

	@:isVar public var isChatScrollOpen(get, never):Bool;

	public function get_isChatScrollOpen():Bool {
		var _loc1_:ASObject;
		final __ax4_iter_110 = mChatScrollTargets;
		if (checkNullIteratee(__ax4_iter_110))
			for (_tmp_ in __ax4_iter_110.keys()) {
				_loc1_ = _tmp_;
				if (cast(_loc1_, IChatScrollTarget).canScroll) {
					return true;
				}
			}
		return false;
	}

	function updateChatScroll(now:Int) {
		var _loc2_ = heldAction("chat_scroll_up") || heldAction("menu_chat_scroll_up");
		var _loc4_ = heldAction("chat_scroll_down") || heldAction("menu_chat_scroll_down");
		var _loc3_ = mChatScrollRepeater.update(_loc2_, _loc4_, (_loc2_ || _loc4_) && isChatScrollOpen, now);
		if (_loc3_ == 0) {
			return;
		}
		var _loc5_:ASObject;
		final __ax4_iter_111 = mChatScrollTargets;
		if (checkNullIteratee(__ax4_iter_111))
			for (_tmp_ in __ax4_iter_111.keys()) {
				_loc5_ = _tmp_;
				cast(_loc5_, IChatScrollTarget).scrollLines(_loc3_);
			}
	}

	function updateLastActiveController():Bool {
		var _loc1_:SteamController;
		final __ax4_iter_112 = mConnectedSteamControllers;
		if (checkNullIteratee(__ax4_iter_112))
			for (_tmp_ in __ax4_iter_112) {
				_loc1_ = _tmp_;
				if (controllerHasActiveInput(_loc1_)) {
					mLastActiveSteamController = _loc1_;
					return true;
				}
			}
		return false;
	}

	@:isVar var glyphController(get, never):SteamController;

	function get_glyphController():SteamController {
		var _loc1_:SteamController;
		var __ax4_iter_113:Vector<SteamController>;
		if (mLastActiveSteamController != null && mConnectedSteamControllers.indexOf(mLastActiveSteamController) != -1) {
			return mLastActiveSteamController;
		}
		if (mConnectedSteamControllers.length == 0) {
			return null;
		}
		if (mIsRunningOnSteamDeck) {
			__ax4_iter_113 = mConnectedSteamControllers;
			if (checkNullIteratee(__ax4_iter_113))
				for (_tmp_ in __ax4_iter_113) {
					_loc1_ = _tmp_;
					if (mSteamworks.getInputTypeForHandle(_loc1_.controllerHandle) == 14) {
						return _loc1_;
					}
				}
		}
		return mConnectedSteamControllers[0];
	}

	function updateActionOrigins() {
		var _loc3_:String = null;
		var _loc6_:String = null;
		if (!isSteamInputReady) {
			return;
		}
		var _loc2_ = new ASDictionary<ASAny, ASAny>();
		var _loc5_ = false;
		var _loc1_:SteamInputAction;
		final __ax4_iter_114 = mMenuControlsActionSet.digitalActionHandles;
		if (checkNullIteratee(__ax4_iter_114))
			for (_tmp_ in __ax4_iter_114) {
				_loc1_ = _tmp_;
				_loc3_ = getFirstGlyphFilePathForDigitalAction(_loc1_.actionName);
				if (!mIsInActionSetWarningState) {
					if (_loc3_ == "error1") {
						_loc5_ = true;
						Logger.warnch("Input", "SteamInputManager: Couldn\'t load Menu actionSet \'" + _loc1_.actionName + "\'");
					}
				}
				_loc2_[_loc1_.actionName] = _loc3_;
			}
		var _loc4_:SteamInputAction;
		final __ax4_iter_115 = mInGameControlsActionSet.digitalActionHandles;
		if (checkNullIteratee(__ax4_iter_115))
			for (_tmp_ in __ax4_iter_115) {
				_loc4_ = _tmp_;
				_loc6_ = getFirstGlyphFilePathForDigitalAction(_loc4_.actionName);
				if (!mIsInActionSetWarningState) {
					if (_loc6_ == "error1") {
						_loc5_ = true;
						Logger.warnch("Input", "SteamInputManager: Couldn\'t load In-Game actionSet \'" + _loc4_.actionName + "\'");
					}
				}
				_loc2_[_loc4_.actionName] = _loc6_;
			}
		if (_loc5_) {
			mIsInActionSetWarningState = true;
		}
		if (!dictionariesHaveSameContents(mInputActionNameToControllerGlyphFilePath, _loc2_)) {
			mInputActionNameToControllerGlyphFilePath = _loc2_;
			mEventComponent.dispatchEvent(new SteamInputGlyphsChangedEvent());
		}
	}

	function getFirstGlyphFilePathForDigitalAction(inActionName:String):String {
		var _loc2_ = getFilePathsOfGlyphsAssignedToDigitalAction(inActionName);
		return _loc2_.length > 0 ? _loc2_[0] : null;
	}

	public function getFilePathsOfGlyphsAssignedToDigitalAction(inActionName:String, inGlyphSize:UInt = (1 : UInt),
			inGlyphFlag:UInt = (2 : UInt)):Vector<String> {
		var _loc4_ = getDigitalActionOriginsAssignedToControlsAction(inActionName);
		var _loc6_ = new Vector<String>();
		if (_loc4_ == null) {
			Logger.warnch("Input", "actionOrigins is null please ensure it\'s loaded properly.");
			return _loc6_;
		}
		var _loc5_:String;
		if (checkNullIteratee(_loc4_))
			for (_tmp_ in _loc4_) {
				_loc5_ = _tmp_;
				if (_loc5_ == null) {
					Logger.warnch("Input", "origin is null please ensure actionOrigins is loaded properly.");
					return _loc6_;
				}
				_loc6_.push(getGlyphFilePathForOrigin(_loc5_, inGlyphSize, inGlyphFlag));
			}
		return _loc6_;
	}

	public function getGlyphFilePathForOrigin(origin:String, glyphSize:UInt = (1 : UInt), glyphFlag:UInt = (2 : UInt)):String {
		// Asked for every action on every frame. Finding the file asks Steam and compiles regular
		// expressions, 2 ms a frame, and their memory brought a full collection every other second.
		var _loc7_ = origin + "|" + glyphSize + "|" + glyphFlag + "|" + getControllerGlyphPreference();
		var _loc8_ = mGlyphFilePathsByOrigin.get(_loc7_);
		if (_loc8_ == null) {
			_loc8_ = findGlyphFilePathForOrigin(origin, glyphSize, glyphFlag);
			mGlyphFilePathsByOrigin.set(_loc7_, _loc8_);
		}
		return _loc8_;
	}

	function findGlyphFilePathForOrigin(origin:String, glyphSize:UInt, glyphFlag:UInt):String {
		var _loc6_ = mSteamworks.getGlyphPNGForActionOrigin(origin, (glyphSize : Int), (glyphFlag : Int));
		var _loc4_ = getControllerGlyphPreference();
		var _loc5_ = mLocalGlyphs.getGlyphPath(_loc6_, _loc4_);
		if (_loc5_ != null) {
			logGlyphResolutionOnce(origin, "preferred \'" + _loc4_ + "\' glyph \'" + _loc5_ + "\'");
			return _loc5_;
		}
		logGlyphResolutionOnce(origin, "Steam fallback \'" + _loc6_ + "\' (preferred family: \'" + _loc4_ + "\')");
		return _loc6_;
	}

	function getControllerGlyphPreference():String {
		var _loc1_ = mDBFacade.dbConfigManager.getConfigString("ControllerGlyphPreference", "");
		if (_loc1_ != "") {
			return _loc1_;
		}
		var _loc2_ = glyphController;
		if (_loc2_ == null) {
			return "";
		}
		switch (mSteamworks.getInputTypeForHandle(_loc2_.controllerHandle) - 1) {
			case 0:
				return "Steam";
			case 1:
				return "Xbox 360";
			case 2:
				return "Xbox One";
			case 4:
				return "PS4";
			case 7 | 8 | 9:
				return "Switch";
			case 11:
				return "PS3";
			case 12:
				return "PS5";
			case 13:
				return "Steam Deck";
			default:
				return "";
		}
		return null;
	}

	function logGlyphResolutionOnce(origin:String, resolution:String) {
		if (ASCompat.toBool(ASDictionary.getString(mLoggedGlyphOrigins, origin))) {
			return;
		}
		mLoggedGlyphOrigins[origin] = true;
		Logger.infoch("Input", "SteamInputManager: Glyph origin \'" + origin + "\' resolved to " + resolution + ".");
	}

	public function getGlyphFilePathForAction(inActionName:String):String {
		if (ASCompat.dictionaryLookupEqNull(mInputActionNameToControllerGlyphFilePath, inActionName)
			|| ASDictionary.getString(mInputActionNameToControllerGlyphFilePath, inActionName) == "error1") {
			updateActionOrigins();
		}
		return ASDictionary.getString(mInputActionNameToControllerGlyphFilePath, inActionName);
	}

	public function getGlyphFilePathForAnalogAction(inActionName:String):String {
		var _loc2_:SteamInputAction;
		var __ax4_iter_117:Vector<SteamInputAction>;
		var _loc3_:Array<ASAny> = null;
		var _loc4_ = glyphController;
		if (!isSteamInputReady || _loc4_ == null) {
			return null;
		}
		var _loc5_:SteamInputActionSet;
		final __ax4_iter_116:Array<ASAny> = [mInGameControlsActionSet, mMenuControlsActionSet];
		if (checkNullIteratee(__ax4_iter_116))
			for (_tmp_ in __ax4_iter_116) {
				_loc5_ = ASCompat.coerce(_tmp_, steamInput.SteamInputActionSet);
				__ax4_iter_117 = _loc5_.analogActionHandles;
				if (checkNullIteratee(__ax4_iter_117))
					for (_tmp_ in __ax4_iter_117) {
						_loc2_ = _tmp_;
						if (_loc2_.actionName == inActionName) {
							_loc3_ = mSteamworks.getAnalogActionOrigins(_loc4_.controllerHandle, _loc5_.actionSetHandle, _loc2_.actionHandle);
							if (_loc3_ == null || _loc3_.length == 0) {
								return null;
							}
							return getGlyphFilePathForOrigin(ASCompat.toString(_loc3_[0]));
						}
					}
			}
		return null;
	}

	public function flushInputs() {
		var _loc1_:SteamController;
		final __ax4_iter_118 = mConnectedSteamControllers;
		if (checkNullIteratee(__ax4_iter_118))
			for (_tmp_ in __ax4_iter_118) {
				_loc1_ = _tmp_;
				_loc1_.flushInput();
			}
	}

	public function getAnalogAction(movementActionName:String):Vector3D {
		var _loc2_:Vector3D = null;
		var _loc3_:SteamController;
		final __ax4_iter_119 = mConnectedSteamControllers;
		if (checkNullIteratee(__ax4_iter_119))
			for (_tmp_ in __ax4_iter_119) {
				_loc3_ = _tmp_;
				_loc2_ = ASCompat.coerce(ASDictionary.getString(_loc3_.analogInputs, movementActionName), flash.geom.Vector3D);
				if (_loc2_ != null) {
					if (_loc2_.lengthSquared > 0) {
						return _loc2_;
					}
				}
			}
		ZERO_VECTOR.setTo(0, 0, 0);
		return ZERO_VECTOR;
	}

	public function fireButtonEvents() {
		var _loc1_:ASObject;
		var __ax4_iter_121:ASDictionary<ASAny, ASAny>;
		var _loc2_:ASObject;
		var __ax4_iter_122:ASDictionary<ASAny, ASAny>;
		var _loc3_:SteamController;
		final __ax4_iter_120 = mConnectedSteamControllers;
		if (checkNullIteratee(__ax4_iter_120))
			for (_tmp_ in __ax4_iter_120) {
				_loc3_ = _tmp_;
				__ax4_iter_121 = _loc3_.pressedDigitalButtons;
				if (checkNullIteratee(__ax4_iter_121))
					for (_tmp_ in __ax4_iter_121.keys()) {
						_loc1_ = _tmp_;
						mEventComponent.dispatchEvent(new OnSteamInputButtonPressedEvent(ASCompat.toString(_loc1_)));
					}
				__ax4_iter_122 = _loc3_.releasedDigitalButtons;
				if (checkNullIteratee(__ax4_iter_122))
					for (_tmp_ in __ax4_iter_122.keys()) {
						_loc2_ = _tmp_;
						mEventComponent.dispatchEvent(new OnSteamInputButtonReleasedEvent(ASCompat.toString(_loc2_)));
					}
			}
		if (mUseMenuControlsInsteadOfInGameControls) {
			flushInputs();
		}
	}

	public function pressedAction(actionName:String):Bool {
		var _loc2_:SteamController;
		final __ax4_iter_123 = mConnectedSteamControllers;
		if (checkNullIteratee(__ax4_iter_123))
			for (_tmp_ in __ax4_iter_123) {
				_loc2_ = _tmp_;
				if (_loc2_.pressedDigitalButtons.exists(actionName)) {
					return true;
				}
			}
		return false;
	}

	public function releasedAction(actionName:String):Bool {
		var _loc2_:SteamController;
		final __ax4_iter_124 = mConnectedSteamControllers;
		if (checkNullIteratee(__ax4_iter_124))
			for (_tmp_ in __ax4_iter_124) {
				_loc2_ = _tmp_;
				if (_loc2_.releasedDigitalButtons.exists(actionName)) {
					return true;
				}
			}
		return false;
	}

	public function heldAction(actionName:String):Bool {
		var _loc2_:SteamController;
		final __ax4_iter_125 = mConnectedSteamControllers;
		if (checkNullIteratee(__ax4_iter_125))
			for (_tmp_ in __ax4_iter_125) {
				_loc2_ = _tmp_;
				if (_loc2_.heldDigitalButtons.exists(actionName)) {
					return true;
				}
			}
		return false;
	}

	public function activateInGameActionLayer() {
		setUseMenuControls(false);
	}

	public function activateMenuControlsActionLayer() {
		setUseMenuControls(true);
	}

	function setUseMenuControls(value:Bool) {
		if (mUseMenuControlsInsteadOfInGameControls == value) {
			return;
		}
		mUseMenuControlsInsteadOfInGameControls = value;
		var _loc2_:ASObject;
		final __ax4_iter_126 = mChatScrollTargets;
		if (checkNullIteratee(__ax4_iter_126))
			for (_tmp_ in __ax4_iter_126.keys()) {
				_loc2_ = _tmp_;
				cast(_loc2_, IChatScrollTarget).refreshScrollGlyphs();
			}
	}

	public function getDigitalActionOriginsAssignedToControlsAction(inActionName:String):Vector<String> {
		var _loc4_ = new Vector<String>();
		var _loc5_ = glyphController;
		if (mMenuControlsActionSet == null
			|| mInGameControlsActionSet == null
			|| _loc5_ == null
			|| mMenuControlsActionSet.digitalActionHandles == null
			|| mInGameControlsActionSet.digitalActionHandles == null) {
			Logger.warnch("Input",
				"SteamInputManager: digitalActionHandles or connectedSteamControllers is null. Unable to getDigitalActionOriginsAssignedToMenuControlsAction.");
			return _loc4_;
		}
		var _loc2_:SteamInputAction;
		final __ax4_iter_127 = mMenuControlsActionSet.digitalActionHandles;
		if (checkNullIteratee(__ax4_iter_127))
			for (_tmp_ in __ax4_iter_127) {
				_loc2_ = _tmp_;
				if (_loc2_.actionName == inActionName) {
					pushActionOrigins(_loc4_,
						mSteamworks.getDigitalActionOrigins(_loc5_.controllerHandle, mMenuControlsActionSet.actionSetHandle, _loc2_.actionHandle));
				}
			}
		var _loc3_:SteamInputAction;
		final __ax4_iter_128 = mInGameControlsActionSet.digitalActionHandles;
		if (checkNullIteratee(__ax4_iter_128))
			for (_tmp_ in __ax4_iter_128) {
				_loc3_ = _tmp_;
				if (_loc3_.actionName == inActionName) {
					pushActionOrigins(_loc4_,
						mSteamworks.getDigitalActionOrigins(_loc5_.controllerHandle, mInGameControlsActionSet.actionSetHandle, _loc3_.actionHandle));
				}
			}
		return _loc4_;
	}

	@:isVar public var isUsingMenuControlsInsteadOfInGameControls(get, never):Bool;

	public function get_isUsingMenuControlsInsteadOfInGameControls():Bool {
		return mUseMenuControlsInsteadOfInGameControls;
	}

	@:isVar public var isSteamInputReady(get, never):Bool;

	public function get_isSteamInputReady():Bool {
		return mConnectedSteamControllers != null && mConnectedSteamControllers.length > 0;
	}

	@:isVar public var wantsControllerPrompts(get, never):Bool;

	public function get_wantsControllerPrompts():Bool {
		return isSteamInputReady && (mLastInputWasController || mIsRunningOnSteamDeck);
	}

	public function hasGlyphForAction(inActionName:String):Bool {
		if (!wantsControllerPrompts) {
			return false;
		}
		var _loc2_ = getGlyphFilePathForAction(inActionName);
		return _loc2_ != null && _loc2_ != "" && _loc2_ != "error1";
	}

	@:isVar public var isRunningOnSteamDeck(get, never):Bool;

	public function get_isRunningOnSteamDeck():Bool {
		return mIsRunningOnSteamDeck;
	}

	@:isVar public var usesSteamOnScreenKeyboard(get, never):Bool;

	public function get_usesSteamOnScreenKeyboard():Bool {
		return isBigPictureMode() || mIsRunningOnSteamDeck;
	}

	function initSteamInput() {
		if (!mSteamworks.isReady) {
			return;
		}
		if (mDBFacade.dbConfigManager == null) {
			return;
		}
		if (!mActionManifestSetupHasRun) {
			mActionManifestSetupHasRun = true;
			setActionManifestFilePathFromConfig();
			mIsRunningOnSteamDeck = mSteamworks.isSteamRunningOnSteamDeck();
			if (mIsRunningOnSteamDeck) {
				mLastInputWasController = true;
			}
			if (mIsRunningOnSteamDeck && mDBFacade.mouseCursorManager != null) {
				mDBFacade.mouseCursorManager.hideMouseCursor();
			}
			return;
		}
		var _loc1_ = mSteamworks.inputInit();
		if (!_loc1_) {
			Logger.infoch("Input", "SteamInputManager: Steamworks inputInit failed");
			return;
		}
		mControllerRumble.isEnabled = mDBFacade.dbConfigManager.getConfigBoolean("ControllerVibrationEnabled", true);
		mIsInitialized = true;
		Logger.infoch("Input", "SteamInputManager: Steam Input initialized." + (mIsRunningOnSteamDeck ? " Running on a Steam Deck." : ""));
	}

	function setActionManifestFilePathFromConfig() {
		var _loc2_ = mDBFacade.dbConfigManager.getConfigString("ActionManifestRelativePath", "");
		if (_loc2_ == "") {
			return;
		}
		var _loc1_ = AssetLoader.resolveFile(_loc2_);
		if (!_loc1_.exists) {
			Logger.warnch("Input", "SteamInputManager: Action manifest file not found at \'" + _loc1_.nativePath + "\'");
			return;
		}
		if (!mSteamworks.setInputActionManifestFilePath(_loc1_.nativePath)) {
			Logger.warnch("Input", "SteamInputManager: setInputActionManifestFilePath failed for \'" + _loc1_.nativePath + "\'");
		}
	}

	function reconcileControllerStateAndNotify() {
		resetControllerConnectedStates();
		updateOrCreateConnectedControllers();
		removeDisconnectedControllers();
		if (mControllerWasConnectedLastUpdate != isSteamInputReady) {
			mControllerRumble.forgetHardwareState();
			mControllerWasConnectedLastUpdate = isSteamInputReady;
		}
	}

	function dictionariesHaveSameContents(inDictOne:ASDictionary<ASAny, ASAny>, inDictTwo:ASDictionary<ASAny, ASAny>):Bool {
		var _loc4_:ASObject;
		if (checkNullIteratee(inDictOne))
			for (_tmp_ in inDictOne.keys()) {
				_loc4_ = _tmp_;
				if (inDictOne[_loc4_] != inDictTwo[_loc4_]) {
					return false;
				}
			}
		var _loc3_:ASObject;
		if (checkNullIteratee(inDictTwo))
			for (_tmp_ in inDictTwo.keys()) {
				_loc3_ = _tmp_;
				if (inDictTwo[_loc3_] != inDictOne[_loc3_]) {
					return false;
				}
			}
		return true;
	}

	function resetControllerConnectedStates() {
		var _loc1_:SteamController;
		final __ax4_iter_129 = mConnectedSteamControllers;
		if (checkNullIteratee(__ax4_iter_129))
			for (_tmp_ in __ax4_iter_129) {
				_loc1_ = _tmp_;
				_loc1_.isConnected = false;
			}
	}

	function updateOrCreateConnectedControllers() {
		var _loc2_:SteamController = null;
		var _loc1_ = mSteamworks.getConnectedControllers();
		if (!tryLazyLoadInGameActionSet(_loc1_)) {
			return;
		}
		if (!tryLazyLoadMenuControlsActionSet(_loc1_)) {
			return;
		}
		var _loc3_:String;
		if (checkNullIteratee(_loc1_))
			for (_tmp_ in _loc1_) {
				_loc3_ = _tmp_;
				_loc2_ = ASCompat.coerce(ASDictionary.getString(mHandlesToSteamControllers, _loc3_), steamInput.SteamController);
				if (_loc2_ == null) {
					_loc2_ = new SteamController(_loc3_, mInGameControlsActionSet, mMenuControlsActionSet);
					mHandlesToSteamControllers[_loc3_] = _loc2_;
				}
				if (mConnectedSteamControllers.indexOf(_loc2_) == -1) {
					mConnectedSteamControllers.push(_loc2_);
				}
				_loc2_.isConnected = true;
				if (mUseMenuControlsInsteadOfInGameControls) {
					mSteamworks.activateActionSet(_loc2_.controllerHandle, mMenuControlsActionSet.actionSetHandle);
				} else {
					mSteamworks.activateActionSet(_loc2_.controllerHandle, mInGameControlsActionSet.actionSetHandle);
				}
			}
	}

	function tryLazyLoadMenuControlsActionSet(connectedControllerHandles:Array<ASAny>):Bool {
		if (mMenuControlsActionSet != null) {
			return true;
		}
		var _loc2_ = tryLoadActionSet("MenuControls", connectedControllerHandles);
		if (_loc2_ == null) {
			return false;
		}
		mMenuControlsActionSet = _loc2_;
		return true;
	}

	function tryLazyLoadInGameActionSet(connectedControllerHandles:Array<ASAny>):Bool {
		if (mInGameControlsActionSet != null) {
			return true;
		}
		var _loc2_ = tryLoadActionSet("InGameControls", connectedControllerHandles);
		if (_loc2_ == null) {
			return false;
		}
		mInGameControlsActionSet = _loc2_;
		return true;
	}

	function tryLoadActionSet(actionSetName:String, connectedControllerHandles:Array<ASAny>):SteamInputActionSet {
		if (connectedControllerHandles.length == 0) {
			return null;
		}
		var _loc4_ = mSteamworks.getActionSetHandle(actionSetName);
		if (_loc4_ == "0") {
			if (!mHasLoggedActionSetLoadFailure) {
				Logger.warnch("Input", "SteamInputManager: Couldn\'t load actionSet \'" + actionSetName + "\'");
				mHasLoggedActionSetLoadFailure = true;
			}
			return null;
		}
		var _loc6_ = new SteamInputActionSet(actionSetName, _loc4_);
		var _loc3_ = false;
		var _loc5_ = false;
		if (actionSetName == "InGameControls") {
			_loc3_ = _loc6_.tryLoadAnalogActions(InGameControlsActionSetData.gatherAnalogActionNames(), mSteamworks);
			_loc5_ = _loc6_.tryLoadDigitalActions(InGameControlsActionSetData.gatherDigitalActionNames(), mSteamworks);
			if (_loc5_) {
				_loc6_.loadOptionalDigitalActions(InGameControlsActionSetData.gatherOptionalDigitalActionNames(), mSteamworks);
			}
		}
		if (actionSetName == "MenuControls") {
			_loc3_ = _loc6_.tryLoadAnalogActions(MenuControlsActionSetData.gatherAnalogActionNames(), mSteamworks);
			_loc5_ = _loc6_.tryLoadDigitalActions(MenuControlsActionSetData.gatherDigitalActionNames(), mSteamworks);
			if (_loc5_) {
				_loc6_.loadOptionalDigitalActions(MenuControlsActionSetData.gatherOptionalDigitalActionNames(), mSteamworks);
			}
		}
		if (!_loc3_ || !_loc5_) {
			if (!mHasLoggedActionSetLoadFailure) {
				Logger.warnch("Input", "SteamInputManager: Couldn\'t load actionSet actions for \'" + actionSetName + "\'");
				mHasLoggedActionSetLoadFailure = true;
			}
			return null;
		}
		return _loc6_;
	}

	function removeDisconnectedControllers() {
		var _loc1_ = 0;
		var _loc2_:SteamController = null;
		_loc1_ = mConnectedSteamControllers.length - 1;
		while (_loc1_ >= 0) {
			_loc2_ = mConnectedSteamControllers[_loc1_];
			if (!_loc2_.isConnected) {
				_loc2_.handleDisconnect();
				mConnectedSteamControllers.removeAt(_loc1_);
			}
			_loc1_--;
		}
	}

	function updateControllers() {
		var _loc1_ = isChatScrollOpen;
		var _loc2_:SteamController;
		final __ax4_iter_130 = mConnectedSteamControllers;
		if (checkNullIteratee(__ax4_iter_130))
			for (_tmp_ in __ax4_iter_130) {
				_loc2_ = _tmp_;
				_loc2_.chatScrollOpen = _loc1_;
				_loc2_.readInput(mSteamworks);
			}
	}

	public function isBigPictureMode():Bool {
		return mSteamworks.isSteamInBigPictureMode();
	}

	@:isVar public var isSteamDeckOrBigPicture(get, never):Bool;

	public function get_isSteamDeckOrBigPicture():Bool {
		return mSteamworks.isReady && (mSteamworks.isSteamRunningOnSteamDeck() || mSteamworks.isSteamInBigPictureMode());
	}

	public function showFloatingGamepadTextInputForField(field:DisplayObject) {
		var _loc2_:Stage = null;
		mSteamKeyboardField = null;
		if (field == null || field.stage == null) {
			Logger.warnch("Input", "Steam floating keyboard requested for a text field that is not on stage");
			_loc2_ = mDBFacade.stageRef;
			showFloatingGamepadTextInput(0, ASCompat.floatToInt(_loc2_.stageHeight / 2), _loc2_.stageWidth, ASCompat.floatToInt(_loc2_.stageHeight / 2));
			return;
		}
		var _loc5_ = field.getBounds(field.stage);
		var _loc4_ = Math.floor(_loc5_.left);
		var _loc3_ = Math.floor(_loc5_.top);
		if (showFloatingGamepadTextInput(_loc4_, _loc3_, ASCompat.floatToInt(Math.fceil(_loc5_.right) - _loc4_),
			ASCompat.floatToInt(Math.fceil(_loc5_.bottom) - _loc3_))) {
			mSteamKeyboardField = field;
		}
	}

	@:isVar var isSteamKeyboardTyping(get, never):Bool;

	function get_isSteamKeyboardTyping():Bool {
		if (mSteamKeyboardField == null) {
			return false;
		}
		if (mStageRef != null && mStageRef.focus == mSteamKeyboardField) {
			return true;
		}
		mSteamKeyboardField = null;
		return false;
	}

	function onSteamResponse(event:SteamEvent) {
		if (event.req_type == 35 || event.req_type == 34) {
			mSteamKeyboardField = null;
			startMouseGuard();
		}
	}

	function onFocusOut(event:FocusEvent) {
		var _loc2_ = mMouseFocusTarget != null && event.relatedObject == mMouseFocusTarget;
		mMouseFocusTarget = null;
		if (mSteamKeyboardField != null && event.target == mSteamKeyboardField && !_loc2_) {
			startMouseGuard();
		}
	}

	function startMouseGuard() {
		mMouseGuardUntil = flash.Lib.getTimer() + 300;
	}

	@:isVar var isMouseGuarded(get, never):Bool;

	function get_isMouseGuarded():Bool {
		return flash.Lib.getTimer() < mMouseGuardUntil;
	}

	function guardMouseAfterSteamKeyboard(event:MouseEvent) {
		switch (event.type) {
			case "mouseDown":
				mSwallowingMouseClick = false;
				mSwallowingMousePress = isMouseGuarded;
				if (!mSwallowingMousePress) {
					return;
				}

			case "mouseUp":
				if (!mSwallowingMousePress) {
					return;
				}
				mSwallowingMousePress = false;
				mSwallowingMouseClick = true;

			case "click":
				if (!mSwallowingMouseClick) {
					return;
				}
				mSwallowingMouseClick = false;
		}
		event.stopImmediatePropagation();
	}

	function guardMouseFocusAfterSteamKeyboard(event:FocusEvent) {
		if (isMouseGuarded) {
			event.preventDefault();
		} else {
			mMouseFocusTarget = event.relatedObject;
		}
	}

	function showFloatingGamepadTextInput(textFieldXPosition:Int, textFieldYPosition:Int, textFieldWidth:Int, textFieldHeight:Int):Bool {
		var _loc5_ = 0;
		if (!mSteamworks.showFloatingGamepadTextInput(_loc5_, textFieldXPosition, textFieldYPosition, textFieldWidth, textFieldHeight)) {
			Logger.warnch("Input", "Steam Input Manager couldn\'t open the virtual keyboard");
			return false;
		}
		return true;
	}

	public function playRumble(effect:RumbleEffect) {
		mControllerRumble.play(effect);
	}

	public function stopRumble() {
		mControllerRumble.stopAll();
	}

	@:isVar public var isRumbleEnabled(get, set):Bool;

	public function get_isRumbleEnabled():Bool {
		return mControllerRumble.isEnabled;
	}

	function set_isRumbleEnabled(value:Bool):Bool {
		return mControllerRumble.isEnabled = value;
	}
}
