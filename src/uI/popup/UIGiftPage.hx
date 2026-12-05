package uI.popup;

import account.StoreServicesController;
import brain.assetRepository.SwfAsset;
import facade.DBFacade;
import facade.Locale;

class UIGiftPage extends UIOfferPopup {
	public function new(dbFacade:DBFacade, buyCallback:ASFunction, closeCallback:ASFunction) {
		super(dbFacade, Locale.getString("SHOP_GIFT_PAGE_TITLE"), StoreServicesController.GIFT_OFFERS, buyCallback, closeCallback, false, false, "POPUP_GIFT");
		if (mBuyCallback == null) {
			mBuyCallback = function(param1:String = null, param2:UInt = 0) {};
		}
	}

	override function setupUI(swfAsset:SwfAsset, titleText:String, content:ASAny, allowClose:Bool, closeCallback:ASFunction) {
		super.setupUI(swfAsset, titleText, content, allowClose, closeCallback);
	}
}
