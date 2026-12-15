package uI.inventory;

import account.InventoryBaseInfo;
import brain.uI.UIObject;
import facade.DBFacade;

/*internal*/
class TypedItemInfoCard {
	var mCard:ItemInfoCard;

	var mDBFacade:DBFacade;

	public function new(card:ItemInfoCard, dbFacade:DBFacade) {
		mCard = card;
		mDBFacade = dbFacade;
	}

	public function show(info:InventoryBaseInfo) {}

	public function hide() {}

	public function setupMenuNavigation(returnObject:UIObject) {}

	@:isVar public var fallbackFocus(get, never):UIObject;

	public function get_fallbackFocus():UIObject {
		return null;
	}

	public function destroy() {
		mCard = null;
		mDBFacade = null;
	}
}
