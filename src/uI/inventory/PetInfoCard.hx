package uI.inventory;

import account.InventoryBaseInfo;
import account.PetInfo;
import brain.utils.TextUtil;
import facade.DBFacade;
import facade.GameMasterLocale;
import facade.Locale;
import uI.equipPicker.PetsWithEquipPicker;
import flash.display.MovieClip;

/*internal*/
class PetInfoCard extends TypedItemInfoCard {
	static inline final MAX_STARS = (5 : UInt);

	var mPetEquipPicker:PetsWithEquipPicker;

	public function new(card:ItemInfoCard, dbFacade:DBFacade, petEquipPicker:PetsWithEquipPicker) {
		super(card, dbFacade);
		mPetEquipPicker = petEquipPicker;
	}

	static function showStars(statClip:MovieClip, rating:UInt) {
		var _loc3_ = (0 : UInt);
		_loc3_ = (1 : UInt);
		while (_loc3_ <= 5) {
			ASCompat.setProperty((statClip : ASAny)["star" + _loc3_], "visible", rating >= _loc3_);
			_loc3_++;
		}
	}

	override public function destroy() {
		mPetEquipPicker = null;
		super.destroy();
	}

	override public function show(info:InventoryBaseInfo) {
		var sellBackPrice:UInt;
		var petInfo = ASCompat.reinterpretAs(info, PetInfo);
		var petStats = ASCompat.coerce((mCard.root : ASAny).pet_stats, flash.display.MovieClip);
		Locale.setText(ASCompat.coerce((petStats : ASAny).pet_stats_power.label, flash.text.TextField), "TAVERN_ATTACK_LABEL");
		Locale.setText(ASCompat.coerce((petStats : ASAny).pet_stats_speed.label, flash.text.TextField), "TAVERN_SPEED_LABEL");
		Locale.setText(ASCompat.coerce((petStats : ASAny).pet_stats_defense.label, flash.text.TextField), "TAVERN_DEFENSE_LABEL");
		ASCompat.setProperty((petStats : ASAny).petname_label, "visible", false);
		petStats.visible = true;
		showStars(ASCompat.coerce((petStats : ASAny).pet_stats_power, flash.display.MovieClip), petInfo.attackRating);
		showStars(ASCompat.coerce((petStats : ASAny).pet_stats_defense, flash.display.MovieClip), petInfo.defenseRating);
		showStars(ASCompat.coerce((petStats : ASAny).pet_stats_speed, flash.display.MovieClip), petInfo.speedRating);
		sellBackPrice = (petInfo.gmNpc.SellCoins : UInt);
		mCard.showSellPrice(sellBackPrice);
		TextUtil.setText(mCard.title, GameMasterLocale.getGameMasterSubString("PET_NAME", petInfo.gmNpc.Constant).toUpperCase());
		TextUtil.setText(mCard.description, GameMasterLocale.getGameMasterSubString("PET_DESCRIPTION", petInfo.gmNpc.Constant));
		mCard.loadIcon();
		mCard.mEquipButton.enabled = true;
		if (petInfo.EquippedHero == 0) {
			mCard.showEquipButton("ITEM_CARD_EQUIP", function() {
				mCard.moveFocusOffInfoCardBeforeEquip();
				mPetEquipPicker.handleItemDrop(null, petInfo, (1 : UInt));
			});
		} else {
			mCard.showEquipButton("ITEM_CARD_UNEQUIP", function() {
				mCard.moveFocusOffInfoCardBeforeEquip();
				mPetEquipPicker.unequipPet(petInfo);
			});
		}
		mCard.greyOut(false);
		if (sellBackPrice == 0) {
			mCard.hideSellButton();
		}
	}

	override public function hide() {
		ASCompat.setProperty((mCard.root : ASAny).pet_stats, "visible", false);
	}
}
