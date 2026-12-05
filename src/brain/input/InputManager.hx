package brain.input;

import brain.event.EventListeners;
import brain.facade.Facade;
import brain.logger.Logger;
import brain.utils.MemoryTracker;
import flash.display.DisplayObject;
import flash.events.Event;
import flash.events.KeyboardEvent;
import flash.events.MouseEvent;

class InputManager {
	public static inline final KEY_CODE_COUNT = 256;

	var mEnabled:Bool = false;

	var mKeysDown:Vector<Bool> = new Vector((256 : UInt));

	var mNumberOfKeysDown:Int = 0;

	var mKeysPressed:Vector<Int> = new Vector((256 : UInt));

	var mKeysReleased:Vector<Int> = new Vector((256 : UInt));

	var mNumberOfKeysPressed:Int = 0;

	var mNumberOfKeysReleased:Int = 0;

	var mMouseWheelDelta:Int = 0;

	var mMouseWheelOwners:Vector<DisplayObject> = new Vector();

	public var lastKey:Int = 0;

	public var mouseDown:Bool = false;

	public var mouseUp:Bool = true;

	public var mousePressed:Bool = false;

	public var mouseReleased:Bool = false;

	public var mouseWheel:Bool = false;

	var mFacade:Facade;

	public var disableInputs:Bool = false;

	var menuNavigationCallback:ASFunction;

	public function new(facade:Facade) {
		mFacade = facade;
		MemoryTracker.track(mKeysDown, "Vector.<Boolean> - keys down state in InputManager()", "brain");
		MemoryTracker.track(mKeysPressed, "Vector.<int> - keys pressed in InputManager()", "brain");
		MemoryTracker.track(mKeysReleased, "Vector.<int> - keys released in InputManager()", "brain");
		enable();
	}

	public function registerMenuNavigationCallback(callback:ASFunction) {
		menuNavigationCallback = callback;
	}

	public function unregisterKeyPressedCallback(callback:ASAny) {
		if (menuNavigationCallback != null) {
			menuNavigationCallback = null;
			return;
		}
		Logger.warn("Unregistering MenuNavigation shouldn\'t have an empty callback");
	}

	@:isVar public var mouseWheelDelta(get, never):Int;

	public function get_mouseWheelDelta():Int {
		if (mouseWheel) {
			mouseWheel = false;
			return mMouseWheelDelta;
		}
		return 0;
	}

	@:isVar public var mouseX(get, never):Int;

	public function get_mouseX():Int {
		return ASCompat.floatToInt(mFacade.scalingRoot.mouseX);
	}

	@:isVar public var mouseY(get, never):Int;

	public function get_mouseY():Int {
		return ASCompat.floatToInt(mFacade.scalingRoot.mouseY);
	}

	@:isVar public var mouseFlashX(get, never):Int;

	public function get_mouseFlashX():Int {
		return ASCompat.floatToInt(mFacade.scalingRoot.mouseX);
	}

	@:isVar public var mouseFlashY(get, never):Int;

	public function get_mouseFlashY():Int {
		return ASCompat.floatToInt(mFacade.scalingRoot.mouseY);
	}

	public function check(input:ASAny):Bool {
		return ASCompat.toNumber(input) < 0 ? mNumberOfKeysDown > 0 : mKeysDown[ASCompat.toInt(input)];
	}

	public function pressed(input:ASAny):Bool {
		return ASCompat.toBool(ASCompat.toNumber(input) < 0 ? mNumberOfKeysPressed != 0 : mKeysPressed.indexOf(ASCompat.toInt(input)) >= 0);
	}

	public function released(input:ASAny):Bool {
		return ASCompat.toBool(ASCompat.toNumber(input) < 0 ? mNumberOfKeysReleased != 0 : mKeysReleased.indexOf(ASCompat.toInt(input)) >= 0);
	}

