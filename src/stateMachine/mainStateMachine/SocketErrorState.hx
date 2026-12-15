package stateMachine.mainStateMachine;

import brain.event.EventListeners;
import brain.stateMachine.State;
import brain.utils.MemoryTracker;
import facade.DBFacade;
import facade.Locale;
import uI.popup.DBUIOneButtonPopup;
import uI.popup.DBUIUnescapablePopup;
import flash.desktop.NativeApplication;
import flash.events.Event;

class SocketErrorState extends State {
	public static inline final NAME = "SocketErrorState";

	public static inline final MAINTENANCE_CODE = (1504 : UInt);

	var mDBFacade:DBFacade;

	public function new(dbFacade:DBFacade, finishedCallback:ASFunction = null) {
		mDBFacade = dbFacade;
		super("SocketErrorState", finishedCallback);
	}

	override public function enterState() {
		super.enterState();
		if (!mDBFacade.mainLoopRunning) {
			EventListeners.add(mDBFacade.stageRef, "enterFrame", pollSteamInputBeforeMainLoop);
		}
	}

	override public function exitState() {
		stopPollingSteamInput();
		super.exitState();
	}

	override public function destroy() {
		stopPollingSteamInput();
		super.destroy();
	}

	function pollSteamInputBeforeMainLoop(event:Event) {
		if (mDBFacade.mainLoopRunning) {
			stopPollingSteamInput();
			return;
		}
		mDBFacade.steamInputManager.runFrame();
		mDBFacade.steamInputManager.flushInputs();
	}

	function stopPollingSteamInput() {
		EventListeners.remove(mDBFacade.stageRef, "enterFrame", pollSteamInputBeforeMainLoop);
	}

	function errorDialogResponse() {
		NativeApplication.nativeApplication.exit();
	}

	public function enterReason(errorCode:UInt, errorText:String = ""):DBUIOneButtonPopup {
		var _loc3_:DBUIOneButtonPopup = null;
		if (errorCode == 60) {
			_loc3_ = new DBUIUnescapablePopup(mDBFacade, "SOCKET_CLOSED_IDLE_POPUP", Locale.getString("SOCKET_CLOSE_60_HEADER"),
				Locale.getString("SOCKET_CLOSE_60_TEXT"), Locale.getString("EXIT"), errorDialogResponse);
		} else if (errorCode == 61) {
			_loc3_ = new DBUIUnescapablePopup(mDBFacade, "SOCKET_CLOSED_DUPLICATE_LOGIN_POPUP", Locale.getString("SOCKET_CLOSE_61_HEADER"),
				Locale.getString("SOCKET_CLOSE_61_TEXT"), Locale.getString("EXIT"), errorDialogResponse);
		} else if (errorCode == 1504) {
			_loc3_ = new DBUIUnescapablePopup(mDBFacade, "MAINTENANCE_POPUP", Locale.getString("SOCKET_CLOSE_61_HEADER"), errorText, Locale.getString("EXIT"),
				errorDialogResponse);
		} else {
			_loc3_ = new DBUIUnescapablePopup(mDBFacade, "SOCKET_UNEXPECTED_CLOSE_POPUP", Locale.getString("SOCKET_UNEXPECT_CLOSE"),
				Locale.getError((errorCode : Int)) + "\n" + errorText, Locale.getString("CENTER_BUTTON_POPUP_RELOAD_TEXT"), errorDialogResponse);
		}
		MemoryTracker.track(_loc3_, "DBUIOneButtonPopup - created in SocketErrorState.enterReason()");
		mDBFacade.enteringSocketError();
		return _loc3_;
	}
}
