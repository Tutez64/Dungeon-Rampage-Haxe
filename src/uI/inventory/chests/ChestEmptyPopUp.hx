package uI.inventory.chests;

import facade.DBFacade;
import facade.Locale;
import uI.popup.DBUIOneButtonPopup;

class ChestEmptyPopUp extends DBUIOneButtonPopup {
	public function new(dbFacade:DBFacade, closedCallback:ASFunction = null) {
		super(dbFacade, "CHEST_EMPTY_POPUP", Locale.getString("CHEST_EMPTY_TITLE"), Locale.getString("CHEST_EMPTY_BODY"), Locale.getString("OK"),
			closedCallback, true, closedCallback);
	}
}
