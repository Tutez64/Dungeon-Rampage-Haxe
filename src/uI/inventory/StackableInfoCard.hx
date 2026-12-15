package uI.inventory;

import account.InventoryBaseInfo;
import account.StackableInfo;
import account.StoreServicesController;
import brain.logger.Logger;
import brain.utils.TextUtil;
import dBGlobals.DBGlobal;
import facade.DBFacade;
import facade.GameMasterLocale;
import facade.Locale;
import flash.text.TextField;

/*internal*/
class StackableInfoCard extends TypedItemInfoCard {
	static inline final ICON_OFFSET_X:Float = 55;

	var mEquipLimitTF:TextField;

	public function new(card:ItemInfoCard, dbFacade:DBFacade) {
		super(card, dbFacade);
		mEquipLimitTF = ASCompat.coerce((card.root : ASAny).equipLimit, flash.text.TextField);
	}

	override public function show(info:InventoryBaseInfo) {
		var _loc2_ = ASCompat.reinterpretAs(info, StackableInfo);
		mCard.hideEquipButton();
		setupEquipButton(_loc2_);
		TextUtil.setText(mCard.title, GameMasterLocale.getGameMasterSubString("STACKABLE_NAME", _loc2_.gmInventoryBase.Constant).toUpperCase());
		TextUtil.setText(mCard.description, GameMasterLocale.getGameMasterSubString("STACKABLE_DESCRIPTION", _loc2_.gmInventoryBase.Constant));
		mCard.loadIcon();
		mCard.setIconOffset(55);
		mCard.hideSellButton();
		mCard.mEquipButton.enabled = true;
		if (mCard.mEquipButton.visible) {
			mEquipLimitTF.visible = true;
			mEquipLimitTF.y = 115;
			TextUtil.setText(mEquipLimitTF, Locale.getString("EQUIP_LIMIT") + Std.string(_loc2_.gmStackable.EquipLimit));
		} else {
			mEquipLimitTF.visible = false;
		}
		mCard.greyOut(false);
	}

	override public function hide() {
		mEquipLimitTF.visible = false;
	}

	override public function destroy() {
		mEquipLimitTF = null;
		super.destroy();
	}

	function setupEquipButton(stackableInfo:StackableInfo) {
		if (stackableInfo.gmId == DBGlobal.RESSURECTION_POTION_STACK_ID || stackableInfo.gmId == DBGlobal.PARTYBOMB_POTION_STACK_ID) {
			return;
		}
		if (stackableInfo.gmStackable.AccountBooster) {
			mCard.showEquipButton("ITEM_CARD_USE", function() {
				StoreServicesController.useAccountBooster(mDBFacade, stackableInfo);
			});
		} else if (!stackableInfo.isEquipped) {
			mCard.showEquipButton("ITEM_CARD_EQUIP", function() {
				mCard.loadEquipOnAvatarPopup(true);
			});
		} else {
			mCard.mEquipButton.enabled = true;
			mCard.showEquipButton("ITEM_CARD_UNEQUIP", function() {
				mCard.moveFocusOffInfoCardBeforeEquip();
				unEquipConsumable(stackableInfo, mCard.refreshInventoryCallback);
			});
		}
	}

	function unEquipConsumable(stackableInfo:StackableInfo, successCallback:ASFunction) {
		var _loc3_ = mDBFacade.dbAccountInfo.inventoryInfo.getAvatarInfoForHeroType(mCard.heroEquipPicker.currentlySelectedHero.Id);
		if (_loc3_ == null) {
			Logger.error("No avatar info found for currently selected hero type: " + mCard.heroEquipPicker.currentlySelectedHero.Id);
			return;
		}
		mDBFacade.dbAccountInfo.inventoryInfo.unequipConsumableOffAvatar(_loc3_.id, stackableInfo.gmStackable.Id, (stackableInfo.equipSlot : UInt),
			successCallback);
	}
}