	function enable() {
		EventListeners.add(mFacade.stageRef, "keyDown", onKeyDown);
		EventListeners.add(mFacade.stageRef, "keyUp", onKeyUp);
		EventListeners.add(mFacade.stageRef, "mouseDown", onMouseDown);
		EventListeners.add(mFacade.stageRef, "mouseUp", onMouseUp);
		EventListeners.add(mFacade.stageRef, "mouseWheel", onMouseWheel);
		EventListeners.add(mFacade.stageRef, "mouseLeave", onMouseLeave);
		EventListeners.add(mFacade.stageRef, "deactivate", onDeactivate);
	}

	public function flush() {
		while (mNumberOfKeysPressed-- != 0) {
			mKeysPressed[mNumberOfKeysPressed] = -1;
		}
		mNumberOfKeysPressed = 0;
		while (mNumberOfKeysReleased-- != 0) {
			mKeysReleased[mNumberOfKeysReleased] = -1;
		}
		mNumberOfKeysReleased = 0;
		mousePressed = false;
		mouseReleased = false;
	}

	public function clear() {
		flush();
		var _loc1_ = mKeysDown.length;
		while (_loc1_-- != 0) {
			mKeysDown[_loc1_] = false;
		}
		mNumberOfKeysDown = 0;
	}

	function onKeyDown(e:KeyboardEvent = null) {
		var _loc2_ = 0;
		if (!disableInputs) {
			_loc2_ = lastKey = (e.keyCode : Int);
			if (!mKeysDown[_loc2_]) {
				mKeysDown[_loc2_] = true;
				mNumberOfKeysDown = mNumberOfKeysDown + 1;
				mKeysPressed[mNumberOfKeysPressed++] = _loc2_;
			}
			if (menuNavigationCallback != null) {
				menuNavigationCallback(_loc2_);
			}
		}
	}

	function onKeyUp(e:KeyboardEvent) {
		if (!disableInputs) {
			releaseKey((e.keyCode : Int));
		}
	}

	public function releaseKey(code:Int) {
		if (code < 0 || code >= mKeysDown.length) {
			return;
		}
		if (mKeysDown[code]) {
			mKeysDown[code] = false;
			mNumberOfKeysDown = mNumberOfKeysDown - 1;
			mKeysReleased[mNumberOfKeysReleased++] = code;
		}
	}

	function onDeactivate(e:Event) {
		clear();
	}

	function onMouseLeave(e:Event) {
		clear();
	}

	public function onMouseDown(e:MouseEvent) {
		if (!disableInputs) {
			mouseDown = true;
			mouseUp = false;
			mousePressed = true;
		}
	}

	public function onMouseUp(e:MouseEvent) {
		if (!disableInputs) {
			mouseUp = true;
			mouseDown = false;
			mouseReleased = true;
		}
	}

	public function addMouseWheelOwner(owner:DisplayObject) {
		if (owner != null && mMouseWheelOwners.indexOf(owner) < 0) {
			mMouseWheelOwners.push(owner);
		}
	}

	public function removeMouseWheelOwner(owner:DisplayObject) {
		var _loc2_ = mMouseWheelOwners.indexOf(owner);
		if (_loc2_ >= 0) {
			mMouseWheelOwners.splice(_loc2_, (1 : UInt));
		}
	}

	function isOverMouseWheelOwner(target:DisplayObject):Bool {
		var _loc2_:DisplayObject = null;
		if (mMouseWheelOwners.length == 0) {
			return false;
		}
		_loc2_ = target;
		while (_loc2_ != null) {
			if (mMouseWheelOwners.indexOf(_loc2_) >= 0) {
				return true;
			}
			_loc2_ = _loc2_.parent;
		}
		return false;
	}

	function onMouseWheel(e:MouseEvent) {
		if (!disableInputs && !isOverMouseWheelOwner(ASCompat.dynamicAs(e.target, DisplayObject))) {
			mouseWheel = true;
			mMouseWheelDelta = e.delta;
		}
	}

	public function enableControls() {
		clear();
		disableInputs = false;
	}

	public function disableControls() {
		clear();
		disableInputs = true;
	}
}
