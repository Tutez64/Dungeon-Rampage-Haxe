package uI.inventory.chests;

import facade.DBFacade;
import facade.Locale;
import uI.popup.DBUIOneButtonPopup;

class ChestNotEnoughCoinsPopUp extends DBUIOneButtonPopup {
	public function new(dbFacade:DBFacade, closedCallback:ASFunction = null) {
		super(dbFacade, "CHEST_NOT_ENOUGH_COINS_POPUP", Locale.getString("SHOP_NOT_ENOUGH_COINS_TITLE"), Locale.getString("CHEST_NOT_ENOUGH_COINS_BODY"),
			Locale.getString("OK"), closedCallback, true, closedCallback);
	}
}
